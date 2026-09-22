// GENERATED SPLIT — part of purchase_history_screen.dart
part of 'purchase_history_screen.dart';

/// Un widget per visualizzare un intero gruppo annuale con mesi espandibili.
class _YearlyGroupView extends StatelessWidget {
  final YearlyPurchaseGroup yearGroup;
  final bool isSearchActive;
  final String searchQuery;

  const _YearlyGroupView({
    required this.yearGroup,
    required this.isSearchActive,
    required this.searchQuery,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: ExpansionTile(
        initiallyExpanded: isSearchActive,
        // Il titolo è l'header dell'anno
        title: _GroupHeader(
          title: yearGroup.year.toString(),
          totalGf: yearGroup.totalGlutenFree,
          totalRegular: yearGroup.totalRegular,
          totalOverall: yearGroup.totalOverall,
          isYear: true,
        ),
        // I figli sono i mesi di quell'anno
        children: yearGroup.months.map((monthGroup) {
          return _MonthlyGroupView(
            monthGroup: monthGroup,
            isSearchActive: isSearchActive,
            searchQuery: searchQuery,
          );
        }).toList(),
      ),
    );
  }
}

/// Un widget per visualizzare un gruppo mensile con gli acquisti espandibili.
class _MonthlyGroupView extends StatelessWidget {
  final MonthlyPurchaseGroup monthGroup;
  final bool isSearchActive;
  final String searchQuery;

  const _MonthlyGroupView({
    required this.monthGroup,
    required this.isSearchActive,
    required this.searchQuery,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Formatta il nome del mese nella lingua corretta
    final monthName = DateFormat.MMMM(
      l10n.localeName,
    ).format(DateTime(monthGroup.year, monthGroup.month));

    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 8, bottom: 8),
      child: ExpansionTile(
        initiallyExpanded: isSearchActive,
        title: _GroupHeader(
          title: monthName,
          totalGf: monthGroup.totalGlutenFree,
          totalRegular: monthGroup.totalRegular,
          totalOverall: monthGroup.totalOverall,
        ),
        // I figli sono le card degli acquisti di quel mese
        children: monthGroup.purchases.map((purchase) {
          final Widget cardToShow;
          if (isSearchActive) {
            // Se la ricerca è attiva, mostra solo i risultati filtrati
            cardToShow = FilteredPurchaseItemCard(
              purchase: purchase,
              searchQuery: searchQuery,
            );
          } else {
            // Altrimenti, la card normale
            cardToShow = PurchaseCard(purchase: purchase);
          }
          return InkWell(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => PurchaseDetailScreen(purchaseId: purchase.id),
                ),
              );
            },
            // Usiamo la nostra PurchaseCard esistente!
            child: cardToShow,
          );
        }).toList(),
      ),
    );
  }
}

/// Un widget riutilizzabile per mostrare il titolo e i totali per anni e mesi.
class _GroupHeader extends StatelessWidget {
  final String title;
  final double totalGf;
  final double totalRegular;
  final double totalOverall;
  final bool isYear;

  const _GroupHeader({
    required this.title,
    required this.totalGf,
    required this.totalRegular,
    required this.totalOverall,
    this.isYear = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    final titleStyle = isYear
        ? theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)
        : theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600);

    final totalStyle = isYear
        ? theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold)
        : theme.textTheme.bodyMedium;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: titleStyle),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('${l10n.totalOverall}:', style: totalStyle),
            Text(
              '${totalOverall.toStringAsFixed(2)} €',
              style: totalStyle?.copyWith(color: theme.colorScheme.primary),
            ),
          ],
        ),
        if (totalGf > 0 || totalRegular > 0) ...[
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${l10n.glutenFree}:', style: theme.textTheme.bodySmall),
              Text(
                '${totalGf.toStringAsFixed(2)} €',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${l10n.other}:', style: theme.textTheme.bodySmall),
              Text(
                '${totalRegular.toStringAsFixed(2)} €',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _SearchedProductSummaryCard extends StatelessWidget {
  final SearchedProductSummary summary;
  const _SearchedProductSummaryCard({required this.summary});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    // Determiniamo se si tratta di un singolo acquisto o di acquisti multipli
    final isSinglePurchase = summary.purchaseCount == 1;
    final singleItem = isSinglePurchase ? summary.items.first : null;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: ExpansionTile(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              summary.productName,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            if (isSinglePurchase && singleItem != null) ...[
              // CASO 1: UN SINGOLO ACQUISTO
              // Mostriamo Quantità x Prezzo Unitario = Subtotale
              Text.rich(
                TextSpan(
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                  children: [
                    TextSpan(
                      text:
                          '${singleItem.quantity.toString()} x ${singleItem.unitPrice.toStringAsFixed(2)} € = ',
                    ),
                    TextSpan(
                      text: '${singleItem.subtotal.toStringAsFixed(2)} €',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ] else ...[
              // CASO 2: ACQUISTI MULTIPLI
              // Mostriamo il totale speso
              Text(
                '${l10n.totalOverall}: ${summary.totalSpent.toStringAsFixed(2)} €',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
            if (!isSinglePurchase)
              Text(
                '${l10n.quantity}: ${summary.totalQuantity.toStringAsFixed(2)} (${l10n.productsCount(summary.purchaseCount)})',
                style: theme.textTheme.bodySmall,
              )
            else if (singleItem !=
                null) // Se è un acquisto singolo, mostriamo dove
              Text(
                '${summary.purchaseContext[singleItem.id]?.store ?? l10n.genericPurchase} - ${DateFormat.yMd(l10n.localeName).format(summary.purchaseContext[singleItem.id]!.date)}',
                style: theme.textTheme.bodySmall,
              ),
          ],
        ),

        // La parte espandibile (children) appare solo se ci sono acquisti multipli.
        // Se c'è un solo acquisto, il titolo mostra già tutte le info.
        children: isSinglePurchase
            ? [] // Non mostrare nulla se l'acquisto è singolo
            : summary.items.map((item) {
                final purchase = summary.purchaseContext[item.id]!;
                return ListTile(
                  title: Text('${purchase.store ?? l10n.genericPurchase}'),
                  subtitle: Text(
                    DateFormat.yMd(l10n.localeName).format(purchase.date),
                  ),
                  trailing: Text.rich(
                    // Usiamo Text.rich anche qui per chiarezza
                    TextSpan(
                      style: theme.textTheme.bodyMedium,
                      children: [
                        TextSpan(
                          text:
                              '${item.quantity.toString()} x ${item.unitPrice.toStringAsFixed(2)} = ',
                        ),
                        TextSpan(
                          text: '${item.subtotal.toStringAsFixed(2)} €',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            PurchaseDetailScreen(purchaseId: purchase.id),
                      ),
                    );
                  },
                );
              }).toList(),
      ),
    );
  }
}
