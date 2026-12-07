import 'dart:typed_data';

import '../services/image_quality.dart';

/// Stages of the HydroSage visual-diagnostics pipeline (manuscript Fig. 15).
enum PipelineStage {
  qualityCheck('Image quality (Variance of Laplacian)'),
  blurRestoration('Blur restoration (Wiener deconvolution)'),
  preprocessing('Preprocessing (CLAHE + sharpening)'),
  regionDetection('Region detection (YOLOv11s + ECA)'),
  featureExtraction('Visual feature extraction'),
  classification('Crop-health classification (RBF-SVM)'),
  guideline('Diagnosis & treatment guideline');

  const PipelineStage(this.label);
  final String label;
}

class Diagnosis {
  const Diagnosis({
    required this.conditionId,
    required this.confidence,
    required this.stages,
    required this.source,
  });

  final String conditionId;

  /// 0..1
  final double confidence;
  final List<PipelineStage> stages;

  /// Which engine produced this result, e.g. "server" or "on-device preview".
  final String source;
}

class Scan {
  Scan({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.cropId,
    required this.diagnosis,
    this.imageBytes,
    this.imageAsset,
    this.quality,
  }) : assert(imageBytes != null || imageAsset != null);

  final String id;
  String name;
  final DateTime createdAt;
  final String cropId;
  final Diagnosis diagnosis;
  final Uint8List? imageBytes;
  final String? imageAsset;
  final ImageQuality? quality;
}
