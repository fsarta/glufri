// lib/features/favorites/presentation/screens/favorite_products_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:glufri/core/l10n/app_localizations.dart';
import 'package:glufri/core/providers/connectivity_provider.dart';
import 'package:glufri/core/widgets/skeletons/shimmer_list.dart';
import 'package:glufri/core/widgets/skeletons/skeleton_card.dart';
import 'package:glufri/features/favorites/data/models/favorite_product_model.dart';
import 'package:glufri/features/favorites/presentation/providers/favorite_providers.dart';
import 'package:glufri/features/favorites/presentation/widgets/add_edit_favorite_dialog.dart';
import 'package:glufri/features/monetization/domain/freemium_limits.dart';
import 'package:glufri/features/monetization/presentation/providers/monetization_provider.dart';
import 'package:glufri/features/monetization/presentation/widgets/rewarded_unlock_dialog.dart';
import 'package:glufri/features/purchase/presentation/providers/product_api_provider.dart';
import 'package:glufri/features/scanner/presentation/screens/barcode_scanner_screen.dart';
import 'package:uuid/uuid.dart';

class FavoriteProductsScreen extends ConsumerWidget {
  const FavoriteProductsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoritesAsync = ref.watch(favoriteListProvider);
    final l10n = AppLocalizations.of(context)!;
    final isPro = ref.watch(isProUserProvider);
    final currentCount = favoritesAsync.valueOrNull?.length ?? 0;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu),
          tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
          onPressed: () => Scaffold.of(context).openDrawer(),
        ),
        title: Text(l10n.settingsFavProducts),
        actions: [
          if (!isPro)
            Center(
              child: Text(
                '$currentCount/$kFreeMaxFavorites',
                style: Theme.of(context).textTheme.labelLarge,
              ),
            ),
          IconButton(
            tooltip: l10n.scanBarcode,
            icon: const Icon(Icons.qr_code_scanner),
            onPressed: () => _handleScanBarcode(context, ref, l10n),
          ),
        ],
      ),
      body: favoritesAsync.when(
        loading: () =>
            const ShimmerList(skeletonCard: ListTileSkeleton(), length: 7),
        error: (err, st) => Center(child: Text(l10n.genericError(err))),
        data: (favorites) {
          if (favorites.isEmpty) {
            return Center(
              child: Text(
                l10n.noFavoriteProducts,
                textAlign: TextAlign.center,
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.only(top: 8, bottom: 80),
            itemCount: favorites.length,
            itemBuilder: (context, index) {
              final product = favorites[index];

              return Slidable(
                key: ValueKey(product.id),
                endActionPane: ActionPane(
                  motion: const StretchMotion(),
                  children: [
                    SlidableAction(
                      onPressed: (ctx) {
                        final actions = ref.read(favoriteActionsProvider);
                        final snapshot = FavoriteProductModel(
                          id: product.id,
                          name: product.name,
                          barcode: product.barcode,
                          defaultPrice: product.defaultPrice,
                          isGlutenFree: product.isGlutenFree,
                        );
                        actions.removeFavorite(product.id);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              l10n.favoriteProductRemoved(product.name),
                            ),
                            action: SnackBarAction(
                              label: l10n.undoAction,
                              onPressed: () => actions.addFavorite(snapshot),
                            ),
                          ),
                        );
                      },
                      backgroundColor: const Color(0xFFFE4A49),
                      foregroundColor: Colors.white,
                      icon: Icons.delete,
                      label: l10n.delete,
                    ),
                  ],
                ),
                child: ListTile(
                  leading: Icon(
                    product.isGlutenFree ? Icons.verified : Icons.label,
                    color: product.isGlutenFree ? Colors.green : Colors.grey,
                  ),
                  title: Text(product.name),
                  subtitle: product.defaultPrice != null
                      ? Text(
                          "${l10n.lastPrice} ${product.defaultPrice!.toStringAsFixed(2)} €",
                        )
                      : null,
                  onTap: () {
                    showAddEditFavoriteDialog(context, product: product);
                  },
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'favorite_products_fab',
        tooltip: l10n.addFavoriteProduct,
        child: const Icon(Icons.add),
        onPressed: () {
          if (!canAddMoreFavorites(isPro: isPro, currentCount: currentCount)) {
            showFreeLimitDialog(
              context,
              title: l10n.freeLimitFavoritesTitle,
              body: l10n.freeLimitFavoritesBody,
            );
            return;
          }
          showAddEditFavoriteDialog(context, isFromScan: false);
        },
      ),
    );
  }

  Future<void> _handleScanBarcode(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) async {
    final isPro = ref.read(isProUserProvider);
    final currentCount = ref.read(favoriteListProvider).valueOrNull?.length ?? 0;
    if (!canAddMoreFavorites(isPro: isPro, currentCount: currentCount)) {
      showFreeLimitDialog(
        context,
        title: l10n.freeLimitFavoritesTitle,
        body: l10n.freeLimitFavoritesBody,
      );
      return;
    }

    final barcode = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const BarcodeScannerScreen()),
    );

    if (barcode == null || barcode.isEmpty || !context.mounted) return;

    final hasConnection = ref.read(hasConnectionProvider);
    if (!hasConnection) {
      showAddEditFavoriteDialog(
        context,
        initialBarcode: barcode,
        isFromScan: true,
      );
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final offProduct = await ref.read(offProductProvider(barcode).future);

      if (context.mounted) {
        Navigator.of(context, rootNavigator: true).pop();
      }

      if (!context.mounted) return;

      if (offProduct == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.productNotFoundOrNetworkError)),
        );
      } else if (offProduct.containsGluten) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.glutenWarningDetected),
            backgroundColor: Colors.orange.shade800,
          ),
        );
      }

      final newProduct = FavoriteProductModel(
        id: const Uuid().v4(),
        name: offProduct?.name ?? '',
        barcode: barcode,
        isGlutenFree: offProduct?.isGlutenFree ?? false,
      );

      showAddEditFavoriteDialog(
        context,
        product: newProduct,
        initialBarcode: barcode,
        isFromScan: true,
      );
    } catch (e) {
      if (context.mounted) {
        Navigator.of(context, rootNavigator: true).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.genericError(e)),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
