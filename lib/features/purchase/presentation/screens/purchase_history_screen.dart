// lib/features/purchase/presentation/screens/purchase_history_screen.dart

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
import 'package:glufri/features/monetization/presentation/providers/monetization_provider.dart';
import 'package:glufri/features/monetization/presentation/screens/upsell_screen.dart';
import 'package:glufri/features/monetization/presentation/widgets/ad_banner_widget.dart';
import 'package:glufri/features/purchase/data/models/purchase_model.dart';
import 'package:glufri/features/purchase/domain/services/pdf_export_service.dart';
import 'package:glufri/features/purchase/presentation/models/purchase_group_models.dart';
import 'package:glufri/features/purchase/presentation/providers/cart_provider.dart';
import 'package:glufri/features/purchase/presentation/providers/purchase_filter_provider.dart';
import 'package:glufri/features/purchase/presentation/providers/purchase_providers.dart';
import 'package:glufri/features/purchase/presentation/screens/purchase_detail_screen.dart';
import 'package:glufri/features/purchase/presentation/screens/purchase_session_screen.dart';
import 'package:glufri/features/purchase/presentation/widgets/filtered_purchase_item_card.dart';
import 'package:glufri/features/purchase/presentation/widgets/purchase_card.dart';
import 'package:glufri/features/scanner/presentation/screens/barcode_scanner_screen.dart';
import 'package:glufri/features/settings/presentation/screens/settings_screen.dart';
import 'package:intl/intl.dart';
import 'package:badges/badges.dart' as badges;
import 'package:printing/printing.dart';

// Lo schermo è suddiviso in più file `part` per leggibilità.
// I membri privati e gli import sono condivisi tra tutte le parti della library.
part 'purchase_history_widgets.part.dart';
part 'purchase_history_export.part.dart';

/// La schermata principale dell'app che mostra la cronologia degli acquisti.
///
/// Funzionalità principali:
/// - Mostra una pubblicità banner per gli utenti del piano gratuito.
/// - Fornisce una barra di ricerca per filtrare gli acquisti.
/// - Visualizza la lista di acquisti recuperata dal database locale.
/// - Permette di navigare al dettaglio di un acquisto o di crearne uno nuovo.
class PurchaseHistoryScreen extends ConsumerStatefulWidget {
  const PurchaseHistoryScreen({super.key});

  @override
  ConsumerState<PurchaseHistoryScreen> createState() =>
      _PurchaseHistoryScreenState();
}

class _PurchaseHistoryScreenState extends ConsumerState<PurchaseHistoryScreen> {
  // Creiamo un controller per poter modificare il testo programmaticamente
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Sincronizza lo stato del provider con il controller all'inizio
    final initialQuery = ref.read(purchaseFilterProvider).searchQuery;
    _searchController.text = initialQuery;

