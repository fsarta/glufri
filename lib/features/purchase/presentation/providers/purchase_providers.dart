import 'dart:math';

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glufri/features/backup/domain/auth_repository.dart';
import 'package:glufri/features/backup/domain/sync_service.dart';
import 'package:glufri/features/backup/presentation/providers/user_provider.dart';
import 'package:glufri/features/purchase/data/datasources/purchase_local_datasource.dart';
import 'package:glufri/features/purchase/data/datasources/purchase_remote_datasource.dart';
import 'package:glufri/features/purchase/data/models/purchase_item_model.dart';
import 'package:glufri/features/purchase/data/models/purchase_model.dart';
import 'package:glufri/features/purchase/data/repositories/purchase_repository_impl.dart';
import 'package:glufri/features/purchase/domain/entities/product_price_history.dart';
import 'package:glufri/features/purchase/domain/repositories/purchase_repository.dart';
import 'package:glufri/features/purchase/presentation/models/purchase_group_models.dart';
import 'package:glufri/features/purchase/presentation/providers/purchase_filter_provider.dart';

final purchaseLocalDataSourceProvider = Provider<PurchaseLocalDataSource>((
  ref,
) {
  final user = ref.watch(userProvider);
  final userId = user?.uid ?? localUserId;
  return PurchaseLocalDataSourceImpl(userId: userId);
});

final purchaseRemoteDataSourceProvider = Provider<PurchaseRemoteDataSource>((
  ref,
) {
  final firestore = ref.watch(firestoreProvider);
  final auth = ref.watch(firebaseAuthProvider);
  return PurchaseFirestoreDataSource(firestore, auth);
});

final purchaseRepositoryProvider = Provider<PurchaseRepository>((ref) {
  final localDataSource = ref.watch(purchaseLocalDataSourceProvider);
  final remoteDataSource = ref.watch(purchaseRemoteDataSourceProvider);
  return PurchaseRepositoryImpl(localDataSource, remoteDataSource);
});

/// Lista completa (non filtrata) degli acquisti per dettaglio, budget ed export PDF.
final allPurchasesProvider = FutureProvider<List<PurchaseModel>>((ref) async {
  final repository = ref.watch(purchaseRepositoryProvider);
  return repository.getPurchases();
});

/// Lista filtrata per la schermata cronologia.
final purchaseListProvider = FutureProvider<List<PurchaseModel>>((ref) async {
  final filters = ref.watch(purchaseFilterProvider);
  final allPurchases = await ref.watch(allPurchasesProvider.future);
  final query = filters.searchQuery.trim().toLowerCase();

  return allPurchases.where((purchase) {
    final searchMatch =
        query.isEmpty ||
        (purchase.store?.toLowerCase().contains(query) ?? false) ||
        purchase.items.any(
          (item) =>
              item.name.toLowerCase().contains(query) ||
              (item.barcode?.toLowerCase().contains(query) ?? false),
        );

    final dateMatch =
        filters.dateRange == null ||
        (purchase.date.isAfter(
              filters.dateRange!.start.subtract(const Duration(seconds: 1)),
            ) &&
            purchase.date.isBefore(
              filters.dateRange!.end.add(const Duration(days: 1)),
            ));

    final glutenFreeMatch =
        !filters.onlyGlutenFree ||
        purchase.items.any((item) => item.isGlutenFree);

    return searchMatch && dateMatch && glutenFreeMatch;
  }).toList();
});

final singlePurchaseProvider = Provider.autoDispose
    .family<PurchaseModel?, String>((ref, purchaseId) {
      final purchasesListAsync = ref.watch(allPurchasesProvider);

      return purchasesListAsync.whenData((purchases) {
        try {
          return purchases.firstWhere((p) => p.id == purchaseId);
        } catch (_) {
          return null;
        }
      }).value;
    });

