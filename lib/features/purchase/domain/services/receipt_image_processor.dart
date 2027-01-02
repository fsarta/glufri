import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

/// Modalità filtro stile scanner documenti per migliorare la leggibilità dello scontrino.
enum ReceiptFilterMode { original, enhanced, blackAndWhite }

/// Punto normalizzato in coordinate `[0.0..1.0]` rispetto all'immagine.
class ReceiptPoint {
  final double x;
  final double y;

  const ReceiptPoint(this.x, this.y);

  ReceiptPoint clamped() =>
      ReceiptPoint(x.clamp(0.0, 1.0), y.clamp(0.0, 1.0));

  ReceiptPoint operator +(ReceiptPoint other) =>
      ReceiptPoint(x + other.x, y + other.y);

  ReceiptPoint operator -(ReceiptPoint other) =>
      ReceiptPoint(x - other.x, y - other.y);

  double distanceTo(ReceiptPoint other) {
    final dx = x - other.x;
    final dy = y - other.y;
    return math.sqrt(dx * dx + dy * dy);
  }
}

/// Quadrilatero normalizzato definito in ordine orario: TL, TR, BR, BL.
class ReceiptQuad {
  final ReceiptPoint topLeft;
  final ReceiptPoint topRight;
  final ReceiptPoint bottomRight;
  final ReceiptPoint bottomLeft;

  const ReceiptQuad({
    required this.topLeft,
    required this.topRight,
    required this.bottomRight,
    required this.bottomLeft,
  });

  static const ReceiptQuad defaultInset = ReceiptQuad(
    topLeft: ReceiptPoint(0.08, 0.08),
    topRight: ReceiptPoint(0.92, 0.08),
    bottomRight: ReceiptPoint(0.92, 0.92),
    bottomLeft: ReceiptPoint(0.08, 0.92),
  );

  static const ReceiptQuad fullImage = ReceiptQuad(
    topLeft: ReceiptPoint(0.0, 0.0),
    topRight: ReceiptPoint(1.0, 0.0),
    bottomRight: ReceiptPoint(1.0, 1.0),
    bottomLeft: ReceiptPoint(0.0, 1.0),
  );

  List<ReceiptPoint> get points => [
    topLeft,
    topRight,
    bottomRight,
    bottomLeft,
  ];

  ReceiptQuad copyWithIndex(int index, ReceiptPoint point) {
    final clamped = point.clamped();
    return switch (index) {
      0 => ReceiptQuad(
        topLeft: clamped,
        topRight: topRight,
        bottomRight: bottomRight,
        bottomLeft: bottomLeft,
      ),
      1 => ReceiptQuad(
        topLeft: topLeft,
        topRight: clamped,
        bottomRight: bottomRight,
        bottomLeft: bottomLeft,
      ),
      2 => ReceiptQuad(
        topLeft: topLeft,
        topRight: topRight,
        bottomRight: clamped,
        bottomLeft: bottomLeft,
      ),
      _ => ReceiptQuad(
        topLeft: topLeft,
        topRight: topRight,
        bottomRight: bottomRight,
        bottomLeft: clamped,
      ),
    };
  }

  /// Ruota il quadrilatero di 90° in senso orario mantenendo l'ordine `(tl, tr, br, bl)`.
  ReceiptQuad rotateClockwise90() {
    ReceiptPoint rot(ReceiptPoint pt) => ReceiptPoint(1.0 - pt.y, pt.x);
    return orderCorners([
      rot(topLeft),
      rot(topRight),
      rot(bottomRight),
      rot(bottomLeft),
    ]);
  }

  /// Area calcolata con la formula di Gauss (Shoelace) in coordinate normalizzate.
  double get area {
    final pts = points;
    double sum = 0.0;
    for (int i = 0; i < 4; i++) {
      final a = pts[i];
      final b = pts[(i + 1) % 4];
      sum += a.x * b.y - b.x * a.y;
    }
    return sum.abs() * 0.5;
  }

