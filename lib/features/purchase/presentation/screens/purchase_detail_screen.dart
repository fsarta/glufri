// lib/features/purchase/presentation/screens/purchase_detail_screen.dart

import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:glufri/core/l10n/app_localizations.dart';
import 'package:glufri/core/providers/connectivity_provider.dart';
import 'package:glufri/features/monetization/presentation/providers/monetization_provider.dart';
import 'package:glufri/features/monetization/presentation/screens/upsell_screen.dart';
import 'package:glufri/features/purchase/data/models/purchase_model.dart';
import 'package:glufri/features/purchase/domain/services/export_service.dart';
import 'package:glufri/features/purchase/domain/services/receipt_image_processor.dart';
import 'package:glufri/features/purchase/presentation/providers/product_api_provider.dart';
import 'package:glufri/features/purchase/presentation/providers/purchase_providers.dart';
import 'package:glufri/features/purchase/presentation/screens/purchase_session_screen.dart';
import 'package:glufri/features/purchase/presentation/screens/receipt_crop_screen.dart';
import 'package:glufri/features/purchase/presentation/widgets/product_details_bottom_sheet.dart';
import 'package:glufri/features/purchase/presentation/widgets/purchase_summary_card.dart';
import 'package:glufri/features/store/presentation/providers/store_providers.dart';
import 'package:glufri/features/store/presentation/widgets/add_edit_store_dialog.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';

class PurchaseDetailScreen extends ConsumerStatefulWidget {
  final String purchaseId;

  const PurchaseDetailScreen({super.key, required this.purchaseId});

  @override
  ConsumerState<PurchaseDetailScreen> createState() =>
      _PurchaseDetailScreenState();
}

class _PurchaseDetailScreenState extends ConsumerState<PurchaseDetailScreen> {
  final ScreenshotController _screenshotController = ScreenshotController();