    // Aggiungi un listener per mostrare/nascondere la X
    _searchController.addListener(() {
      setState(() {}); // Forza un rebuild per aggiornare la UI della X
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Osserva i provider necessari per la build della UI.
    // `purchaseListProvider` contiene i dati (o lo stato di caricamento/errore).
    final groupedPurchases = ref.watch(groupedPurchaseProvider);
    final purchasesAsyncValue = ref.watch(purchaseListProvider);
    // `isProUserProvider` determina se mostrare le funzionalità premium (es. nascondere ads).
    final isPro = ref.watch(isProUserProvider);
    final filters = ref.watch(purchaseFilterProvider);
    final user = ref.watch(userProvider);
    final searchQuery = filters.searchQuery;
    final bool isSearchActive = filters.searchQuery.isNotEmpty;
    final isDateFilterActive = filters.dateRange != null;

    // `l10n` per le stringhe tradotte.
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu),
          tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
          onPressed: () => Scaffold.of(context).openDrawer(),
        ),
        title: Text(l10n!.purchaseHistory),
        actions: [
          IconButton(
            tooltip: l10n!.exportPdfReportTooltip,
            icon: const Icon(Icons.picture_as_pdf_outlined),
            onPressed: () {
              // Controlla se l'utente è PRO prima di mostrare il menu
              if (!ref.read(isProUserProvider)) {
                Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (_) => const UpsellScreen()));
                return;
              }
              _showExportOptions(context, ref);
            },
          ),
          IconButton(
            tooltip: l10n!.filterByDateTooltip,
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
          // Pulsante per cancellare il filtro (appare solo se il filtro è attivo)
          if (isDateFilterActive)
            IconButton(
              tooltip: l10n!.removeDateFilterTooltip,
              icon: const Icon(Icons.filter_alt_off_outlined),
              onPressed: () {
                ref.read(purchaseFilterProvider.notifier).clearDateRange();
              },
            ),
          IconButton(
            tooltip: user != null ? l10n.account : l10n.login,
            icon: user != null
                ? const Icon(Icons.person_outline_rounded, color: Colors.white)
                : const Icon(Icons.login_rounded, color: Colors.white),
            onPressed: () {
              if (user != null) {
                // Naviga alla pagina dell'account, dove l'utente può fare logout, ecc.
                // Navigator.of(context).push(MaterialPageRoute(builder: (_) => AccountScreen()));
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.loggedInAs(user.email!))),
                );
              } else {
                // Naviga alla pagina di login/registrazione
                Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (_) => const LoginScreen()));
              }
            },
          ),
          /* IconButton(
            icon: const Icon(Icons.settings),
            tooltip: l10n.settings,
            onPressed: () {
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const SettingsScreen()));
            },
          ), */
        ],
      ),
      body: Column(
        children: [
          // 1. Mostra il banner pubblicitario solo se l'utente NON è Pro.
          // Il widget `AdBannerWidget` gestisce internamente il caricamento
          // e la visualizzazione dell'annuncio.
          if (!ref.watch(isProUserProvider)) const AdBannerWidget(),

          // 2. Barra di ricerca che aggiorna il provider dei filtri.
          // Ad ogni carattere digitato, `setSearchQuery` viene chiamato,
          // provocando la ri-esecuzione del `purchaseListProvider` con il
          // nuovo filtro di ricerca.
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: l10n.searchPlaceholder,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: Row(
                  mainAxisSize: MainAxisSize
                      .min, // La Row occupa solo lo spazio necessario
                  children: [
                    // Icona "X" per cancellare
                    if (_searchController.text.isNotEmpty)
                      IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          ref
                              .read(purchaseFilterProvider.notifier)
                              .setSearchQuery('');
                        },
                      ),
                    // Icona dello scanner
                    IconButton(
                      tooltip: l10n.scanBarcode,
                      icon: const Icon(Icons.qr_code_scanner),
                      onPressed: () async {
                        // la logica dello scanner rimane identica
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

          // 3. Lista degli acquisti, che occupa tutto lo spazio rimanente.
          // Il `when` di Riverpod gestisce elegantemente i diversi stati del Future.
          Expanded(
            child: purchasesAsyncValue.when(
              // STATO CARICAMENTO: mostra un indicatore di progresso.
              loading: () =>
                  const ShimmerList(skeletonCard: PurchaseCardSkeleton()),
              // STATO ERRORE: mostra un messaggio di errore informativo.
              error: (error, stackTrace) => Center(
                child: Text(
                  l10n.genericError(error),
                  textAlign: TextAlign.center,
                ),
              ),
              data: (_) {
                final isSearchActive = ref
                    .watch(purchaseFilterProvider)
                    .searchQuery
                    .isNotEmpty;

                // --- INIZIA LA MODIFICA CHIAVE ---

                // Definiamo il widget della lista che vogliamo mostrare
                final listContent = _buildListContent(ref, isSearchActive);

                // Avvolgiamo la nostra logica della lista nel RefreshIndicator
                return RefreshIndicator(
                  onRefresh: () async {
                    // 1. Leggi i provider necessari per la logica
                    final user = ref.read(userProvider);
                    final isPro = ref.read(isProUserProvider);
                    final l10n = AppLocalizations.of(context)!;

                    // 2. Esegui la sincronizzazione solo se l'utente è loggato e Pro
                    if (user != null && isPro) {
                      // 3. Mostra l'indicatore di caricamento globale
                      ref.read(syncInProgressProvider.notifier).state = true;
                      try {
                        // 4. Chiama il servizio di sync per scaricare i dati dal cloud
                        await ref.read(syncServiceProvider).restoreFromCloud();
                      } catch (e) {
                        // In caso di errore (es. offline), mostra un messaggio
                        debugPrint('Errore di sincronizzazione manuale: $e');
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(l10n.syncError),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      } finally {
                        // 5. In ogni caso, nascondi l'indicatore di caricamento
                        if (mounted) {
                          ref.read(syncInProgressProvider.notifier).state =
                              false;
                        }
                      }
                    }

                    // 6. ALLA FINE, invalida il provider locale. La UI si aggiornerà
                    //    con i dati appena scaricati (o con quelli vecchi se la sync fallisce).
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
      // Pulsante per creare una nuova sessione d'acquisto.
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'purchase_history_fab',
        onPressed: () {
          // Fondamentale: resetta lo stato del carrello per iniziare una sessione pulita.
          ref.read(cartProvider.notifier).reset();
          // Naviga alla schermata della sessione d'acquisto.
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

  Widget _buildListContent(WidgetRef ref, bool isSearchActive) {
    // Questa è la logica if/else che avevi già nel blocco 'data'
    if (isSearchActive) {
      final searchResults = ref.watch(searchedProductsSummaryProvider);
      final l10n = AppLocalizations.of(ref.context)!;
      if (searchResults.isEmpty) {
        return Center(
          child: Text(
            l10n.noProductsFoundFor(
              ref.read(purchaseFilterProvider).searchQuery,
            ),
          ),
        );
      }
      return ListView.builder(
        itemCount: searchResults.length,
        itemBuilder: (context, index) {
          return _SearchedProductSummaryCard(summary: searchResults[index]);
        },
      );
    } else {
      final groupedPurchases = ref.watch(groupedPurchaseProvider);
      final l10n = AppLocalizations.of(ref.context)!;
      if (groupedPurchases.isEmpty) {
        return Center(child: Text(l10n.noPurchases));
      }
      return ListView.builder(
        itemCount: groupedPurchases.length,
        itemBuilder: (context, index) {
          final yearGroup = groupedPurchases[index];
          final filters = ref.watch(purchaseFilterProvider);
          return _YearlyGroupView(
            yearGroup: yearGroup,
            isSearchActive: false,
            searchQuery: filters.searchQuery,
          );
        },
      );
    }
  }
}

