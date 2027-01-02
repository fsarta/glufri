import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:glufri/core/l10n/app_localizations.dart';
import 'package:share_plus/share_plus.dart';

/// Apre il visualizzatore scontrino full-screen con transizione fade+scale.
Future<void> showReceiptViewer(
  BuildContext context, {
  required String imagePath,
  VoidCallback? onCrop,
}) {
  return Navigator.of(context).push<void>(
    PageRouteBuilder<void>(
      opaque: false,
      barrierColor: Colors.black,
      transitionDuration: const Duration(milliseconds: 220),
      reverseTransitionDuration: const Duration(milliseconds: 180),
      pageBuilder: (ctx, animation, secondaryAnimation) {
        return ReceiptViewerScreen(
          imagePath: imagePath,
          onCrop: onCrop,
        );
      },
      transitionsBuilder: (ctx, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.94, end: 1.0).animate(curved),
            child: child,
          ),
        );
      },
    ),
  );
}

/// Visualizzatore interattivo riutilizzabile per scontrini:
/// - Doppio tap animato centrato esattamente sul punto toccato (`1× → 2.8× → 1×`)
/// - Pinch-to-zoom fluido fino a `6×` con scorrimento libero
/// - Feedback aptico leggero
/// - Swipe-down per chiudere quando lo zoom è a `1×`
class ZoomableReceiptView extends StatefulWidget {
  final ImageProvider imageProvider;
  final TransformationController? controller;
  final ValueChanged<double>? onScaleChanged;
  final VoidCallback? onSingleTap;
  final VoidCallback? onSwipeDownDismiss;
  final double maxScale;
  final double doubleTapScale;
  final EdgeInsets padding;

  const ZoomableReceiptView({
    super.key,
    required this.imageProvider,
    this.controller,
    this.onScaleChanged,
    this.onSingleTap,
    this.onSwipeDownDismiss,
    this.maxScale = 6.0,
    this.doubleTapScale = 2.8,
    this.padding = EdgeInsets.zero,
  });

  @override
  State<ZoomableReceiptView> createState() => ZoomableReceiptViewState();
}