final groupedPurchaseProvider = Provider.autoDispose<List<YearlyPurchaseGroup>>(
  (ref) {
    final purchases = ref.watch(purchaseListProvider).valueOrNull ?? [];
    if (purchases.isEmpty) {
      return [];
    }

    final yearlyMap = purchases.groupListsBy((p) => p.date.year);

    return yearlyMap.entries.map((yearEntry) {
      final year = yearEntry.key;
      final yearPurchases = yearEntry.value;
      final monthlyMap = yearPurchases.groupListsBy((p) => p.date.month);

      final monthlyGroups =
          monthlyMap.entries.map((monthEntry) {
            final month = monthEntry.key;
            final monthPurchases = monthEntry.value;
            final totalGf = monthPurchases.map((p) => p.totalGlutenFree).sum;
            final totalReg = monthPurchases.map((p) => p.totalRegular).sum;

            return MonthlyPurchaseGroup(
              year: year,
              month: month,
              purchases: monthPurchases,
              totalGlutenFree: totalGf,
              totalRegular: totalReg,
              totalOverall: totalGf + totalReg,
            );
          }).toList()..sort((a, b) => b.month.compareTo(a.month));

      final yearTotalGf = monthlyGroups.map((m) => m.totalGlutenFree).sum;
      final yearTotalReg = monthlyGroups.map((m) => m.totalRegular).sum;

      return YearlyPurchaseGroup(
        year: year,
        months: monthlyGroups,
        totalGlutenFree: yearTotalGf,
        totalRegular: yearTotalReg,
        totalOverall: yearTotalGf + yearTotalReg,
      );
    }).toList()..sort((a, b) => b.year.compareTo(a.year));
  },
);

/// Restituisce gli acquisti il cui nome negozio corrisponde alla ricerca.
final searchedStorePurchasesProvider =
    Provider.autoDispose<List<PurchaseModel>>((ref) {
      final purchases = ref.watch(purchaseListProvider).valueOrNull ?? [];
      final searchQuery = ref
          .watch(purchaseFilterProvider)
          .searchQuery
          .trim()
          .toLowerCase();

      if (searchQuery.isEmpty || purchases.isEmpty) return [];

      return purchases
          .where((p) => p.store?.toLowerCase().contains(searchQuery) ?? false)
          .toList();
    });

final searchedProductsSummaryProvider =
    Provider.autoDispose<List<SearchedProductSummary>>((ref) {
      final purchases = ref.watch(purchaseListProvider).valueOrNull ?? [];
      final searchQuery = ref
          .watch(purchaseFilterProvider)
          .searchQuery
          .trim()
          .toLowerCase();

      if (searchQuery.isEmpty || purchases.isEmpty) return [];

      final allItemsWithContext = purchases.expand((purchase) {
        return purchase.items.map(
          (item) => {'item': item, 'purchase': purchase},
        );
      });

      final matchingItems = allItemsWithContext.where((data) {
        final item = data['item'] as PurchaseItemModel;
        return item.name.toLowerCase().contains(searchQuery) ||
            (item.barcode?.toLowerCase().contains(searchQuery) ?? false);
      }).toList();

      final groupedByNormalizedName = matchingItems.groupListsBy((data) {
        final item = data['item'] as PurchaseItemModel;
        return item.name.trim().toLowerCase();
      });

      return groupedByNormalizedName.entries.map((entry) {
        final dataEntries = entry.value;
        final items = dataEntries
            .map((d) => d['item'] as PurchaseItemModel)
            .toList();
        final displayName = items.first.name.trim();
        final contextMap = {
          for (var d in dataEntries)
            (d['item'] as PurchaseItemModel).id: d['purchase'] as PurchaseModel,
        };

        final totalSpent = items.map((i) => i.subtotal).sum;
        final totalQuantity = items.map((i) => i.quantity).sum;

        return SearchedProductSummary(
          productName: displayName,
          items: items,
          purchaseCount: items.length,
          totalSpent: totalSpent,
          totalQuantity: totalQuantity,
          purchaseContext: contextMap,
        );
      }).toList()..sort((a, b) => b.totalSpent.compareTo(a.totalSpent));
    });

final productHistoryProvider = FutureProvider.autoDispose
    .family<ProductPriceHistory?, String>((ref, barcode) async {
      final repository = ref.watch(purchaseRepositoryProvider);
      final allPurchases = await repository.getPurchases();

      if (allPurchases.isEmpty) return null;

      final List<(PurchaseItemModel, PurchaseModel)> matchingEntries = [];
      for (final purchase in allPurchases) {
        for (final item in purchase.items) {
          if (item.barcode == barcode) {
            matchingEntries.add((item, purchase));
          }
        }
      }

      if (matchingEntries.isEmpty) return null;

      matchingEntries.sort((a, b) => b.$2.date.compareTo(a.$2.date));

      final lastEntry = matchingEntries.first;
      final totalOccurrences = matchingEntries.length;
      final lowestPrice = matchingEntries
          .map((e) => e.$1.unitPrice)
          .reduce(min);
      final highestPrice = matchingEntries
          .map((e) => e.$1.unitPrice)
          .reduce(max);

      return ProductPriceHistory(
        lastPurchaseItem: lastEntry.$1,
        lastPurchaseContext: lastEntry.$2,
        totalOccurrences: totalOccurrences,
        lowestPrice: lowestPrice,
        highestPrice: highestPrice,
      );
    });
