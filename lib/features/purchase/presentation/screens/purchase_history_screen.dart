// lib/features/purchase/presentation/screens/purchase_history_screen.dart

import 'package:badges/badges.dart' as badges;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glufri/core/l10n/app_localizations.dart';
import 'package:glufri/core/widgets/month_picker.dart';
import 'package:glufri/core/widgets/skeletons/shimmer_list.dart';
import 'package:glufri/core/widgets/skeletons/skeleton_card.dart';
import 'package:glufri/features/backup/domain/sync_service.dart';
import 'package:glufri/features/backup/presentation/providers/sync_providers.dart';
import 'package:glufri/features/backup/presentation/providers/user_provider.dart';
import 'package:glufri/features/backup/presentation/screens/login_screen.dart';
import 'package:glufri/features/budget/presentation/widgets/monthly_budget_banner.dart';
import 'package:glufri/features/monetization/presentation/providers/monetization_provider.dart';
import 'package:glufri/features/monetization/presentation/widgets/ad_banner_widget.dart';
import 'package:glufri/features/monetization/presentation/widgets/rewarded_unlock_dialog.dart';
import 'package:glufri/features/purchase/data/models/purchase_model.dart';
import 'package:glufri/features/purchase/domain/services/pdf_export_service.dart';
import 'package:glufri/features/purchase/presentation/models/purchase_group_models.dart';
import 'package:glufri/features/purchase/presentation/providers/cart_provider.dart';
import 'package:glufri/features/purchase/presentation/providers/purchase_filter_provider.dart';
import 'package:glufri/features/purchase/presentation/providers/purchase_providers.dart';
import 'package:glufri/features/purchase/presentation/screens/purchase_detail_screen.dart';
import 'package:glufri/features/purchase/presentation/screens/purchase_session_screen.dart';
import 'package:glufri/features/purchase/presentation/widgets/purchase_card.dart';
import 'package:glufri/features/scanner/presentation/screens/barcode_scanner_screen.dart';
import 'package:glufri/features/store/data/models/store_model.dart';
import 'package:glufri/features/store/presentation/providers/store_providers.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';

class PurchaseHistoryScreen extends ConsumerStatefulWidget {
  const PurchaseHistoryScreen({super.key});

  @override
  ConsumerState<PurchaseHistoryScreen> createState() =>
      _PurchaseHistoryScreenState();
}