  /// Verifica che il quadrilatero sia convesso e abbia area/lati validi.
  bool get isValidConvex {
    if (area < 0.03) return false;
    final pts = points;
    int sign = 0;
    for (int i = 0; i < 4; i++) {
      final a = pts[i];
      final b = pts[(i + 1) % 4];
      final c = pts[(i + 2) % 4];
      final cross = (b.x - a.x) * (c.y - b.y) - (b.y - a.y) * (c.x - b.x);
      if (cross.abs() < 1e-6) return false;
      final currentSign = cross > 0 ? 1 : -1;
      if (sign == 0) {
        sign = currentSign;
      } else if (sign != currentSign) {
        return false;
      }
    }
    return true;
  }

  /// Ordina 4 punti qualsiasi in senso orario: Top-Left, Top-Right, Bottom-Right, Bottom-Left.
  static ReceiptQuad orderCorners(List<ReceiptPoint> pts) {
    final cx = pts.fold<double>(0.0, (s, p) => s + p.x) / pts.length;
    final cy = pts.fold<double>(0.0, (s, p) => s + p.y) / pts.length;
    final sorted = List<ReceiptPoint>.from(pts)
      ..sort((a, b) {
        final angA = math.atan2(a.y - cy, a.x - cx);
        final angB = math.atan2(b.y - cy, b.x - cx);
        return angA.compareTo(angB);
      });

    // Trova l'indice del vertice Top-Left (minimo x + y)
    int tlIndex = 0;
    double bestSum = double.infinity;
    for (int i = 0; i < 4; i++) {
      final s = sorted[i].x + sorted[i].y;
      if (s < bestSum) {
        bestSum = s;
        tlIndex = i;
      }
    }

    return ReceiptQuad(
      topLeft: sorted[tlIndex].clamped(),
      topRight: sorted[(tlIndex + 1) % 4].clamped(),
      bottomRight: sorted[(tlIndex + 2) % 4].clamped(),
      bottomLeft: sorted[(tlIndex + 3) % 4].clamped(),
    );
  }
}

/// Risultato della preparazione iniziale dell'immagine (orientamento EXIF fissato + angoli auto).
class PreparedReceiptImage {
  final Uint8List bakedJpegBytes;
  final int width;
  final int height;
  final ReceiptQuad autoCorners;

  const PreparedReceiptImage({
    required this.bakedJpegBytes,
    required this.width,
    required this.height,
    required this.autoCorners,
  });
}

/// Richiesta serializzabile per eseguire warp prospettico + filtro in `compute()`.
class WarpReceiptRequest {
  final Uint8List bakedBytes;
  final ReceiptQuad quad;
  final int quarterTurns;
  final ReceiptFilterMode filterMode;

  const WarpReceiptRequest({
    required this.bakedBytes,
    required this.quad,
    required this.quarterTurns,
    required this.filterMode,
  });
}

/// Decodifica l'immagine, normalizza l'orientamento EXIF, limita il lato lungo a 2000px
/// e rileva automaticamente i 4 angoli dello scontrino.
PreparedReceiptImage prepareAndDetectReceipt(Uint8List rawBytes) {
  final decoded = img.decodeImage(rawBytes);
  if (decoded == null) {
    throw const FormatException('Impossibile decodificare l\'immagine dello scontrino.');
  }

  var baked = img.bakeOrientation(decoded);
  const maxWorkSide = 2000;
  if (baked.width > maxWorkSide || baked.height > maxWorkSide) {
    if (baked.width >= baked.height) {
      baked = img.copyResize(
        baked,
        width: maxWorkSide,
        interpolation: img.Interpolation.linear,
      );
    } else {
      baked = img.copyResize(
        baked,
        height: maxWorkSide,
        interpolation: img.Interpolation.linear,
      );
    }
  }

  final detected = detectReceiptCornersFromImage(baked);
  final encoded = Uint8List.fromList(img.encodeJpg(baked, quality: 90));

  return PreparedReceiptImage(
    bakedJpegBytes: encoded,
    width: baked.width,
    height: baked.height,
    autoCorners: detected,
  );
}

