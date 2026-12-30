// lib/features/budget/presentation/screens/budget_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glufri/core/l10n/app_localizations.dart';
import 'package:glufri/features/backup/domain/auth_repository.dart';
import 'package:glufri/features/backup/domain/sync_service.dart';
import 'package:glufri/features/budget/data/models/budget_model.dart';
import 'package:glufri/features/budget/domain/celiac_voucher_presets.dart';
import 'package:glufri/features/budget/presentation/providers/budget_providers.dart';
import 'package:glufri/features/statistics/presentation/screens/statistics_screen.dart';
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

  void _goToCurrentMonth() {
    final now = DateTime.now();
    _loadedKey = null;
    ref.read(selectedBudgetMonthProvider.notifier).state = DateTime(
      now.year,
      now.month,
    );
  }

  double? _parseBudgetInput(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final parsed = double.tryParse(trimmed.replaceAll(',', '.'));
    if (parsed == null || parsed < 0) return -1;
    return parsed;
  }

  String _capitalize(String value) {
    if (value.isEmpty) return value;
    return '${value[0].toUpperCase()}${value.substring(1)}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final selectedMonth = ref.watch(selectedBudgetMonthProvider);
    final now = DateTime.now();
    final isCurrentMonth =
        selectedMonth.year == now.year && selectedMonth.month == now.month;
    final monthKey = '${selectedMonth.year}-${selectedMonth.month}';
    final monthName = _capitalize(
      DateFormat.yMMMM(
        Localizations.localeOf(context).languageCode,
      ).format(selectedMonth),
    );
    final prevMonth = DateTime(selectedMonth.year, selectedMonth.month - 1);

    final budgetAsync = ref.watch(budgetForMonthProvider(selectedMonth));
    final prevBudget = ref.watch(budgetForMonthProvider(prevMonth)).valueOrNull;
    final voucherConfig = ref.watch(celiacVoucherProvider);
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
            icon: const Icon(Icons.bar_chart_rounded),
            tooltip: l10n.statisticsOpenTooltip,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const StatisticsScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: budgetAsync.isLoading ? null : _saveBudget,
            tooltip: l10n.saveBudget,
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
          final gfLimit =
              (budget?.glutenFreeBudget != null && budget!.glutenFreeBudget! > 0)
              ? budget.glutenFreeBudget
              : null;
          final totalLimit =
              (budget?.totalBudget != null && budget!.totalBudget! > 0)
              ? budget.totalBudget
              : null;
          final hasAnyBudget = gfLimit != null || totalLimit != null;
          final prevHasBudget =
              (prevBudget?.glutenFreeBudget != null &&
                  prevBudget!.glutenFreeBudget! > 0) ||
              (prevBudget?.totalBudget != null && prevBudget!.totalBudget! > 0);

          final gfStatus = computeBudgetStatus(
            spending.spentGlutenFree,
            gfLimit,
          );
          final totalStatus = computeBudgetStatus(
            spending.spentTotal,
            totalLimit,
          );
          final isExceeded =
              gfStatus == BudgetStatus.exceeded ||
              totalStatus == BudgetStatus.exceeded;
          final isWarning =
              !isExceeded &&
              (gfStatus == BudgetStatus.warning ||
                  totalStatus == BudgetStatus.warning);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Selettore mese
                Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.chevron_left),
                          onPressed: () => _changeMonth(-1),
                        ),
                        Expanded(
                          child: Column(
                            children: [
                              Text(
                                monthName,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                l10n.budgetPurchasesCount(
                                  spending.purchaseCount,
                                ),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (!isCurrentMonth)
                          TextButton(
                            onPressed: _goToCurrentMonth,
                            child: Text(l10n.budgetCurrentMonthAction),
                          ),
                        IconButton(
                          icon: const Icon(Icons.chevron_right),
                          onPressed: () => _changeMonth(1),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Alert di stato (soglia 80% / superamento)
                if (isExceeded || isWarning) ...[
                  _BudgetAlertBanner(
                    isExceeded: isExceeded,
                    message: isExceeded
                        ? l10n.budgetExceededWarning
                        : l10n.budgetApproachingWarning,
                  ),
                  const SizedBox(height: 12),
                ],

                // Suggerimento quando non è impostato alcun budget
                if (!hasAnyBudget) ...[
                  Card(
                    color: theme.colorScheme.secondaryContainer.withValues(
                      alpha: 0.5,
                    ),
                    elevation: 0,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                color: theme.colorScheme.onSecondaryContainer,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  l10n.budgetNotSetHint,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color:
                                        theme.colorScheme.onSecondaryContainer,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (prevHasBudget) ...[
                            const SizedBox(height: 10),
                            OutlinedButton.icon(
                              icon: const Icon(Icons.copy, size: 18),
                              label: Text(l10n.budgetCopyPreviousMonth),
                              onPressed: () =>
                                  _copyAndSaveBudget(prevBudget),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],

                // Metriche di spesa vs budget
                Text(l10n.budgetTrend, style: theme.textTheme.titleLarge),
                const SizedBox(height: 10),
                _BudgetMetricCard(
                  icon: voucherConfig.enabled
                      ? Icons.medical_services_outlined
                      : Icons.verified,
                  label: voucherConfig.enabled
                      ? l10n.celiacVoucherActiveLabel
                      : l10n.glutenFree,
                  spent: spending.spentGlutenFree,
                  budget: gfLimit,
                  baseColor: Colors.green.shade700,
                ),
                const SizedBox(height: 10),
                _BudgetMetricCard(
                  icon: Icons.account_balance_wallet_outlined,
                  label: l10n.total,
                  spent: spending.spentTotal,
                  budget: totalLimit,
                  baseColor: theme.colorScheme.primary,
                  footerText:
                      '${l10n.other}: ${spentOther.toStringAsFixed(2)} €',
                ),

                const SizedBox(height: 20),

                // Modalità Buono Celiachia (ASL/SSN)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          secondary: Icon(
                            Icons.medical_services_outlined,
                            color: Colors.green.shade700,
                          ),
                          title: Text(
                            l10n.celiacVoucherTitle,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(l10n.celiacVoucherSubtitle),
                          value: voucherConfig.enabled,
                          onChanged: (enabled) => ref
                              .read(celiacVoucherProvider.notifier)
                              .setEnabled(enabled),
                        ),
                        if (voucherConfig.enabled) ...[
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              for (final preset in kCeliacVoucherPresets)
                                ChoiceChip(
                                  label: Text(
                                    '${_presetLabel(l10n, preset.id)} · ${preset.monthlyAmount.toStringAsFixed(0)} €',
                                  ),
                                  selected: voucherConfig.presetId == preset.id,
                                  onSelected: (_) =>
                                      _applyCeliacVoucherPreset(preset),
                                ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Form di impostazione budget con pulsante Salva visibile
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          l10n.setBudget,
                          style: theme.textTheme.titleLarge,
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
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          icon: const Icon(Icons.save),
                          label: Text(l10n.saveBudget),
                          onPressed: _saveBudget,
                        ),
                        if (hasAnyBudget) ...[
                          const SizedBox(height: 8),
                          TextButton.icon(
                            icon: Icon(
                              Icons.delete_outline,
                              color: theme.colorScheme.error,
                            ),
                            label: Text(
                              l10n.budgetClearAction,
                              style: TextStyle(color: theme.colorScheme.error),
                            ),
                            onPressed: _clearBudget,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  String _presetLabel(AppLocalizations l10n, String id) {
    return switch (id) {
      'age_6m_5y' => l10n.celiacVoucherAge6m5y,
      'age_6_9' => l10n.celiacVoucherAge6_9,
      'age_10_13_m' => l10n.celiacVoucherAge10_13M,
      'age_10_13_f' => l10n.celiacVoucherAge10_13F,
      'age_14_17_m' => l10n.celiacVoucherAge14_17M,
      'age_14_17_f' => l10n.celiacVoucherAge14_17F,
      'age_18_59_m' => l10n.celiacVoucherAge18_59M,
      'age_18_59_f' => l10n.celiacVoucherAge18_59F,
      'age_60_m' => l10n.celiacVoucherAge60M,
      'age_60_f' => l10n.celiacVoucherAge60F,
      _ => id,
    };
  }

  Future<void> _applyCeliacVoucherPreset(CeliacVoucherPreset preset) async {
    final l10n = AppLocalizations.of(context)!;
    await ref.read(celiacVoucherProvider.notifier).selectPreset(preset);
    _gfController.text = preset.monthlyAmount.toStringAsFixed(0);
    await _saveBudget();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          l10n.celiacVoucherPresetApplied(
            preset.monthlyAmount.toStringAsFixed(0),
          ),
        ),
      ),
    );
  }

  Future<void> _copyAndSaveBudget(BudgetModel source) async {
    _gfController.text = source.glutenFreeBudget?.toString() ?? '';
    _totalController.text = source.totalBudget?.toString() ?? '';
    await _saveBudget();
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

  Future<void> _clearBudget() async {
    final l10n = AppLocalizations.of(context)!;
    final box = await ref.read(budgetBoxProvider.future);
    final selectedMonth = ref.read(selectedBudgetMonthProvider);
    final id = '${selectedMonth.year}-${selectedMonth.month}';

    await box.delete(id);
    try {
      final user = ref.read(firebaseAuthProvider).currentUser;
      if (user != null) {
        await ref
            .read(firestoreProvider)
            .collection('users')
            .doc(user.uid)
            .collection('budgets')
            .doc(id)
            .delete();
      }
    } catch (e) {
      debugPrint("[Sync Budget] Errore sync (delete budget): $e");
    }

    _gfController.clear();
    _totalController.clear();
    _loadedKey = id;
    ref.invalidate(budgetForMonthProvider(selectedMonth));
    ref.invalidate(currentMonthBudgetProvider);

    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(l10n.budgetCleared)));
    FocusScope.of(context).unfocus();
  }
}

class _BudgetAlertBanner extends StatelessWidget {
  final bool isExceeded;
  final String message;

  const _BudgetAlertBanner({required this.isExceeded, required this.message});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = isExceeded ? theme.colorScheme.error : Colors.orange.shade800;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Row(
        children: [
          Icon(
            isExceeded ? Icons.error_outline : Icons.warning_amber_rounded,
            color: color,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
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

class _BudgetMetricCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final double spent;
  final double? budget;
  final Color baseColor;
  final String? footerText;

  const _BudgetMetricCard({
    required this.icon,
    required this.label,
    required this.spent,
    required this.budget,
    required this.baseColor,
    this.footerText,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final status = computeBudgetStatus(spent, budget);
    final hasBudget = budget != null && budget! > 0;
    final rawRatio = hasBudget ? (spent / budget!) : 0.0;
    final percent = hasBudget ? (rawRatio * 100).round() : 0;

    final color = switch (status) {
      BudgetStatus.exceeded => theme.colorScheme.error,
      BudgetStatus.warning => Colors.orange.shade800,
      _ => baseColor,
    };

    final diff = hasBudget ? budget! - spent : 0.0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 22),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    label,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (hasBudget)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '$percent%',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: color,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              hasBudget
                  ? '${spent.toStringAsFixed(2)} € / ${budget!.toStringAsFixed(2)} €'
                  : '${spent.toStringAsFixed(2)} €',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            if (hasBudget) ...[
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: rawRatio.clamp(0.0, 1.0),
                minHeight: 10,
                borderRadius: BorderRadius.circular(6),
                backgroundColor: color.withValues(alpha: 0.18),
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
              const SizedBox(height: 6),
              Text(
                diff < 0
                    ? l10n.budgetExceededAmount((-diff).toStringAsFixed(2))
                    : l10n.budgetRemainingAmount(diff.toStringAsFixed(2)),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            if (footerText != null) ...[
              const SizedBox(height: 4),
              Text(
                footerText!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
