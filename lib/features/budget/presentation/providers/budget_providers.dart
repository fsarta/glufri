// lib/features/budget/presentation/providers/budget_providers.dart

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glufri/features/backup/presentation/providers/user_provider.dart';
import 'package:glufri/features/budget/data/models/budget_model.dart';
import 'package:glufri/features/budget/domain/celiac_voucher_presets.dart';
import 'package:glufri/features/purchase/data/datasources/purchase_local_datasource.dart';
import 'package:glufri/features/purchase/presentation/providers/cart_provider.dart';
import 'package:glufri/features/purchase/presentation/providers/purchase_providers.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Stato visivo rispetto al limite di budget impostato.
enum BudgetStatus { none, ok, warning, exceeded }

/// Calcola lo stato del budget (soglia di attenzione all'80%).
BudgetStatus computeBudgetStatus(double spent, double? limit) {
  if (limit == null || limit <= 0) return BudgetStatus.none;
  if (spent > limit) return BudgetStatus.exceeded;
  if (spent / limit >= 0.8) return BudgetStatus.warning;
  return BudgetStatus.ok;
}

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
/// Se il mese non ha un budget Senza Glutine manuale ma la modalità Buono Celiachia
/// con applicazione automatica è attiva, applica automaticamente il tetto del buono.
final budgetForMonthProvider = FutureProvider.family<BudgetModel?, DateTime>((
  ref,
  month,
) async {
  final box = await ref.watch(budgetBoxProvider.future);
  final voucher = ref.watch(celiacVoucherProvider);
  final id = '${month.year}-${month.month}';
  final stored = box.get(id);

  if (stored != null &&
      stored.glutenFreeBudget != null &&
      stored.glutenFreeBudget! > 0) {
    return stored;
  }

  final voucherAmount = voucher.effectiveAmount;
  if (voucher.enabled &&
      voucher.autoApplyMonthly &&
      voucherAmount != null &&
      voucherAmount > 0) {
    return BudgetModel(
      id: id,
      year: month.year,
      month: month.month,
      glutenFreeBudget: voucherAmount,
      totalBudget: stored?.totalBudget,
    );
  }

  return stored;
});

/// Provider che fornisce il budget per il MESE CORRENTE.
final currentMonthBudgetProvider = FutureProvider<BudgetModel?>((ref) async {
  final now = DateTime.now();
  return ref.watch(
    budgetForMonthProvider(DateTime(now.year, now.month)).future,
  );
});

/// Modello che contiene la spesa calcolata e il numero di acquisti del mese.
class MonthlySpending {
  final double spentGlutenFree;
  final double spentTotal;
  final int purchaseCount;
  const MonthlySpending(
    this.spentGlutenFree,
    this.spentTotal, {
    this.purchaseCount = 0,
  });
}

/// Contiene i valori calcolati per il budget rimanente (con carrello incluso).
class BudgetResidue {
  final double? residueGlutenFree;
  final double? residueTotal;
  final double? limitGlutenFree;
  final double? limitTotal;
  final double projectedGlutenFree;
  final double projectedTotal;

  const BudgetResidue({
    this.residueGlutenFree,
    this.residueTotal,
    this.limitGlutenFree,
    this.limitTotal,
    this.projectedGlutenFree = 0,
    this.projectedTotal = 0,
  });

  bool get hasAnyBudget =>
      (limitGlutenFree != null && limitGlutenFree! > 0) ||
      (limitTotal != null && limitTotal! > 0);

  BudgetStatus get statusGlutenFree =>
      computeBudgetStatus(projectedGlutenFree, limitGlutenFree);

  BudgetStatus get statusTotal =>
      computeBudgetStatus(projectedTotal, limitTotal);

  BudgetStatus get overallStatus {
    final gf = statusGlutenFree;
    final tot = statusTotal;
    if (gf == BudgetStatus.exceeded || tot == BudgetStatus.exceeded) {
      return BudgetStatus.exceeded;
    }
    if (gf == BudgetStatus.warning || tot == BudgetStatus.warning) {
      return BudgetStatus.warning;
    }
    if (gf == BudgetStatus.ok || tot == BudgetStatus.ok) {
      return BudgetStatus.ok;
    }
    return BudgetStatus.none;
  }

  /// Massimo importo sforato tra budget totale e budget senza glutine (0 se nei limiti).
  double get maxExceededAmount {
    double maxExceeded = 0.0;
    if (limitGlutenFree != null &&
        limitGlutenFree! > 0 &&
        residueGlutenFree != null &&
        residueGlutenFree! < 0) {
      maxExceeded = -residueGlutenFree!;
    }
    if (limitTotal != null &&
        limitTotal! > 0 &&
        residueTotal != null &&
        residueTotal! < 0 &&
        -residueTotal! > maxExceeded) {
      maxExceeded = -residueTotal!;
    }
    return maxExceeded;
  }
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

      final monthPurchases = purchases
          .where(
            (p) =>
                p.date.year == key.year &&
                p.date.month == key.month &&
                p.id != key.purchaseIdToExclude,
          )
          .toList();

      final spentGf = monthPurchases.map((p) => p.totalGlutenFree).sum;
      final spentTotal = monthPurchases.map((p) => p.total).sum;

      return MonthlySpending(
        spentGf,
        spentTotal,
        purchaseCount: monthPurchases.length,
      );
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

/// Provider che calcola il budget rimanente in tempo reale rispetto al mese
/// della data selezionata nel carrello, includendo il carrello attuale.
final budgetResidueProvider = Provider.autoDispose<BudgetResidue>((ref) {
  final cartState = ref.watch(cartProvider);
  final cartGfTotal = cartState.items
      .where((i) => i.isGlutenFree)
      .fold(0.0, (sum, i) => sum + i.subtotal);
  final cartTotal = cartState.total;

  final activeDate = cartState.date ?? DateTime.now();
  final purchaseMonth = DateTime(activeDate.year, activeDate.month);
  final budget = ref.watch(budgetForMonthProvider(purchaseMonth)).valueOrNull;

  final previousSpending = ref.watch(
    spendingForMonthProvider(
      MonthlySpendingKey(
        year: purchaseMonth.year,
        month: purchaseMonth.month,
        purchaseIdToExclude: cartState.originalPurchaseId,
      ),
    ),
  );

  final projectedGf = previousSpending.spentGlutenFree + cartGfTotal;
  final projectedTotal = previousSpending.spentTotal + cartTotal;

  final limitGf =
      (budget?.glutenFreeBudget != null && budget!.glutenFreeBudget! > 0)
      ? budget.glutenFreeBudget
      : null;
  final limitTotal = (budget?.totalBudget != null && budget!.totalBudget! > 0)
      ? budget.totalBudget
      : null;

  return BudgetResidue(
    residueGlutenFree: limitGf != null ? limitGf - projectedGf : null,
    residueTotal: limitTotal != null ? limitTotal - projectedTotal : null,
    limitGlutenFree: limitGf,
    limitTotal: limitTotal,
    projectedGlutenFree: projectedGf,
    projectedTotal: projectedTotal,
  );
});
