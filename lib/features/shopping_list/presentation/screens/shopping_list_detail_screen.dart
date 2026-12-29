import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:glufri/core/l10n/app_localizations.dart';
import 'package:glufri/features/favorites/data/models/favorite_product_model.dart';
import 'package:glufri/features/favorites/presentation/providers/favorite_providers.dart';
import 'package:glufri/features/purchase/data/models/purchase_item_model.dart';
import 'package:glufri/features/purchase/presentation/providers/cart_provider.dart';
import 'package:glufri/features/purchase/presentation/screens/purchase_session_screen.dart';
import 'package:glufri/features/shopping_list/data/models/shopping_list_item_model.dart';
import 'package:glufri/features/shopping_list/data/models/shopping_list_model.dart';
import 'package:glufri/features/shopping_list/presentation/providers/shopping_list_providers.dart';
import 'package:uuid/uuid.dart';

class ShoppingListDetailScreen extends ConsumerWidget {
  final String listId;
  const ShoppingListDetailScreen({super.key, required this.listId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listAsync = ref.watch(singleShoppingListProvider(listId));
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(listAsync.value?.name ?? l10n.loading),
        actions: [
          if (listAsync.value != null)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: l10n.renameList,
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (_) => _RenameListDialog(list: listAsync.value!),
                );
              },
            ),
        ],
      ),
      body: listAsync.when(
        data: (list) {
          if (list == null) {
            return Center(child: Text(l10n.listNotFound));
          }
          final sortedItems = List<ShoppingListItemModel>.from(list.items);
          sortedItems.sort((a, b) {
            if (a.isChecked && !b.isChecked) return 1;
            if (!a.isChecked && b.isChecked) return -1;
            return a.name.toLowerCase().compareTo(b.name.toLowerCase());
          });

          return ListView.builder(
            itemCount: sortedItems.length,
            itemBuilder: (ctx, index) {
              final item = sortedItems[index];
              return _ShoppingListItemTile(
                key: ValueKey(item.id),
                item: item,
                list: list,
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, st) => Center(child: Text(l10n.shoppingListError)),
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'shopping_list_detail_fab',
        tooltip: l10n.addItemTooltip,
        child: const Icon(Icons.add),
        onPressed: () => _showAddItemSourceDialog(context, ref),
      ),
      persistentFooterButtons: [
        SafeArea(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            width: double.infinity,
            child: FilledButton.icon(
              icon: const Icon(Icons.shopping_cart_checkout),
              label: Text(l10n.startPurchaseFromList),
              onPressed: () {
                final list = ref.read(singleShoppingListProvider(listId)).value;
                if (list == null ||
                    list.items.where((i) => !i.isChecked).isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n.noItemsInShoppingList)),
                  );
                  return;
                }

                ref.read(cartProvider.notifier).reset();

                for (final item in list.items.where((i) => !i.isChecked)) {
                  final purchaseItem = PurchaseItemModel(
                    id: const Uuid().v4(),
                    name: item.name,
                    quantity: item.quantity,
                    isGlutenFree: item.isGlutenFree,
                    unitPrice: item.defaultPrice ?? 0.0,
                    barcode: item.barcode,
                  );
                  ref.read(cartProvider.notifier).addItem(purchaseItem);
                }

                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (_) => const PurchaseSessionScreen(),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  void _showAddItemSourceDialog(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Wrap(
        children: [
          ListTile(
            leading: const Icon(Icons.favorite),
            title: Text(l10n.addFromFavorites),
            onTap: () {
              Navigator.of(ctx).pop();
              _showFavoritesPickerForList(context, ref);
            },
          ),
          ListTile(
            leading: const Icon(Icons.edit),
            title: Text(l10n.addManually),
            onTap: () {
              Navigator.of(ctx).pop();
              final list = ref.read(singleShoppingListProvider(listId)).value;
              if (list != null) {
                showDialog(
                  context: context,
                  builder: (_) => _AddEditItemDialog(list: list),
                );
              }
            },
          ),
        ],
      ),
    );
  }

  void _showFavoritesPickerForList(BuildContext context, WidgetRef ref) async {
    final favorites = await ref.read(favoriteListProvider.future);
    final list = ref.read(singleShoppingListProvider(listId)).value;
    if (!context.mounted) return;
    final l10n = AppLocalizations.of(context)!;

    if (list == null) return;

    if (favorites.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.noFavoritesAvailable)));
      return;
    }

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          minChildSize: 0.3,
          maxChildSize: 0.9,
          expand: false,
          builder: (BuildContext context, ScrollController scrollController) {
            return Column(
              children: [
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  height: 5,
                  width: 40,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: Text(
                    l10n.selectFavorite,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                Expanded(
                  child: GridView.builder(
                    controller: scrollController,
                    padding: const EdgeInsets.all(12),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          childAspectRatio: 0.9,
                        ),
                    itemCount: favorites.length,
                    itemBuilder: (ctx, index) {
                      final fav = favorites[index];
                      return _FavoriteProductCard(
                        product: fav,
                        onTap: () {
                          ref
                              .read(shoppingListActionsProvider)
                              .addFavoriteToList(list, fav);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(l10n.itemAddedToList(fav.name)),
                              duration: const Duration(seconds: 1),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _RenameListDialog extends ConsumerStatefulWidget {
  final ShoppingListModel list;
  const _RenameListDialog({required this.list});

  @override
  ConsumerState<_RenameListDialog> createState() => _RenameListDialogState();
}

class _RenameListDialogState extends ConsumerState<_RenameListDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.list.name);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(l10n.renameList),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          autofocus: true,
          decoration: InputDecoration(labelText: l10n.listName),
          validator: (v) =>
              (v == null || v.trim().isEmpty) ? l10n.listNameEmptyError : null,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            ref
                .read(shoppingListActionsProvider)
                .renameList(widget.list, _controller.text.trim());
            Navigator.of(context).pop();
          },
          child: Text(l10n.save),
        ),
      ],
    );
  }
}

class _AddEditItemDialog extends ConsumerStatefulWidget {
  final ShoppingListModel list;
  final ShoppingListItemModel? item;
  const _AddEditItemDialog({required this.list, this.item});

  @override
  ConsumerState<_AddEditItemDialog> createState() => _AddEditItemDialogState();
}

class _AddEditItemDialogState extends ConsumerState<_AddEditItemDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _priceController;
  late bool _isGlutenFree;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.item?.name ?? '');
    _priceController = TextEditingController(
      text: widget.item?.defaultPrice?.toString() ?? '',
    );
    _isGlutenFree = widget.item?.isGlutenFree ?? false;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isEditing = widget.item != null;

    return AlertDialog(
      title: Text(isEditing ? l10n.editItem : l10n.addItemToShoppingList),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                autofocus: true,
                decoration: InputDecoration(labelText: l10n.productName),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? l10n.requiredField : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _priceController,
                decoration: InputDecoration(
                  labelText: l10n.defaultPrice,
                  suffixText: '€',
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (v) {
                  final raw = v?.trim() ?? '';
                  if (raw.isEmpty) return null;
                  final parsed = double.tryParse(raw.replaceAll(',', '.'));
                  if (parsed == null || parsed < 0) return l10n.invalidValue;
                  return null;
                },
              ),
              CheckboxListTile(
                title: Text(l10n.glutenFree),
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
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            final rawPrice = _priceController.text.trim().replaceAll(',', '.');
            final price = rawPrice.isEmpty ? null : double.tryParse(rawPrice);
            final actions = ref.read(shoppingListActionsProvider);
            if (isEditing) {
              actions.updateItem(
                widget.list,
                widget.item!,
                name: _nameController.text.trim(),
                isGlutenFree: _isGlutenFree,
                defaultPrice: price,
                barcode: widget.item!.barcode,
              );
            } else {
              actions.addItemToList(
                widget.list,
                _nameController.text.trim(),
                _isGlutenFree,
                defaultPrice: price,
              );
            }
            Navigator.of(context).pop();
          },
          child: Text(isEditing ? l10n.save : l10n.add),
        ),
      ],
    );
  }
}

