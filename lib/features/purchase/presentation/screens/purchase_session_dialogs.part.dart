// GENERATED SPLIT — part of purchase_session_screen.dart
part of 'purchase_session_screen.dart';

void _showAddItemDialog(
  BuildContext context,
  WidgetRef ref, {
  PurchaseItemModel? item,
  String? barcode,
  OffProduct? offProduct,
  double? lastPrice,
}) {
  final isEditing = item != null;
  final l10n = AppLocalizations.of(context)!;
  final formKey = GlobalKey<FormState>();
  final theme = Theme.of(context);
  // Determina se il barcode proviene da una scansione e quindi non deve essere modificato
  final bool isFromScan = barcode != null && offProduct != null;

  // Controller per i campi di testo. Pre-popolati se si modifica o si scansiona.
  final nameController = TextEditingController(
    text: item?.name ?? offProduct?.name ?? '',
  );
  final priceController = TextEditingController(
    // Se c'è un `lastPrice`, usalo! Altrimenti usa il prezzo dell'item in modifica, altrimenti vuoto
    text:
        item?.unitPrice.toString().replaceAll('.', ',') ??
        (lastPrice?.toString().replaceAll('.', ',') ?? ''),
  );
  final quantityController = TextEditingController(
    text: item?.quantity.toString().replaceAll('.', ',') ?? '1',
  );

  final barcodeController = TextEditingController(
    text: item?.barcode ?? barcode ?? '',
  );

  File? _imageFile;
  if (item?.imagePath != null && item!.imagePath!.isNotEmpty) {
    _imageFile = File(item.imagePath!);
  }

  bool isGlutenFree = item?.isGlutenFree ?? false;
  bool saveAsFavorite = false;

  final unitValueController = TextEditingController(
    text: item?.unitValue?.toString().replaceAll('.', ',') ?? '',
  );
  String? selectedUnit = item?.unitOfMeasure;

  showModalBottomSheet(
    context: context,
    isScrollControlled: true, // Fondamentale per far spazio alla tastiera
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (ctx) {
      return StatefulBuilder(
        builder: (modalContext, setStateDialog) {
          // Usiamo Padding per gestire lo spazio occupato dalla tastiera (viewInsets)
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom,
              left: 16,
              right: 16,
              top: 16,
            ),
            // SingleChildScrollView rende il contenuto scorrevole.
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize:
                      MainAxisSize.min, // Occupa solo lo spazio necessario
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        if (isEditing)
                          const SizedBox(width: 48)
                        else
                          const Spacer(),
                        Expanded(
                          child: Text(
                            isEditing ? l10n.editProduct : l10n.addItem,
                            style: theme.textTheme.headlineMedium,
                            textAlign: TextAlign.center,
                          ),
                        ),
                        if (isEditing)
                          IconButton(
                            tooltip: l10n.delete,
                            icon: Icon(
                              Icons.delete_outline,
                              color: theme.colorScheme.error,
                            ),
                            onPressed: () {
                              ref
                                  .read(cartProvider.notifier)
                                  .removeItem(item!.id);
                              Navigator.of(ctx).pop();
                            },
                          )
                        else
                          const Spacer(),
                      ],
                    ),

                    const SizedBox(height: 24),
                    // ... (logica immagine, se presente, può andare qui)
                    TextFormField(
                      controller: nameController,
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
                            controller: priceController,
                            decoration: InputDecoration(
                              labelText: l10n.price,
                              suffixText: '€',
                            ),
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            autovalidateMode:
                                AutovalidateMode.onUserInteraction,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return l10n.requiredField;
                              }
                              // Gestisce sia il punto che la virgola
                              final normalizedValue = value.replaceAll(
                                ',',
                                '.',
                              );
                              if (double.tryParse(normalizedValue) == null) {
                                return l10n.invalidValue;
                              }
                              return null;
                            },
                          ),
                        ),

                        const SizedBox(width: 16),
                        Expanded(
                          child: TextFormField(
                            controller: quantityController,
                            decoration: InputDecoration(
                              labelText: l10n.quantity,
                            ),
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            autovalidateMode:
                                AutovalidateMode.onUserInteraction,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return l10n.requiredField;
                              }
                              final normalizedValue = value.replaceAll(
                                ',',
                                '.',
                              );
                              if (double.tryParse(normalizedValue) == null) {
                                return l10n.invalidValue;
                              }
                              if (double.parse(normalizedValue) <= 0) {
                                return l10n.mustBeGreaterThanZero;
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),
                    // Campo Barcode (nella sua Row separata)
                    TextFormField(
                      controller: barcodeController,
                      readOnly: isFromScan,
                      decoration: InputDecoration(
                        labelText: l10n.barcodeOptional,
                        prefixIcon: const Icon(Icons.qr_code_2),
                        filled: isFromScan,
                        fillColor: isFromScan
                            ? theme.disabledColor.withOpacity(0.1)
                            : null,
                      ),
                    ),

                    const SizedBox(height: 16), // Spazio prima del checkbox

                    ExpansionTile(
                      title: Text(l10n.optionalDetails),
                      tilePadding: EdgeInsets.zero,
                      initiallyExpanded: item?.unitValue != null,
                      children: [
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: unitValueController,
                                decoration: InputDecoration(
                                  labelText: l10n.weightVolumePieces,
                                ),
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                value: selectedUnit,
                                hint: Text(l10n.unit),
                                items: UnitOfMeasure.values
                                    .map(
                                      (unit) => DropdownMenuItem(
                                        value: unit.name,
                                        child: Text(
                                          unit.name,
                                        ), // Potresti localizzare anche questi
                                      ),
                                    )
                                    .toList(),
                                onChanged: (value) {
                                  setStateDialog(() {
                                    selectedUnit = value;
                                  });
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    CheckboxListTile(
                      title: Text(l10n.glutenFreeProduct),
                      value: isGlutenFree,
                      onChanged: (bool? value) {
                        setStateDialog(() {
                          // Usa setStateDialog per aggiornare la UI del modal
                          isGlutenFree = value ?? false;
                        });
                      },
                      secondary: Icon(
                        Icons.verified,
                        color: isGlutenFree ? Colors.green : Colors.grey,
                      ),
                      controlAffinity: ListTileControlAffinity.leading,
                    ),

                    // --- NUOVO CHECKBOX (da aggiungere PRIMA del pulsante Salva) ---
                    // Lo mostriamo solo se l'item non è già un preferito (logica futura)
                    // e se è un nuovo prodotto
                    if (item == null)
                      CheckboxListTile(
                        title: Text(l10n.addToFavorites),
                        value: saveAsFavorite,
                        onChanged: (val) =>
                            setStateDialog(() => saveAsFavorite = val ?? false),
                        controlAffinity: ListTileControlAffinity.leading,
                      ),

                    const SizedBox(height: 8),

                    FilledButton(
                      child: Text(isEditing ? l10n.update : l10n.addItem),
                      onPressed: () async {
                        // La funzione diventa async
                        // 1. Controlla la validità del form
                        if (!(formKey.currentState?.validate() ?? false)) {
                          return;
                        }

                        // 2. Converte i valori in modo sicuro (gestendo virgola/punto)
                        final unitValueText = unitValueController.text
                            .replaceAll(',', '.');
                        final priceText = priceController.text.replaceAll(
                          ',',
                          '.',
                        );
                        final quantityText = quantityController.text.replaceAll(
                          ',',
                          '.',
                        );

                        debugPrint('--- [DEBUG 1: CATTURA UI] ---');
                        debugPrint(
                          'Valore del peso/volume (stringa): "${unitValueController.text}"',
                        );
                        debugPrint(
                          'Unità di misura selezionata: $selectedUnit',
                        );
                        debugPrint('----------------------------------');

                        final price = double.parse(priceText);
                        final quantity = double.parse(quantityText);

                        // 3. Gestisce il salvataggio dell'immagine (se presente)
                        String? finalImagePath;
                        if (_imageFile != null) {
                          final appDir =
                              await getApplicationDocumentsDirectory();
                          final fileName = p.basename(_imageFile!.path);
                          final savedImage = await _imageFile!.copy(
                            p.join(appDir.path, fileName),
                          );
                          finalImagePath = savedImage.path;
                        }

                        // 4. Crea o aggiorna l'oggetto
                        final newItem = PurchaseItemModel(
                          id: item?.id ?? const Uuid().v4(),
                          name: nameController.text.trim(),
                          unitPrice: price,
                          quantity: quantity,
                          barcode: barcode ?? item?.barcode,
                          imagePath: finalImagePath,
                          isGlutenFree: isGlutenFree,
                          unitValue: unitValueText.isEmpty
                              ? null
                              : double.tryParse(unitValueText),
                          unitOfMeasure: selectedUnit,
                        );

                        debugPrint('--- [DEBUG 2: CREAZIONE MODELLO] ---');
                        debugPrint(
                          'Oggetto newItem.unitValue: ${newItem.unitValue}',
                        );
                        debugPrint(
                          'Oggetto newItem.unitOfMeasure: ${newItem.unitOfMeasure}',
                        );
                        debugPrint(
                          'Calcolo prezzo/unità: ${newItem.pricePerStandardUnitDisplayString}',
                        );
                        debugPrint('----------------------------------');

                        if (saveAsFavorite) {
                          await ref
                              .read(favoriteActionsProvider)
                              .addFavoriteFromItem(newItem);
                        }

                        // 5. Aggiorna lo stato del carrello
                        final notifier = ref.read(cartProvider.notifier);
                        if (isEditing) {
                          notifier.updateItem(newItem);
                        } else {
                          notifier.addItem(newItem);
                        }

                        // 6. Chiudi il dialog
                        if (ctx.mounted) Navigator.of(ctx).pop();
                      },
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          );
        },
      );
    },
  );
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
