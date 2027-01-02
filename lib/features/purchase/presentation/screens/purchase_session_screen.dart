// lib/features/purchase/presentation/screens/purchase_session_screen.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:glufri/core/l10n/app_localizations.dart';
import 'package:glufri/core/providers/connectivity_provider.dart';
import 'package:glufri/features/budget/presentation/providers/budget_providers.dart';
import 'package:glufri/features/favorites/data/models/favorite_product_model.dart';
import 'package:glufri/features/favorites/presentation/providers/favorite_providers.dart';
import 'package:glufri/features/monetization/domain/freemium_limits.dart';
import 'package:glufri/features/monetization/presentation/providers/interstitial_ad_manager.dart';
import 'package:glufri/features/monetization/presentation/providers/monetization_provider.dart';
import 'package:glufri/features/monetization/presentation/providers/rewarded_ad_manager.dart';
import 'package:glufri/features/monetization/presentation/widgets/rewarded_unlock_dialog.dart';
import 'package:glufri/features/purchase/data/models/purchase_item_model.dart';
import 'package:glufri/features/purchase/data/models/purchase_model.dart';
import 'package:glufri/features/purchase/domain/entities/off_product.dart';
import 'package:glufri/features/purchase/domain/entities/product_price_history.dart';
import 'package:glufri/features/purchase/domain/entities/unit_of_measure.dart';
import 'package:glufri/features/purchase/domain/services/receipt_image_processor.dart';
import 'package:glufri/features/purchase/presentation/providers/cart_provider.dart';
import 'package:glufri/features/purchase/presentation/providers/product_api_provider.dart';
import 'package:glufri/features/purchase/presentation/providers/purchase_providers.dart';
import 'package:glufri/features/purchase/presentation/screens/receipt_crop_screen.dart';
import 'package:glufri/features/purchase/presentation/widgets/product_details_bottom_sheet.dart';
import 'package:glufri/features/purchase/presentation/widgets/receipt_viewer_screen.dart';
import 'package:glufri/features/scanner/presentation/screens/barcode_scanner_screen.dart';
import 'package:glufri/features/store/domain/services/nearby_store_service.dart';
import 'package:glufri/features/store/presentation/providers/store_providers.dart';
import 'package:glufri/features/store/presentation/widgets/add_edit_store_dialog.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

class PurchaseSessionScreen extends ConsumerStatefulWidget {
  final PurchaseModel? purchaseToEdit;
  final bool isDuplicate;

  const PurchaseSessionScreen({
    super.key,
    this.purchaseToEdit,
    this.isDuplicate = false,
  });

  @override
  ConsumerState<PurchaseSessionScreen> createState() =>
      _PurchaseSessionScreenState();
}

class _PurchaseSessionScreenState extends ConsumerState<PurchaseSessionScreen> {
  final _storeNameController = TextEditingController();
  final _storeFocusNode = FocusNode();
  bool _isInitialized = false;
  List<NearbyStoreSuggestion> _nearbySuggestions = const [];
  bool _isSearchingNearby = false;
  bool _nearbyDismissed = false;
  NearbyStoreSuggestion? _selectedSuggestion;

