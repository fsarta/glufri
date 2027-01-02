import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glufri/core/l10n/app_localizations.dart';
import 'package:glufri/features/purchase/presentation/widgets/receipt_viewer_screen.dart';
import 'package:image/image.dart' as img;

Uint8List _testPngBytes() {
  final canvas = img.Image(width: 120, height: 200);
  img.fill(canvas, color: img.ColorRgb8(245, 245, 245));
  img.fillRect(
    canvas,
    x1: 20,
    y1: 40,
    x2: 100,
    y2: 52,
    color: img.ColorRgb8(30, 30, 30),
  );
  return Uint8List.fromList(img.encodePng(canvas));
}

void main() {
  testWidgets('ZoomableReceiptView double-tap toggles zoom smoothly', (
    tester,
  ) async {
    final bytes = _testPngBytes();
    final key = GlobalKey<ZoomableReceiptViewState>();
    double latestScale = 1.0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 300,
            height: 500,
            child: ZoomableReceiptView(
              key: key,
              imageProvider: MemoryImage(bytes),
              onScaleChanged: (s) => latestScale = s,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(latestScale, closeTo(1.0, 0.05));

    final center = tester.getCenter(find.byType(ZoomableReceiptView));
    await tester.tapAt(center);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tapAt(center);
    await tester.pumpAndSettle();

    expect(latestScale, closeTo(2.8, 0.1));

    await tester.tapAt(center);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tapAt(center);
    await tester.pumpAndSettle();

    expect(latestScale, closeTo(1.0, 0.05));
  });

  testWidgets('ReceiptViewerScreen + and reset buttons update scale badge', (
    tester,
  ) async {
    final bytes = _testPngBytes();

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('it'),
        home: ReceiptViewerScreen(
          imagePath: 'receipt.png',
          imageProvider: MemoryImage(bytes),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('1.0×'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    expect(find.text('1.5×'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.fit_screen));
    await tester.pumpAndSettle();
    expect(find.text('1.0×'), findsOneWidget);
  });
}