class _ShoppingListItemTile extends ConsumerWidget {
  const _ShoppingListItemTile({
    super.key,
    required this.item,
    required this.list,
  });

  final ShoppingListItemModel item;
  final ShoppingListModel list;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;

    return Slidable(
      key: key!,
      endActionPane: ActionPane(
        motion: const StretchMotion(),
        children: [
          SlidableAction(
            onPressed: (_) {
              showDialog(
                context: context,
                builder: (_) => _AddEditItemDialog(list: list, item: item),
              );
            },
            backgroundColor: Theme.of(context).colorScheme.primary,
            foregroundColor: Colors.white,
            icon: Icons.edit,
            label: l10n.edit,
          ),
          SlidableAction(
            onPressed: (_) {
              ref
                  .read(shoppingListActionsProvider)
                  .deleteItemFromList(list, item);
            },
            backgroundColor: const Color(0xFFFE4A49),
            foregroundColor: Colors.white,
            icon: Icons.delete,
            label: l10n.delete,
          ),
        ],
      ),
      child: CheckboxListTile(
        value: item.isChecked,
        title: Text(
          item.name,
          style: TextStyle(
            decoration: item.isChecked
                ? TextDecoration.lineThrough
                : TextDecoration.none,
            color: item.isChecked ? Colors.grey : null,
          ),
        ),
        subtitle: item.defaultPrice != null && item.defaultPrice! > 0
            ? Text('${item.defaultPrice!.toStringAsFixed(2)} €')
            : null,
        secondary: item.isGlutenFree
            ? const Icon(Icons.verified, color: Colors.green, size: 20)
            : null,
        onChanged: (newValue) {
          item.isChecked = newValue ?? false;
          ref.read(shoppingListActionsProvider).updateItemInList(list, item);
        },
        activeColor: Theme.of(context).colorScheme.primary,
      ),
    );
  }
}

class _FavoriteProductCard extends StatelessWidget {
  final FavoriteProductModel product;
  final VoidCallback onTap;

  const _FavoriteProductCard({required this.product, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(
                product.isGlutenFree ? Icons.verified : Icons.label_outline,
                color: product.isGlutenFree
                    ? Colors.green
                    : theme.colorScheme.primary,
                size: 36,
              ),
              const SizedBox(height: 8),
              Text(
                product.name,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (product.defaultPrice != null &&
                  product.defaultPrice! > 0) ...[
                const SizedBox(height: 4),
                Text(
                  '${product.defaultPrice!.toStringAsFixed(2)} €',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
