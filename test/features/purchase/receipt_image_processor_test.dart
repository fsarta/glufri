import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:glufri/features/purchase/domain/services/receipt_image_processor.dart';
import 'package:image/image.dart' as img;

/// Genera un'immagine sintetica: sfondo scuro con uno scontrino bianco centrato e righe scure.
Uint8List _buildSyntheticReceiptBytes({int width = 400, int height = 600}) {
  final canvas = img.Image(width: width, height: height);
  // Sfondo tavolo scuro
  img.fill(canvas, color: img.ColorRgb8(40, 45, 50));

  // Rettangolo scontrino bianco (x: 80..320, y: 70..530)
  img.fillRect(
    canvas,
    x1: 80,
    y1: 70,
    x2: 320,
    y2: 530,
    color: img.ColorRgb8(245, 245, 240),
  );

  // Righe di "testo" scure all'interno dello scontrino
  for (int y = 120; y < 480; y += 40) {
    img.fillRect(
      canvas,
      x1: 110,
      y1: y,
      x2: 290,
      y2: y + 8,
      color: img.ColorRgb8(25, 25, 25),
    );
  }

  return Uint8List.fromList(img.encodePng(canvas));
}

void main() {
  group('ReceiptQuad', () {
    test('rotateClockwise90 four times restores original corners', () {
      const original = ReceiptQuad(
        topLeft: ReceiptPoint(0.10, 0.15),
        topRight: ReceiptPoint(0.85, 0.12),
        bottomRight: ReceiptPoint(0.90, 0.88),
        bottomLeft: ReceiptPoint(0.12, 0.90),
      );

      var q = original;
      for (int i = 0; i < 4; i++) {
        q = q.rotateClockwise90();
        expect(q.isValidConvex, isTrue);
      }

      expect(q.topLeft.x, closeTo(original.topLeft.x, 1e-6));
      expect(q.topLeft.y, closeTo(original.topLeft.y, 1e-6));
      expect(q.topRight.x, closeTo(original.topRight.x, 1e-6));
      expect(q.topRight.y, closeTo(original.topRight.y, 1e-6));
      expect(q.bottomRight.x, closeTo(original.bottomRight.x, 1e-6));
      expect(q.bottomRight.y, closeTo(original.bottomRight.y, 1e-6));
      expect(q.bottomLeft.x, closeTo(original.bottomLeft.x, 1e-6));
      expect(q.bottomLeft.y, closeTo(original.bottomLeft.y, 1e-6));
    });
  });

  group('prepareAndDetectReceipt', () {
    test('detects bright receipt corners over dark background', () {
      final raw = _buildSyntheticReceiptBytes();
      final prepared = prepareAndDetectReceipt(raw);

      expect(prepared.width, 400);
      expect(prepared.height, 600);
      expect(prepared.autoCorners.isValidConvex, isTrue);

      // Atteso: TL ~ (0.20, 0.117), BR ~ (0.80, 0.883)
      expect(prepared.autoCorners.topLeft.x, closeTo(0.20, 0.05));
      expect(prepared.autoCorners.topLeft.y, closeTo(0.117, 0.05));
      expect(prepared.autoCorners.topRight.x, closeTo(0.80, 0.05));
      expect(prepared.autoCorners.topRight.y, closeTo(0.117, 0.05));
      expect(prepared.autoCorners.bottomRight.x, closeTo(0.80, 0.05));
      expect(prepared.autoCorners.bottomRight.y, closeTo(0.883, 0.05));
      expect(prepared.autoCorners.bottomLeft.x, closeTo(0.20, 0.05));
      expect(prepared.autoCorners.bottomLeft.y, closeTo(0.883, 0.05));
    });
  });

  group('solveHomography and warpAndFilterReceipt', () {
    test('solves identity homography accurately', () {
      const dst = [
        ReceiptPoint(0, 0),
        ReceiptPoint(100, 0),
        ReceiptPoint(100, 200),
        ReceiptPoint(0, 200),
      ];
      final h = solveHomography(dst, dst);
      expect(h, isNotNull);
      expect(h![0], closeTo(1.0, 1e-6));
      expect(h[4], closeTo(1.0, 1e-6));
      expect(h[8], closeTo(1.0, 1e-6));
      expect(h[1], closeTo(0.0, 1e-6));
      expect(h[2], closeTo(0.0, 1e-6));
      expect(h[3], closeTo(0.0, 1e-6));
      expect(h[5], closeTo(0.0, 1e-6));
    });

    test('warps and applies original, enhanced and blackAndWhite filters', () {
      final raw = _buildSyntheticReceiptBytes();
      final prepared = prepareAndDetectReceipt(raw);

      for (final mode in ReceiptFilterMode.values) {
        final outBytes = warpAndFilterReceipt(
          WarpReceiptRequest(
            bakedBytes: prepared.bakedJpegBytes,
            quad: prepared.autoCorners,
            quarterTurns: 0,
            filterMode: mode,
          ),
        );
        final decoded = img.decodeImage(outBytes);
        expect(decoded, isNotNull);
        expect(decoded!.width, greaterThan(150));
        expect(decoded.height, greaterThan(350));

        if (mode == ReceiptFilterMode.blackAndWhite) {
          // Verifica che carta bianca e testo nero abbiano forte separazione di luminanza.
          final paperPx = decoded.getPixel(decoded.width ~/ 2, 10);
          final paperLum = 0.299 * paperPx.r + 0.587 * paperPx.g + 0.114 * paperPx.b;
          expect(paperLum, greaterThan(220));
        }
      }
    });
  });

  group('Non-destructive receipt sidecar helpers', () {
    test('derives _orig and .meta.json paths accurately', () {
      expect(
        receiptOriginalPathFor('/data/receipts/abc.jpg'),
        '/data/receipts/abc_orig.jpg',
      );
      expect(
        receiptMetadataPathFor('/data/receipts/abc.jpg'),
        '/data/receipts/abc.meta.json',
      );
    });

    test('saveReceiptCropResult persists orig/meta and deleteReceiptFiles cleans up', () async {
      final tempDir = await Directory.systemTemp.createTemp('glufri_sidecar_');
      addTearDown(() async {
        if (tempDir.existsSync()) await tempDir.delete(recursive: true);
      });

      final raw = _buildSyntheticReceiptBytes();
      final prepared = prepareAndDetectReceipt(raw);
      final enhancedBytes = warpAndFilterReceipt(
        WarpReceiptRequest(
          bakedBytes: prepared.bakedJpegBytes,
          quad: prepared.autoCorners,
          quarterTurns: 0,
          filterMode: ReceiptFilterMode.enhanced,
        ),
      );

      final savedPath = await saveReceiptCropResult(
        ReceiptCropResult(
          croppedBytes: enhancedBytes,
          originalBakedBytes: prepared.bakedJpegBytes,
          quad: prepared.autoCorners,
          quarterTurns: 1,
          filterMode: ReceiptFilterMode.enhanced,
          saveOriginalBackup: true,
        ),
        targetDirectory: tempDir,
      );

      final origFile = File(receiptOriginalPathFor(savedPath));
      final metaFile = File(receiptMetadataPathFor(savedPath));
      expect(File(savedPath).existsSync(), isTrue);
      expect(origFile.existsSync(), isTrue);
      expect(metaFile.existsSync(), isTrue);

      final meta = await loadReceiptMetadata(savedPath);
      expect(meta, isNotNull);
      expect(meta!.quarterTurns, 1);
      expect(meta.filterMode, ReceiptFilterMode.enhanced);
      expect(meta.quad.topLeft.x, closeTo(prepared.autoCorners.topLeft.x, 1e-6));

      // Riapplicando enhanced sull'originale intatto si ottiene un risultato identico (idempotente).
      final reEnhanced = warpAndFilterReceipt(
        WarpReceiptRequest(
          bakedBytes: await origFile.readAsBytes(),
          quad: prepared.autoCorners,
          quarterTurns: 0,
          filterMode: ReceiptFilterMode.enhanced,
        ),
      );
      expect(reEnhanced, equals(enhancedBytes));

      await deleteReceiptFiles(savedPath);
      expect(File(savedPath).existsSync(), isFalse);
      expect(origFile.existsSync(), isFalse);
      expect(metaFile.existsSync(), isFalse);
    });
  });
}
