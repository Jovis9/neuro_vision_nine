// lib/models/prediction_result.dart

import 'package:hive/hive.dart';

part 'prediction_result.g.dart';

// Les 10 classes CIFAR-10
const List<String> cifarClasses = [
  'Avion',
  'Automobile',
  'Oiseau',
  'Chat',
  'Cerf',
  'Chien',
  'Grenouille',
  'Cheval',
  'Bateau',
  'Camion',
];

// Etiquette de rejet quand l'image est hors distribution CIFAR-10
// ou quand la prediction est trop incertaine.
const String unknownClassLabel = 'Incertain / Hors distribution';

@HiveType(typeId: 0)
class PredictionResult extends HiveObject {
  @HiveField(0)
  final String predictedClass;

  @HiveField(1)
  final double confidence;

  @HiveField(2)
  final List<double> allScores;

  @HiveField(3)
  final int inferenceTimeMs;

  @HiveField(4)
  final DateTime timestamp;

  @HiveField(5)
  final String? imagePath;

  @HiveField(6)
  // 'CNN' ou 'LSTM'
  final String moduleType;

  PredictionResult({
    required this.predictedClass,
    required this.confidence,
    required this.allScores,
    required this.inferenceTimeMs,
    required this.timestamp,
    this.imagePath,
    this.moduleType = 'CNN',
  });

  // Retourne les N meilleures classes avec leur score
  List<MapEntry<String, double>> get topClasses {
    final indexed = List.generate(
      allScores.length,
      (i) => MapEntry(cifarClasses[i], allScores[i]),
    );
    indexed.sort((a, b) => b.value.compareTo(a.value));
    return indexed;
  }
}
