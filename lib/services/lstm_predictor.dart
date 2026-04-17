// lib/services/lstm_predictor.dart
import 'dart:math';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'package:tflite_flutter/tflite_flutter.dart'
    if (dart.library.html) 'stub_tflite.dart' as tflite;

import '../models/stock_data.dart';

class LstmPredictor {
  tflite.Interpreter? _interpreter;

  static const int sequenceLength = 60;
  static const int numFeatures = 1;
  static const double priceMin = 8.34;
  static const double priceMax = 222.21;
  static const int maxHorizon = 5;
  static const String _tslaDailyCsvUrl = 'https://stooq.com/q/d/l/?s=tsla.us&i=d';

  // ✅ AJOUT : getter isLoaded comme CnnClassifier
  bool get isLoaded => _interpreter != null;

  bool get isTfliteSupported {
    if (kIsWeb) return false;
    return Platform.isAndroid ||
        Platform.isIOS ||
        Platform.isWindows ||
        Platform.isMacOS ||
        Platform.isLinux;
  }

  Future<void> loadModel() async {
    if (!isTfliteSupported) return;
    if (_interpreter != null) return; // Déjà chargé
    try {
      _interpreter =
          await tflite.Interpreter.fromAsset('assets/models/lstm_model.tflite');
    } catch (e) {
      rethrow;
    }
  }

  Future<List<StockObservation>> fetchRecentTslaHistory({
    int maxRows = 300,
  }) async {
    final response = await http.get(Uri.parse(_tslaDailyCsvUrl)).timeout(
          const Duration(seconds: 15),
        );
    if (response.statusCode != 200) {
      throw Exception('Impossible de recuperer les donnees TSLA.');
    }

    final lines = response.body
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
    if (lines.length <= 1) {
      throw Exception('Flux TSLA vide.');
    }

    final observations = <StockObservation>[];
    for (final line in lines.skip(1)) {
      final cols = line.split(',');
      if (cols.length < 6) continue;
      final date = DateTime.tryParse(cols[0]);
      final open = double.tryParse(cols[1]);
      final high = double.tryParse(cols[2]);
      final low = double.tryParse(cols[3]);
      final close = double.tryParse(cols[4]);
      final volume = double.tryParse(cols[5]);
      if (date == null ||
          open == null ||
          high == null ||
          low == null ||
          close == null ||
          volume == null) {
        continue;
      }
      observations.add(
        StockObservation(
          date: date,
          open: open,
          high: high,
          low: low,
          close: close,
          volume: volume,
        ),
      );
    }

    if (observations.length < sequenceLength + 1) {
      throw Exception('Pas assez de donnees pour la prediction LSTM.');
    }

    observations.sort((a, b) => a.date.compareTo(b.date));
    if (observations.length > maxRows) {
      return observations.sublist(observations.length - maxRows);
    }
    return observations;
  }

  Future<StockPrediction> buildLivePrediction({
    required int horizon,
  }) async {
    final history = await fetchRecentTslaHistory(maxRows: 240);
    final highs = history.map((o) => o.high).toList();
    final dates = history.map((o) => o.date).toList();
    final lastKnownHigh = highs.last;
    final lastKnownDate = dates.last;

    // Affiche les 120 derniers points pour le graphe.
    final chartStart = (highs.length - 120).clamp(0, highs.length);
    final chartHighs = highs.sublist(chartStart);
    final chartDates = dates.sublist(chartStart);

    // La fenetre d'inference LSTM doit faire exactement 60 points.
    final windowStart = highs.length - sequenceLength;
    final recentWindow = highs.sublist(windowStart);
    final predictions = await predictMultiStep(
      realPriceSequence: recentWindow,
      horizon: horizon,
      fromDate: lastKnownDate,
    );

    return StockPrediction(
      predictedHigh: predictions.first.predictedPrice,
      lastKnownHigh: lastKnownHigh,
      lastKnownDate: lastKnownDate,
      historicalHighs: chartHighs,
      historicalDates: chartDates,
      multiDayPredictions: predictions,
      selectedHorizon: horizon,
      // Metriques du rapport de training (reference statique)
      mape: 7.91,
      mae: 11.04,
      rmse: 15.14,
      valMse: 0.000693,
      bestEpoch: 17,
      computedAt: DateTime.now(),
    );
  }

