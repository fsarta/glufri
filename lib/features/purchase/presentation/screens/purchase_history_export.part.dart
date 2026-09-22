// GENERATED SPLIT — part of purchase_history_screen.dart
part of 'purchase_history_screen.dart';

// Funzione che mostra il BottomSheet con le opzioni
void _showExportOptions(BuildContext context, WidgetRef ref) {
  final l10n = AppLocalizations.of(context)!;

  showModalBottomSheet(
    context: context,
    builder: (ctx) {
      return SafeArea(
        child: Wrap(
          children: <Widget>[
            ListTile(
              leading: const Icon(Icons.calendar_today),
              title: Text(l10n.exportPdfMonthlyReport),
              onTap: () {
                Navigator.of(ctx).pop();
                _selectAndExportMonth(context, ref);
              },
            ),
            ListTile(
              leading: const Icon(Icons.calendar_view_week),
              title: Text(l10n.exportPdfAnnualReport),
              onTap: () {
                Navigator.of(ctx).pop();
                _selectAndExportYear(context, ref);
              },
            ),
            ListTile(
              leading: const Icon(Icons.select_all),
              title: Text(l10n.exportPdfCompleteReport),
              onTap: () {
                Navigator.of(ctx).pop();
                final allPurchases =
                    ref.read(purchaseListProvider).valueOrNull ?? [];
                _exportPurchases(
                  context,
                  allPurchases,
                  l10n.pdfReportTitleComplete,
                );
              },
            ),
          ],
        ),
      );
    },
  );
}

// Guida l'utente nella selezione di ANNO e MESE
Future<void> _selectAndExportMonth(BuildContext context, WidgetRef ref) async {
  // 1. Seleziona l'anno
  final now = DateTime.now();
  final selectedYear = await showDialog<int>(
    context: context,
    builder: (ctx) => AlertDialog(
      contentPadding: const EdgeInsets.all(0),
      content: SizedBox(
        height: 300,
        width: 300,
        child: YearPicker(
          firstDate: DateTime(2020),
          lastDate: now,
          selectedDate: DateTime(now.year),
          onChanged: (dateTime) => Navigator.of(ctx).pop(dateTime.year),
        ),
      ),
    ),
  );

  if (selectedYear == null || !context.mounted) return;

  // 2. Seleziona il mese, usando il nostro helper
  final selectedMonth = await showMonthPicker(
    context: context,
    initialYear: selectedYear,
  );

  if (selectedMonth == null || !context.mounted) return;

  // 3. Filtra i dati e avvia l'esportazione
  final allPurchases = ref.read(purchaseListProvider).valueOrNull ?? [];
  final monthPurchases = allPurchases
      .where(
        (p) => p.date.year == selectedYear && p.date.month == selectedMonth,
      )
      .toList();

  final titleDate = DateTime(selectedYear, selectedMonth);
  final l10n = AppLocalizations.of(context)!;
  final title = l10n.pdfReportTitleMonthly(
    DateFormat.yMMMM(l10n.localeName).format(titleDate),
  );

  _exportPurchases(context, monthPurchases, title);
}

// Guida l'utente nella selezione dell'ANNO
Future<void> _selectAndExportYear(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context)!;

  final now = DateTime.now();
  final selectedYear = await showDialog<int>(
    context: context,
    builder: (ctx) => AlertDialog(
      content: SizedBox(
        height: 300,
        width: 300,
        child: YearPicker(
          firstDate: DateTime(2020),
          lastDate: now,
          selectedDate: DateTime(now.year),
          onChanged: (dateTime) => Navigator.of(ctx).pop(dateTime.year),
        ),
      ),
    ),
  );

  if (selectedYear == null || !context.mounted) return;

  final allPurchases = ref.read(purchaseListProvider).valueOrNull ?? [];
  final yearPurchases = allPurchases
      .where((p) => p.date.year == selectedYear)
      .toList();

  final title = l10n.pdfReportTitleAnnual(selectedYear.toString());
  _exportPurchases(context, yearPurchases, title);
}

// Funzione che raccoglie i dati e genera il PDF
Future<void> _exportPurchases(
  BuildContext context,
  List<PurchaseModel> purchases,
  String title,
) async {
  final l10n = AppLocalizations.of(context)!;

  // Mostra un caricamento
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => const Center(child: CircularProgressIndicator()),
  );

  try {
    final pdfData = await PdfExportService().generatePurchaseReport(
      title: title,
      purchases: purchases,
    );

    // Chiudi il caricamento
    Navigator.of(context, rootNavigator: true).pop();

    // Mostra l'anteprima di stampa/condivisione
    await Printing.layoutPdf(onLayout: (format) => pdfData);
  } catch (e) {
    // Chiudi il caricamento in caso di errore
    Navigator.of(context, rootNavigator: true).pop();
    // Mostra errore
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.pdfCreationError),
        backgroundColor: Colors.red,
      ),
    );
  }
}

// Funzione per esportare il report del MESE corrente
void _exportCurrentMonthReport(BuildContext context, WidgetRef ref) {
  final l10n = AppLocalizations.of(context)!;
  final now = DateTime.now();
  final allPurchases = ref.read(purchaseListProvider).valueOrNull ?? [];

  final monthPurchases = allPurchases
      .where((p) => p.date.year == now.year && p.date.month == now.month)
      .toList();

  final title = l10n.pdfReportTitleMonthly(
    DateFormat.yMMMM(l10n.localeName).format(now),
  );
  _exportPurchases(context, monthPurchases, title);
}

// Funzione per esportare il report dell'ANNO corrente
void _exportCurrentYearReport(BuildContext context, WidgetRef ref) {
  final l10n = AppLocalizations.of(context)!;

  final now = DateTime.now();
  final allPurchases = ref.read(purchaseListProvider).valueOrNull ?? [];

  final yearPurchases = allPurchases
      .where((p) => p.date.year == now.year)
      .toList();

  final title = l10n.pdfReportTitleAnnual(now.year.toString());
  _exportPurchases(context, yearPurchases, title);
}

// Funzione per esportare TUTTI gli acquisti
void _exportFullReport(BuildContext context, WidgetRef ref) {
  final l10n = AppLocalizations.of(context)!;

  final allPurchases = ref.read(purchaseListProvider).valueOrNull ?? [];
  final title = l10n.pdfReportTitleComplete;
  _exportPurchases(context, allPurchases, title);
}
