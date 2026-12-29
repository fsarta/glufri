// lib/features/favorites/presentation/widgets/add_edit_favorite_dialog.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glufri/core/l10n/app_localizations.dart';
import 'package:glufri/features/favorites/data/models/favorite_product_model.dart';
import 'package:glufri/features/favorites/presentation/providers/favorite_providers.dart';
import 'package:uuid/uuid.dart';

void showAddEditFavoriteDialog(
  BuildContext context, {
  FavoriteProductModel? product,
  String? initialBarcode,
  bool isFromScan = false,
}) {
  showDialog(
    context: context,
    builder: (ctx) => _AddEditFavoriteDialogContent(
      product: product,
      initialBarcode: initialBarcode,
      isFromScan: isFromScan,
    ),
  );
}

class _AddEditFavoriteDialogContent extends ConsumerStatefulWidget {
  final FavoriteProductModel? product;
  final String? initialBarcode;
  final bool isFromScan;
  const _AddEditFavoriteDialogContent({
    this.product,
    this.initialBarcode,
    this.isFromScan = false,
  });

  @override
  ConsumerState<_AddEditFavoriteDialogContent> createState() =>
      _AddEditFavoriteDialogContentState();
}

class _AddEditFavoriteDialogContentState
    extends ConsumerState<_AddEditFavoriteDialogContent> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _barcodeController;
  late final TextEditingController _priceController;
  late bool _isGlutenFree;

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _nameController = TextEditingController(text: p?.name ?? '');
    _barcodeController = TextEditingController(
      text: p?.barcode ?? widget.initialBarcode ?? '',
    );
    _priceController = TextEditingController(
      text: p?.defaultPrice?.toString() ?? '',
    );
    _isGlutenFree = p?.isGlutenFree ?? false;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _barcodeController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _saveFavorite() {
    if (!_formKey.currentState!.validate()) return;

    final l10n = AppLocalizations.of(context)!;
    final name = _nameController.text.trim();
    final barcode = _barcodeController.text.trim().isEmpty
        ? null
        : _barcodeController.text.trim();
    final rawPrice = _priceController.text.trim().replaceAll(',', '.');
    final parsedPrice = rawPrice.isEmpty ? null : double.tryParse(rawPrice);

    final actions = ref.read(favoriteActionsProvider);
    final isDuplicate = actions.existsDuplicate(
      name: name,
      barcode: barcode,
      excludeId: widget.isFromScan ? null : widget.product?.id,
    );
    if (isDuplicate) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.duplicateFavoriteWarning)),
      );
      return;
    }

    final newOrUpdatedProduct = FavoriteProductModel(
      id: widget.product?.id ?? const Uuid().v4(),
      name: name,
      barcode: barcode,
      defaultPrice: parsedPrice,
      isGlutenFree: _isGlutenFree,
    );

    actions.addFavorite(newOrUpdatedProduct);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isEditing = widget.product != null && !widget.isFromScan;

    return AlertDialog(
      title: Text(
        isEditing
            ? l10n.addEditFavoriteDialogEdit
            : l10n.addEditFavoriteDialogAdd,
      ),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(labelText: l10n.productName),
                validator: (val) =>
                    (val?.trim().isEmpty ?? true) ? l10n.requiredField : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _barcodeController,
                readOnly: widget.isFromScan,
                decoration: InputDecoration(
                  labelText: l10n.barcodeOptional,
                  prefixIcon: const Icon(Icons.qr_code_2),
                  filled: widget.isFromScan,
                  fillColor: widget.isFromScan
                      ? theme.disabledColor.withValues(alpha: 0.1)
                      : null,
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _priceController,
                decoration: InputDecoration(
                  labelText: l10n.defaultPrice,
                  suffixText: "€",
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (val) {
                  final raw = val?.trim() ?? '';
                  if (raw.isEmpty) return null;
                  final parsed = double.tryParse(raw.replaceAll(',', '.'));
                  if (parsed == null || parsed < 0) {
                    return l10n.invalidValue;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              CheckboxListTile(
                title: Text(l10n.glutenFreeProduct),
                value: _isGlutenFree,
                onChanged: (val) =>
                    setState(() => _isGlutenFree = val ?? false),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: _saveFavorite, child: Text(l10n.save)),
      ],
    );
  }
}