  Future<double> predictNext(List<double> normalizedSequence) async {
    if (!isTfliteSupported || _interpreter == null) {
      return 0.5;
    }
    if (normalizedSequence.length != sequenceLength) {
      throw Exception(
        'La séquence doit avoir $sequenceLength jours, '
        'reçu: ${normalizedSequence.length}',
      );
    }

    final input = [
      normalizedSequence.map((v) => [v]).toList(),
    ];

    final output = [
      [0.0]
    ];

    _interpreter!.run(input, output);
    return inverseTransform(output[0][0]);
  }

  double normalize(double price) => (price - priceMin) / (priceMax - priceMin);

  double inverseTransform(double normalizedValue) =>
      normalizedValue * (priceMax - priceMin) + priceMin;

  Future<List<DayPrediction>> predictMultiStep({
    required List<double> realPriceSequence,
    required int horizon,
    required DateTime fromDate,
  }) async {
    final safeHorizon = horizon.clamp(1, maxHorizon);
    var window = List<double>.from(realPriceSequence);
    final predictions = <DayPrediction>[];
    var currentDate = fromDate;

    for (int step = 1; step <= safeHorizon; step++) {
      currentDate = _nextBusinessDay(currentDate);

      double predictedPrice;
      if (!isTfliteSupported || _interpreter == null) {
        // Fallback démo si modèle non disponible
        final random = Random(step * 42);
        predictedPrice =
            window.last + (random.nextDouble() - 0.45) * (step * 2.5);
      } else {
        final normalized = window.map(normalize).toList();
        predictedPrice = await predictNext(normalized);
      }

      predictedPrice = predictedPrice.clamp(1.0, 9999.0);

      predictions.add(
        DayPrediction(
          dayIndex: step,
          predictedPrice: predictedPrice,
          predictedDate: currentDate,
        ),
      );

      // Fenêtre glissante : on remplace le plus ancien par la nouvelle prédiction
      window = [...window.sublist(1), predictedPrice];
    }

    return predictions;
  }

  DateTime _nextBusinessDay(DateTime date) {
    var next = date.add(const Duration(days: 1));
    while (
        next.weekday == DateTime.saturday || next.weekday == DateTime.sunday) {
      next = next.add(const Duration(days: 1));
    }
    return next;
  }

  StockPrediction generateDemoPrediction() {
    final random = Random(42);
    final now = DateTime(2024, 12, 31);

    final historicalHighs = <double>[];
    double price = 120.0;
    for (int i = 0; i < 120; i++) {
      price += (random.nextDouble() - 0.42) * 6 + 0.4;
      price = price.clamp(90.0, 230.0);
      historicalHighs.add(double.parse(price.toStringAsFixed(2)));
    }
    historicalHighs[119] = 170.87;

    final historicalDates = List.generate(
      120,
      (i) => now.subtract(Duration(days: 119 - i)),
    );

    final demoPredictions = [
      DayPrediction(
        dayIndex: 1,
        predictedPrice: 163.42,
        predictedDate: DateTime(2025, 1, 2),
      ),
      DayPrediction(
        dayIndex: 2,
        predictedPrice: 161.87,
        predictedDate: DateTime(2025, 1, 3),
      ),
      DayPrediction(
        dayIndex: 3,
        predictedPrice: 164.20,
        predictedDate: DateTime(2025, 1, 6),
      ),
      DayPrediction(
        dayIndex: 4,
        predictedPrice: 162.55,
        predictedDate: DateTime(2025, 1, 7),
      ),
      DayPrediction(
        dayIndex: 5,
        predictedPrice: 165.10,
        predictedDate: DateTime(2025, 1, 8),
      ),
    ];

    return StockPrediction(
      predictedHigh: 163.42,
      lastKnownHigh: 170.87,
      lastKnownDate: now,
      historicalHighs: historicalHighs,
      historicalDates: historicalDates,
      multiDayPredictions: demoPredictions,
      selectedHorizon: 1,
      mape: 7.91,
      mae: 11.04,
      rmse: 15.14,
      valMse: 0.000693,
      bestEpoch: 17,
      computedAt: DateTime.now(),
    );
  }

  void dispose() {
    _interpreter?.close();
    _interpreter = null;
  }
}
