// lib/features/budget/presentation/screens/budget_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glufri/core/l10n/app_localizations.dart';
import 'package:glufri/features/backup/domain/auth_repository.dart';
import 'package:glufri/features/backup/domain/sync_service.dart';
import 'package:glufri/features/budget/data/models/budget_model.dart';
import 'package:glufri/features/budget/presentation/providers/budget_providers.dart';
import 'package:intl/intl.dart';

class BudgetScreen extends ConsumerStatefulWidget {
  const BudgetScreen({super.key});

  @override
  ConsumerState<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends ConsumerState<BudgetScreen> {
  final _gfController = TextEditingController();
  final _totalController = TextEditingController();
  String? _loadedKey;

  @override
  void dispose() {
    _gfController.dispose();
    _totalController.dispose();
    super.dispose();
  }

  void _syncControllers(String monthKey, BudgetModel? budget) {
    if (_loadedKey == monthKey) return;
    _loadedKey = monthKey;
    _gfController.text = budget?.glutenFreeBudget?.toString() ?? '';
    _totalController.text = budget?.totalBudget?.toString() ?? '';
  }

  void _changeMonth(int delta) {
    final current = ref.read(selectedBudgetMonthProvider);
    final next = DateTime(current.year, current.month + delta);
    _loadedKey = null;
    ref.read(selectedBudgetMonthProvider.notifier).state = next;
  }

  double? _parseBudgetInput(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final parsed = double.tryParse(trimmed.replaceAll(',', '.'));
    if (parsed == null || parsed < 0) return -1;
    return parsed;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final selectedMonth = ref.watch(selectedBudgetMonthProvider);
    final monthKey = '${selectedMonth.year}-${selectedMonth.month}';
    final monthName = DateFormat.yMMMM(
      Localizations.localeOf(context).languageCode,
    ).format(selectedMonth);

    final budgetAsync = ref.watch(budgetForMonthProvider(selectedMonth));
    final spending = ref.watch(
      spendingForMonthProvider(
        MonthlySpendingKey(
          year: selectedMonth.year,
          month: selectedMonth.month,
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu),
          tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
          onPressed: () => Scaffold.of(context).openDrawer(),
        ),
        title: Text(l10n.budgetScreenTitle(monthName)),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: budgetAsync.isLoading ? null : _saveBudget,
            tooltip: l10n.save,
          ),
        ],
      ),
      body: budgetAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, st) => Center(child: Text(l10n.genericError(err))),
        data: (budget) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              _syncControllers(monthKey, budget);
            }
          });
          final spentOther = spending.spentTotal - spending.spentGlutenFree;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Selettore mese
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.chevron_left),
                      onPressed: () => _changeMonth(-1),
                    ),
                    Text(
                      monthName,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.chevron_right),
                      onPressed: () => _changeMonth(1),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Sezione Spesa vs Budget
                Text(l10n.budgetTrend, style: theme.textTheme.headlineSmall),
                const SizedBox(height: 16),
                _BudgetProgressIndicator(
                  label: l10n.glutenFree,
                  spent: spending.spentGlutenFree,
                  budget: budget?.glutenFreeBudget,
                  color: Colors.green,
                ),
                const SizedBox(height: 12),
                _BudgetProgressIndicator(
                  label: l10n.other,
                  spent: spentOther,
                  budget: null,
                  color: Colors.orange,
                ),
                const SizedBox(height: 12),
                _BudgetProgressIndicator(
                  label: l10n.total,
                  spent: spending.spentTotal,
                  budget: budget?.totalBudget,
                  color: theme.colorScheme.primary,
                ),

                const Divider(height: 48),

                // Sezione per impostare i budget
                Text(
                  l10n.setBudget,
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: 16),
                _BudgetTextField(
                  controller: _gfController,
                  label: l10n.budgetGlutenFree,
                ),
                const SizedBox(height: 12),
                _BudgetTextField(
                  controller: _totalController,
                  label: l10n.budgetTotal,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _saveBudget() async {
    final l10n = AppLocalizations.of(context)!;
    final newGfBudget = _parseBudgetInput(_gfController.text);
    final newTotalBudget = _parseBudgetInput(_totalController.text);

    if (newGfBudget == -1 || newTotalBudget == -1) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.budgetInvalidAmount),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
      return;
    }

    final box = await ref.read(budgetBoxProvider.future);
    final selectedMonth = ref.read(selectedBudgetMonthProvider);
    final id = '${selectedMonth.year}-${selectedMonth.month}';

    final budget = BudgetModel(
      id: id,
      year: selectedMonth.year,
      month: selectedMonth.month,
      glutenFreeBudget: newGfBudget,
      totalBudget: newTotalBudget,
    );

    // 1. Salva in locale
    await box.put(id, budget);
    debugPrint("[Sync Budget] Budget per '$id' salvato in Hive.");

    // 2. Prova a salvare in cloud
    try {
      final user = ref.read(firebaseAuthProvider).currentUser;
      if (user != null) {
        final remoteCollection = ref
            .read(firestoreProvider)
            .collection('users')
            .doc(user.uid)
            .collection('budgets');

        await remoteCollection.doc(id).set(budget.toJson());
        debugPrint(
          "[Sync Budget] Budget per '$id' salvato anche su Firestore.",
        );
      }
    } catch (e) {
      debugPrint(
        "[Sync Budget] Errore sync (save budget) su cloud (probabilmente offline): $e",
      );
    }

    _loadedKey = id;
    ref.invalidate(budgetForMonthProvider(selectedMonth));
    ref.invalidate(currentMonthBudgetProvider);

    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(l10n.budgetSaved)));
    FocusScope.of(context).unfocus();
  }
}

class _BudgetTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  const _BudgetTextField({required this.controller, required this.label});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        suffixText: '€',
        border: const OutlineInputBorder(),
      ),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
    );
  }
}

class _BudgetProgressIndicator extends StatelessWidget {
  final String label;
  final double spent;
  final double? budget;
  final Color color;

  const _BudgetProgressIndicator({
    required this.label,
    required this.spent,
    required this.budget,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasBudget = budget != null && budget! > 0;
    final progress = hasBudget ? (spent / budget!) : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: theme.textTheme.titleMedium),
            Text(
              '${spent.toStringAsFixed(2)} € ${hasBudget ? "/ ${budget!.toStringAsFixed(2)} €" : ""}',
              style: theme.textTheme.titleMedium,
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (hasBudget)
          LinearProgressIndicator(
            value: progress.clamp(0.0, 1.0),
            minHeight: 12,
            borderRadius: BorderRadius.circular(6),
            backgroundColor: color.withValues(alpha: 0.2),
            valueColor: AlwaysStoppedAnimation<Color>(
              progress > 1.0 ? Colors.red : color,
            ),
          ),
      ],
    );
  }
}
