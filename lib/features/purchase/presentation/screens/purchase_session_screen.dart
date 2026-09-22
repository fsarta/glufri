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
import 'package:glufri/features/monetization/presentation/providers/interstitial_ad_manager.dart';
import 'package:glufri/features/monetization/presentation/providers/monetization_provider.dart';
import 'package:glufri/features/monetization/presentation/screens/upsell_screen.dart';
import 'package:glufri/features/purchase/data/models/purchase_model.dart';
import 'package:glufri/features/purchase/domain/entities/off_product.dart';
import 'package:glufri/features/purchase/domain/entities/product_price_history.dart';
import 'package:glufri/features/purchase/domain/entities/unit_of_measure.dart';
import 'package:glufri/features/purchase/presentation/providers/cart_provider.dart';
import 'package:glufri/features/purchase/data/models/purchase_item_model.dart';
import 'package:glufri/features/purchase/presentation/providers/product_api_provider.dart';
import 'package:glufri/features/purchase/presentation/providers/purchase_providers.dart';
import 'package:glufri/features/purchase/presentation/widgets/product_details_bottom_sheet.dart';
import 'package:glufri/features/scanner/presentation/screens/barcode_scanner_screen.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

// Lo schermo è suddiviso in più file `part` per leggibilità.
// I membri privati e gli import sono condivisi tra tutte le parti della library.
part 'purchase_session_sections.part.dart';
part 'purchase_session_dialogs.part.dart';
part 'purchase_session_widgets.part.dart';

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
  bool _isInitialized = false; // Flag per l'inizializzazione

  void _showOfflineSnackbar() {
    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.featureRequiresConnection),
        backgroundColor: Colors.orange,
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    // Esegui la logica di caricamento qui.
    // Usiamo `Future.microtask` per assicurarci che la build iniziale sia completata
    // prima di tentare di modificare lo stato di un provider.
    // Questo previene potenziali errori di 'modifying a provider during build'.
    Future.microtask(() {
      final isPro = ref.read(isProUserProvider);
      if (!isPro) {
        ref.read(interstitialAdManagerProvider).loadAd();
      }

      final purchase = widget.purchaseToEdit;
      if (purchase != null) {
        // Chiama la funzione di caricamento sul notifier!
        ref
            .read(cartProvider.notifier)
            .loadPurchase(
              purchase,
              isDuplicate: widget.isDuplicate, // Passa anche questo flag!
            );
      }
    });
  }

  @override
  void dispose() {
    _storeNameController.dispose();
    super.dispose();
  }

  Widget build(BuildContext context) {
    final cartState = ref.watch(cartProvider);
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final isPro = ref.watch(isProUserProvider);

    if (!_isInitialized && cartState.storeName != null) {
      _storeNameController.text = cartState.storeName!;
      _isInitialized = true;
    }

    // Ascolta i cambiamenti futuri (utile se lo stato potesse cambiare da altrove)
    ref.listen<String?>(cartProvider.select((state) => state.storeName), (
      previous,
      next,
    ) {
      if (next != _storeNameController.text) {
        _storeNameController.text = next ?? '';
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.purchaseToEdit != null && !widget.isDuplicate
              ? l10n!.editPurchase
              : l10n!.newPurchase,
        ),
        actions: [
          // Bottone Salva abilitato solo se ci sono items
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: FilledButton.icon(
              icon: const Icon(Icons.save),
              label: Text(l10n!.savePurchase),
              onPressed: cartState.items.isNotEmpty
                  ? () async {
                      // Prima salva l'acquisto
                      await ref.read(cartProvider.notifier).savePurchase();

                      if (!context.mounted) return;

                      // Mostra la conferma all'utente SUBITO
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.purchaseSavedSuccess)),
                      );

                      // Funzione che chiude la pagina
                      final void Function() navigateBack = () {
                        if (context.mounted) {
                          Navigator.of(context).pop();
                        }
                      };

                      // Ora gestisci l'annuncio o la navigazione
                      final isPro = ref.read(isProUserProvider);
                      if (!isPro) {
                        // Se l'utente non è Pro, prova a mostrare l'annuncio.
                        // La navigazione indietro avverrà DOPO che l'annuncio è stato chiuso.
                        ref
                            .read(interstitialAdManagerProvider)
                            .showAdIfAvailable(onAdDismissed: navigateBack);
                      } else {
                        // Se l'utente è Pro, torna indietro subito.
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
            child: TextFormField(
              controller: _storeNameController,
              decoration: InputDecoration(
                labelText: l10n.store,
                hintText: l10n.storeHint,
                border: const OutlineInputBorder(),
              ),
              onChanged: (value) {
                ref.read(cartProvider.notifier).setStoreName(value);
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
                      if (index == 0) {
                        // Stampiamo solo per il primo item per non intasare la console
                        debugPrint('--- [DEBUG 3: VISUALIZZAZIONE UI] ---');
                        debugPrint('Visualizzando item: ${item.name}');
                        debugPrint(
                          'Item dal provider ha unitValue: ${item.unitValue}',
                        );
                        debugPrint(
                          'Item dal provider ha unitOfMeasure: ${item.unitOfMeasure}',
                        );
                        debugPrint(
                          'Risultato del calcolo: ${item.pricePerStandardUnitDisplayString}',
                        );
                        debugPrint('------------------------------------');
                      }
                      final priceInfo =
                          '${item.quantity} x ${NumberFormat.currency(locale: l10n!.localeName, symbol: '€').format(item.unitPrice)}';
                      final unitPriceInfo =
                          item.pricePerStandardUnitDisplayString;
                      return Slidable(
                        key: ValueKey(item.id),
                        endActionPane: ActionPane(
                          motion: const StretchMotion(),
                          children: [
                            // AZIONE: Dettagli Prodotto
                            // La mostriamo solo se l'item ha un barcode
                            if (item.barcode != null &&
                                item.barcode!.isNotEmpty &&
                                isPro)
                              SlidableAction(
                                onPressed: (context) async {
                                  // Aggiungi il controllo di connessione
                                  if (!ref.read(hasConnectionProvider)) {
                                    _showOfflineSnackbar();
                                    return;
                                  }
                                  // Mostriamo un caricamento perché dobbiamo fare la chiamata API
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
                                    // Togliamo il dialog di caricamento
                                    Navigator.of(
                                      context,
                                      rootNavigator: true,
                                    ).pop();

                                    if (context.mounted && offProduct != null) {
                                      showProductDetailsBottomSheet(
                                        context,
                                        offProduct,
                                      );
                                    } else if (context.mounted) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            l10n.productNotFoundOrNetworkError,
                                          ),
                                        ),
                                      );
                                    }
                                  } catch (e) {
                                    // Assicurati di chiudere il dialogo anche in caso di errore
                                    if (context.mounted) {
                                      Navigator.of(
                                        context,
                                        rootNavigator: true,
                                      ).pop();
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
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
                                label: l10n.details,
                                //borderRadius: BorderRadius.circular(12),
                              ),

                            // AZIONE: Elimina
                            SlidableAction(
                              onPressed: (context) {
                                // Non serve un'ulteriore conferma qui, l'azione
                                // di per sé è a basso rischio in questa schermata.
                                ref
                                    .read(cartProvider.notifier)
                                    .removeItem(item.id);
                              },
                              backgroundColor: const Color(0xFFFE4A49),
                              foregroundColor: Colors.white,
                              icon: Icons.delete,
                              label: l10n.delete,
                              //borderRadius: BorderRadius.circular(12),
                            ),
                          ],
                        ),
                        child: ListTile(
                          leading: item.isGlutenFree
                              ? const Icon(Icons.verified, color: Colors.green)
                              : const Icon(Icons.shopping_cart_outlined),
                          title: Text(item.name),
                          subtitle: Text(
                            unitPriceInfo.isNotEmpty
                                ? '$priceInfo  •  $unitPriceInfo' // Se c'è prezzo/kg, lo mostriamo
                                : priceInfo, // Altrimenti solo il normale sottotitolo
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
      // --- NUOVA PARTE: USA IL bottomNavigationBar ---
      // Usiamo SafeArea per assicurarci che i pulsanti non finiscano sotto
      // le barre di sistema inferiori (es. la home bar su iOS)
      bottomNavigationBar: SafeArea(
        child: Material(
          elevation: 16.0,
          child: Column(
            mainAxisSize: MainAxisSize
                .min, // La Colonna è alta solo quanto il suo contenuto
            children: [
              const _TotalSummarySection(),
              Padding(
                // Un po' di padding per staccare i pulsanti dal bordo
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                child: _buildActionButtons(context, ref, l10n),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