class _PurchaseHistoryScreenState extends ConsumerState<PurchaseHistoryScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.text = ref.read(purchaseFilterProvider).searchQuery;
    _searchController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final purchasesAsyncValue = ref.watch(purchaseListProvider);
    final filters = ref.watch(purchaseFilterProvider);
    final user = ref.watch(userProvider);
    final isDateFilterActive = filters.dateRange != null;
    final l10n = AppLocalizations.of(context)!;

    ref.listen<String>(
      purchaseFilterProvider.select((s) => s.searchQuery),
      (previous, next) {
        if (next != _searchController.text) {
          _searchController.text = next;
        }
      },
    );

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu),
          tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
          onPressed: () => Scaffold.of(context).openDrawer(),
        ),
        title: Text(l10n.purchaseHistory),
        actions: [
          IconButton(
            tooltip: l10n.exportReport,
            icon: const Icon(Icons.picture_as_pdf_outlined),
            onPressed: () {
              if (ref.read(isProUserProvider)) {
                _showExportOptions(context, ref, l10n);
                return;
              }
              showRewardedUnlockDialog(
                context,
                ref,
                title: l10n.rewardedUnlockExportTitle,
                description: l10n.rewardedUnlockExportBody,
                onUnlocked: () {
                  if (context.mounted) {
                    _showExportOptions(context, ref, l10n);
                  }
                },
              );
            },
          ),
          IconButton(
            tooltip: l10n.filterByDate,
            icon: badges.Badge(
              showBadge: isDateFilterActive,
              child: const Icon(Icons.calendar_month_outlined),
            ),
            onPressed: () async {
              final range = await showDateRangePicker(
                context: context,
                firstDate: DateTime(2020),
                lastDate: DateTime.now(),
                initialDateRange: filters.dateRange,
              );

              if (range != null) {
                ref.read(purchaseFilterProvider.notifier).setDateRange(range);
              }
            },
          ),
          if (isDateFilterActive)
            IconButton(
              tooltip: l10n.clearDateFilter,
              icon: const Icon(Icons.filter_alt_off_outlined),
              onPressed: () {
                ref.read(purchaseFilterProvider.notifier).clearDateRange();
              },
            ),
          IconButton(
            tooltip: user != null ? l10n.account : l10n.login,
            icon: user != null
                ? const Icon(Icons.person_outline_rounded)
                : const Icon(Icons.login_rounded),
            onPressed: () {
              if (user != null) {
                final label = user.email ?? user.displayName ?? l10n.user;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.loggedInAs(label))),
                );
              } else {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          if (!ref.watch(isProUserProvider)) const AdBannerWidget(),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: l10n.searchPlaceholder,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_searchController.text.isNotEmpty)
                      IconButton(
                        tooltip: l10n.cancel,
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          ref
                              .read(purchaseFilterProvider.notifier)
                              .setSearchQuery('', immediate: true);
                        },
                      ),
                    IconButton(
                      tooltip: l10n.scanBarcode,
                      icon: const Icon(Icons.qr_code_scanner),
                      onPressed: () async {
                        final barcode = await Navigator.of(context)
                            .push<String>(
                              MaterialPageRoute(
                                builder: (_) => const BarcodeScannerScreen(),
                              ),
                            );

                        if (barcode != null && barcode.isNotEmpty) {
                          _searchController.text = barcode;
                          ref
                              .read(purchaseFilterProvider.notifier)
                              .setSearchQuery(barcode, immediate: true);
                        }
                      },
                    ),
                  ],
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12),
              ),
              onChanged: (query) {
                ref.read(purchaseFilterProvider.notifier).setSearchQuery(query);
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: FilterChip(
                label: Text(l10n.onlyGlutenFreeFilter),
                selected: filters.onlyGlutenFree,
                onSelected: (_) {
                  ref
                      .read(purchaseFilterProvider.notifier)
                      .toggleOnlyGlutenFree();
                },
              ),
            ),
          ),
          const MonthlyBudgetBanner(),
          Expanded(
            child: purchasesAsyncValue.when(
              loading: () =>
                  const ShimmerList(skeletonCard: PurchaseCardSkeleton()),
              error: (error, stackTrace) => Center(
                child: Text(
                  l10n.genericError(error),
                  textAlign: TextAlign.center,
                ),
              ),
              data: (_) {
                final isSearchActive = filters.searchQuery.trim().isNotEmpty;
                final listContent = _buildListContent(
                  context,
                  ref,
                  isSearchActive,
                  l10n,
                );

                return RefreshIndicator(
                  onRefresh: () async {
                    final currentUser = ref.read(userProvider);
                    final isPro = ref.read(isProUserProvider);

                    if (currentUser != null && isPro) {
                      ref.read(syncInProgressProvider.notifier).state = true;
                      try {
                        await ref
                            .read(syncServiceProvider)
                            .restoreFromCloud(mergeWithLocal: true);
                      } catch (e) {
                        debugPrint('Errore sync manuale: $e');
                        if (mounted && context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(l10n.syncError),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      } finally {
                        if (mounted) {
                          ref.read(syncInProgressProvider.notifier).state =
                              false;
                        }
                      }
                    }

                    ref.invalidate(allPurchasesProvider);
                    ref.invalidate(purchaseListProvider);
                    await ref.read(purchaseListProvider.future);
                  },
                  child: listContent,
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'purchase_history_fab',
        onPressed: () {
          ref.read(cartProvider.notifier).reset();
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const PurchaseSessionScreen(),
            ),
          );
        },
        label: Text(l10n.newPurchase),
        icon: const Icon(Icons.add_shopping_cart),
      ),
    );
  }

  Widget _buildListContent(
    BuildContext context,
    WidgetRef ref,
    bool isSearchActive,
    AppLocalizations l10n,
  ) {
    if (isSearchActive) {
      final storeMatches = ref.watch(searchedStorePurchasesProvider);
      final searchResults = ref.watch(searchedProductsSummaryProvider);

      if (storeMatches.isEmpty && searchResults.isEmpty) {
        return ListView(
          children: [
            const SizedBox(height: 80),
            Center(
              child: Text(
                l10n.noProductsFoundFor(
                  ref.read(purchaseFilterProvider).searchQuery,
                ),
              ),
            ),
          ],
        );
      }

      return ListView(
        children: [
          if (storeMatches.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Text(
                l10n.storeMatches,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ...storeMatches.map(
              (purchase) => InkWell(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          PurchaseDetailScreen(purchaseId: purchase.id),
                    ),
                  );
                },
                child: PurchaseCard(purchase: purchase),
              ),
            ),
          ],
          if (searchResults.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Text(
                l10n.foundProducts,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ...searchResults.map(
              (summary) => _SearchedProductSummaryCard(summary: summary),
            ),
          ],
        ],
      );
    } else {
      final groupedPurchases = ref.watch(groupedPurchaseProvider);
      if (groupedPurchases.isEmpty) {
        return ListView(
          children: [
            const SizedBox(height: 80),
            Center(child: Text(l10n.noPurchases, textAlign: TextAlign.center)),
          ],
        );
      }
      return ListView.builder(
        itemCount: groupedPurchases.length,
        itemBuilder: (context, index) {
          return _YearlyGroupView(yearGroup: groupedPurchases[index]);
        },
      );
    }
  }
}

