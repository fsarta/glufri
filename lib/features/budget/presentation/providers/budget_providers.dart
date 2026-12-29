// lib/features/budget/presentation/providers/budget_providers.dart

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glufri/features/backup/presentation/providers/user_provider.dart';
import 'package:glufri/features/budget/data/models/budget_model.dart';
import 'package:glufri/features/purchase/data/datasources/purchase_local_datasource.dart';
import 'package:glufri/features/purchase/presentation/providers/cart_provider.dart';
import 'package:glufri/features/purchase/presentation/providers/purchase_providers.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Mese attualmente selezionato nella schermata Budget (normalizzato al 1° del mese).
final selectedBudgetMonthProvider = StateProvider<DateTime>((ref) {
  final now = DateTime.now();
  return DateTime(now.year, now.month);
});

/// Provider Asincrono per il box Hive dei budget (separato per utente).
final budgetBoxProvider = FutureProvider<Box<BudgetModel>>((ref) async {
  final user = ref.watch(userProvider);
  final userId = user?.uid ?? localUserId;
  final boxName = 'budgets_$userId';

  return await Hive.openBox<BudgetModel>(boxName);
});

/// Provider che fornisce il budget per uno specifico mese.
final budgetForMonthProvider = FutureProvider.family<BudgetModel?, DateTime>((
  ref,
  month,
) async {
  final box = await ref.watch(budgetBoxProvider.future);
  final id = '${month.year}-${month.month}';
  return box.get(id);
});

/// Provider che fornisce il budget per il MESE CORRENTE.
final currentMonthBudgetProvider = FutureProvider<BudgetModel?>((ref) async {
  final now = DateTime.now();
  return ref.watch(budgetForMonthProvider(DateTime(now.year, now.month)).future);
});

/// Un piccolo modello per contenere la spesa calcolata del mese.
class MonthlySpending {
  final double spentGlutenFree;
  final double spentTotal;
  const MonthlySpending(this.spentGlutenFree, this.spentTotal);
}

/// Contiene i valori calcolati per il budget rimanente.
class BudgetResidue {
  final double? residueGlutenFree;
  final double? residueTotal;
  const BudgetResidue({this.residueGlutenFree, this.residueTotal});
}

class MonthlySpendingKey {
  final int year;
  final int month;
  final String? purchaseIdToExclude;

  const MonthlySpendingKey({
    required this.year,
    required this.month,
    this.purchaseIdToExclude,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MonthlySpendingKey &&
          runtimeType == other.runtimeType &&
          year == other.year &&
          month == other.month &&
          purchaseIdToExclude == other.purchaseIdToExclude;

  @override
  int get hashCode => Object.hash(year, month, purchaseIdToExclude);
}

/// Provider che calcola la spesa totale per un dato mese usando tutti gli acquisti
/// (non influenzati dai filtri della cronologia).
final spendingForMonthProvider = Provider.autoDispose
    .family<MonthlySpending, MonthlySpendingKey>((ref, key) {
      final purchases = ref.watch(allPurchasesProvider).valueOrNull ?? [];

      final monthPurchases = purchases.where(
        (p) =>
            p.date.year == key.year &&
            p.date.month == key.month &&
            p.id != key.purchaseIdToExclude,
      );

      final spentGf = monthPurchases.map((p) => p.totalGlutenFree).sum;
      final spentTotal = monthPurchases.map((p) => p.total).sum;

      return MonthlySpending(spentGf, spentTotal);
    });

/// Provider che calcola la spesa totale per il mese corrente.
final currentMonthSpendingProvider = Provider.autoDispose
    .family<MonthlySpending, String?>((ref, purchaseIdToExclude) {
      final now = DateTime.now();
      return ref.watch(
        spendingForMonthProvider(
          MonthlySpendingKey(
            year: now.year,
            month: now.month,
            purchaseIdToExclude: purchaseIdToExclude,
          ),
        ),
      );
    });

/// Provider che calcola il budget rimanente in tempo reale,
/// tenendo conto del budget impostato, della spesa passata e del carrello attuale.
final budgetResidueProvider = Provider.autoDispose<BudgetResidue>((ref) {
  final cartState = ref.watch(cartProvider);
  final cartGfTotal = cartState.items
      .where((i) => i.isGlutenFree)
      .fold(0.0, (sum, i) => sum + i.subtotal);
  final cartTotal = cartState.total;

  final budget = ref.watch(currentMonthBudgetProvider).valueOrNull;

  final previousSpending = ref.watch(
    currentMonthSpendingProvider(cartState.originalPurchaseId),
  );

  double? residueGf;
  if (budget?.glutenFreeBudget != null) {
    residueGf =
        budget!.glutenFreeBudget! -
        (previousSpending.spentGlutenFree + cartGfTotal);
  }

  double? residueTotal;
  if (budget?.totalBudget != null) {
    residueTotal =
        budget!.totalBudget! - (previousSpending.spentTotal + cartTotal);
  }

  return BudgetResidue(
    residueGlutenFree: residueGf,
    residueTotal: residueTotal,
  );
});
