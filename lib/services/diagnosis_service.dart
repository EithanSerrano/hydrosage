import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;
import 'package:flutter/foundation.dart' show compute;

import '../models/scan.dart';
import 'image_quality.dart';

/// Produces a crop-health diagnosis for a leaf image.
abstract interface class DiagnosisService {
  Future<Diagnosis> diagnose({
    required Uint8List imageBytes,
    required String cropId,
    required ImageQuality quality,
  });
}

/// Calls the HydroSage FastAPI backend, which runs the full pipeline:
/// Wiener deconvolution (if needed) → CLAHE + sharpening → YOLOv11s-ECA
/// detection / feature extraction → RBF-SVM classification.
///
/// Expected contract:
///   POST {baseUrl}/diagnose   multipart: image, crop_id, blur_level
///   200 {"condition_id": "bacterial_leaf_spot", "confidence": 0.91}
class RemoteDiagnosisService implements DiagnosisService {
  RemoteDiagnosisService(this.baseUrl, {http.Client? client})
    : _client = client ?? http.Client();

  final String baseUrl;
  final http.Client _client;

  @override
  Future<Diagnosis> diagnose({
    required Uint8List imageBytes,
    required String cropId,
    required ImageQuality quality,
  }) async {
    final uri = Uri.parse(baseUrl).resolve('diagnose');
    final req = http.MultipartRequest('POST', uri)
      ..fields['crop_id'] = cropId
      ..fields['blur_level'] = quality.level.name
      ..files.add(
        http.MultipartFile.fromBytes('image', imageBytes, filename: 'leaf.jpg'),
      );
    final streamed = await _client
        .send(req)
        .timeout(const Duration(seconds: 30));
    final res = await http.Response.fromStream(streamed);
    if (res.statusCode != 200) {
      throw Exception('Server returned ${res.statusCode}');
    }
    final json = jsonDecode(res.body) as Map<String, dynamic>;
    return Diagnosis(
      conditionId: json['condition_id'] as String,
      confidence: (json['confidence'] as num).toDouble(),
      stages: _stagesFor(quality),
      source: 'HydroSage server',
    );
  }
}

/// On-device stand-in used until the trained models are available.
///
/// This is NOT the YOLOv11s-ECA + RBF-SVM classifier. It is a simple
/// colour-ratio heuristic over the leaf pixels so the app flow can be
/// exercised end to end. It recognises only three outcomes (healthy,
/// chlorosis-like yellowing, and leaf-spot-like brown lesions).
class PreviewDiagnosisService implements DiagnosisService {
  const PreviewDiagnosisService();

  @override
  Future<Diagnosis> diagnose({
    required Uint8List imageBytes,
    required String cropId,
    required ImageQuality quality,
  }) async {
    final stats = await compute(colorStats, imageBytes);
    final (id, conf) = classifyStats(stats);
    return Diagnosis(
      conditionId: id,
      confidence: conf,
      stages: _stagesFor(quality),
      source: 'On-device preview',
    );
  }

  static (String, double) classifyStats(ColorStats s) {
    if (s.plantPixels == 0) return ('healthy', 0.4);
    if (s.brownRatio > 0.03) {
      return ('bacterial_leaf_spot', (0.65 + s.brownRatio * 3).clamp(0, 0.95));
    }
    if (s.yellowRatio > 0.15) {
      return ('chlorosis', (0.55 + s.yellowRatio).clamp(0, 0.95));
    }
    return ('healthy', (0.6 + s.greenRatio / 3).clamp(0, 0.95));
  }
}

class ColorStats {
  const ColorStats(
    this.plantPixels,
    this.greenRatio,
    this.yellowRatio,
    this.brownRatio,
  );
  final int plantPixels;
  final double greenRatio;
  final double yellowRatio;
  final double brownRatio;

  @override
  String toString() =>
      'ColorStats(plant=$plantPixels, green=${greenRatio.toStringAsFixed(3)}, '
      'yellow=${yellowRatio.toStringAsFixed(3)}, '
      'brown=${brownRatio.toStringAsFixed(3)})';
}

ColorStats colorStats(Uint8List bytes) {
  final decoded = img.decodeImage(bytes);
  if (decoded == null) return const ColorStats(0, 0, 0, 0);
  final small = img.copyResize(decoded, width: 160);
  var plant = 0, green = 0, yellow = 0, brown = 0;
  for (final p in small) {
    final r = p.r / 255, g = p.g / 255, b = p.b / 255;
    final maxC = [r, g, b].reduce((a, c) => a > c ? a : c);
    final minC = [r, g, b].reduce((a, c) => a < c ? a : c);
    final v = maxC, d = maxC - minC;
    final s = maxC == 0 ? 0.0 : d / maxC;
    double hue;
    if (d == 0) {
      hue = 0;
    } else if (maxC == r) {
      hue = 60 * (((g - b) / d) % 6);
    } else if (maxC == g) {
      hue = 60 * (((b - r) / d) + 2);
    } else {
      hue = 60 * (((r - g) / d) + 4);
    }
    if (hue < 0) hue += 360;

    if (hue >= 75 && hue <= 170 && s > 0.15 && v > 0.2) {
      plant++;
      green++;
    } else if (hue >= 45 && hue < 75 && s > 0.3 && v > 0.45) {
      plant++;
      yellow++;
    } else if (hue >= 5 && hue < 45 && s > 0.2 && v > 0.12 && v < 0.65) {
      plant++;
      brown++;
    }
  }
  if (plant == 0) return const ColorStats(0, 0, 0, 0);
  return ColorStats(plant, green / plant, yellow / plant, brown / plant);
}

List<PipelineStage> _stagesFor(ImageQuality q) => [
  PipelineStage.qualityCheck,
  if (q.level == BlurLevel.moderate) PipelineStage.blurRestoration,
  PipelineStage.preprocessing,
  PipelineStage.regionDetection,
  PipelineStage.featureExtraction,
  PipelineStage.classification,
  PipelineStage.guideline,
];