class _YearlyGroupView extends StatelessWidget {
  final YearlyPurchaseGroup yearGroup;

  const _YearlyGroupView({required this.yearGroup});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: ExpansionTile(
        title: _GroupHeader(
          title: yearGroup.year.toString(),
          totalGf: yearGroup.totalGlutenFree,
          totalRegular: yearGroup.totalRegular,
          totalOverall: yearGroup.totalOverall,
          isYear: true,
        ),
        children: yearGroup.months.map((monthGroup) {
          return _MonthlyGroupView(monthGroup: monthGroup);
        }).toList(),
      ),
    );
  }
}

class _MonthlyGroupView extends StatelessWidget {
  final MonthlyPurchaseGroup monthGroup;

  const _MonthlyGroupView({required this.monthGroup});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final monthName = DateFormat.MMMM(
      l10n.localeName,
    ).format(DateTime(monthGroup.year, monthGroup.month));

    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 8, bottom: 8),
      child: ExpansionTile(
        title: _GroupHeader(
          title: monthName,
          totalGf: monthGroup.totalGlutenFree,
          totalRegular: monthGroup.totalRegular,
          totalOverall: monthGroup.totalOverall,
        ),
        children: monthGroup.purchases.map((purchase) {
          return InkWell(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => PurchaseDetailScreen(purchaseId: purchase.id),
                ),
              );
            },
            child: PurchaseCard(purchase: purchase),
          );
        }).toList(),
      ),
    );
  }
}

class _GroupHeader extends StatelessWidget {
  final String title;
  final double totalGf;
  final double totalRegular;
  final double totalOverall;
  final bool isYear;

  const _GroupHeader({
    required this.title,
    required this.totalGf,
    required this.totalRegular,
    required this.totalOverall,
    this.isYear = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    final titleStyle = isYear
        ? theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)
        : theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600);