  void _showOfflineSnackbar() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context)!.offlineFeatureUnavailable),
        backgroundColor: Colors.orange,
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      final isPro = ref.read(isProUserProvider);
      if (!isPro) {
        ref.read(interstitialAdManagerProvider).loadAd();
        ref.read(rewardedAdManagerProvider).loadAd();
      }
      final purchase = widget.purchaseToEdit;
      if (purchase != null) {
        ref
            .read(cartProvider.notifier)
            .loadPurchase(purchase, isDuplicate: widget.isDuplicate);
      } else {
        _checkNearbyStores(requestPermission: false);
      }
    });
  }

  @override
  void dispose() {
    _storeFocusNode.dispose();
    _storeNameController.dispose();
    super.dispose();
  }

  Future<void> _checkNearbyStores({required bool requestPermission}) async {
    if (_isSearchingNearby || !mounted) return;
    setState(() {
      _isSearchingNearby = true;
      if (requestPermission) _nearbyDismissed = false;
    });

    try {
      await ref.read(storeBoxProvider.future);
      if (!mounted) return;
      final savedStores = ref.read(storeListProvider).valueOrNull ?? const [];
      final hasInternet = ref.read(hasConnectionProvider);

      final result = await ref
          .read(nearbyStoreServiceProvider)
          .findNearbyStores(
            savedStores: savedStores,
            requestPermissionIfNeeded: requestPermission,
            hasInternet: hasInternet,
          );
      if (!mounted) return;

      final l10n = AppLocalizations.of(context)!;
      setState(() {
        _isSearchingNearby = false;
        if (result.status == GpsLookupStatus.success &&
            (result.suggestions.isNotEmpty || requestPermission)) {
          _nearbySuggestions = result.suggestions;
        }
      });

      if (!requestPermission) return;
      if (result.status == GpsLookupStatus.serviceDisabled) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.storeLocationServiceDisabled)),
        );
      } else if (result.status == GpsLookupStatus.permissionDenied) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.storeLocationPermissionDenied)),
        );
      } else if (result.status == GpsLookupStatus.success &&
          result.suggestions.isEmpty) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.storeNearbyNoneFound)));
      } else if (result.status == GpsLookupStatus.error) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.storeNearbyNoneFound)));
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSearchingNearby = false);
      if (requestPermission) {
        final l10n = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.storeNearbyNoneFound)));
      }
    }
  }

  Future<void> _openSaveStoreDialog() async {
    final typedName = _storeNameController.text.trim();
    await ref.read(storeBoxProvider.future);
    if (!mounted) return;
    final existing = ref.read(storeActionsProvider).findByName(typedName);
    final saved = await showAddEditStoreDialog(
      context,
      store: existing,
      initialName: typedName,
      fromSuggestion: existing == null ? _selectedSuggestion : null,
    );
    if (saved != null && mounted) {
      _storeNameController.text = saved.name;
      ref.read(cartProvider.notifier).setStoreName(saved.name);
      setState(() => _selectedSuggestion = null);
    }
  }

  Future<void> _pickReceiptImage(ImageSource source) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: source,
      imageQuality: 92,
      maxWidth: 2200,
    );
    if (picked == null || !mounted) return;
    await _cropAndSaveReceipt(picked.path, isReCrop: false);
  }

  Future<void> _cropAndSaveReceipt(
    String sourcePath, {
    required bool isReCrop,
  }) async {
    if (!File(sourcePath).existsSync() || !mounted) return;
    final previousPath = ref.read(cartProvider).receiptImagePath;
    final result = await Navigator.of(context).push<ReceiptCropResult>(
      MaterialPageRoute(
        builder: (_) => ReceiptCropScreen(
          sourceImagePath: sourcePath,
          isReCrop: isReCrop,
        ),
      ),
    );
    if (result == null || !mounted) return;
    final savedPath = await saveReceiptCropResult(result);
    if (!mounted) return;
    ref.read(cartProvider.notifier).setReceiptImagePath(savedPath);
    // Elimina la vecchia bozza solo se non è il file originale della spesa in modifica.
    if (previousPath != null &&
        previousPath != savedPath &&
        previousPath != widget.purchaseToEdit?.receiptImagePath) {
      await deleteReceiptFiles(previousPath);
    }
  }

  void _showReceiptSourcePicker(BuildContext context, AppLocalizations l10n) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(l10n.camera),
              onTap: () {
                Navigator.of(ctx).pop();
                _pickReceiptImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(l10n.gallery),
              onTap: () {
                Navigator.of(ctx).pop();
                _pickReceiptImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showReceiptFullScreen(BuildContext context, String imagePath) {
    showReceiptViewer(
      context,
      imagePath: imagePath,
      onCrop: () => _cropAndSaveReceipt(imagePath, isReCrop: true),
    );
  }

  Future<bool> _confirmDiscardCart(
    BuildContext context,
    AppLocalizations l10n,
  ) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.unsavedCartTitle),
        content: Text(l10n.unsavedCartMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.discard),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<void> _pickPurchaseDate(
    BuildContext context,
    DateTime currentDate,
  ) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: currentDate.isAfter(now) ? now : currentDate,
      firstDate: DateTime(2015),
      lastDate: now,
    );
    if (picked != null && mounted) {
      final updated = DateTime(
        picked.year,
        picked.month,
        picked.day,
        currentDate.hour,
        currentDate.minute,
      );
      ref.read(cartProvider.notifier).setDate(updated);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cartState = ref.watch(cartProvider);
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final canUsePriceHistory = ref.watch(canUsePriceHistoryProvider);
    final activeDate = cartState.date ?? DateTime.now();
    // Mantiene attivo il caricamento dei supermercati salvati/storici per l'autocompletamento.
    ref.watch(allKnownStoreNamesProvider);

    if (!_isInitialized && cartState.storeName != null) {
      _storeNameController.text = cartState.storeName!;
      _isInitialized = true;
    }

    ref.listen<String?>(cartProvider.select((state) => state.storeName), (
      previous,
      next,
    ) {
      if (next != _storeNameController.text) {
        _storeNameController.text = next ?? '';
      }
    });

    return PopScope(
      canPop: cartState.items.isEmpty,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final shouldDiscard = await _confirmDiscardCart(context, l10n);
        if (shouldDiscard && context.mounted) {
          ref.read(cartProvider.notifier).reset();
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.purchaseToEdit != null && !widget.isDuplicate
                ? l10n.editPurchase
                : l10n.newPurchase,
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: FilledButton.icon(
                icon: const Icon(Icons.save),
                label: Text(l10n.savePurchase),
                onPressed: cartState.items.isNotEmpty
                    ? () async {
                        final isPro = ref.read(isProUserProvider);
                        final preSaveResidue = ref.read(budgetResidueProvider);
                        await ref.read(cartProvider.notifier).savePurchase();
                        if (!context.mounted) return;

                        final exceededAmount =
                            preSaveResidue.maxExceededAmount;
                        if (exceededAmount > 0) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                l10n.budgetExceededOnSave(
                                  exceededAmount.toStringAsFixed(2),
                                ),
                              ),
                              backgroundColor: Theme.of(
                                context,
                              ).colorScheme.error,
                              duration: const Duration(seconds: 4),
                            ),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(l10n.purchaseSavedSuccess)),
                          );
                        }

                        void navigateBack() {
                          if (context.mounted) {
                            Navigator.of(context).pop();
                          }
                        }

                        if (!isPro) {
                          await ref
                              .read(interstitialAdManagerProvider)
                              .showAdIfAvailable(onAdDismissed: navigateBack);
                        } else {
                          navigateBack();
                        }
                      }
                    : null,
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final fieldWidth = constraints.maxWidth;
                        return RawAutocomplete<StoreAutocompleteOption>(
                          textEditingController: _storeNameController,
                          focusNode: _storeFocusNode,
                          displayStringForOption: (opt) => opt.name,
                          optionsBuilder: (textEditingValue) {
                            final query = textEditingValue.text
                                .trim()
                                .toLowerCase();
                            final options = ref.read(
                              allKnownStoreNamesProvider,
                            );
                            if (query.isEmpty) {
                              return options.take(6);
                            }
                            return options.where((opt) {
                              final nameMatch = opt.name
                                  .toLowerCase()
                                  .contains(query);
                              final subtitleMatch =
                                  opt.subtitle?.toLowerCase().contains(query) ??
                                  false;
                              return nameMatch || subtitleMatch;
                            });
                          },
                          onSelected: (opt) {
                            _storeNameController.text = opt.name;
                            _storeNameController.selection =
                                TextSelection.fromPosition(
                                  TextPosition(offset: opt.name.length),
                                );
                            ref
                                .read(cartProvider.notifier)
                                .setStoreName(opt.name);
                            if (_selectedSuggestion != null) {
                              setState(() => _selectedSuggestion = null);
                            }
                          },
                          fieldViewBuilder:
                              (context, controller, focusNode, onSubmit) {
                                return TextFormField(
                                  controller: controller,
                                  focusNode: focusNode,
                                  decoration: InputDecoration(
                                    labelText: l10n.store,
                                    hintText: l10n.storeHint,
                                    border: const OutlineInputBorder(),
                                    suffixIcon: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          tooltip:
                                              l10n.storeNearbyButtonTooltip,
                                          icon: _isSearchingNearby
                                              ? const SizedBox(
                                                  width: 18,
                                                  height: 18,
                                                  child:
                                                      CircularProgressIndicator(
                                                        strokeWidth: 2,
                                                      ),
                                                )
                                              : const Icon(
                                                  Icons.my_location,
                                                  size: 20,
                                                ),
                                          onPressed: _isSearchingNearby
                                              ? null
                                              : () => _checkNearbyStores(
                                                  requestPermission: true,
                                                ),
                                        ),
                                        IconButton(
                                          tooltip:
                                              l10n.storeSaveOptionalTooltip,
                                          icon: const Icon(
                                            Icons.add_business_outlined,
                                            size: 20,
                                          ),
                                          onPressed: _openSaveStoreDialog,
                                        ),
                                      ],
                                    ),
                                  ),
                                  onChanged: (value) {
                                    ref
                                        .read(cartProvider.notifier)
                                        .setStoreName(value);
                                    if (_selectedSuggestion != null &&
                                        value.trim().toLowerCase() !=
                                            _selectedSuggestion!.name
                                                .trim()
                                                .toLowerCase()) {
                                      setState(
                                        () => _selectedSuggestion = null,
                                      );
                                    }
                                  },
                                );
                              },
                          optionsViewBuilder: (context, onSelected, options) {
                            final items = options.toList();
                            return Align(
                              alignment: Alignment.topLeft,
                              child: Material(
                                elevation: 4,
                                borderRadius: BorderRadius.circular(12),
                                clipBehavior: Clip.antiAlias,
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(
                                    maxHeight: 220,
                                    maxWidth: fieldWidth,
                                    minWidth: fieldWidth,
                                  ),
                                  child: ListView.builder(
                                    padding: EdgeInsets.zero,
                                    shrinkWrap: true,
                                    itemCount: items.length,
                                    itemBuilder: (context, idx) {
                                      final opt = items[idx];
                                      return ListTile(
                                        dense: true,
                                        leading: Icon(
                                          opt.isSaved
                                              ? Icons.storefront_outlined
                                              : Icons.history,
                                          size: 20,
                                        ),
                                        title: Text(
                                          opt.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        subtitle: opt.subtitle != null
                                            ? Text(
                                                opt.subtitle!,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              )
                                            : null,
                                        trailing: Text(
                                          opt.isSaved
                                              ? l10n.storeSavedBadge
                                              : l10n.storeFromHistoryBadge,
                                          style: textTheme.labelSmall?.copyWith(
                                            color: opt.isSaved
                                                ? Theme.of(
                                                    context,
                                                  ).colorScheme.primary
                                                : Theme.of(
                                                    context,
                                                  ).colorScheme.outline,
                                          ),
                                        ),
                                        onTap: () => onSelected(opt),
                                      );
                                    },
                                  ),
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  ActionChip(
                    avatar: const Icon(Icons.calendar_today, size: 16),
                    label: Text(
                      DateFormat.yMd(l10n.localeName).format(activeDate),
                    ),
                    tooltip: l10n.purchaseDate,
                    onPressed: () => _pickPurchaseDate(context, activeDate),
                  ),
                ],
              ),
            ),
            if (!_nearbyDismissed && _nearbySuggestions.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 8, 8),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(10, 6, 4, 6),
                  decoration: BoxDecoration(
                    color: Theme.of(
                      context,
                    ).colorScheme.secondaryContainer.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.near_me,
                        size: 16,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        l10n.storeNearbyTitle,
                        style: textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              for (final s in _nearbySuggestions)
                                Padding(
                                  padding: const EdgeInsets.only(right: 6),
                                  child: ActionChip(
                                    visualDensity: VisualDensity.compact,
                                    avatar: s.isSaved
                                        ? const Icon(
                                            Icons.storefront_outlined,
                                            size: 14,
                                          )
                                        : null,
                                    label: Text(
                                      '${s.name} · ${l10n.storeDistanceMeters(s.distanceMeters.round())}',
                                      style: textTheme.labelSmall,
                                    ),
                                    onPressed: () {
                                      _storeNameController.text = s.name;
                                      _storeNameController.selection =
                                          TextSelection.fromPosition(
                                            TextPosition(offset: s.name.length),
                                          );
                                      ref
                                          .read(cartProvider.notifier)
                                          .setStoreName(s.name);
                                      setState(() => _selectedSuggestion = s);
                                    },
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(Icons.close, size: 16),
                        onPressed: () =>
                            setState(() => _nearbyDismissed = true),
                      ),
                    ],
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
              child: Builder(
                builder: (context) {
                  final receiptPath = cartState.receiptImagePath;
                  final hasReceipt =
                      receiptPath != null &&
                      receiptPath.isNotEmpty &&
                      File(receiptPath).existsSync();
                  if (!hasReceipt) {
                    return Align(
                      alignment: Alignment.centerLeft,
                      child: ActionChip(
                        avatar: const Icon(
                          Icons.receipt_long_outlined,
                          size: 16,
                        ),
                        label: Text(l10n.receiptAddPhoto),
                        onPressed: () =>
                            _showReceiptSourcePicker(context, l10n),
                      ),
                    );
                  }
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Theme.of(context)
                          .colorScheme
                          .primaryContainer
                          .withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () =>
                              _showReceiptFullScreen(context, receiptPath),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: Image.file(
                              File(receiptPath),
                              width: 36,
                              height: 36,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: GestureDetector(
                            onTap: () =>
                                _showReceiptFullScreen(context, receiptPath),
                            child: Text(
                              l10n.receiptAttached,
                              style: textTheme.labelLarge,
                            ),
                          ),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          tooltip: l10n.receiptCropAction,
                          icon: const Icon(Icons.crop, size: 18),
                          onPressed: () =>
                              _cropAndSaveReceipt(receiptPath, isReCrop: true),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          tooltip: l10n.receiptReplacePhoto,
                          icon: const Icon(Icons.edit_outlined, size: 18),
                          onPressed: () =>
                              _showReceiptSourcePicker(context, l10n),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          tooltip: l10n.receiptRemovePhoto,
                          icon: const Icon(Icons.delete_outline, size: 18),
                          onPressed: () => ref
                              .read(cartProvider.notifier)
                              .setReceiptImagePath(null),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Expanded(
              child: cartState.items.isEmpty
                  ? Center(child: Text(l10n.addProductToStart))
                  : ListView.builder(
                      itemCount: cartState.items.length,
                      itemBuilder: (context, index) {
                        final item = cartState.items[index];
                        final priceInfo =
                            '${item.quantity} x ${NumberFormat.currency(locale: l10n.localeName, symbol: '€').format(item.unitPrice)}';
                        final unitPriceInfo =
                            item.pricePerStandardUnitDisplayString;
                        return Slidable(
                          key: ValueKey(item.id),
                          endActionPane: ActionPane(
                            motion: const StretchMotion(),
                            children: [
                              if (item.barcode != null &&
                                  item.barcode!.isNotEmpty &&
                                  canUsePriceHistory)
                                SlidableAction(
                                  onPressed: (slidableCtx) async {
                                    if (!ref.read(hasConnectionProvider)) {
                                      _showOfflineSnackbar();
                                      return;
                                    }
                                    showDialog(
                                      context: context,
                                      barrierDismissible: false,
                                      builder: (ctx) => const Center(
                                        child: CircularProgressIndicator(),
                                      ),
                                    );
                                    try {
                                      final offProduct = await ref.read(
                                        offProductProvider(item.barcode!).future,
                                      );
                                      if (context.mounted) {
                                        Navigator.of(
                                          context,
                                          rootNavigator: true,
                                        ).pop();
                                      }
                                      if (context.mounted && offProduct != null) {
                                        showProductDetailsBottomSheet(
                                          context,
                                          offProduct,
                                        );
                                      } else if (context.mounted) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  l10n.productNotFoundOrNetworkError,
                                                ),
                                              ),
                                            );
                                      }
                                    } catch (_) {
                                      if (context.mounted) {
                                        Navigator.of(
                                          context,
                                          rootNavigator: true,
                                        ).pop();
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  l10n.productNotFoundOrNetworkError,
                                                ),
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
                              SlidableAction(
                                onPressed: (slidableCtx) {
                                  ref
                                      .read(cartProvider.notifier)
                                      .removeItem(item.id);
                                },
                                backgroundColor: const Color(0xFFFE4A49),
                                foregroundColor: Colors.white,
                                icon: Icons.delete,
                                label: l10n.delete,
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ],
                          ),
                          child: ListTile(
                            leading: item.isGlutenFree
                                ? const Icon(
                                    Icons.verified,
                                    color: Colors.green,
                                  )
                                : const Icon(Icons.shopping_cart_outlined),
                            title: Text(item.name),
                            subtitle: Text(
                              unitPriceInfo.isNotEmpty
                                  ? '$priceInfo  •  $unitPriceInfo'
                                  : priceInfo,
                            ),
                            trailing: Text(
                              '${item.subtotal.toStringAsFixed(2)} €',
                              style: textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            onTap: () =>
                                _showAddItemDialog(context, ref, item: item),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: Material(
            elevation: 16.0,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const _TotalSummarySection(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                  child: _buildActionButtons(context, ref, l10n),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Widget _buildActionButtons(
  BuildContext context,
  WidgetRef ref,
  AppLocalizations l10n,
) {
  return Padding(
    padding: const EdgeInsets.all(8.0),
    child: Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Expanded(
              child: ElevatedButton.icon(
                icon: const Icon(Icons.add),
                label: Text(l10n.addItem),
                onPressed: () => _showAddItemDialog(context, ref),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton.icon(
                icon: const Icon(Icons.qr_code_scanner),
                label: Text(l10n.scanBarcode),
                onPressed: () async {
                  final barcode = await Navigator.of(context).push<String>(
                    MaterialPageRoute(
                      builder: (ctx) => const BarcodeScannerScreen(),
                    ),
                  );

                  if (barcode == null || !context.mounted) return;

                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (ctx) =>
                        const Center(child: CircularProgressIndicator()),
                  );

                  final canUseHistory = ref.read(canUsePriceHistoryProvider);
                  final hasConnection = ref.read(hasConnectionProvider);
                  OffProduct? offProduct;
                  ProductPriceHistory? historyResult;
                  bool lookupFailed = false;

                  try {
                    final Future<OffProduct?> apiResultFuture = hasConnection
                        ? ref
                              .read(offProductProvider(barcode).future)
                              .catchError((_) {
                                lookupFailed = true;
                                return null;
                              })
                        : Future.value(null);

                    final Future<ProductPriceHistory?> historyResultFuture =
                        canUseHistory
                        ? ref.read(productHistoryProvider(barcode).future)
                        : Future.value(null);

                    final List<dynamic> results = await Future.wait([
                      apiResultFuture,
                      historyResultFuture,
                    ]);

                    offProduct = results[0] as OffProduct?;
                    historyResult = results[1] as ProductPriceHistory?;
                  } catch (_) {
                    lookupFailed = true;
                  } finally {
                    if (context.mounted) {
                      Navigator.of(context, rootNavigator: true).pop();
                    }
                  }

                  if (lookupFailed && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(l10n.productNotFoundOrNetworkError),
                      ),
                    );
                  }

                  if (context.mounted && historyResult != null) {
                    await _showPriceHistoryBottomSheet(
                      context,
                      l10n,
                      historyResult,
                    );
                  }

                  if (context.mounted && !canUseHistory) {
                    ref.read(productHistoryProvider(barcode).future).then((
                      history,
                    ) {
                      if (history != null && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(l10n.proPriceHistoryTeaser),
                            action: SnackBarAction(
                              label: l10n.discover,
                              onPressed: () => showRewardedUnlockDialog(
                                context,
                                ref,
                                title: l10n.rewardedUnlockHistoryTitle,
                                description: l10n.rewardedUnlockHistoryBody,
                                onUnlocked: () async {
                                  await ref
                                      .read(temporaryUnlockProvider.notifier)
                                      .grantPriceHistory24h();
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          l10n.rewardedHistoryUnlocked,
                                        ),
                                      ),
                                    );
                                    _showPriceHistoryBottomSheet(
                                      context,
                                      l10n,
                                      history,
                                    );
                                  }
                                },
                              ),
                            ),
                          ),
                        );
                      }
                    });
                  }

                  if (context.mounted) {
                    _showAddItemDialog(
                      context,
                      ref,
                      barcode: barcode,
                      offProduct: offProduct,
                      lastPrice: historyResult?.lastPurchaseItem.unitPrice,
                    );
                  }
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            icon: const Icon(Icons.favorite),
            label: Text(l10n.addFromFavorites),
            onPressed: () async {
              final favorites = await ref.read(favoriteListProvider.future);
              if (context.mounted) {
                _showFavoritesPicker(context, ref, l10n, favorites);
              }
            },
          ),
        ),
      ],
    ),
  );
}

void _showAddItemDialog(
  BuildContext context,
  WidgetRef ref, {
  PurchaseItemModel? item,
  String? barcode,
  OffProduct? offProduct,
  double? lastPrice,
}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (ctx) => _AddEditCartItemSheet(
      item: item,
      barcode: barcode,
      offProduct: offProduct,
      lastPrice: lastPrice,
    ),
  );
}

class _AddEditCartItemSheet extends ConsumerStatefulWidget {
  final PurchaseItemModel? item;
  final String? barcode;
  final OffProduct? offProduct;
  final double? lastPrice;

  const _AddEditCartItemSheet({
    this.item,
    this.barcode,
    this.offProduct,
    this.lastPrice,
  });

  @override
  ConsumerState<_AddEditCartItemSheet> createState() =>
      _AddEditCartItemSheetState();
}

class _AddEditCartItemSheetState extends ConsumerState<_AddEditCartItemSheet> {
  final _formKey = GlobalKey<FormState>();
  final _imagePicker = ImagePicker();
  late final TextEditingController _nameController;
  late final TextEditingController _priceController;
  late final TextEditingController _quantityController;
  late final TextEditingController _barcodeController;
  late final TextEditingController _unitValueController;
  String? _selectedUnit;
  late bool _isGlutenFree;
  bool _saveAsFavorite = false;
  File? _imageFile;

  bool get _isEditing => widget.item != null;
  bool get _isFromScan => widget.barcode != null && widget.offProduct != null;

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    _nameController = TextEditingController(
      text: item?.name ?? widget.offProduct?.name ?? '',
    );
    _priceController = TextEditingController(
      text:
          item?.unitPrice.toString().replaceAll('.', ',') ??
          (widget.lastPrice?.toString().replaceAll('.', ',') ?? ''),
    );
    _quantityController = TextEditingController(
      text: item?.quantity.toString().replaceAll('.', ',') ?? '1',
    );
    _barcodeController = TextEditingController(
      text: item?.barcode ?? widget.barcode ?? '',
    );
    _unitValueController = TextEditingController(
      text: item?.unitValue?.toString().replaceAll('.', ',') ?? '',
    );
    _selectedUnit = item?.unitOfMeasure;
    if (item?.imagePath != null && item!.imagePath!.isNotEmpty) {
      _imageFile = File(item.imagePath!);
    }
    _isGlutenFree =
        item?.isGlutenFree ?? (widget.offProduct?.isGlutenFree ?? false);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _quantityController.dispose();
    _barcodeController.dispose();
    _unitValueController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picked = await _imagePicker.pickImage(
        source: source,
        imageQuality: 80,
      );
      if (picked != null && mounted) {
        setState(() => _imageFile = File(picked.path));
      }
    } catch (_) {
      // Ignora cancellazione o permessi non concessi.
    }
  }

  Future<void> _saveItem() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final price = double.parse(_priceController.text.replaceAll(',', '.'));
    final quantity = double.parse(
      _quantityController.text.replaceAll(',', '.'),
    );
    final rawUnitVal = _unitValueController.text.trim().replaceAll(',', '.');
    final unitValue = rawUnitVal.isEmpty ? null : double.tryParse(rawUnitVal);

    String? finalImagePath;
    if (_imageFile != null && await _imageFile!.exists()) {
      final appDir = await getApplicationDocumentsDirectory();
      final isAlreadyInAppDir = p.isWithin(appDir.path, _imageFile!.path);
      if (isAlreadyInAppDir) {
        finalImagePath = _imageFile!.path;
      } else {
        final ext = p.extension(_imageFile!.path);
        final fileName = '${const Uuid().v4()}$ext';
        final savedImage = await _imageFile!.copy(
          p.join(appDir.path, fileName),
        );
        finalImagePath = savedImage.path;
      }
    }

    final normalizedBarcode = _barcodeController.text.trim();
    final newItem = PurchaseItemModel(
      id: widget.item?.id ?? const Uuid().v4(),
      name: _nameController.text.trim(),
      unitPrice: price,
      quantity: quantity,
      barcode: normalizedBarcode.isEmpty ? null : normalizedBarcode,
      imagePath: finalImagePath,
      isGlutenFree: _isGlutenFree,
      unitValue: unitValue,
      unitOfMeasure: unitValue != null ? _selectedUnit : null,
    );

    if (_saveAsFavorite) {
      final isPro = ref.read(isProUserProvider);
      final currentFavs = ref.read(favoriteListProvider).valueOrNull?.length ?? 0;
      if (canAddMoreFavorites(isPro: isPro, currentCount: currentFavs)) {
        await ref.read(favoriteActionsProvider).addFavoriteFromItem(newItem);
      } else if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        await showFreeLimitDialog(
          context,
          title: l10n.freeLimitFavoritesTitle,
          body: l10n.freeLimitFavoritesBody,
        );
      }
    }

    final notifier = ref.read(cartProvider.notifier);
    if (_isEditing) {
      notifier.updateItem(newItem);
    } else {
      notifier.addItem(newItem);
    }

    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final canUseDetails = ref.watch(canUsePriceHistoryProvider);

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 16,
        right: 16,
        top: 16,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (_isEditing)
                    const SizedBox(width: 48)
                  else
                    const Spacer(),
                  Expanded(
                    child: Text(
                      _isEditing ? l10n.editProduct : l10n.addItem,
                      style: theme.textTheme.headlineMedium,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  if (_isEditing)
                    IconButton(
                      tooltip: l10n.delete,
                      icon: Icon(
                        Icons.delete_outline,
                        color: theme.colorScheme.error,
                      ),
                      onPressed: () {
                        ref
                            .read(cartProvider.notifier)
                            .removeItem(widget.item!.id);
                        Navigator.of(context).pop();
                      },
                    )
                  else
                    const Spacer(),
                ],
              ),
              if (widget.offProduct?.containsGluten == true) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.error.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: theme.colorScheme.error),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.warning_amber_rounded,
                        color: theme.colorScheme.error,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.glutenWarningDetected,
                          style: TextStyle(color: theme.colorScheme.error),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      width: 56,
                      height: 56,
                      color: theme.colorScheme.surfaceContainerHighest,
                      child: _imageFile != null
                          ? Image.file(
                              _imageFile!,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) =>
                                  const Icon(Icons.image_not_supported),
                            )
                          : const Icon(Icons.image_outlined),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Wrap(
                    spacing: 8,
                    children: [
                      TextButton.icon(
                        icon: const Icon(Icons.camera_alt_outlined, size: 18),
                        label: Text(l10n.camera),
                        onPressed: () => _pickImage(ImageSource.camera),
                      ),
                      TextButton.icon(
                        icon: const Icon(
                          Icons.photo_library_outlined,
                          size: 18,
                        ),
                        label: Text(l10n.gallery),
                        onPressed: () => _pickImage(ImageSource.gallery),
                      ),
                      if (_imageFile != null)
                        IconButton(
                          tooltip: l10n.removePhoto,
                          icon: Icon(
                            Icons.close,
                            color: theme.colorScheme.error,
                          ),
                          onPressed: () => setState(() => _imageFile = null),
                        ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(labelText: l10n.productName),
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return l10n.productNameCannotBeEmpty;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _priceController,
                      decoration: InputDecoration(
                        labelText: l10n.price,
                        suffixText: '€',
                      ),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return l10n.requiredField;
                        }
                        final parsed = double.tryParse(
                          value.trim().replaceAll(',', '.'),
                        );
                        if (parsed == null || parsed < 0) {
                          return l10n.invalidValue;
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _quantityController,
                      decoration: InputDecoration(labelText: l10n.quantity),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return l10n.requiredField;
                        }
                        final parsed = double.tryParse(
                          value.trim().replaceAll(',', '.'),
                        );
                        if (parsed == null) {
                          return l10n.invalidValue;
                        }
                        if (parsed <= 0) {
                          return l10n.mustBeGreaterThanZero;
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _barcodeController,
                readOnly: _isFromScan,
                decoration: InputDecoration(
                  labelText: l10n.barcodeOptional,
                  prefixIcon: const Icon(Icons.qr_code_2),
                  filled: _isFromScan,
                  fillColor: _isFromScan
                      ? theme.disabledColor.withValues(alpha: 0.1)
                      : null,
                ),
              ),
              const SizedBox(height: 8),
              ExpansionTile(
                title: Text(l10n.optionalDetails),
                tilePadding: EdgeInsets.zero,
                initiallyExpanded: widget.item?.unitValue != null,
                children: [
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _unitValueController,
                          decoration: InputDecoration(
                            labelText: l10n.weightVolumePieces,
                          ),
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          validator: (val) {
                            final raw = val?.trim() ?? '';
                            if (raw.isEmpty) return null;
                            final parsed = double.tryParse(
                              raw.replaceAll(',', '.'),
                            );
                            if (parsed == null || parsed <= 0) {
                              return l10n.mustBeGreaterThanZero;
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _selectedUnit,
                          hint: Text(l10n.unit),
                          items: UnitOfMeasure.values
                              .map(
                                (unit) => DropdownMenuItem(
                                  value: unit.name,
                                  child: Text(unit.name),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedUnit = value;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
              ),
              CheckboxListTile(
                title: Text(l10n.glutenFreeProduct),
                value: _isGlutenFree,
                onChanged: (bool? value) {
                  setState(() {
                    _isGlutenFree = value ?? false;
                  });
                },
                secondary: Icon(
                  Icons.verified,
                  color: _isGlutenFree ? Colors.green : Colors.grey,
                ),
                controlAffinity: ListTileControlAffinity.leading,
              ),
              if (!_isEditing)
                CheckboxListTile(
                  title: Text(l10n.addToFavorites),
                  value: _saveAsFavorite,
                  onChanged: (val) =>
                      setState(() => _saveAsFavorite = val ?? false),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
              if (widget.offProduct != null && canUseDetails) ...[
                TextButton.icon(
                  icon: const Icon(Icons.info_outline),
                  label: Text(l10n.productDetails),
                  onPressed: () =>
                      showProductDetailsBottomSheet(context, widget.offProduct!),
                ),
              ],
              const SizedBox(height: 8),
              FilledButton(
                onPressed: _saveItem,
                child: Text(_isEditing ? l10n.update : l10n.addItem),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _TotalRow extends StatelessWidget {
  final String label;
  final double amount;
  final bool isTotal;

  const _TotalRow(this.label, this.amount, {this.isTotal = false});

  @override
  Widget build(BuildContext context) {
    final style = isTotal
        ? Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)
        : Theme.of(context).textTheme.titleLarge;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: style),
        Text('${amount.toStringAsFixed(2)} €', style: style),
      ],
    );
  }
}

Future<void> _showPriceHistoryBottomSheet(
  BuildContext context,
  AppLocalizations l10n,
  ProductPriceHistory history,
) {
  final lastPurchase = history.lastPurchaseItem;
  final lastContext = history.lastPurchaseContext;

  return showModalBottomSheet(
    context: context,
    builder: (ctx) {
      final theme = Theme.of(ctx);
      return Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.productHistoryTitle,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                style: theme.textTheme.titleLarge,
                children: [
                  TextSpan(text: '${l10n.lastPrice} '),
                  TextSpan(
                    text: '${lastPurchase.unitPrice.toStringAsFixed(2)} €',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  TextSpan(
                    text:
                        ' ${l10n.atStore} ${lastContext.store ?? l10n.genericPurchase}',
                  ),
                ],
              ),
            ),
            Text(
              DateFormat.yMMMd(l10n.localeName).format(lastContext.date),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            Text(
              l10n.purchasedXTimes(history.totalOccurrences),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
            if (history.lowestPrice != history.highestPrice)
              Text(
                l10n.priceRange(
                  history.lowestPrice.toStringAsFixed(2),
                  history.highestPrice.toStringAsFixed(2),
                ),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => Navigator.of(ctx).pop(),
              icon: const Icon(Icons.arrow_forward),
              label: Text(l10n.continueAction),
            ),
          ],
        ),
      );
    },
  );
}

class _BudgetResidueView extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final residue = ref.watch(budgetResidueProvider);
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    if (!residue.hasAnyBudget) {
      return const SizedBox.shrink();
    }

    final status = residue.overallStatus;
    final accentColor = switch (status) {
      BudgetStatus.exceeded => theme.colorScheme.error,
      BudgetStatus.warning => Colors.orange.shade800,
      _ => theme.colorScheme.primary,
    };
    final iconData = switch (status) {
      BudgetStatus.exceeded => Icons.error_outline,
      BudgetStatus.warning => Icons.warning_amber_rounded,
      _ => Icons.account_balance_wallet_outlined,
    };

    return Container(
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: accentColor.withValues(alpha: 0.35)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(iconData, size: 18, color: accentColor),
              const SizedBox(width: 6),
              Text(
                l10n.budgetResidue,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: accentColor,
                ),
              ),
            ],
          ),
          const Divider(height: 12),
          if (residue.limitTotal != null && residue.residueTotal != null)
            _ResidueProgressRow(
              label: l10n.total,
              projected: residue.projectedTotal,
              limit: residue.limitTotal!,
              residue: residue.residueTotal!,
            ),
          if (residue.limitGlutenFree != null && residue.limitTotal != null)
            const SizedBox(height: 8),
          if (residue.limitGlutenFree != null &&
              residue.residueGlutenFree != null)
            _ResidueProgressRow(
              label: l10n.glutenFree,
              projected: residue.projectedGlutenFree,
              limit: residue.limitGlutenFree!,
              residue: residue.residueGlutenFree!,
            ),
        ],
      ),
    );
  }
}

