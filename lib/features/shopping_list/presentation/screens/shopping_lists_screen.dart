// lib/features/shopping_list/presentation/screens/shopping_lists_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glufri/core/l10n/app_localizations.dart';
import 'package:glufri/features/monetization/domain/freemium_limits.dart';
import 'package:glufri/features/monetization/presentation/providers/monetization_provider.dart';
import 'package:glufri/features/monetization/presentation/widgets/rewarded_unlock_dialog.dart';
import 'package:glufri/features/shopping_list/data/models/shopping_list_model.dart';
import 'package:glufri/features/shopping_list/presentation/providers/shopping_list_filter_provider.dart';
import 'package:glufri/features/shopping_list/presentation/providers/shopping_list_providers.dart';
import 'package:glufri/features/shopping_list/presentation/screens/shopping_list_detail_screen.dart';

class ShoppingListsScreen extends ConsumerStatefulWidget {
  const ShoppingListsScreen({super.key});

  @override
  ConsumerState<ShoppingListsScreen> createState() =>
      _ShoppingListsScreenState();
}

class _ShoppingListsScreenState extends ConsumerState<ShoppingListsScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: ref.read(shoppingListSearchNotifierProvider),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lists = ref.watch(filteredShoppingListsProvider);
    final l10n = AppLocalizations.of(context)!;
    final query = ref.watch(shoppingListSearchNotifierProvider);
    final allListsAsync = ref.watch(shoppingListsProvider);
    final isPro = ref.watch(isProUserProvider);
    final currentCount = allListsAsync.valueOrNull?.length ?? 0;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu),
          tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
          onPressed: () => Scaffold.of(context).openDrawer(),
        ),
        title: Text(l10n.shoppingListsScreenTitle),
        actions: [
          if (!isPro)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Text(
                  '$currentCount/$kFreeMaxShoppingLists',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() {});
                ref
                    .read(shoppingListSearchNotifierProvider.notifier)
                    .setSearchQuery(value);
              },
              decoration: InputDecoration(
                hintText: l10n.searchPlaceholder,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                          ref
                              .read(shoppingListSearchNotifierProvider.notifier)
                              .setSearchQuery('', immediate: true);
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
            child: allListsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, st) => Center(child: Text(l10n.shoppingListError)),
              data: (allLists) {
                if (allLists.isEmpty) {
                  return Center(
                    child: Text(
                      l10n.emptyShoppingList,
                      textAlign: TextAlign.center,
                    ),
                  );
                }

                if (lists.isEmpty && query.isNotEmpty) {
                  return Center(child: Text(l10n.noResultsFound));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: lists.length,
                  itemBuilder: (ctx, index) {
                    final list = lists[index];
                    final totalItems = list.items.length;
                    final checkedItems = list.items
                        .where((i) => i.isChecked)
                        .length;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        title: Text(
                          list.name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          l10n.checkedItems(
                            checkedItems.toString(),
                            totalItems.toString(),
                          ),
                        ),
                        leading: CircleAvatar(
                          backgroundColor: Theme.of(
                            context,
                          ).primaryColor.withValues(alpha: 0.1),
                          child: Text("${totalItems - checkedItems}"),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit_outlined),
                              tooltip: l10n.renameList,
                              onPressed: () => _showRenameListDialog(list),
                            ),
                            IconButton(
                              icon: Icon(
                                Icons.delete_outline,
                                color: Theme.of(context).colorScheme.error,
                              ),
                              tooltip: l10n.delete,
                              onPressed: () =>
                                  _showDeleteConfirmationDialog(list, l10n),
                            ),
                          ],
                        ),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                ShoppingListDetailScreen(listId: list.id),
                          ),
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
        heroTag: 'shopping_lists_fab',
        icon: const Icon(Icons.add),
        label: Text(l10n.createNewListTooltip),
        onPressed: _showCreateListDialog,
      ),
    );
  }

  void _showCreateListDialog() {
    final isPro = ref.read(isProUserProvider);
    final currentCount = ref.read(shoppingListsProvider).valueOrNull?.length ?? 0;
    if (!canCreateMoreLists(isPro: isPro, currentCount: currentCount)) {
      final l10n = AppLocalizations.of(context)!;
      showFreeLimitDialog(
        context,
        title: l10n.freeLimitListsTitle,
        body: l10n.freeLimitListsBody,
      );
      return;
    }
    showDialog(
      context: context,
      builder: (_) => const _ListNameDialog(),
    );
  }

  void _showRenameListDialog(ShoppingListModel list) {
    showDialog(
      context: context,
      builder: (_) => _ListNameDialog(existingList: list),
    );
  }

  void _showDeleteConfirmationDialog(
    ShoppingListModel list,
    AppLocalizations l10n,
  ) {
    showDialog(
      context: context,
      builder: (dCtx) => AlertDialog(
        title: Text(l10n.deleteListConfirmationTitle),
        content: Text(l10n.deleteListConfirmationBody(list.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dCtx).pop(),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () {
              ref.read(shoppingListActionsProvider).deleteList(list);
              Navigator.of(dCtx).pop();
            },
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
  }
}

class _ListNameDialog extends ConsumerStatefulWidget {
  final ShoppingListModel? existingList;
  const _ListNameDialog({this.existingList});

  @override
  ConsumerState<_ListNameDialog> createState() => _ListNameDialogState();
}

class _ListNameDialogState extends ConsumerState<_ListNameDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.existingList?.name ?? '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isRenaming = widget.existingList != null;
    final isLoading =
        ref.watch(shoppingListBoxProvider).isLoading ||
        ref.watch(shoppingListItemBoxProvider).isLoading;

    return AlertDialog(
      title: Text(isRenaming ? l10n.renameList : l10n.createListDialogTitle),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          autofocus: true,
          decoration: InputDecoration(labelText: l10n.listName),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return l10n.listNameEmptyError;
            }
            return null;
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: isLoading
              ? null
              : () async {
                  if (!_formKey.currentState!.validate()) return;
                  final name = _controller.text.trim();
                  try {
                    final actions = ref.read(shoppingListActionsProvider);
                    if (isRenaming) {
                      await actions.renameList(widget.existingList!, name);
                    } else {
                      await actions.createNewList(name);
                    }
                    if (context.mounted) Navigator.of(context).pop();
                  } catch (e, stack) {
                    debugPrint("Errore lista: $e\n$stack");
                    if (context.mounted) {
                      Navigator.of(context).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.shoppingListError)),
                      );
                    }
                  }
                },
          child: isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(isRenaming ? l10n.save : l10n.create),
        ),
      ],
    );
  }
}