  void _showOfflineSnackbar() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context)!.offlineFeatureUnavailable),
        backgroundColor: Colors.orange,
      ),
    );
  }

  Future<void> _recropReceipt(
    BuildContext context,
    PurchaseModel purchase,
  ) async {
    final path = purchase.receiptImagePath;
    if (path == null || path.isEmpty || !File(path).existsSync()) return;

    final croppedBytes = await Navigator.of(context).push<Uint8List>(
      MaterialPageRoute(
        builder: (_) => ReceiptCropScreen(sourceImagePath: path),
      ),
    );
    if (croppedBytes == null || !mounted) return;

    final newPath = await saveReceiptJpegBytes(croppedBytes);
    final updated = PurchaseModel(
      id: purchase.id,
      date: purchase.date,
      store: purchase.store,
      total: purchase.total,
      items: purchase.items,
      currency: purchase.currency,
      receiptImagePath: newPath,
    );

    await ref.read(purchaseRepositoryProvider).updatePurchase(updated);
    ref.invalidate(allPurchasesProvider);
    ref.invalidate(purchaseListProvider);

    if (!mounted || !context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context)!.receiptUpdated)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final allPurchasesAsync = ref.watch(allPurchasesProvider);
    final purchase = ref.watch(singlePurchaseProvider(widget.purchaseId));
    final isPro = ref.watch(isProUserProvider);
    final l10n = AppLocalizations.of(context)!;
    final savedStore = purchase != null
        ? ref.watch(savedStoreByNameProvider(purchase.store))
        : null;

    if (allPurchasesAsync.isLoading) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.purchaseDetail)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (purchase == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.purchaseDetail)),
        body: Center(child: Text(l10n.purchaseNotFound)),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(purchase.store ?? l10n.purchaseDetail),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            tooltip: l10n.shareSummary,
            onPressed: () => _sharePurchaseAsImage(purchase),
          ),
          PopupMenuButton<String>(
            onSelected: (value) =>
                _handleMenuSelection(value, context, ref, purchase),
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              PopupMenuItem<String>(
                value: 'edit',
                child: ListTile(
                  leading: const Icon(Icons.edit_note),
                  title: Text(l10n.edit),
                ),
              ),
              PopupMenuItem<String>(
                value: 'duplicate',
                child: ListTile(
                  leading: const Icon(Icons.copy_all_outlined),
                  title: Text(l10n.duplicate),
                ),
              ),
              PopupMenuItem<String>(
                value: 'export_csv',
                child: ListTile(
                  leading: const Icon(Icons.description_outlined),
                  title: Text(l10n.exportCsvPro),
                ),
              ),
              const PopupMenuDivider(),
              PopupMenuItem<String>(
                value: 'delete',
                child: ListTile(
                  leading: Icon(
                    Icons.delete_outline,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  title: Text(
                    l10n.delete,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  purchase.store ?? l10n.noStoreSpecified,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  DateFormat(
                    'EEEE d MMMM yyyy, HH:mm',
                    l10n.localeName,
                  ).format(purchase.date),
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context).textTheme.bodySmall?.color,
                  ),
                ),
                if (savedStore != null) ...[
                  const SizedBox(height: 12),
                  Card(
                    margin: EdgeInsets.zero,
                    color: Theme.of(context)
                        .colorScheme
                        .secondaryContainer
                        .withValues(alpha: 0.45),
                    elevation: 0,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.storefront_outlined,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (savedStore.businessName != null &&
                                    savedStore.businessName!.trim().isNotEmpty)
                                  Text(
                                    savedStore.businessName!.trim(),
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                if (savedStore.vatNumber != null &&
                                    savedStore.vatNumber!.trim().isNotEmpty)
                                  Text(
                                    'P.IVA ${savedStore.vatNumber!.trim()}',
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                if (savedStore.fullAddress.isNotEmpty)
                                  Text(
                                    savedStore.fullAddress,
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                if (savedStore.phone != null &&
                                    savedStore.phone!.trim().isNotEmpty)
                                  Text(
                                    savedStore.phone!.trim(),
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                if (savedStore.notes != null &&
                                    savedStore.notes!.trim().isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(
                                      savedStore.notes!.trim(),
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            fontStyle: FontStyle.italic,
                                          ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            tooltip: l10n.storeEditDetailsTooltip,
                            icon: const Icon(Icons.edit_outlined, size: 18),
                            onPressed: () => showAddEditStoreDialog(
                              context,
                              store: savedStore,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ] else if (purchase.store != null &&
                    purchase.store!.trim().isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      icon: const Icon(Icons.add_business_outlined, size: 18),
                      label: Text(l10n.storeSaveDetailsButton),
                      onPressed: () => showAddEditStoreDialog(
                        context,
                        initialName: purchase.store!.trim(),
                      ),
                    ),
                  ),
                ],
                if (purchase.receiptImagePath != null &&
                    purchase.receiptImagePath!.isNotEmpty &&
                    File(purchase.receiptImagePath!).existsSync()) ...[
                  const SizedBox(height: 12),
                  Card(
                    margin: EdgeInsets.zero,
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => showDialog<void>(
                        context: context,
                        builder: (ctx) => Dialog.fullscreen(
                          backgroundColor: Colors.black,
                          child: Stack(
                            children: [
                              Center(
                                child: InteractiveViewer(
                                  child: Image.file(
                                    File(purchase.receiptImagePath!),
                                  ),
                                ),
                              ),
                              Positioned(
                                top: 16,
                                right: 16,
                                child: SafeArea(
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton.filled(
                                        tooltip: l10n.receiptCropAction,
                                        icon: const Icon(Icons.crop),
                                        onPressed: () {
                                          Navigator.of(ctx).pop();
                                          _recropReceipt(context, purchase);
                                        },
                                      ),
                                      const SizedBox(width: 8),
                                      IconButton.filled(
                                        icon: const Icon(Icons.close),
                                        onPressed: () =>
                                            Navigator.of(ctx).pop(),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.file(
                                File(purchase.receiptImagePath!),
                                width: 52,
                                height: 52,
                                fit: BoxFit.cover,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.receiptTitle,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                  Text(
                                    l10n.receiptViewFullScreen,
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              tooltip: l10n.receiptCropAction,
                              icon: const Icon(Icons.crop),
                              onPressed: () =>
                                  _recropReceipt(context, purchase),
                            ),
                            const Icon(Icons.zoom_in),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _TotalDetailRow(
                      l10n.totalGlutenFree,
                      purchase.totalGlutenFree,
                      color: Colors.green,
                    ),
                    const SizedBox(height: 8),
                    _TotalDetailRow(l10n.totalOther, purchase.totalRegular),
                    const Divider(height: 24, thickness: 1.0),
                    _TotalDetailRow(
                      l10n.totalOverall,
                      purchase.total,
                      isTotal: true,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(thickness: 1.5),
          ListTile(
            title: Text(
              l10n.productsCount(purchase.items.length),
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          ...purchase.items.map((item) {
            final priceInfo =
                '${item.quantity} x ${NumberFormat.currency(locale: l10n.localeName, symbol: '€').format(item.unitPrice)}';
            final unitPriceInfo = item.pricePerStandardUnitDisplayString;
            final hasImage =
                item.imagePath != null && item.imagePath!.isNotEmpty;
            final bool hasSlidableActions =
                isPro && (item.barcode != null && item.barcode!.isNotEmpty);

            final tile = ListTile(
              leading: hasImage
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(8.0),
                      child: SizedBox(
                        width: 44,
                        height: 44,
                        child: Image.file(
                          File(item.imagePath!),
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) =>
                              const Icon(Icons.image_not_supported),
                        ),
                      ),
                    )
                  : (item.isGlutenFree
                        ? const Icon(Icons.verified, color: Colors.green)
                        : const Icon(Icons.shopping_cart_outlined)),
              title: Row(
                children: [
                  Expanded(
                    child: Text(
                      item.name,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 2,
                    ),
                  ),
                  if (hasImage && item.isGlutenFree) ...[
                    const SizedBox(width: 6),
                    const Icon(Icons.verified, size: 16, color: Colors.green),
                  ],
                ],
              ),
              subtitle: Text(
                unitPriceInfo.isNotEmpty
                    ? '$priceInfo  •  $unitPriceInfo'
                    : priceInfo,
              ),
              trailing: Text(
                '${item.subtotal.toStringAsFixed(2)} €',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            );

            if (!hasSlidableActions) return tile;

            return Slidable(
              key: ValueKey(item.id),
              endActionPane: ActionPane(
                motion: const StretchMotion(),
                children: [
                  SlidableAction(
                    onPressed: (slidableCtx) async {
                      if (!ref.read(hasConnectionProvider)) {
                        _showOfflineSnackbar();
                        return;
                      }
                      showDialog(
                        context: context,
                        barrierDismissible: false,
                        builder: (ctx) =>
                            const Center(child: CircularProgressIndicator()),
                      );
                      try {
                        final offProduct = await ref.read(
                          offProductProvider(item.barcode!).future,
                        );
                        if (context.mounted) {
                          Navigator.of(context, rootNavigator: true).pop();
                        }
                        if (context.mounted && offProduct != null) {
                          showProductDetailsBottomSheet(context, offProduct);
                        } else if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(l10n.productNotFoundOrNetworkError),
                            ),
                          );
                        }
                      } catch (_) {
                        if (context.mounted) {
                          Navigator.of(context, rootNavigator: true).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(l10n.productNotFoundOrNetworkError),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      }
                    },
                    backgroundColor: Colors.blue.shade700,
                    foregroundColor: Colors.white,
                    icon: Icons.info_outline,
                    label: l10n.productDetails,
                  ),
                ],
              ),
              child: tile,
            );
          }),
        ],
      ),
    );
  }

  void _handleMenuSelection(
    String value,
    BuildContext context,
    WidgetRef ref,
    PurchaseModel purchase,
  ) {
    switch (value) {
      case 'edit':
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => PurchaseSessionScreen(purchaseToEdit: purchase),
          ),
        );
        break;
      case 'duplicate':
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => PurchaseSessionScreen(
              purchaseToEdit: purchase,
              isDuplicate: true,
            ),
          ),
        );
        break;
      case 'export_csv':
        _exportPurchaseAsCsv(context, ref, purchase);
        break;
      case 'delete':
        _showDeleteConfirmationDialog(context, ref, purchase);
        break;
    }
  }

  Future<void> _exportPurchaseAsCsv(
    BuildContext context,
    WidgetRef ref,
    PurchaseModel purchase,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final isPro = ref.read(isProUserProvider);
    if (!isPro && context.mounted) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const UpsellScreen()),
      );
      return;
    }

    try {
      final csvData = ExportService().purchaseToCsv(purchase);
      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/glufri-export-${purchase.id}.csv');
      await file.writeAsString(csvData);

      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          subject: l10n.purchaseExport(purchase.store ?? ''),
        ),
      );
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.exportError)),
        );
      }
    }
  }

  Future<void> _sharePurchaseAsImage(PurchaseModel purchase) async {
    final l10n = AppLocalizations.of(context)!;

    try {
      final image = await _screenshotController.captureFromWidget(
        InheritedTheme.captureAll(
          context,
          Material(child: PurchaseSummaryCard(purchase: purchase)),
        ),
      );

      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/glufri-share-${purchase.id}.png');
      await file.writeAsBytes(image);

      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          text: l10n.shareText,
        ),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.shareError)),
        );
      }
    }
  }

  void _showDeleteConfirmationDialog(
    BuildContext context,
    WidgetRef ref,
    PurchaseModel purchase,
  ) {
    final l10n = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteConfirmationTitle),
        content: Text(l10n.deleteConfirmationMessage),
        actions: [
          TextButton(
            child: Text(l10n.cancel),
            onPressed: () => Navigator.of(ctx).pop(),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: Text(l10n.delete),
            onPressed: () async {
              for (final item in purchase.items) {
                final path = item.imagePath;
                if (path != null && path.isNotEmpty) {
                  try {
                    final f = File(path);
                    if (await f.exists()) {
                      await f.delete();
                    }
                  } catch (_) {}
                }
              }

              await ref
                  .read(purchaseRepositoryProvider)
                  .deletePurchase(purchase.id);
              ref.invalidate(allPurchasesProvider);
              ref.invalidate(purchaseListProvider);

              if (context.mounted) {
                Navigator.of(ctx).pop();
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.purchaseDeletedSuccess)),
                );
              }
            },
          ),
        ],
      ),
    );
  }
}

class _TotalDetailRow extends StatelessWidget {
  final String label;
  final double amount;
  final bool isTotal;
  final Color? color;

  const _TotalDetailRow(
    this.label,
    this.amount, {
    this.isTotal = false,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final style = isTotal
        ? Theme.of(
            context,
          ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)
        : Theme.of(context).textTheme.titleLarge;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: style?.copyWith(color: color)),
        Text(
          '${amount.toStringAsFixed(2)} €',
          style: style?.copyWith(
            fontWeight: FontWeight.bold,
            color:
                color ??
                (isTotal ? Theme.of(context).colorScheme.primary : null),
          ),
        ),
      ],
    );
  }
}