/// Rileva i 4 angoli dello scontrino su un'immagine già orientata.
/// Funziona offline in Dart puro:
/// 1. Strategia principale: segmentazione luminosità carta rispetto allo sfondo +
///    componente connessa più grande + convex hull (Andrew's monotone chain).
/// 2. Fallback: magnitudine gradiente Sobel per foto su sfondo chiaro.
ReceiptQuad detectReceiptCornersFromImage(img.Image baked) {
  const maxDetectSide = 280;
  final scale =
      math.max(baked.width, baked.height) > maxDetectSide
          ? maxDetectSide / math.max(baked.width, baked.height)
          : 1.0;
  final w = math.max(16, (baked.width * scale).round());
  final h = math.max(16, (baked.height * scale).round());
  final small = img.copyResize(
    baked,
    width: w,
    height: h,
    interpolation: img.Interpolation.average,
  );

  // Calcola mappa di luminanza [0..255]
  final lum = Uint8List(w * h);
  for (int y = 0; y < h; y++) {
    for (int x = 0; x < w; x++) {
      final px = small.getPixel(x, y);
      lum[y * w + x] =
          (0.299 * px.r + 0.587 * px.g + 0.114 * px.b).round().clamp(0, 255);
    }
  }

  // Campiona bordo esterno (5%) vs area interna per decidere se la carta è più chiara dello sfondo.
  final borderSamples = <int>[];
  final innerSamples = <int>[];
  final bx = math.max(2, (w * 0.05).round());
  final by = math.max(2, (h * 0.05).round());
  for (int y = 0; y < h; y++) {
    for (int x = 0; x < w; x++) {
      final v = lum[y * w + x];
      if (x < bx || x >= w - bx || y < by || y >= h - by) {
        borderSamples.add(v);
      } else {
        innerSamples.add(v);
      }
    }
  }
  borderSamples.sort();
  innerSamples.sort();

  final borderMedian =
      borderSamples.isEmpty ? 0 : borderSamples[borderSamples.length ~/ 2];
  final innerP80 =
      innerSamples.isEmpty
          ? 255
          : innerSamples[(innerSamples.length * 0.80).floor()];
  final contrastDiff = innerP80 - borderMedian;

  Uint8List mask;
  if (contrastDiff >= 15) {
    // Scontrino chiaro su sfondo più scuro (caso più comune su tavolo/cassa).
    final threshold = (borderMedian + contrastDiff * 0.45).round().clamp(40, 235);
    mask = Uint8List(w * h);
    for (int i = 0; i < lum.length; i++) {
      if (lum[i] >= threshold) mask[i] = 1;
    }
  } else {
    // Fallback Sobel per scontrini su superfici chiare con basso contrasto di luminanza.
    mask = Uint8List(w * h);
    final mags = <int>[];
    final grad = Float32List(w * h);
    for (int y = 1; y < h - 1; y++) {
      for (int x = 1; x < w - 1; x++) {
        final gx =
            -lum[(y - 1) * w + (x - 1)] +
            lum[(y - 1) * w + (x + 1)] -
            2 * lum[y * w + (x - 1)] +
            2 * lum[y * w + (x + 1)] -
            lum[(y + 1) * w + (x - 1)] +
            lum[(y + 1) * w + (x + 1)];
        final gy =
            -lum[(y - 1) * w + (x - 1)] -
            2 * lum[(y - 1) * w + x] -
            lum[(y - 1) * w + (x + 1)] +
            lum[(y + 1) * w + (x - 1)] +
            2 * lum[(y + 1) * w + x] +
            lum[(y + 1) * w + (x + 1)];
        final m = math.sqrt((gx * gx + gy * gy).toDouble());
        grad[y * w + x] = m;
        if (m > 0) mags.add(m.round());
      }
    }
    if (mags.isEmpty) return ReceiptQuad.defaultInset;
    mags.sort();
    final edgeThr = math.max(35.0, mags[(mags.length * 0.90).floor()].toDouble());
    for (int i = 0; i < grad.length; i++) {
      if (grad[i] >= edgeThr) mask[i] = 1;
    }
  }

  // Trova la componente connessa più grande (4-connessa) se usiamo maschera di area.
  List<math.Point<int>> contourPoints;
  if (contrastDiff >= 15) {
    final visited = Uint8List(w * h);
    final stack = <int>[];
    List<int> bestComponent = const [];

    for (int start = 0; start < w * h; start++) {
      if (mask[start] == 0 || visited[start] == 1) continue;
      stack.clear();
      stack.add(start);
      visited[start] = 1;
      final comp = <int>[];

      while (stack.isNotEmpty) {
        final cur = stack.removeLast();
        comp.add(cur);
        final cx = cur % w;
        final cy = cur ~/ w;
        if (cx > 0) {
          final n = cur - 1;
          if (mask[n] == 1 && visited[n] == 0) {
            visited[n] = 1;
            stack.add(n);
          }
        }
        if (cx < w - 1) {
          final n = cur + 1;
          if (mask[n] == 1 && visited[n] == 0) {
            visited[n] = 1;
            stack.add(n);
          }
        }
        if (cy > 0) {
          final n = cur - w;
          if (mask[n] == 1 && visited[n] == 0) {
            visited[n] = 1;
            stack.add(n);
          }
        }
        if (cy < h - 1) {
          final n = cur + w;
          if (mask[n] == 1 && visited[n] == 0) {
            visited[n] = 1;
            stack.add(n);
          }
        }
      }

      if (comp.length > bestComponent.length) {
        bestComponent = comp;
      }
    }

    if (bestComponent.length < (w * h * 0.05)) {
      return ReceiptQuad.defaultInset;
    }

    // Estrae solo i punti di bordo della componente più grande per velocizzare l'inviluppo convesso.
    contourPoints = <math.Point<int>>[];
    for (final idx in bestComponent) {
      final x = idx % w;
      final y = idx ~/ w;
      final isEdge =
          x == 0 ||
          x == w - 1 ||
          y == 0 ||
          y == h - 1 ||
          mask[idx - 1] == 0 ||
          mask[idx + 1] == 0 ||
          mask[idx - w] == 0 ||
          mask[idx + w] == 0;
      if (isEdge) contourPoints.add(math.Point(x, y));
    }
  } else {
    contourPoints = <math.Point<int>>[];
    for (int y = 0; y < h; y++) {
      for (int x = 0; x < w; x++) {
        if (mask[y * w + x] == 1) contourPoints.add(math.Point(x, y));
      }
    }
  }

  if (contourPoints.length < 4) return ReceiptQuad.defaultInset;

  final hull = _convexHull(contourPoints);
  if (hull.length < 4) return ReceiptQuad.defaultInset;

  // Estrae i 4 angoli estremi dall'inviluppo convesso.
  math.Point<int> tl = hull.first;
  math.Point<int> tr = hull.first;
  math.Point<int> br = hull.first;
  math.Point<int> bl = hull.first;
  int minSum = tl.x + tl.y;
  int maxSum = minSum;
  int minDiff = tl.x - tl.y;
  int maxDiff = minDiff;

  for (final pt in hull) {
    final sum = pt.x + pt.y;
    final diff = pt.x - pt.y;
    if (sum < minSum) {
      minSum = sum;
      tl = pt;
    }
    if (sum > maxSum) {
      maxSum = sum;
      br = pt;
    }
    if (diff > maxDiff) {
      maxDiff = diff;
      tr = pt;
    }
    if (diff < minDiff) {
      minDiff = diff;
      bl = pt;
    }
  }

  final quad = ReceiptQuad(
    topLeft: ReceiptPoint(tl.x / (w - 1), tl.y / (h - 1)).clamped(),
    topRight: ReceiptPoint(tr.x / (w - 1), tr.y / (h - 1)).clamped(),
    bottomRight: ReceiptPoint(br.x / (w - 1), br.y / (h - 1)).clamped(),
    bottomLeft: ReceiptPoint(bl.x / (w - 1), bl.y / (h - 1)).clamped(),
  );

  final area = quad.area;
  final topW = quad.topLeft.distanceTo(quad.topRight);
  final bottomW = quad.bottomLeft.distanceTo(quad.bottomRight);
  final leftH = quad.topLeft.distanceTo(quad.bottomLeft);
  final rightH = quad.topRight.distanceTo(quad.bottomRight);

  if (!quad.isValidConvex ||
      area < 0.08 ||
      area > 0.96 ||
      math.min(topW, bottomW) < 0.12 ||
      math.min(leftH, rightH) < 0.12) {
    return ReceiptQuad.defaultInset;
  }

  return quad;
}

