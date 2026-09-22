// GENERATED SPLIT — part of purchase_session_screen.dart
part of 'purchase_session_screen.dart';

// UI per i bottoni
Widget _buildActionButtons(
  BuildContext context,
  WidgetRef ref,
  AppLocalizations l10n,
) {
  final isPro = ref.watch(isProUserProvider);

  // Funzione helper locale (il context è già disponibile)
  void _showOfflineSnackbar() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.featureRequiresConnection),
        backgroundColor: Colors.orange,
      ),
    );
  }

  return Padding(
    padding: const EdgeInsets.all(8.0),
    child: Column(
      // Trasformiamo in Column per avere due righe
      children: [
        // --- Prima riga con i pulsanti principali ---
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
                  // Aggiungi il controllo PRIMA di avviare lo scanner
                  // (non ha senso scansionare se poi non possiamo fare la chiamata API)
                  if (!ref.read(hasConnectionProvider)) {
                    _showOfflineSnackbar();
                    return;
                  }
                  final barcode = await Navigator.of(context).push<String>(
                    MaterialPageRoute(
                      builder: (ctx) => const BarcodeScannerScreen(),
                    ),
                  );

                  if (barcode != null && context.mounted) {
                    showDialog(
                      context: context,
                      barrierDismissible: false,
                      builder: (ctx) =>
                          const Center(child: CircularProgressIndicator()),
                    );

                    // 1. Controlla se l'utente è Pro PRIMA di fare la ricerca nella cronologia
                    final isPro = ref.read(isProUserProvider);

                    // Prepariamo i future, ma eseguiremo quello della cronologia solo se necessario
                    final apiResultFuture = ref.read(
                      offProductProvider(barcode).future,
                    );

                    // Future condizionale per la cronologia
                    final Future<ProductPriceHistory?> historyResultFuture =
                        isPro
                        ? ref.read(productHistoryProvider(barcode).future)
                        : Future.value(
                            null,
                          ); // Se non è Pro, il risultato sarà sempre null

                    // Usiamo 'Future.wait<dynamic>' per evitare problemi con i tipi
                    final List<dynamic> results = await Future.wait([
                      apiResultFuture,
                      historyResultFuture,
                    ]);

                    final apiResult = results[0]; // Questo è OffProduct?
                    final historyResult = results[1] as ProductPriceHistory?;

                    // Ora che abbiamo entrambi i risultati, chiudiamo il dialog di caricamento
                    if (context.mounted) Navigator.pop(context);

                    // 2. Se abbiamo trovato una cronologia, la mostriamo
                    if (context.mounted && historyResult != null) {
                      await _showPriceHistoryBottomSheet(
                        context,
                        l10n,
                        historyResult,
                      );
                    }

                    final offProduct = apiResult is OffProduct
                        ? apiResult
                        : null;
                    if (context.mounted && offProduct != null && isPro) {
                      // Aspetta che il bottom sheet venga chiuso prima di procedere
                      await showProductDetailsBottomSheet(context, offProduct);
                    }

                    // Aggiungiamo un feedback per l'utente NON-PRO quando scansiona un prodotto
                    // per fargli sapere cosa si sta perdendo.
                    if (context.mounted && offProduct != null && !isPro) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(l10n.proRequiredForDetails),
                          action: SnackBarAction(
                            label: l10n.unlockPro,
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const UpsellScreen(),
                              ),
                            ),
                          ),
                        ),
                      );
                    }

                    // Aggiungiamo un piccolo feedback visivo per gli utenti non-Pro
                    // che scansionano un prodotto che avrebbero in cronologia (ma non possono vederla)
                    if (context.mounted && !isPro) {
                      // Controlliamo in background (senza 'await') se ci sarebbero stati risultati
                      ref.read(productHistoryProvider(barcode).future).then((
                        history,
                      ) {
                        if (history != null && context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(l10n.proRequiredForHistory),
                              action: SnackBarAction(
                                label: l10n.unlockPro,
                                onPressed: () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => const UpsellScreen(),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }
                      });
                    }

                    // 3. Apriamo il dialogo di aggiunta prodotto, come prima
                    if (context.mounted) {
                      // L'apiResult qui potrebbe essere un `OffProduct` o `null`
                      final offProduct = apiResult is OffProduct
                          ? apiResult
                          : null;

                      _showAddItemDialog(
                        context,
                        ref,
                        barcode: barcode,
                        offProduct: offProduct,
                        // Pre-compiliamo il prezzo con l'ultimo prezzo pagato!
                        lastPrice: historyResult?.lastPurchaseItem.unitPrice,
                      );
                    }
                  }
                },
              ),
            ),
          ],
        ),

        if (isPro) ...[
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              icon: const Icon(Icons.favorite),
              label: Text(l10n.addFromFavorites),
              onPressed: () async {
                // Apriamo un nuovo BottomSheet per mostrare i preferiti
                final favorites = await ref.read(favoriteListProvider.future);
                if (context.mounted) {
                  _showFavoritesPicker(context, ref, favorites);
                }
              },
            ),
          ),
        ],
      ],
    ),
  );
}

// UI per il totale
Widget _buildTotalSummary(BuildContext context, WidgetRef ref) {
  // <-- Ora riceve ref
  final l10n = AppLocalizations.of(context)!;
  final cartState = ref.watch(cartProvider); // Osserva il carrello
  final isPro = ref.watch(isProUserProvider); // Controlla se è Pro

  final double totalSg = cartState.items
      .where((i) => i.isGlutenFree)
      .fold(0.0, (sum, i) => sum + i.subtotal);

  return Container(
    padding: const EdgeInsets.all(16.0),
    decoration: BoxDecoration(
      color: Theme.of(context).cardColor,
      border: Border(top: BorderSide(color: Theme.of(context).dividerColor)),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.1),
          spreadRadius: 0,
          blurRadius: 8,
          offset: const Offset(0, -4),
        ),
      ],
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // --- NUOVO WIDGET PER IL RESIDUO DEL BUDGET ---
        // Lo mostriamo solo se l'utente è Pro
        if (isPro)
          Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: _BudgetResidueView(),
          ),

        if (totalSg > 0) ...[
          _TotalRow(l10n.totalGlutenFree, totalSg),
          const SizedBox(height: 8),
        ],
        _TotalRow(l10n.total, cartState.total, isTotal: true),
      ],
    ),
  );
}