class ZoomableReceiptViewState extends State<ZoomableReceiptView>
    with SingleTickerProviderStateMixin {
  late final TransformationController _controller;
  late final bool _ownsController;
  late final AnimationController _animController;
  Animation<Matrix4>? _matrixAnimation;

  Offset? _doubleTapPosition;
  Size _lastViewportSize = Size.zero;

  double get currentScale => _controller.value.getMaxScaleOnAxis();

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? TransformationController();
    _controller.addListener(_notifyScale);
    _animController =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 240),
        )..addListener(() {
          final anim = _matrixAnimation;
          if (anim != null) {
            _controller.value = anim.value;
          }
        });
  }

  @override
  void dispose() {
    _controller.removeListener(_notifyScale);
    if (_ownsController) {
      _controller.dispose();
    }
    _animController.dispose();
    super.dispose();
  }

  void _notifyScale() {
    widget.onScaleChanged?.call(currentScale);
  }

  void _animateTo(Matrix4 target) {
    _matrixAnimation = Matrix4Tween(begin: _controller.value, end: target)
        .animate(
          CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic),
        );
    _animController.forward(from: 0);
  }

  /// Anima fluidamente verso una scala specifica mantenendo il centro corrente.
  void animateToScale(double targetScale) {
    final clamped = targetScale.clamp(1.0, widget.maxScale);
    if (clamped <= 1.001) {
      HapticFeedback.lightImpact();
      _animateTo(Matrix4.identity());
      return;
    }

    if (_lastViewportSize.isEmpty) {
      _animateTo(Matrix4.diagonal3Values(clamped, clamped, 1.0));
      return;
    }

    final center = Offset(
      _lastViewportSize.width * 0.5,
      _lastViewportSize.height * 0.5,
    );
    final current = _controller.value;
    final curScale = current.getMaxScaleOnAxis();
    final curTranslation = current.getTranslation();
    final sceneCenter = Offset(
      (center.dx - curTranslation.x) / curScale,
      (center.dy - curTranslation.y) / curScale,
    );

    final rawTx = center.dx - sceneCenter.dx * clamped;
    final rawTy = center.dy - sceneCenter.dy * clamped;
    final minTx = _lastViewportSize.width * (1.0 - clamped);
    final minTy = _lastViewportSize.height * (1.0 - clamped);
    final matrix = Matrix4.diagonal3Values(clamped, clamped, 1.0)
      ..setTranslationRaw(rawTx.clamp(minTx, 0.0), rawTy.clamp(minTy, 0.0), 0);
    _animateTo(matrix);
  }

  void resetZoom() => animateToScale(1.0);

  void _handleDoubleTap() {
    if (_lastViewportSize.isEmpty) return;
    HapticFeedback.selectionClick();
    if (currentScale > 1.15) {
      _animateTo(Matrix4.identity());
      return;
    }

    final focal =
        _doubleTapPosition ??
        Offset(_lastViewportSize.width * 0.5, _lastViewportSize.height * 0.5);
    final targetScale = widget.doubleTapScale.clamp(1.5, widget.maxScale);
    final rawTx = -focal.dx * (targetScale - 1.0);
    final rawTy = -focal.dy * (targetScale - 1.0);
    final minTx = _lastViewportSize.width * (1.0 - targetScale);
    final minTy = _lastViewportSize.height * (1.0 - targetScale);
    final target = Matrix4.diagonal3Values(targetScale, targetScale, 1.0)
      ..setTranslationRaw(rawTx.clamp(minTx, 0.0), rawTy.clamp(minTy, 0.0), 0);
    _animateTo(target);
  }

  void _handleInteractionEnd(ScaleEndDetails details) {
    final scale = currentScale;
    final ty = _controller.value.getTranslation().y;
    if (scale <= 1.05) {
      if (widget.onSwipeDownDismiss != null && ty > 110) {
        HapticFeedback.lightImpact();
        widget.onSwipeDownDismiss!();
        return;
      }
      if (scale < 0.99 || ty.abs() > 2 || _controller.value.getTranslation().x.abs() > 2) {
        _animateTo(Matrix4.identity());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        _lastViewportSize = constraints.biggest;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onSingleTap,
          onDoubleTapDown: (d) => _doubleTapPosition = d.localPosition,
          onDoubleTap: _handleDoubleTap,
          child: InteractiveViewer(
            transformationController: _controller,
            minScale: 0.9,
            maxScale: widget.maxScale,
            boundaryMargin: const EdgeInsets.all(96),
            clipBehavior: Clip.none,
            onInteractionEnd: _handleInteractionEnd,
            child: SizedBox(
              width: constraints.maxWidth,
              height: constraints.maxHeight,
              child: Padding(
                padding: widget.padding,
                child: Image(
                  image: widget.imageProvider,
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.medium,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Schermata full-screen dedicata alla lettura ottimizzata dello scontrino.
class ReceiptViewerScreen extends StatefulWidget {
  final String imagePath;
  final VoidCallback? onCrop;
  final ImageProvider? imageProvider;

  const ReceiptViewerScreen({
    super.key,
    required this.imagePath,
    this.onCrop,
    this.imageProvider,
  });

  @override
  State<ReceiptViewerScreen> createState() => _ReceiptViewerScreenState();
}

class _ReceiptViewerScreenState extends State<ReceiptViewerScreen> {
  final _zoomKey = GlobalKey<ZoomableReceiptViewState>();
  double _scale = 1.0;
  bool _showControls = true;

  void _toggleControls() {
    setState(() => _showControls = !_showControls);
  }

  void _zoomIn() {
    final next = (_scale * 1.5).clamp(1.0, 6.0);
    _zoomKey.currentState?.animateToScale(next);
  }

  void _zoomOut() {
    final next = (_scale / 1.5).clamp(1.0, 6.0);
    _zoomKey.currentState?.animateToScale(next);
  }

  void _resetZoom() {
    _zoomKey.currentState?.resetZoom();
  }

  Future<void> _shareReceipt() async {
    try {
      await SharePlus.instance.share(
        ShareParams(files: [XFile(widget.imagePath)]),
      );
    } catch (_) {
      // Ignora errori di condivisione piattaforme non supportate.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final canReset = _scale > 1.05;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned.fill(
            child: ZoomableReceiptView(
              key: _zoomKey,
              imageProvider:
                  widget.imageProvider ?? FileImage(File(widget.imagePath)),
              padding: const EdgeInsets.symmetric(vertical: 72, horizontal: 8),
              onScaleChanged: (scale) {
                if ((scale - _scale).abs() >= 0.02) {
                  setState(() => _scale = scale);
                }
              },
              onSingleTap: _toggleControls,
              onSwipeDownDismiss: () => Navigator.of(context).pop(),
            ),
          ),

          // Barra superiore traslucida a scomparsa
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: IgnorePointer(
              ignoring: !_showControls,
              child: AnimatedOpacity(
                opacity: _showControls ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 180),
                child: ClipRect(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                    child: Container(
                      color: Colors.black.withValues(alpha: 0.58),
                      child: SafeArea(
                        bottom: false,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 6,
                          ),
                          child: Row(
                            children: [
                              IconButton(
                                tooltip: MaterialLocalizations.of(
                                  context,
                                ).closeButtonTooltip,
                                color: Colors.white,
                                icon: const Icon(Icons.close),
                                onPressed: () => Navigator.of(context).pop(),
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  l10n.receiptTitle,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              IconButton(
                                tooltip: l10n.receiptShareTooltip,
                                color: Colors.white,
                                icon: const Icon(Icons.share_outlined),
                                onPressed: _shareReceipt,
                              ),
                              if (widget.onCrop != null)
                                IconButton(
                                  tooltip: l10n.receiptCropAction,
                                  color: Colors.white,
                                  icon: const Icon(Icons.crop),
                                  onPressed: () {
                                    Navigator.of(context).pop();
                                    widget.onCrop!();
                                  },
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Pillola controlli zoom inferiore traslucida
          Positioned(
            left: 16,
            right: 16,
            bottom: 0,
            child: IgnorePointer(
              ignoring: !_showControls,
              child: AnimatedOpacity(
                opacity: _showControls ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 180),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(28),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.62),
                                borderRadius: BorderRadius.circular(28),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.16),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    tooltip: l10n.receiptZoomOutTooltip,
                                    color: Colors.white,
                                    icon: const Icon(Icons.remove),
                                    onPressed: canReset ? _zoomOut : null,
                                  ),
                                  InkWell(
                                    borderRadius: BorderRadius.circular(14),
                                    onTap: canReset ? _resetZoom : null,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 6,
                                      ),
                                      child: Text(
                                        '${_scale.toStringAsFixed(1)}×',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontFeatures: [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: l10n.receiptZoomInTooltip,
                                    color: Colors.white,
                                    icon: const Icon(Icons.add),
                                    onPressed: _scale < 5.95 ? _zoomIn : null,
                                  ),
                                  Container(
                                    width: 1,
                                    height: 22,
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 2,
                                    ),
                                    color: Colors.white24,
                                  ),
                                  IconButton(
                                    tooltip: l10n.receiptZoomResetTooltip,
                                    color: Colors.white,
                                    icon: const Icon(Icons.fit_screen),
                                    onPressed: canReset ? _resetZoom : null,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.receiptZoomHint,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.72),
                            fontSize: 12,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