/// Andrew's monotone chain per calcolare l'inviluppo convesso in O(n log n).
List<math.Point<int>> _convexHull(List<math.Point<int>> points) {
  final pts = List<math.Point<int>>.from(points)
    ..sort((a, b) => a.x == b.x ? a.y.compareTo(b.y) : a.x.compareTo(b.x));

  int cross(math.Point<int> o, math.Point<int> a, math.Point<int> b) =>
      (a.x - o.x) * (b.y - o.y) - (a.y - o.y) * (b.x - o.x);

  final lower = <math.Point<int>>[];
  for (final p in pts) {
    while (lower.length >= 2 &&
        cross(lower[lower.length - 2], lower.last, p) <= 0) {
      lower.removeLast();
    }
    lower.add(p);
  }

  final upper = <math.Point<int>>[];
  for (int i = pts.length - 1; i >= 0; i--) {
    final p = pts[i];
    while (upper.length >= 2 &&
        cross(upper[upper.length - 2], upper.last, p) <= 0) {
      upper.removeLast();
    }
    upper.add(p);
  }

  lower.removeLast();
  upper.removeLast();
  return [...lower, ...upper];
}

/// Risolve la matrice omografica 3×3 (`[h0..h7, 1.0]`) che mappa `dstPts` in `srcPts`
/// tramite eliminazione di Gauss con pivoting parziale su sistema 8×8.
List<double>? solveHomography(
  List<ReceiptPoint> dstPts,
  List<ReceiptPoint> srcPts,
) {
  if (dstPts.length != 4 || srcPts.length != 4) return null;

  final a = List.generate(8, (_) => List<double>.filled(9, 0.0));
  for (int i = 0; i < 4; i++) {
    final x = dstPts[i].x;
    final y = dstPts[i].y;
    final u = srcPts[i].x;
    final v = srcPts[i].y;

    final r0 = i * 2;
    a[r0][0] = x;
    a[r0][1] = y;
    a[r0][2] = 1.0;
    a[r0][6] = -u * x;
    a[r0][7] = -u * y;
    a[r0][8] = u;

    final r1 = r0 + 1;
    a[r1][3] = x;
    a[r1][4] = y;
    a[r1][5] = 1.0;
    a[r1][6] = -v * x;
    a[r1][7] = -v * y;
    a[r1][8] = v;
  }

  // Eliminazione di Gauss con pivoting parziale
  for (int col = 0; col < 8; col++) {
    int pivot = col;
    double maxAbs = a[col][col].abs();
    for (int row = col + 1; row < 8; row++) {
      final val = a[row][col].abs();
      if (val > maxAbs) {
        maxAbs = val;
        pivot = row;
      }
    }
    if (maxAbs < 1e-12) return null;

    if (pivot != col) {
      final tmp = a[col];
      a[col] = a[pivot];
      a[pivot] = tmp;
    }

    final diag = a[col][col];
    for (int j = col; j <= 8; j++) {
      a[col][j] /= diag;
    }
    for (int row = 0; row < 8; row++) {
      if (row == col) continue;
      final factor = a[row][col];
      for (int j = col; j <= 8; j++) {
        a[row][j] -= factor * a[col][j];
      }
    }
  }

  return [
    a[0][8],
    a[1][8],
    a[2][8],
    a[3][8],
    a[4][8],
    a[5][8],
    a[6][8],
    a[7][8],
    1.0,
  ];
}

