import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:glufri/core/l10n/app_localizations.dart';
import 'package:glufri/features/purchase/presentation/providers/purchase_filter_provider.dart';
import 'package:glufri/features/shell/presentation/screens/main_shell_screen.dart';
import 'package:glufri/features/store/data/models/store_model.dart';
import 'package:glufri/features/store/presentation/providers/store_providers.dart';
import 'package:glufri/features/store/presentation/widgets/add_edit_store_dialog.dart';

class StoresScreen extends ConsumerStatefulWidget {
  const StoresScreen({super.key});

  @override
  ConsumerState<StoresScreen> createState() => _StoresScreenState();
}

class _StoresScreenState extends ConsumerState<StoresScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final storesAsync = ref.watch(storeListProvider);
    final statsMap = ref.watch(storeStatsMapProvider);
    final query = _searchController.text.trim().toLowerCase();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.savedStoresTitle)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: l10n.storeSearchHint,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: query.isNotEmpty
                    ? IconButton(
                        tooltip: l10n.cancel,
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          Expanded(
            child: storesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text(l10n.genericError(err))),
              data: (allStores) {
                if (allStores.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        l10n.noSavedStores,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }

                final stores = query.isEmpty
                    ? allStores
                    : allStores.where((s) {
                        return s.name.toLowerCase().contains(query) ||
                            (s.businessName?.toLowerCase().contains(query) ??
                                false) ||
                            (s.vatNumber?.toLowerCase().contains(query) ??
                                false) ||
                            s.fullAddress.toLowerCase().contains(query);
                      }).toList();

                if (stores.isEmpty) {
                  return Center(child: Text(l10n.noResultsFound));
                }

                return ListView.builder(
                  padding: const EdgeInsets.only(bottom: 88, top: 4),
                  itemCount: stores.length,
                  itemBuilder: (context, index) {
                    final store = stores[index];
                    final stats = statsMap[store.name.trim().toLowerCase()];
                    final details = <String>[
                      if (store.businessName != null &&
                          store.businessName!.isNotEmpty)
                        store.businessName!,
                      if (store.vatNumber != null &&
                          store.vatNumber!.isNotEmpty)
                        'P.IVA ${store.vatNumber!}',
                      if (store.fullAddress.isNotEmpty) store.fullAddress,
                      if (stats != null && stats.purchaseCount > 0)
                        l10n.storeStatsSummary(
                          stats.purchaseCount,
                          stats.totalSpent.toStringAsFixed(2),
                        ),
                    ];

                    return Slidable(
                      key: ValueKey(store.id),
                      endActionPane: ActionPane(
                        motion: const StretchMotion(),
                        children: [
                          SlidableAction(
                            onPressed: (_) {
                              final actions = ref.read(storeActionsProvider);
                              final snapshot = StoreModel(
                                id: store.id,
                                name: store.name,
                                businessName: store.businessName,
                                vatNumber: store.vatNumber,
                                address: store.address,
                                city: store.city,
                                postalCode: store.postalCode,
                                province: store.province,
                                country: store.country,
                                phone: store.phone,
                                notes: store.notes,
                                latitude: store.latitude,
                                longitude: store.longitude,
                              );
                              actions.deleteStore(store.id);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(l10n.storeDeleted(store.name)),
                                  action: SnackBarAction(
                                    label: l10n.undoAction,
                                    onPressed: () =>
                                        actions.saveStore(snapshot),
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
                      child: Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        child: ListTile(
                          leading: Icon(
                            Icons.storefront_outlined,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          title: Text(
                            store.name,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: details.isNotEmpty
                              ? Text(details.join('\n'))
                              : null,
                          isThreeLine: details.length >= 2,
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (stats != null && stats.purchaseCount > 0)
                                IconButton(
                                  tooltip: l10n.storeFilterHistoryTooltip,
                                  icon: const Icon(Icons.history, size: 20),
                                  onPressed: () {
                                    ref
                                        .read(purchaseFilterProvider.notifier)
                                        .setSearchQuery(
                                          store.name,
                                          immediate: true,
                                        );
                                    ref
                                            .read(
                                              selectedShellTabProvider.notifier,
                                            )
                                            .state =
                                        0;
                                    Navigator.of(context).pop();
                                  },
                                ),
                              if (store.latitude != null &&
                                  store.longitude != null)
                                Icon(
                                  Icons.location_on,
                                  color: Colors.green.shade700,
                                  size: 20,
                                )
                              else
                                const Icon(Icons.chevron_right),
                            ],
                          ),
                          onTap: () =>
                              showAddEditStoreDialog(context, store: store),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'stores_fab',
        icon: const Icon(Icons.add_business_outlined),
        label: Text(l10n.addStore),
        onPressed: () => showAddEditStoreDialog(context),
      ),
    );
  }
}
