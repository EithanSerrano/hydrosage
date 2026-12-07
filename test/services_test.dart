import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:hydrosage/services/diagnosis_service.dart';
import 'package:hydrosage/services/image_quality.dart';
import 'package:image/image.dart' as img;

Uint8List _asset(String name) => File('assets/images/$name').readAsBytesSync();

Uint8List _blur(Uint8List bytes, int radius) => Uint8List.fromList(
  img.encodeJpg(img.gaussianBlur(img.decodeImage(bytes)!, radius: radius)),
);

void main() {
  group('Variance of Laplacian', () {
    test('sharp photo is routed as sharp', () {
      final q = ImageQualityAnalyzer.analyzeSync(_asset('lettuce.jpg'));
      expect(q.level, BlurLevel.sharp);
      expect(q.blurPercent, 0);
    });

    test('heavily blurred photo is rejected as severe', () {
      final q = ImageQualityAnalyzer.analyzeSync(
        _blur(_asset('lettuce.jpg'), 8),
      );
      expect(q.level, BlurLevel.severe);
      expect(q.blurPercent, greaterThan(70));
    });

    test('blurring always lowers the variance', () {
      final sharp = ImageQualityAnalyzer.analyzeSync(_asset('leaf_spot.jpg'));
      final soft = ImageQualityAnalyzer.analyzeSync(
        _blur(_asset('leaf_spot.jpg'), 2),
      );
      expect(soft.laplacianVariance, lessThan(sharp.laplacianVariance));
    });

    test('thresholds split the three routes', () {
      expect(ImageQualityAnalyzer.classify(10), BlurLevel.severe);
      expect(ImageQualityAnalyzer.classify(80), BlurLevel.moderate);
      expect(ImageQualityAnalyzer.classify(500), BlurLevel.sharp);
    });

    test('undecodable bytes are treated as severe', () {
      final q = ImageQualityAnalyzer.analyzeSync(Uint8List.fromList([1, 2, 3]));
      expect(q.level, BlurLevel.severe);
    });
  });

  group('Preview classifier', () {
    String classify(String asset) =>
        PreviewDiagnosisService.classifyStats(colorStats(_asset(asset))).$1;

    test('brown lesions → bacterial leaf spot', () {
      expect(classify('leaf_spot.jpg'), 'bacterial_leaf_spot');
    });

    test('yellowing → chlorosis', () {
      expect(classify('chlorosis.jpg'), 'chlorosis');
    });

    test('uniform green → healthy', () {
      expect(classify('lettuce.jpg'), 'healthy');
      expect(classify('bok_choy.jpg'), 'healthy');
    });
  });
}
