import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:glufri/core/l10n/app_localizations.dart';
import 'package:glufri/features/purchase/domain/services/receipt_image_processor.dart';

/// Editor interattivo stile scanner documenti per ritagliare, raddrizzare
/// (omografia prospettica), ruotare e filtrare la foto di uno scontrino.
///
/// Restituisce i byte JPEG finali se confermato, oppure `null` se annullato.
class ReceiptCropScreen extends ConsumerOrStateful {
  const ReceiptCropScreen({super.key, required this.sourceImagePath});

  final String sourceImagePath;

  @override
  State<ReceiptCropScreen> createState() => _ReceiptCropScreenState();
}

typedef ConsumerOrStateful = StatefulWidget;

class _ReceiptCropScreenState extends State<ReceiptCropScreen> {
  PreparedReceiptImage? _prepared;
  ui.Image? _decodedUiImage;
  ReceiptQuad _quad = ReceiptQuad.defaultInset;
  int _quarterTurns = 0;

  bool _isLoading = true;
  bool _isProcessing = false;
  bool _isPreviewStep = false;
  String? _loadError;

  int? _activeHandleIndex;
  ReceiptFilterMode _filterMode = ReceiptFilterMode.enhanced;
  final Map<ReceiptFilterMode, Uint8List> _previewCache = {};

  @override
  void initState() {
    super.initState();
    _prepareImage();
  }

  @override
  void dispose() {
    _decodedUiImage?.dispose();
    super.dispose();
  }

  Future<void> _prepareImage() async {
    try {
      final rawBytes = await File(widget.sourceImagePath).readAsBytes();
      final prepared = await compute(prepareAndDetectReceipt, rawBytes);
      final codec = await ui.instantiateImageCodec(prepared.bakedJpegBytes);
      final frame = await codec.getNextFrame();
      if (!mounted) {
        frame.image.dispose();
        return;
      }
      setState(() {
        _prepared = prepared;
        _decodedUiImage = frame.image;
        _quad = prepared.autoCorners;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadError = e.toString();
        _isLoading = false;
      });
    }
  }

  void _rotate90() {
    if (_prepared == null) return;
    setState(() {
      _quarterTurns = (_quarterTurns + 1) % 4;
      _quad = _quad.rotateClockwise90();
      _previewCache.clear();
    });
  }

  void _resetToAutoDetected() {
    final prepared = _prepared;
    if (prepared == null) return;
    var q = prepared.autoCorners;
    for (int i = 0; i < _quarterTurns; i++) {
      q = q.rotateClockwise90();
    }
    setState(() {
      _quad = q;
      _previewCache.clear();
    });
  }

  void _selectFullImage() {
    setState(() {
      _quad = ReceiptQuad.fullImage;
      _previewCache.clear();
    });
  }

  Rect _computeImageRect(Size boxSize) {
    final prepared = _prepared!;
    final isOdd = _quarterTurns.isOdd;
    final imgW = (isOdd ? prepared.height : prepared.width).toDouble();
    final imgH = (isOdd ? prepared.width : prepared.height).toDouble();
    final aspect = imgW / imgH;

    double drawW = boxSize.width;
    double drawH = drawW / aspect;
    if (drawH > boxSize.height) {
      drawH = boxSize.height;
      drawW = drawH * aspect;
    }

    final left = (boxSize.width - drawW) * 0.5;
    final top = (boxSize.height - drawH) * 0.5;
    return Rect.fromLTWH(left, top, drawW, drawH);
  }

