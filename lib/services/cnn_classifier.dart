// lib/services/cnn_classifier.dart

import 'dart:io';
import 'dart:math';
import 'package:flutter/foundation.dart';

import 'package:tflite_flutter/tflite_flutter.dart'
    if (dart.library.html) 'stub_tflite.dart' as tflite;

import 'package:image/image.dart' as img;
import '../models/prediction_result.dart';

img.Image _processImageInIsolate(String imagePath) {
  const int inputSize = 32;
  final imageFile = File(imagePath);
  final imageBytes = imageFile.readAsBytesSync();
  final originalImage = img.decodeImage(imageBytes);

  if (originalImage == null) {
    throw Exception('Impossible de décoder l\'image: $imagePath');
  }

  return img.copyResize(originalImage, width: inputSize, height: inputSize);
}

class CnnClassifier {
  tflite.Interpreter? _interpreter;

  static const int inputSize = 32;
  static const int numClasses = 10;
  // Temperature scaling pour attenuer la surconfiance des logits.
  // >1.0 adoucit la distribution softmax.
  static const double logitTemperature = 1.35;
  // Seuils de rejet pour limiter les faux positifs confiants sur images
  // hors distribution CIFAR-10 (photos reelles mobiles).
  static const double unknownConfidenceThreshold = 0.55;
  static const double unknownMarginThreshold = 0.15;

  bool get isLoaded => _interpreter != null;

  bool get isTfliteSupported {
    if (kIsWeb) return false;
    return Platform.isAndroid ||
        Platform.isIOS ||
        Platform.isWindows ||
        Platform.isMacOS ||
        Platform.isLinux;
  }

  void clearCache() {}

  Future<void> loadModel() async {
    if (!isTfliteSupported) return;
    if (_interpreter != null) return;
    try {
      _interpreter = await tflite.Interpreter.fromAsset(
        'assets/models/cnn_model.tflite',
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<PredictionResult> classify(File imageFile) async {
    if (!isTfliteSupported) {
      throw UnsupportedError(
        'Inference CNN non supportee sur cette plateforme.',
      );
    }

    // Tentative de rechargement automatique si modèle non chargé
    if (_interpreter == null) {
      try {
        await loadModel();
      } catch (e) {
        throw Exception(
          'Modele CNN introuvable/non charge. Verifiez assets/models/cnn_model.tflite. Détail: $e',
        );
      }
      if (_interpreter == null) {
        throw Exception(
          'Modele CNN non charge. Verifiez la presence du fichier TFLite.',
        );
      }
    }

    final stopwatch = Stopwatch()..start();

    final processedImage =
        await compute(_processImageInIsolate, imageFile.path);
    final qualityScore = _estimateImageInformationQuality(processedImage);

    final input = _imageToFloat32List(processedImage);
    final inputTensor = input.reshape([1, inputSize, inputSize, 3]);
    final outputTensor =
        List.filled(1 * numClasses, 0.0).reshape([1, numClasses]);

    _interpreter!.run(inputTensor, outputTensor);

    stopwatch.stop();

    // ✅ FIX CRITIQUE : CNN entraîné avec from_logits=True
    // La couche de sortie ne contient PAS de softmax
    // → il faut appliquer softmax manuellement pour obtenir des probabilités
    final rawLogits = List<double>.from(outputTensor[0]);
    final scores = _softmax(rawLogits, temperature: logitTemperature);

    int bestIndex = 0;
    for (int i = 1; i < scores.length; i++) {
      if (scores[i] > scores[bestIndex]) bestIndex = i;
    }
    double secondBest = 0.0;
    for (int i = 0; i < scores.length; i++) {
      if (i == bestIndex) continue;
      if (scores[i] > secondBest) secondBest = scores[i];
    }
    final bestConfidence = scores[bestIndex];
    final margin = bestConfidence - secondBest;
    final lowImageQuality = qualityScore < 0.35;
    final isUncertain = bestConfidence < unknownConfidenceThreshold ||
        margin < unknownMarginThreshold ||
        lowImageQuality;
    final predictedClass =
        isUncertain ? unknownClassLabel : cifarClasses[bestIndex];
    final displayedConfidence =
        lowImageQuality ? bestConfidence.clamp(0.0, 0.49) : bestConfidence;

    final result = PredictionResult(
      predictedClass: predictedClass,
      confidence: displayedConfidence,
      allScores: scores,
      inferenceTimeMs: stopwatch.elapsedMilliseconds,
      timestamp: DateTime.now(),
      imagePath: imageFile.path,
      moduleType: 'CNN',
    );

    return result;
  }

  double _estimateImageInformationQuality(img.Image image) {
    final width = image.width;
    final height = image.height;
    if (width < 8 || height < 8) return 0.0;

    final luma = List<double>.filled(width * height, 0.0);
    double sum = 0.0;
    int idx = 0;
    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        final p = image.getPixel(x, y);
        final v = 0.299 * p.r + 0.587 * p.g + 0.114 * p.b;
        luma[idx++] = v;
        sum += v;
      }
    }

    final n = (width * height).toDouble();
    final mean = sum / n;
    double variance = 0.0;
    for (final v in luma) {
      final d = v - mean;
      variance += d * d;
    }
    variance /= n;
    final brightnessStd = sqrt(variance);

    double gradientSum = 0.0;
    int gradientCount = 0;
    for (int y = 0; y < height - 1; y++) {
      for (int x = 0; x < width - 1; x++) {
        final i = y * width + x;
        final gx = (luma[i] - luma[i + 1]).abs();
        final gy = (luma[i] - luma[i + width]).abs();
        gradientSum += gx + gy;
        gradientCount += 2;
      }
    }
    final meanGradient = gradientCount == 0 ? 0.0 : gradientSum / gradientCount;

    final contrastScore = (brightnessStd / 64.0).clamp(0.0, 1.0);
    final sharpnessScore = (meanGradient / 24.0).clamp(0.0, 1.0);
    return (contrastScore * 0.45 + sharpnessScore * 0.55).clamp(0.0, 1.0);
  }

  /// Softmax numérique stable : convertit logits bruts → probabilités [0,1]
  List<double> _softmax(List<double> logits, {double temperature = 1.0}) {
    final safeTemp = temperature <= 0 ? 1.0 : temperature;
    final scaled = logits.map((v) => v / safeTemp).toList();
    final maxLogit = scaled.reduce((a, b) => a > b ? a : b);
    final exps = scaled.map((v) => exp(v - maxLogit)).toList();
    final sumExps = exps.reduce((a, b) => a + b);
    return exps.map((e) => e / sumExps).toList();
  }

  Float32List _imageToFloat32List(img.Image image) {
    final buffer = Float32List(inputSize * inputSize * 3);
    int idx = 0;
    for (int y = 0; y < inputSize; y++) {
      for (int x = 0; x < inputSize; x++) {
        final pixel = image.getPixel(x, y);
        buffer[idx++] = pixel.r / 255.0;
        buffer[idx++] = pixel.g / 255.0;
        buffer[idx++] = pixel.b / 255.0;
      }
    }
    return buffer;
  }

  void dispose() {
    _interpreter?.close();
    _interpreter = null;
  }
}
