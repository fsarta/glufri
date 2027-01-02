import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glufri/core/l10n/app_localizations.dart';
import 'package:glufri/features/monetization/presentation/providers/monetization_provider.dart';
import 'package:glufri/features/monetization/presentation/screens/upsell_screen.dart';
import 'package:glufri/features/purchase/presentation/providers/purchase_filter_provider.dart';
import 'package:glufri/features/shell/presentation/screens/main_shell_screen.dart';
import 'package:glufri/features/statistics/domain/statistics_calculator.dart';
import 'package:glufri/features/statistics/presentation/providers/statistics_providers.dart';
import 'package:intl/intl.dart';

class StatisticsScreen extends ConsumerStatefulWidget {
  const StatisticsScreen({super.key});

  @override
  ConsumerState<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends ConsumerState<StatisticsScreen> {
  int? _selectedMonthIndex;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final monthsBack = ref.watch(statisticsRangeMonthsProvider);
    final summary = ref.watch(statisticsSummaryProvider);
    final isPro = ref.watch(isProUserProvider);
    final effectiveMonthsBack = (!isPro && monthsBack > 6) ? 6 : monthsBack;

    final gfColor = Colors.green.shade700;
    final otherColor = theme.colorScheme.secondary;

    final activeIdx =
        (_selectedMonthIndex != null &&
            _selectedMonthIndex! < summary.monthlyPoints.length)
        ? _selectedMonthIndex
        : null;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.statisticsTitle)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SegmentedButton<int>(
              segments: [
                ButtonSegment(
                  value: 6,
                  label: Text(l10n.statisticsRange6Months),
                  icon: const Icon(Icons.calendar_view_month),
                ),
                ButtonSegment(
                  value: 12,
                  label: Text(l10n.statisticsRange12Months),
                  icon: Icon(
                    isPro ? Icons.date_range : Icons.lock_outline,
                  ),
                ),
              ],
              selected: {effectiveMonthsBack},
              onSelectionChanged: (selection) {
                final next = selection.first;
                if (next == 12 && !isPro) {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const UpsellScreen()),
                  );
                  return;
                }
                setState(() => _selectedMonthIndex = null);
                ref.read(statisticsRangeMonthsProvider.notifier).state = next;
              },
            ),
            const SizedBox(height: 16),

            // KPI Grid
            Row(
              children: [
                Expanded(
                  child: _KpiCard(
                    icon: Icons.payments_outlined,
                    label: l10n.statisticsTotalPeriod,
                    value: '${summary.totalSpent.toStringAsFixed(2)} €',
                    accent: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _KpiCard(
                    icon: Icons.verified,
                    label: l10n.glutenFree,
                    value: '${summary.totalGlutenFree.toStringAsFixed(2)} €',
                    subtitle: l10n.statisticsGfShare(
                      summary.glutenFreePercent.toStringAsFixed(0),
                    ),
                    accent: gfColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _KpiCard(
                    icon: Icons.shopping_cart_outlined,
                    label: l10n.statisticsAverageTicket,
                    value: '${summary.averagePerPurchase.toStringAsFixed(2)} €',
                    subtitle: l10n.statisticsPurchasesShort(
                      summary.purchaseCount,
                    ),
                    accent: theme.colorScheme.tertiary,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _KpiCard(
                    icon: Icons.calendar_today_outlined,
                    label: l10n.statisticsAverageMonthly,
                    value: '${summary.averagePerMonth.toStringAsFixed(2)} €',
                    accent: theme.colorScheme.secondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            if (summary.purchaseCount == 0)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    l10n.statisticsNoData,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge,
                  ),
                ),
              )
            else ...[
              // Grafico a barre impilate mensili
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.statisticsMonthlyTrend,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.statisticsMonthlyHint,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _MonthlyStackedBarChart(
                        points: summary.monthlyPoints,
                        gfColor: gfColor,
                        otherColor: otherColor,
                        selectedIndex: activeIdx,
                        onSelect: (idx) => setState(() {
                          _selectedMonthIndex =
                              _selectedMonthIndex == idx ? null : idx;
                        }),
                      ),
                      if (activeIdx != null) ...[
                        const SizedBox(height: 12),
                        _SelectedMonthDetail(
                          point: summary.monthlyPoints[activeIdx],
                          gfColor: gfColor,
                          otherColor: otherColor,
                        ),
                      ],
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _LegendDot(color: gfColor, label: l10n.glutenFree),
                          const SizedBox(width: 16),
                          _LegendDot(color: otherColor, label: l10n.other),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Ripartizione Senza Glutine vs Altro
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.statisticsBreakdownTitle,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _BreakdownBar(
                        gfAmount: summary.totalGlutenFree,
                        otherAmount: summary.totalOther,
                        gfColor: gfColor,
                        otherColor: otherColor,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.glutenFree,
                                style: theme.textTheme.bodySmall,
                              ),
                              Text(
                                '${summary.totalGlutenFree.toStringAsFixed(2)} € (${summary.glutenFreePercent.toStringAsFixed(1)}%)',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: gfColor,
                                ),
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                l10n.other,
                                style: theme.textTheme.bodySmall,
                              ),
                              Text(
                                '${summary.totalOther.toStringAsFixed(2)} € (${(100 - summary.glutenFreePercent).clamp(0, 100).toStringAsFixed(1)}%)',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: otherColor,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Classifica supermercati
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.statisticsTopStoresTitle,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...summary.topStores.asMap().entries.map((entry) {
                        final idx = entry.key;
                        final store = entry.value;
                        final maxTotal = summary.topStores.first.totalSpent;
                        final ratio = maxTotal <= 0
                            ? 0.0
                            : (store.totalSpent / maxTotal).clamp(0.0, 1.0);
                        final displayName =
                            store.storeName ?? l10n.statisticsUnnamedStore;

                        return InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: store.storeName == null
                              ? null
                              : () {
                                  ref
                                      .read(purchaseFilterProvider.notifier)
                                      .setSearchQuery(
                                        store.storeName!,
                                        immediate: true,
                                      );
                                  ref
                                          .read(
                                            selectedShellTabProvider.notifier,
                                          )
                                          .state =
                                      0;
                                  Navigator.of(context).pop();
                                },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 12,
                                      backgroundColor: theme
                                          .colorScheme
                                          .primaryContainer,
                                      child: Text(
                                        '${idx + 1}',
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                              fontWeight: FontWeight.bold,
                                            ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        displayName,
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w600,
                                            ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    Text(
                                      '${store.totalSpent.toStringAsFixed(2)} €',
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                            color: theme.colorScheme.primary,
                                          ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: LinearProgressIndicator(
                                    value: ratio,
                                    minHeight: 6,
                                    backgroundColor: theme
                                        .colorScheme
                                        .surfaceContainerHighest,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${l10n.statisticsPurchasesShort(store.purchaseCount)} · '
                                  '${l10n.statisticsAverageShort(store.averageTicket.toStringAsFixed(2))} · '
                                  '${l10n.statisticsGfShare(store.glutenFreePercent.toStringAsFixed(0))}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String? subtitle;
  final Color accent;

  const _KpiCard({
    required this.icon,
    required this.label,
    required this.value,
    this.subtitle,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 16, color: accent),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    label,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 2),
              Text(
                subtitle!,
                style: theme.textTheme.labelSmall?.copyWith(color: accent),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MonthlyStackedBarChart extends StatelessWidget {
  final List<MonthlyStatPoint> points;
  final Color gfColor;
  final Color otherColor;
  final int? selectedIndex;
  final ValueChanged<int> onSelect;

  const _MonthlyStackedBarChart({
    required this.points,
    required this.gfColor,
    required this.otherColor,
    required this.selectedIndex,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final maxVal = points.fold<double>(
      0,
      (prev, p) => math.max(prev, p.totalSpent),
    );
    final safeMax = maxVal <= 0 ? 1.0 : maxVal;
    const barAreaHeight = 140.0;

    return SizedBox(
      height: barAreaHeight + 32,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (int i = 0; i < points.length; i++)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onSelect(i),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      width: points.length > 8 ? 14 : 24,
                      height: barAreaHeight,
                      alignment: Alignment.bottomCenter,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(6),
                        color: selectedIndex == i
                            ? theme.colorScheme.primary.withValues(alpha: 0.12)
                            : Colors.transparent,
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(5),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            if (points[i].otherSpent > 0)
                              Container(
                                height:
                                    (points[i].otherSpent / safeMax) *
                                    barAreaHeight,
                                color: otherColor.withValues(
                                  alpha:
                                      selectedIndex == null ||
                                          selectedIndex == i
                                      ? 0.85
                                      : 0.4,
                                ),
                              ),
                            if (points[i].glutenFreeSpent > 0)
                              Container(
                                height:
                                    (points[i].glutenFreeSpent / safeMax) *
                                    barAreaHeight,
                                color: gfColor.withValues(
                                  alpha:
                                      selectedIndex == null ||
                                          selectedIndex == i
                                      ? 1.0
                                      : 0.45,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      DateFormat.MMM(locale).format(points[i].date),
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: selectedIndex == i
                            ? FontWeight.bold
                            : FontWeight.normal,
                        fontSize: points.length > 8 ? 9 : 11,
                      ),
                      overflow: TextOverflow.clip,
                      maxLines: 1,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SelectedMonthDetail extends StatelessWidget {
  final MonthlyStatPoint point;
  final Color gfColor;
  final Color otherColor;

  const _SelectedMonthDetail({
    required this.point,
    required this.gfColor,
    required this.otherColor,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final title = DateFormat.yMMMM(locale).format(point.date);

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  l10n.statisticsPurchasesShort(point.purchaseCount),
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${point.totalSpent.toStringAsFixed(2)} €',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '${l10n.glutenFree}: ${point.glutenFreeSpent.toStringAsFixed(2)} € · '
                '${l10n.other}: ${point.otherSpent.toStringAsFixed(2)} €',
                style: theme.textTheme.labelSmall?.copyWith(color: gfColor),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BreakdownBar extends StatelessWidget {
  final double gfAmount;
  final double otherAmount;
  final Color gfColor;
  final Color otherColor;

  const _BreakdownBar({
    required this.gfAmount,
    required this.otherAmount,
    required this.gfColor,
    required this.otherColor,
  });

  @override
  Widget build(BuildContext context) {
    final total = gfAmount + otherAmount;
    final gfFlex = total <= 0 ? 1 : ((gfAmount / total) * 1000).round();
    final otherFlex = total <= 0 ? 1 : ((otherAmount / total) * 1000).round();

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        height: 18,
        child: Row(
          children: [
            if (gfFlex > 0)
              Expanded(flex: gfFlex, child: ColoredBox(color: gfColor)),
            if (otherFlex > 0)
              Expanded(flex: otherFlex, child: ColoredBox(color: otherColor)),
          ],
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