  Future<void> _goToPreviewAndRender(ReceiptFilterMode mode) async {
    final prepared = _prepared;
    if (prepared == null) return;

    final cached = _previewCache[mode];
    if (cached != null) {
      setState(() {
        _filterMode = mode;
        _isPreviewStep = true;
      });
      return;
    }

    setState(() {
      _filterMode = mode;
      _isProcessing = true;
    });

    try {
      final result = await compute(
        warpAndFilterReceipt,
        WarpReceiptRequest(
          bakedBytes: prepared.bakedJpegBytes,
          quad: _quad,
          quarterTurns: _quarterTurns,
          filterMode: mode,
        ),
      );
      if (!mounted) return;
      setState(() {
        _previewCache[mode] = result;
        _isPreviewStep = true;
        _isProcessing = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isProcessing = false);
    }
  }

  void _handlePanStart(DragStartDetails details, Rect imageRect) {
    final pts = _quad.points;
    int? nearest;
    double minDist = 48.0; // Hit radius generoso per uso comodo con il dito.
    for (int i = 0; i < 4; i++) {
      final screenPt = Offset(
        imageRect.left + pts[i].x * imageRect.width,
        imageRect.top + pts[i].y * imageRect.height,
      );
      final dist = (screenPt - details.localPosition).distance;
      if (dist < minDist) {
        minDist = dist;
        nearest = i;
      }
    }
    if (nearest != null) {
      setState(() => _activeHandleIndex = nearest);
    }
  }

  void _handlePanUpdate(DragUpdateDetails details, Rect imageRect) {
    final idx = _activeHandleIndex;
    if (idx == null) return;
    final nx = ((details.localPosition.dx - imageRect.left) / imageRect.width)
        .clamp(0.0, 1.0);
    final ny = ((details.localPosition.dy - imageRect.top) / imageRect.height)
        .clamp(0.0, 1.0);
    final candidate = _quad.copyWithIndex(idx, ReceiptPoint(nx, ny));
    if (candidate.isValidConvex) {
      setState(() {
        _quad = candidate;
        _previewCache.clear();
      });
    }
  }

  void _handlePanEnd(DragEndDetails details) {
    if (_activeHandleIndex != null) {
      setState(() => _activeHandleIndex = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Theme(
      data: ThemeData.dark(useMaterial3: true).copyWith(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2E7D32),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: Colors.black,
      ),
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(l10n.receiptCropTitle),
          actions: _isLoading || _loadError != null || _isPreviewStep
              ? null
              : [
                  IconButton(
                    tooltip: l10n.receiptRotateTooltip,
                    icon: const Icon(Icons.rotate_right),
                    onPressed: _isProcessing ? null : _rotate90,
                  ),
                  IconButton(
                    tooltip: l10n.receiptAutoDetectTooltip,
                    icon: const Icon(Icons.auto_fix_high),
                    onPressed: _isProcessing ? null : _resetToAutoDetected,
                  ),
                  IconButton(
                    tooltip: l10n.receiptFullImageTooltip,
                    icon: const Icon(Icons.crop_free),
                    onPressed: _isProcessing ? null : _selectFullImage,
                  ),
                ],
        ),
        body: _isLoading
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: 12),
                    Text(
                      l10n.receiptProcessing,
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              )
            : _loadError != null
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    _loadError!,
                    style: const TextStyle(color: Colors.white70),
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            : _isPreviewStep
            ? _buildPreviewBody(l10n)
            : _buildCropBody(l10n),
      ),
    );
  }

  Widget _buildCropBody(AppLocalizations l10n) {
    final prepared = _prepared!;
    final activePoint =
        _activeHandleIndex != null ? _quad.points[_activeHandleIndex!] : null;

    return SafeArea(
      child: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final boxSize = constraints.biggest;
                  final imageRect = _computeImageRect(boxSize);

                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onPanStart: (d) => _handlePanStart(d, imageRect),
                    onPanUpdate: (d) => _handlePanUpdate(d, imageRect),
                    onPanEnd: _handlePanEnd,
                    child: Stack(
                      children: [
                        Positioned.fromRect(
                          rect: imageRect,
                          child: RotatedBox(
                            quarterTurns: _quarterTurns,
                            child: Image.memory(
                              prepared.bakedJpegBytes,
                              fit: BoxFit.fill,
                              gaplessPlayback: true,
                            ),
                          ),
                        ),
                        Positioned.fill(
                          child: CustomPaint(
                            painter: _QuadCropPainter(
                              imageRect: imageRect,
                              quad: _quad,
                              activeHandleIndex: _activeHandleIndex,
                            ),
                          ),
                        ),
                        // Lente di ingrandimento (Loupe) durante il trascinamento di un angolo.
                        if (activePoint != null && _decodedUiImage != null)
                          Positioned(
                            top: 12,
                            left: activePoint.x > 0.5 ? 12 : null,
                            right: activePoint.x <= 0.5 ? 12 : null,
                            child: IgnorePointer(
                              child: Container(
                                width: 108,
                                height: 108,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: const Color(0xFF4CAF50),
                                    width: 2.5,
                                  ),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Colors.black54,
                                      blurRadius: 10,
                                    ),
                                  ],
                                ),
                                child: ClipOval(
                                  child: CustomPaint(
                                    painter: _CornerLoupePainter(
                                      image: _decodedUiImage!,
                                      normalizedPoint: activePoint,
                                      quarterTurns: _quarterTurns,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        if (_isProcessing)
                          Positioned.fill(
                            child: ColoredBox(
                              color: Colors.black54,
                              child: Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const CircularProgressIndicator(),
                                    const SizedBox(height: 12),
                                    Text(
                                      l10n.receiptProcessing,
                                      style: const TextStyle(
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            color: const Color(0xFF121212),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.receiptCropHint,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  icon: const Icon(Icons.crop),
                  label: Text(l10n.receiptApplyCrop),
                  onPressed: _isProcessing
                      ? null
                      : () => _goToPreviewAndRender(_filterMode),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewBody(AppLocalizations l10n) {
    final bytes = _previewCache[_filterMode];

    return SafeArea(
      child: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                if (bytes != null)
                  Center(
                    child: InteractiveViewer(
                      minScale: 0.8,
                      maxScale: 4.0,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Image.memory(
                          bytes,
                          fit: BoxFit.contain,
                          gaplessPlayback: true,
                        ),
                      ),
                    ),
                  ),
                if (_isProcessing)
                  const Positioned.fill(
                    child: ColoredBox(
                      color: Colors.black54,
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            color: const Color(0xFF121212),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SegmentedButton<ReceiptFilterMode>(
                  segments: [
                    ButtonSegment(
                      value: ReceiptFilterMode.original,
                      label: Text(l10n.receiptFilterOriginal),
                    ),
                    ButtonSegment(
                      value: ReceiptFilterMode.enhanced,
                      label: Text(l10n.receiptFilterEnhanced),
                    ),
                    ButtonSegment(
                      value: ReceiptFilterMode.blackAndWhite,
                      label: Text(l10n.receiptFilterBw),
                    ),
                  ],
                  selected: {_filterMode},
                  onSelectionChanged: _isProcessing
                      ? null
                      : (sel) => _goToPreviewAndRender(sel.first),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.edit_outlined),
                        label: Text(l10n.receiptAdjustCorners),
                        onPressed: _isProcessing
                            ? null
                            : () => setState(() => _isPreviewStep = false),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        icon: const Icon(Icons.check),
                        label: Text(l10n.receiptSaveCropped),
                        onPressed: _isProcessing || bytes == null
                            ? null
                            : () => Navigator.of(context).pop(bytes),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuadCropPainter extends CustomPainter {
  final Rect imageRect;
  final ReceiptQuad quad;
  final int? activeHandleIndex;

  const _QuadCropPainter({
    required this.imageRect,
    required this.quad,
    required this.activeHandleIndex,
  });

  Offset _toScreen(ReceiptPoint p) => Offset(
    imageRect.left + p.x * imageRect.width,
    imageRect.top + p.y * imageRect.height,
  );

  @override
  void paint(Canvas canvas, Size size) {
    final pts = quad.points.map(_toScreen).toList();
    final quadPath = Path()..addPolygon(pts, true);

    // Maschera scura esterna al quadrilatero
    final outerPath = Path()..addRect(Offset.zero & size);
    final dimPath = Path.combine(
      PathOperation.difference,
      outerPath,
      quadPath,
    );
    canvas.drawPath(
      dimPath,
      Paint()..color = Colors.black.withValues(alpha: 0.55),
    );

    // Griglia guida 3×3 prospettica leggera all'interno del quad
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.25)
      ..strokeWidth = 1.0;
    for (int i = 1; i <= 2; i++) {
      final t = i / 3.0;
      final top = Offset.lerp(pts[0], pts[1], t)!;
      final bottom = Offset.lerp(pts[3], pts[2], t)!;
      canvas.drawLine(top, bottom, gridPaint);

      final left = Offset.lerp(pts[0], pts[3], t)!;
      final right = Offset.lerp(pts[1], pts[2], t)!;
      canvas.drawLine(left, right, gridPaint);
    }

    // Bordo verde emerald del quadrilatero
    canvas.drawPath(
      quadPath,
      Paint()
        ..color = const Color(0xFF4CAF50)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );

    // 4 maniglie circolari sugli angoli
    for (int i = 0; i < 4; i++) {
      final isActive = i == activeHandleIndex;
      final center = pts[i];
      canvas.drawCircle(
        center,
        isActive ? 17 : 13,
        Paint()..color = Colors.white.withValues(alpha: isActive ? 0.95 : 0.85),
      );
      canvas.drawCircle(
        center,
        isActive ? 17 : 13,
        Paint()
          ..color = const Color(0xFF4CAF50)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
      canvas.drawCircle(
        center,
        4,
        Paint()..color = const Color(0xFF2E7D32),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _QuadCropPainter oldDelegate) =>
      oldDelegate.imageRect != imageRect ||
      oldDelegate.quad != quad ||
      oldDelegate.activeHandleIndex != activeHandleIndex;
}

class _CornerLoupePainter extends CustomPainter {
  final ui.Image image;
  final ReceiptPoint normalizedPoint;
  final int quarterTurns;

  const _CornerLoupePainter({
    required this.image,
    required this.normalizedPoint,
    required this.quarterTurns,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.5);
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.black);

    // Converte la coordinata normalizzata post-rotazione in coordinata sull'immagine base.
    final turns = quarterTurns % 4;
    double bx = normalizedPoint.x;
    double by = normalizedPoint.y;
    for (int i = 0; i < (4 - turns) % 4; i++) {
      final nx = by;
      final ny = 1.0 - bx;
      bx = nx;
      by = ny;
    }

    final srcW = image.width.toDouble();
    final srcH = image.height.toDouble();
    final cropSpan = math.min(srcW, srcH) * 0.14;
    final srcRect = Rect.fromCenter(
      center: Offset(bx * srcW, by * srcH),
      width: cropSpan,
      height: cropSpan,
    );

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(turns * math.pi * 0.5);
    canvas.drawImageRect(
      image,
      srcRect,
      Rect.fromCenter(
        center: Offset.zero,
        width: size.width,
        height: size.height,
      ),
      Paint()..filterQuality = FilterQuality.low,
    );
    canvas.restore();

    // Mirino a croce al centro della lente
    final crossPaint = Paint()
      ..color = const Color(0xFF4CAF50)
      ..strokeWidth = 1.8;
    canvas.drawLine(
      Offset(center.dx - 14, center.dy),
      Offset(center.dx + 14, center.dy),
      crossPaint,
    );
    canvas.drawLine(
      Offset(center.dx, center.dy - 14),
      Offset(center.dx, center.dy + 14),
      crossPaint,
    );
    canvas.drawCircle(center, 3, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _CornerLoupePainter oldDelegate) =>
      oldDelegate.image != image ||
      oldDelegate.normalizedPoint != normalizedPoint ||
      oldDelegate.quarterTurns != quarterTurns;
}