/// Applica rotazione, raddrizzamento prospettico (interpolazione bilineare) e filtro scelto.
Uint8List warpAndFilterReceipt(WarpReceiptRequest req) {
  var src = img.decodeImage(req.bakedBytes);
  if (src == null) {
    throw const FormatException('Impossibile decodificare l\'immagine sorgente.');
  }

  final turns = req.quarterTurns % 4;
  if (turns != 0) {
    src = img.copyRotate(src, angle: turns * 90);
  }

  final sw = src.width.toDouble();
  final sh = src.height.toDouble();
  final srcPts = [
    ReceiptPoint(req.quad.topLeft.x * (sw - 1), req.quad.topLeft.y * (sh - 1)),
    ReceiptPoint(
      req.quad.topRight.x * (sw - 1),
      req.quad.topRight.y * (sh - 1),
    ),
    ReceiptPoint(
      req.quad.bottomRight.x * (sw - 1),
      req.quad.bottomRight.y * (sh - 1),
    ),
    ReceiptPoint(
      req.quad.bottomLeft.x * (sw - 1),
      req.quad.bottomLeft.y * (sh - 1),
    ),
  ];

  final widthTop = srcPts[0].distanceTo(srcPts[1]);
  final widthBottom = srcPts[3].distanceTo(srcPts[2]);
  final heightLeft = srcPts[0].distanceTo(srcPts[3]);
  final heightRight = srcPts[1].distanceTo(srcPts[2]);

  double outWDouble = math.max(widthTop, widthBottom);
  double outHDouble = math.max(heightLeft, heightRight);
  if (outWDouble < 16 || outHDouble < 16) {
    outWDouble = sw;
    outHDouble = sh;
  }

  const maxOutputSide = 1600.0;
  if (outWDouble > maxOutputSide || outHDouble > maxOutputSide) {
    final factor = maxOutputSide / math.max(outWDouble, outHDouble);
    outWDouble *= factor;
    outHDouble *= factor;
  }

  final outW = math.max(16, outWDouble.round());
  final outH = math.max(16, outHDouble.round());

  final dstPts = [
    const ReceiptPoint(0, 0),
    ReceiptPoint((outW - 1).toDouble(), 0),
    ReceiptPoint((outW - 1).toDouble(), (outH - 1).toDouble()),
    ReceiptPoint(0, (outH - 1).toDouble()),
  ];

  final h = solveHomography(dstPts, srcPts);
  final out = img.Image(width: outW, height: outH);

  if (h == null) {
    final fallback = img.copyResize(src, width: outW, height: outH);
    _applyFilter(fallback, req.filterMode);
    return Uint8List.fromList(img.encodeJpg(fallback, quality: 85));
  }

  final maxX = src.width - 1;
  final maxY = src.height - 1;

  for (int y = 0; y < outH; y++) {
    for (int x = 0; x < outW; x++) {
      final denom = h[6] * x + h[7] * y + h[8];
      if (denom.abs() < 1e-8) continue;
      final sx = ((h[0] * x + h[1] * y + h[2]) / denom).clamp(0.0, maxX.toDouble());
      final sy = ((h[3] * x + h[4] * y + h[5]) / denom).clamp(0.0, maxY.toDouble());

      final x0 = sx.floor();
      final y0 = sy.floor();
      final x1 = math.min(x0 + 1, maxX);
      final y1 = math.min(y0 + 1, maxY);
      final fx = sx - x0;
      final fy = sy - y0;

      final p00 = src.getPixel(x0, y0);
      final p10 = src.getPixel(x1, y0);
      final p01 = src.getPixel(x0, y1);
      final p11 = src.getPixel(x1, y1);

      final w00 = (1.0 - fx) * (1.0 - fy);
      final w10 = fx * (1.0 - fy);
      final w01 = (1.0 - fx) * fy;
      final w11 = fx * fy;

      final r = (p00.r * w00 + p10.r * w10 + p01.r * w01 + p11.r * w11).round();
      final g = (p00.g * w00 + p10.g * w10 + p01.g * w01 + p11.g * w11).round();
      final b = (p00.b * w00 + p10.b * w10 + p01.b * w01 + p11.b * w11).round();

      out.setPixelRgb(x, y, r, g, b);
    }
  }

  _applyFilter(out, req.filterMode);
  return Uint8List.fromList(img.encodeJpg(out, quality: 85));
}

