// lib/features/purchase/domain/services/pdf_export_service.dart

import 'package:flutter/services.dart';
import 'package:glufri/features/purchase/data/models/purchase_model.dart';
import 'package:glufri/features/store/data/models/store_model.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// Etichette localizzate per la generazione del PDF.
class PdfExportLabels {
  final String summaryTitle;
  final String totalSpent;
  final String glutenFreeSpent;
  final String otherSpent;
  final String genericPurchase;
  final String colProduct;
  final String colQty;
  final String colUnitPrice;
  final String colSubtotal;
  final String Function(int page, int total) pageOf;
  final String Function(String amount) purchaseTotal;

  const PdfExportLabels({
    this.summaryTitle = 'Riepilogo Generale',
    this.totalSpent = 'Spesa Totale:',
    this.glutenFreeSpent = 'Spesa Senza Glutine:',
    this.otherSpent = 'Spesa Altro:',
    this.genericPurchase = 'Acquisto generico',
    this.colProduct = 'Prodotto',
    this.colQty = 'Q.tà',
    this.colUnitPrice = 'P. Unitario',
    this.colSubtotal = 'Subtotale',
    this.pageOf = _defaultPageOf,
    this.purchaseTotal = _defaultPurchaseTotal,
  });

  static String _defaultPageOf(int page, int total) =>
      'Pagina $page di $total';

  static String _defaultPurchaseTotal(String amount) =>
      'Totale Acquisto: $amount';
}