class _ResidueProgressRow extends StatelessWidget {
  final String label;
  final double projected;
  final double limit;
  final double residue;

  const _ResidueProgressRow({
    required this.label,
    required this.projected,
    required this.limit,
    required this.residue,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final status = computeBudgetStatus(projected, limit);
    final color = switch (status) {
      BudgetStatus.exceeded => theme.colorScheme.error,
      BudgetStatus.warning => Colors.orange.shade800,
      _ => Colors.green.shade700,
    };
    final text = residue < 0
        ? l10n.budgetExceededAmount((-residue).toStringAsFixed(2))
        : l10n.budgetRemainingAmount(residue.toStringAsFixed(2));

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: TextStyle(color: theme.colorScheme.onSurface)),
            Text(
              text,
              style: TextStyle(fontWeight: FontWeight.bold, color: color),
            ),
          ],
        ),
        const SizedBox(height: 4),
        LinearProgressIndicator(
          value: (projected / limit).clamp(0.0, 1.0),
          minHeight: 6,
          borderRadius: BorderRadius.circular(4),
          backgroundColor: color.withValues(alpha: 0.18),
          valueColor: AlwaysStoppedAnimation<Color>(color),
        ),
      ],
    );
  }
}

class _TotalSummarySection extends ConsumerWidget {
  const _TotalSummarySection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final cartState = ref.watch(cartProvider);