void _applyFilter(img.Image image, ReceiptFilterMode mode) {
  switch (mode) {
    case ReceiptFilterMode.original:
      return;
    case ReceiptFilterMode.enhanced:
      // Contrasto potenziato e schiarimento dello sfondo mantenendo i colori.
      for (int y = 0; y < image.height; y++) {
        for (int x = 0; x < image.width; x++) {
          final px = image.getPixel(x, y);
          int adj(num c) {
            final norm = (c - 128) * 1.28 + 144;
            return norm.round().clamp(0, 255);
          }

          image.setPixelRgb(x, y, adj(px.r), adj(px.g), adj(px.b));
        }
      }
      return;
    case ReceiptFilterMode.blackAndWhite:
      // Sogliatura locale adattiva O(W×H) tramite integral image (summed-area table).
      final w = image.width;
      final h = image.height;
      final lum = Uint8List(w * h);
      final stride = w + 1;
      final sat = Float64List((w + 1) * (h + 1));

      for (int y = 0; y < h; y++) {
        double rowSum = 0;
        for (int x = 0; x < w; x++) {
          final px = image.getPixel(x, y);
          final l = (0.299 * px.r + 0.587 * px.g + 0.114 * px.b)
              .round()
              .clamp(0, 255);
          lum[y * w + x] = l;
          rowSum += l;
          sat[(y + 1) * stride + (x + 1)] =
              sat[y * stride + (x + 1)] + rowSum;
        }
      }

      const radius = 15; // Finestra 31x31 px
      for (int y = 0; y < h; y++) {
        final y0 = math.max(0, y - radius);
        final y1 = math.min(h - 1, y + radius);
        for (int x = 0; x < w; x++) {
          final x0 = math.max(0, x - radius);
          final x1 = math.min(w - 1, x + radius);
          final area = (x1 - x0 + 1) * (y1 - y0 + 1);
          final sum =
              sat[(y1 + 1) * stride + (x1 + 1)] -
              sat[y0 * stride + (x1 + 1)] -
              sat[(y1 + 1) * stride + x0] +
              sat[y0 * stride + x0];
          final localMean = sum / area;
          final val = lum[y * w + x] < (localMean - 10) ? 20 : 255;
          image.setPixelRgb(x, y, val, val, val);
        }
      }
      return;
  }
}