class PdfExportService {
  Future<Uint8List> generatePurchaseReport({
    required String title,
    required List<PurchaseModel> purchases,
    PdfExportLabels labels = const PdfExportLabels(),
    Map<String, StoreModel> savedStoresByName = const {},
  }) async {
    final pdf = pw.Document();

    // Carica i font locali dagli asset per funzionare 100% offline.
    final regularData = await rootBundle.load(
      'assets/fonts/Roboto-Regular.ttf',
    );
    final boldData = await rootBundle.load('assets/fonts/Roboto-Bold.ttf');
    final font = pw.Font.ttf(regularData);
    final boldFont = pw.Font.ttf(boldData);

    final double totalOverall = purchases.fold(0, (sum, p) => sum + p.total);
    final double totalGlutenFree = purchases.fold(
      0,
      (sum, p) => sum + p.totalGlutenFree,
    );
    final double totalOther = purchases.fold(
      0,
      (sum, p) => sum + p.totalRegular,
    );

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        header: (context) => _buildHeader(title, boldFont),
        footer: (context) => _buildFooter(context, font, labels),
        build: (context) => [
          _buildSummary(
            totalOverall: totalOverall,
            totalGlutenFree: totalGlutenFree,
            totalOther: totalOther,
            boldFont: boldFont,
            font: font,
            labels: labels,
          ),
          pw.Divider(height: 30),
          // Espande ogni acquisto in widget piatti così le tabelle lunghe
          // possono scorrere su più pagine senza TooManyPagesException.
          ...purchases.expand(
            (purchase) => _buildPurchaseDetails(
              purchase,
              boldFont,
              font,
              labels,
              savedStoresByName: savedStoresByName,
            ),
          ),
        ],
      ),
    );

    return pdf.save();
  }

  pw.Widget _buildHeader(String title, pw.Font boldFont) {
    return pw.Container(
      alignment: pw.Alignment.center,
      margin: const pw.EdgeInsets.only(bottom: 20),
      child: pw.Text(title, style: pw.TextStyle(font: boldFont, fontSize: 18)),
    );
  }

  pw.Widget _buildFooter(
    pw.Context context,
    pw.Font font,
    PdfExportLabels labels,
  ) {
    return pw.Container(
      alignment: pw.Alignment.centerRight,
      child: pw.Text(
        labels.pageOf(context.pageNumber, context.pagesCount),
        style: pw.TextStyle(font: font, fontSize: 10),
      ),
    );
  }

  pw.Widget _buildSummary({
    required double totalOverall,
    required double totalGlutenFree,
    required double totalOther,
    required pw.Font boldFont,
    required pw.Font font,
    required PdfExportLabels labels,
  }) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          labels.summaryTitle,
          style: pw.TextStyle(font: boldFont, fontSize: 16),
        ),
        pw.SizedBox(height: 10),
        _summaryRow(
          labels.totalSpent,
          '${totalOverall.toStringAsFixed(2)} €',
          boldFont,
          font,
          isTotal: true,
        ),
        pw.SizedBox(height: 5),
        _summaryRow(
          labels.glutenFreeSpent,
          '${totalGlutenFree.toStringAsFixed(2)} €',
          boldFont,
          font,
        ),
        pw.SizedBox(height: 5),
        _summaryRow(
          labels.otherSpent,
          '${totalOther.toStringAsFixed(2)} €',
          boldFont,
          font,
        ),
      ],
    );
  }

  pw.Widget _summaryRow(
    String label,
    String value,
    pw.Font boldFont,
    pw.Font font, {
    bool isTotal = false,
  }) {
    final style = pw.TextStyle(font: isTotal ? boldFont : font, fontSize: 12);
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(label, style: style),
        pw.Text(value, style: style),
      ],
    );
  }

  List<pw.Widget> _buildPurchaseDetails(
    PurchaseModel purchase,
    pw.Font boldFont,
    pw.Font font,
    PdfExportLabels labels, {
    Map<String, StoreModel> savedStoresByName = const {},
  }) {
    final storeKey = purchase.store?.trim().toLowerCase() ?? '';
    final savedStore = storeKey.isNotEmpty ? savedStoresByName[storeKey] : null;
    final storeMeta = <String>[
      if (savedStore?.businessName != null &&
          savedStore!.businessName!.trim().isNotEmpty)
        savedStore.businessName!.trim(),
      if (savedStore?.vatNumber != null &&
          savedStore!.vatNumber!.trim().isNotEmpty)
        'P.IVA ${savedStore.vatNumber!.trim()}',
      if (savedStore != null && savedStore.fullAddress.isNotEmpty)
        savedStore.fullAddress,
      if (savedStore?.phone != null && savedStore!.phone!.trim().isNotEmpty)
        savedStore.phone!.trim(),
    ];

    return [
      pw.Text(
        '${DateFormat.yMMMd().format(purchase.date)} - ${purchase.store ?? labels.genericPurchase}',
        style: pw.TextStyle(font: boldFont, fontSize: 14),
      ),
      if (storeMeta.isNotEmpty) ...[
        pw.SizedBox(height: 2),
        pw.Text(
          storeMeta.join(' · '),
          style: pw.TextStyle(
            font: font,
            fontSize: 9,
            color: PdfColors.grey700,
          ),
        ),
      ],
      pw.SizedBox(height: 8),
      pw.TableHelper.fromTextArray(
        headers: [
          labels.colProduct,
          labels.colQty,
          labels.colUnitPrice,
          labels.colSubtotal,
        ],
        cellStyle: pw.TextStyle(font: font, fontSize: 10),
        headerStyle: pw.TextStyle(font: boldFont, fontSize: 10),
        data: purchase.items
            .map(
              (item) => [
                '${item.name} ${item.isGlutenFree ? "(SG)" : ""}',
                item.quantity.toString(),
                '${item.unitPrice.toStringAsFixed(2)} €',
                '${item.subtotal.toStringAsFixed(2)} €',
              ],
            )
            .toList(),
      ),
      pw.SizedBox(height: 4),
      pw.Align(
        alignment: pw.Alignment.centerRight,
        child: pw.Text(
          labels.purchaseTotal('${purchase.total.toStringAsFixed(2)} €'),
          style: pw.TextStyle(font: boldFont, fontSize: 12),
        ),
      ),
      pw.SizedBox(height: 20),
    ];
  }
}
