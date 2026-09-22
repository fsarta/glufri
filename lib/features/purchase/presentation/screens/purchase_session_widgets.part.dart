// GENERATED SPLIT — part of purchase_session_screen.dart
part of 'purchase_session_screen.dart';

class _BudgetResidueView extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final residue = ref.watch(budgetResidueProvider);
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    // Non mostrare nulla se nessun budget è impostato
    if (residue.residueGlutenFree == null && residue.residueTotal == null) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Theme.of(context).colorScheme.primary.withOpacity(0.2),
        ),
      ),
      child: Column(
        children: [
          Text(
            l10n.remainingBudget,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.primary,
            ),
          ),
          const Divider(height: 12),

          if (residue.residueTotal != null)
            _ResidueRow(label: l10n.total, amount: residue.residueTotal!),

          if (residue.residueGlutenFree != null && residue.residueTotal != null)
            const SizedBox(height: 4),

          if (residue.residueGlutenFree != null)
            _ResidueRow(
              label: l10n.glutenFree,
              amount: residue.residueGlutenFree!,
            ),
        ],
      ),
    );
  }
}

class _ResidueRow extends StatelessWidget {
  final String label;
  final double amount;
  const _ResidueRow({required this.label, required this.amount});

  @override
  Widget build(BuildContext context) {
    // Il colore diventa rosso se il budget è stato sforato
    final color = amount < 0 ? Colors.red.shade700 : Colors.grey.shade800;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: color)),
        Text(
          '${amount.toStringAsFixed(2)} €',
          style: TextStyle(fontWeight: FontWeight.bold, color: color),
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
    final isPro = ref.watch(isProUserProvider);

    final double totalSg = cartState.items
        .where((i) => i.isGlutenFree)
        .fold(0.0, (sum, i) => sum + i.subtotal);

    final double totalOther = cartState.total - totalSg;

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
          // Mostriamo il residuo del budget solo se l'utente è Pro
          if (isPro)
            Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: _BudgetResidueView(), // Questo widget già usa Consumer
            ),

          if (totalSg > 0) ...[
            _TotalRow(l10n.totalGlutenFree, totalSg),
            const SizedBox(height: 8),
          ],

          // Abbiamo riaggiunto il totale 'Altro' per un riepilogo completo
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
  List<FavoriteProductModel> favorites,
) {
  final l10n = AppLocalizations.of(context)!;

  if (favorites.isEmpty) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(l10n.noFavoritesAvailable)));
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
            leading: Icon(product.isGlutenFree ? Icons.verified : Icons.label),
            onTap: () {
              final newItem = PurchaseItemModel(
                id: const Uuid().v4(),
                name: product.name,
                unitPrice: product.defaultPrice ?? 0.0,
                quantity: 1, // Di default 1, poi l'utente lo modifica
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