/// Metadati salvati accanto allo scontrino per consentire un editing non-distruttivo.
class ReceiptCropMetadata {
  final ReceiptQuad quad;
  final int quarterTurns;
  final ReceiptFilterMode filterMode;

  const ReceiptCropMetadata({
    required this.quad,
    required this.quarterTurns,
    required this.filterMode,
  });

  Map<String, dynamic> toJson() {
    return {
      'quad': [
        for (final pt in quad.points) {'x': pt.x, 'y': pt.y},
      ],
      'quarterTurns': quarterTurns,
      'filterMode': filterMode.name,
    };
  }

  factory ReceiptCropMetadata.fromJson(Map<String, dynamic> json) {
    final rawQuad = json['quad'];
    ReceiptQuad quad = ReceiptQuad.defaultInset;
    if (rawQuad is List && rawQuad.length == 4) {
      final pts = <ReceiptPoint>[];
      for (final item in rawQuad) {
        if (item is Map<String, dynamic>) {
          final x = (item['x'] as num?)?.toDouble();
          final y = (item['y'] as num?)?.toDouble();
          if (x != null && y != null) pts.add(ReceiptPoint(x, y));
        }
      }
      if (pts.length == 4) {
        quad = ReceiptQuad(
          topLeft: pts[0],
          topRight: pts[1],
          bottomRight: pts[2],
          bottomLeft: pts[3],
        );
      }
    }

    final filterName = json['filterMode'] as String?;
    final mode = ReceiptFilterMode.values.firstWhere(
      (m) => m.name == filterName,
      orElse: () => ReceiptFilterMode.original,
    );

    return ReceiptCropMetadata(
      quad: quad,
      quarterTurns: (json['quarterTurns'] as num?)?.toInt() ?? 0,
      filterMode: mode,
    );
  }
}

