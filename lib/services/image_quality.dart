import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:flutter/foundation.dart' show compute;

/// Image-quality routing classes from the manuscript's preprocessing stage.
enum BlurLevel {
  /// Too blurry to analyse; the user is asked to retake the photo.
  severe,

  /// Recoverable; Wiener deconvolution is applied before analysis.
  moderate,

  /// Sharp enough to go straight to CLAHE + sharpening.
  sharp,
}

class ImageQuality {
  const ImageQuality({required this.laplacianVariance, required this.level});

  /// Variance of the Laplacian of the grayscale image (higher = sharper).
  final double laplacianVariance;
  final BlurLevel level;

  /// 0..100 "how blurry" score shown to the user.
  int get blurPercent {
    final v = laplacianVariance;
    final pct = (1 - (v / ImageQualityAnalyzer.sharpThreshold)) * 100;
    return pct.clamp(0, 100).round();
  }
}

/// Variance-of-Laplacian blur assessment (manuscript Objective 4).
///
/// The image is downscaled to a fixed width so the variance is comparable
/// across camera resolutions, converted to luminance, convolved with the 3×3
/// Laplacian kernel and the variance of the response is taken.
class ImageQualityAnalyzer {
  /// Working width in pixels. Thresholds below are calibrated for this width.
  static const workingWidth = 512;

  /// Below this variance an image is treated as severely blurred.
  static const severeThreshold = 40.0;

  /// At or above this variance an image is treated as sharp.
  static const sharpThreshold = 150.0;

  static Future<ImageQuality> analyze(Uint8List bytes) =>
      compute(_analyzeSync, bytes);

  static ImageQuality analyzeSync(Uint8List bytes) => _analyzeSync(bytes);

  static BlurLevel classify(double variance) {
    if (variance < severeThreshold) return BlurLevel.severe;
    if (variance < sharpThreshold) return BlurLevel.moderate;
    return BlurLevel.sharp;
  }
}

ImageQuality _analyzeSync(Uint8List bytes) {
  final decoded = img.decodeImage(bytes);
  if (decoded == null) {
    return const ImageQuality(laplacianVariance: 0, level: BlurLevel.severe);
  }
  final resized = decoded.width > ImageQualityAnalyzer.workingWidth
      ? img.copyResize(
          decoded,
          width: ImageQualityAnalyzer.workingWidth,
          interpolation: img.Interpolation.average,
        )
      : decoded;
  final w = resized.width, h = resized.height;
  final lum = Float64List(w * h);
  for (final p in resized) {
    lum[p.y * w + p.x] = 0.299 * p.r + 0.587 * p.g + 0.114 * p.b;
  }

  double sum = 0, sumSq = 0;
  var n = 0;
  for (var y = 1; y < h - 1; y++) {
    for (var x = 1; x < w - 1; x++) {
      final i = y * w + x;
      final l = lum[i - w] + lum[i + w] + lum[i - 1] + lum[i + 1] - 4 * lum[i];
      sum += l;
      sumSq += l * l;
      n++;
    }
  }
  if (n == 0) {
    return const ImageQuality(laplacianVariance: 0, level: BlurLevel.severe);
  }
  final mean = sum / n;
  final variance = sumSq / n - mean * mean;
  return ImageQuality(
    laplacianVariance: variance,
    level: ImageQualityAnalyzer.classify(variance),
  );
}
