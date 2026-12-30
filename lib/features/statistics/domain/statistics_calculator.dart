import 'package:glufri/features/purchase/data/models/purchase_model.dart';

/// Punto mensile aggregato per i grafici della dashboard statistiche.
class MonthlyStatPoint {
  final int year;
  final int month;
  final double glutenFreeSpent;
  final double otherSpent;
  final int purchaseCount;

  const MonthlyStatPoint({
    required this.year,
    required this.month,
    required this.glutenFreeSpent,
    required this.otherSpent,
    required this.purchaseCount,
  });

  double get totalSpent => glutenFreeSpent + otherSpent;
  DateTime get date => DateTime(year, month);
}

/// Aggregazione spese per singolo punto vendita.
class StoreStatPoint {
  final String? storeName;
  final int purchaseCount;
  final double totalSpent;
  final double glutenFreeSpent;

  const StoreStatPoint({
    required this.storeName,
    required this.purchaseCount,
    required this.totalSpent,
    required this.glutenFreeSpent,
  });

  double get averageTicket =>
      purchaseCount == 0 ? 0.0 : totalSpent / purchaseCount;

  double get glutenFreePercent =>
      totalSpent <= 0 ? 0.0 : (glutenFreeSpent / totalSpent) * 100.0;
}

/// Riepilogo completo delle statistiche sul periodo selezionato.
class StatisticsSummary {
  final List<MonthlyStatPoint> monthlyPoints;
  final List<StoreStatPoint> topStores;
  final double totalSpent;
  final double totalGlutenFree;
  final double totalOther;
  final int purchaseCount;

  const StatisticsSummary({
    required this.monthlyPoints,
    required this.topStores,
    required this.totalSpent,
    required this.totalGlutenFree,
    required this.totalOther,
    required this.purchaseCount,
  });

  double get glutenFreePercent =>
      totalSpent <= 0 ? 0.0 : (totalGlutenFree / totalSpent) * 100.0;

  double get averagePerPurchase =>
      purchaseCount == 0 ? 0.0 : totalSpent / purchaseCount;

  double get averagePerMonth =>
      monthlyPoints.isEmpty ? 0.0 : totalSpent / monthlyPoints.length;
}

/// Calcola statistiche continue su `monthsBack` mesi terminanti con `referenceDate`.
StatisticsSummary computeStatistics(
  List<PurchaseModel> purchases, {
  required int monthsBack,
  DateTime? referenceDate,
}) {
  final now = referenceDate ?? DateTime.now();
  final endMonth = DateTime(now.year, now.month);
  final months = <DateTime>[
    for (int i = monthsBack - 1; i >= 0; i--)
      DateTime(endMonth.year, endMonth.month - i),
  ];

  final startBound = months.first;
  final endBoundExclusive = DateTime(endMonth.year, endMonth.month + 1);

  final gfByMonth = <String, double>{};
  final otherByMonth = <String, double>{};
  final countByMonth = <String, int>{};

  final storeDisplayNames = <String, String?>{};
  final storeCounts = <String, int>{};
  final storeTotals = <String, double>{};
  final storeGfTotals = <String, double>{};

  double totalSpent = 0;
  double totalGf = 0;
  double totalOther = 0;
  int purchaseCount = 0;

  for (final p in purchases) {
    if (p.date.isBefore(startBound) || !p.date.isBefore(endBoundExclusive)) {
      continue;
    }

    final mKey = '${p.date.year}-${p.date.month}';
    final gf = p.totalGlutenFree;
    final other = p.totalRegular;

    gfByMonth[mKey] = (gfByMonth[mKey] ?? 0) + gf;
    otherByMonth[mKey] = (otherByMonth[mKey] ?? 0) + other;
    countByMonth[mKey] = (countByMonth[mKey] ?? 0) + 1;

    totalSpent += p.total;
    totalGf += gf;
    totalOther += other;
    purchaseCount += 1;

    final rawStore = p.store?.trim() ?? '';
    final storeKey = rawStore.isEmpty ? '__unnamed__' : rawStore.toLowerCase();
    storeDisplayNames.putIfAbsent(
      storeKey,
      () => rawStore.isEmpty ? null : rawStore,
    );
    storeCounts[storeKey] = (storeCounts[storeKey] ?? 0) + 1;
    storeTotals[storeKey] = (storeTotals[storeKey] ?? 0) + p.total;
    storeGfTotals[storeKey] = (storeGfTotals[storeKey] ?? 0) + gf;
  }

  final monthlyPoints = months.map((m) {
    final key = '${m.year}-${m.month}';
    return MonthlyStatPoint(
      year: m.year,
      month: m.month,
      glutenFreeSpent: gfByMonth[key] ?? 0,
      otherSpent: otherByMonth[key] ?? 0,
      purchaseCount: countByMonth[key] ?? 0,
    );
  }).toList();

  final topStores = storeCounts.keys
      .map(
        (key) => StoreStatPoint(
          storeName: storeDisplayNames[key],
          purchaseCount: storeCounts[key]!,
          totalSpent: storeTotals[key]!,
          glutenFreeSpent: storeGfTotals[key]!,
        ),
      )
      .toList()
    ..sort((a, b) => b.totalSpent.compareTo(a.totalSpent));

  return StatisticsSummary(
    monthlyPoints: monthlyPoints,
    topStores: topStores,
    totalSpent: totalSpent,
    totalGlutenFree: totalGf,
    totalOther: totalOther,
    purchaseCount: purchaseCount,
  );
}