    final double totalSg = cartState.items
        .where((i) => i.isGlutenFree)
        .fold(0.0, (total, i) => total + i.subtotal);

    final double totalOther = cartState.total - totalSg;

    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        border: Border(top: BorderSide(color: Theme.of(context).dividerColor)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            spreadRadius: 0,
            blurRadius: 8,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: _BudgetResidueView(),
          ),
          if (totalSg > 0) ...[
            _TotalRow(l10n.totalGlutenFree, totalSg),
            const SizedBox(height: 8),
          ],
          if (totalOther > 0) ...[
            _TotalRow(l10n.totalOther, totalOther),
            const SizedBox(height: 8),
          ],
          const Divider(),
          _TotalRow(l10n.total, cartState.total, isTotal: true),
        ],
      ),
    );
  }
}

void _showFavoritesPicker(
  BuildContext context,
  WidgetRef ref,
  AppLocalizations l10n,
  List<FavoriteProductModel> favorites,
) {
  if (favorites.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.noFavoritesYet)),
    );
    return;
  }

  showModalBottomSheet(
    context: context,
    builder: (ctx) {
      return ListView.builder(
        itemCount: favorites.length,
        itemBuilder: (context, index) {
          final product = favorites[index];
          return ListTile(
            title: Text(product.name),
            leading: Icon(
              product.isGlutenFree ? Icons.verified : Icons.label,
              color: product.isGlutenFree ? Colors.green : Colors.grey,
            ),
            trailing: product.defaultPrice != null
                ? Text('${product.defaultPrice!.toStringAsFixed(2)} €')
                : null,
            onTap: () {
              final newItem = PurchaseItemModel(
                id: const Uuid().v4(),
                name: product.name,
                unitPrice: product.defaultPrice ?? 0.0,
                quantity: 1,
                barcode: product.barcode,
                isGlutenFree: product.isGlutenFree,
              );
              ref.read(cartProvider.notifier).addItem(newItem);
              Navigator.of(ctx).pop();
            },
          );
        },
      );
    },
  );
}
