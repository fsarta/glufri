import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glufri/features/purchase/presentation/providers/purchase_providers.dart';
import 'package:glufri/features/statistics/domain/statistics_calculator.dart';

/// Periodo selezionato nella dashboard statistiche (6 o 12 mesi).
final statisticsRangeMonthsProvider = StateProvider<int>((ref) => 6);

/// Statistiche calcolate sugli acquisti del periodo selezionato.
final statisticsSummaryProvider = Provider<StatisticsSummary>((ref) {
  final monthsBack = ref.watch(statisticsRangeMonthsProvider);
  final purchases = ref.watch(allPurchasesProvider).valueOrNull ?? const [];
  return computeStatistics(purchases, monthsBack: monthsBack);
});