    final totalStyle = isYear
        ? theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold)
        : theme.textTheme.bodyMedium;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: titleStyle),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('${l10n.totalOverall}:', style: totalStyle),
            Text(
              '${totalOverall.toStringAsFixed(2)} €',
              style: totalStyle?.copyWith(color: theme.colorScheme.primary),
            ),
          ],
        ),
        if (totalGf > 0 || totalRegular > 0) ...[
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${l10n.glutenFree}:', style: theme.textTheme.bodySmall),
              Text(
                '${totalGf.toStringAsFixed(2)} €',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${l10n.other}:', style: theme.textTheme.bodySmall),
              Text(
                '${totalRegular.toStringAsFixed(2)} €',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _SearchedProductSummaryCard extends StatelessWidget {
  final SearchedProductSummary summary;
  const _SearchedProductSummaryCard({required this.summary});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    final isSinglePurchase = summary.purchaseCount == 1;
    final singleItem = isSinglePurchase ? summary.items.first : null;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: ExpansionTile(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              summary.productName,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            if (isSinglePurchase && singleItem != null) ...[
              Text.rich(
                TextSpan(
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                  children: [
                    TextSpan(
                      text:
                          '${singleItem.quantity} x ${singleItem.unitPrice.toStringAsFixed(2)} € = ',
                    ),
                    TextSpan(
                      text: '${singleItem.subtotal.toStringAsFixed(2)} €',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ] else ...[
              Text(
                '${l10n.totalOverall}: ${summary.totalSpent.toStringAsFixed(2)} €',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
            if (!isSinglePurchase)
              Text(
                '${l10n.quantity}: ${summary.totalQuantity.toStringAsFixed(2)} (${l10n.productsCount(summary.purchaseCount)})',
                style: theme.textTheme.bodySmall,
              )
            else if (singleItem != null)
              Text(
                '${summary.purchaseContext[singleItem.id]?.store ?? l10n.genericPurchase} - ${DateFormat.yMd(l10n.localeName).format(summary.purchaseContext[singleItem.id]!.date)}',
                style: theme.textTheme.bodySmall,
              ),
          ],
        ),
        children: isSinglePurchase
            ? []
            : summary.items.map((item) {
                final purchase = summary.purchaseContext[item.id]!;
                return ListTile(
                  title: Text(purchase.store ?? l10n.genericPurchase),
                  subtitle: Text(
                    DateFormat.yMd(l10n.localeName).format(purchase.date),
                  ),
                  trailing: Text.rich(
                    TextSpan(
                      style: theme.textTheme.bodyMedium,
                      children: [
                        TextSpan(
                          text:
                              '${item.quantity} x ${item.unitPrice.toStringAsFixed(2)} = ',
                        ),
                        TextSpan(
                          text: '${item.subtotal.toStringAsFixed(2)} €',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            PurchaseDetailScreen(purchaseId: purchase.id),
                      ),
                    );
                  },
                );
              }).toList(),
      ),
    );
  }
}

void _showExportOptions(
  BuildContext context,
  WidgetRef ref,
  AppLocalizations l10n,
) {
  showModalBottomSheet(
    context: context,
    builder: (ctx) {
      return SafeArea(
        child: Wrap(
          children: <Widget>[
            ListTile(
              leading: const Icon(Icons.calendar_today),
              title: Text(l10n.exportMonthlyReport),
              onTap: () {
                Navigator.of(ctx).pop();
                _selectAndExportMonth(context, ref, l10n);
              },
            ),
            ListTile(
              leading: const Icon(Icons.calendar_view_week),
              title: Text(l10n.exportAnnualReport),
              onTap: () {
                Navigator.of(ctx).pop();
                _selectAndExportYear(context, ref, l10n);
              },
            ),
            ListTile(
              leading: const Icon(Icons.select_all),
              title: Text(l10n.exportFullReport),
              onTap: () async {
                Navigator.of(ctx).pop();
                final allPurchases = await ref
                    .read(purchaseRepositoryProvider)
                    .getPurchases();
                if (context.mounted) {
                  _exportPurchases(
                    context,
                    ref,
                    allPurchases,
                    l10n.fullReportTitle,
                    l10n,
                  );
                }
              },
            ),
          ],
        ),
      );
    },
  );
}

Future<void> _selectAndExportMonth(
  BuildContext context,
  WidgetRef ref,
  AppLocalizations l10n,
) async {
  final now = DateTime.now();
  final selectedYear = await showDialog<int>(
    context: context,
    builder: (ctx) => AlertDialog(
      contentPadding: EdgeInsets.zero,
      content: SizedBox(
        height: 300,
        width: 300,
        child: YearPicker(
          firstDate: DateTime(2020),
          lastDate: now,
          selectedDate: DateTime(now.year),
          onChanged: (dateTime) => Navigator.of(ctx).pop(dateTime.year),
        ),
      ),
    ),
  );

  if (selectedYear == null || !context.mounted) return;

  final selectedMonth = await showMonthPicker(
    context: context,
    initialYear: selectedYear,
  );

  if (selectedMonth == null || !context.mounted) return;

  final allPurchases = await ref
      .read(purchaseRepositoryProvider)
      .getPurchases();
  final monthPurchases = allPurchases
      .where(
        (p) => p.date.year == selectedYear && p.date.month == selectedMonth,
      )
      .toList();

  final titleDate = DateTime(selectedYear, selectedMonth);
  final period = DateFormat.yMMMM(l10n.localeName).format(titleDate);
  final title = l10n.reportTitleWithPeriod(period);

  if (context.mounted) {
    _exportPurchases(context, ref, monthPurchases, title, l10n);
  }
}

Future<void> _selectAndExportYear(
  BuildContext context,
  WidgetRef ref,
  AppLocalizations l10n,
) async {
  final now = DateTime.now();
  final selectedYear = await showDialog<int>(
    context: context,
    builder: (ctx) => AlertDialog(
      content: SizedBox(
        height: 300,
        width: 300,
        child: YearPicker(
          firstDate: DateTime(2020),
          lastDate: now,
          selectedDate: DateTime(now.year),
          onChanged: (dateTime) => Navigator.of(ctx).pop(dateTime.year),
        ),
      ),
    ),
  );

  if (selectedYear == null || !context.mounted) return;

  final allPurchases = await ref
      .read(purchaseRepositoryProvider)
      .getPurchases();
  final yearPurchases = allPurchases
      .where((p) => p.date.year == selectedYear)
      .toList();

  final title = l10n.reportTitleWithPeriod(selectedYear.toString());
  if (context.mounted) {
    _exportPurchases(context, ref, yearPurchases, title, l10n);
  }
}

Future<void> _exportPurchases(
  BuildContext context,
  WidgetRef ref,
  List<PurchaseModel> purchases,
  String title,
  AppLocalizations l10n,
) async {
  if (purchases.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.noPurchasesToExport)),
    );
    return;
  }

  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => const Center(child: CircularProgressIndicator()),
  );

  try {
    final labels = PdfExportLabels(
      summaryTitle: l10n.pdfSummaryTitle,
      totalSpent: l10n.pdfTotalSpent,
      glutenFreeSpent: l10n.pdfGlutenFreeSpent,
      otherSpent: l10n.pdfOtherSpent,
      genericPurchase: l10n.genericPurchase,
      colProduct: l10n.pdfColProduct,
      colQty: l10n.pdfColQty,
      colUnitPrice: l10n.pdfColUnitPrice,
      colSubtotal: l10n.pdfColSubtotal,
      pageOf: l10n.pdfPageOf,
      purchaseTotal: l10n.pdfPurchaseTotal,
    );

    final savedStores = ref.read(storeListProvider).valueOrNull ?? const [];
    final savedStoresByName = <String, StoreModel>{
      for (final s in savedStores) s.name.trim().toLowerCase(): s,
    };

    final pdfData = await PdfExportService().generatePurchaseReport(
      title: title,
      purchases: purchases,
      labels: labels,
      savedStoresByName: savedStoresByName,
    );

    if (context.mounted) {
      Navigator.of(context, rootNavigator: true).pop();
    }

    await Printing.layoutPdf(onLayout: (format) => pdfData);
  } catch (e) {
    if (context.mounted) {
      Navigator.of(context, rootNavigator: true).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.pdfExportError),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