/// Risultato restituito da `ReceiptCropScreen`.
class ReceiptCropResult {
  final Uint8List croppedBytes;
  final Uint8List originalBakedBytes;
  final ReceiptQuad quad;
  final int quarterTurns;
  final ReceiptFilterMode filterMode;
  final bool saveOriginalBackup;

  const ReceiptCropResult({
    required this.croppedBytes,
    required this.originalBakedBytes,
    required this.quad,
    required this.quarterTurns,
    required this.filterMode,
    this.saveOriginalBackup = true,
  });
}

/// Percorso della copia originale intatta associata a uno scontrino ritagliato.
String receiptOriginalPathFor(String receiptPath) {
  final ext = p.extension(receiptPath);
  if (ext.isEmpty) return '${receiptPath}_orig.jpg';
  return '${receiptPath.substring(0, receiptPath.length - ext.length)}_orig$ext';
}

/// Percorso del file metadati JSON associato a uno scontrino ritagliato.
String receiptMetadataPathFor(String receiptPath) {
  final ext = p.extension(receiptPath);
  if (ext.isEmpty) return '$receiptPath.meta.json';
  return '${receiptPath.substring(0, receiptPath.length - ext.length)}.meta.json';
}

/// Carica i metadati di ritaglio se presenti (null per scontrini legacy).
Future<ReceiptCropMetadata?> loadReceiptMetadata(String receiptPath) async {
  try {
    final file = File(receiptMetadataPathFor(receiptPath));
    if (!file.existsSync()) return null;
    final decoded = json.decode(await file.readAsString());
    if (decoded is! Map<String, dynamic>) return null;
    return ReceiptCropMetadata.fromJson(decoded);
  } catch (_) {
    return null;
  }
}

/// Salva i byte JPEG dello scontrino nella cartella documenti locale dell'app.
Future<String> saveReceiptJpegBytes(Uint8List bytes) async {
  final appDir = await getApplicationDocumentsDirectory();
  final receiptsDir = Directory(p.join(appDir.path, 'receipts'));
  if (!receiptsDir.existsSync()) {
    await receiptsDir.create(recursive: true);
  }
  final savedPath = p.join(receiptsDir.path, '${const Uuid().v4()}.jpg');
  await File(savedPath).writeAsBytes(bytes, flush: true);
  return savedPath;
}

/// Salva in modo non-distruttivo scontrino ritagliato, copia originale intatta
/// (se disponibile) e metadati JSON con un nuovo UUID (cache-busting immediato).
Future<String> saveReceiptCropResult(
  ReceiptCropResult result, {
  Directory? targetDirectory,
}) async {
  final dir =
      targetDirectory ??
      Directory(
        p.join((await getApplicationDocumentsDirectory()).path, 'receipts'),
      );
  if (!dir.existsSync()) {
    await dir.create(recursive: true);
  }

  final savedPath = p.join(dir.path, '${const Uuid().v4()}.jpg');
  await File(savedPath).writeAsBytes(result.croppedBytes, flush: true);

  if (result.saveOriginalBackup) {
    await File(
      receiptOriginalPathFor(savedPath),
    ).writeAsBytes(result.originalBakedBytes, flush: true);
  }

  final meta = ReceiptCropMetadata(
    quad: result.quad,
    quarterTurns: result.quarterTurns,
    filterMode: result.filterMode,
  );
  await File(
    receiptMetadataPathFor(savedPath),
  ).writeAsString(json.encode(meta.toJson()), flush: true);

  return savedPath;
}

/// Elimina in sicurezza scontrino, copia originale e metadati JSON associati.
Future<void> deleteReceiptFiles(String? receiptPath) async {
  if (receiptPath == null || receiptPath.isEmpty) return;
  for (final path in [
    receiptPath,
    receiptOriginalPathFor(receiptPath),
    receiptMetadataPathFor(receiptPath),
  ]) {
    try {
      final f = File(path);
      if (f.existsSync()) await f.delete();
    } catch (_) {
      // Ignora errori di rimozione file locali.
    }
  }
}
