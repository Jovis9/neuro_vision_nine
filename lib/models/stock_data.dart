// lib/models/stock_data.dart

class StockObservation {
  final DateTime date;
  final double open;
  final double high;
  final double low;
  final double close;
  final double volume;

  StockObservation({
    required this.date,
    required this.open,
    required this.high,
    required this.low,
    required this.close,
    required this.volume,
  });
}

class DayPrediction {
  final int dayIndex;
  String get label => 'J+$dayIndex';
  final double predictedPrice;
  final DateTime predictedDate;

  ConfidenceLevel get confidenceLevel {
    if (dayIndex == 1) return ConfidenceLevel.high;
    if (dayIndex <= 3) return ConfidenceLevel.medium;
    return ConfidenceLevel.low;
  }

  DayPrediction({
    required this.dayIndex,
    required this.predictedPrice,
    required this.predictedDate,
  });
}

enum ConfidenceLevel { high, medium, low }

extension ConfidenceLevelExtension on ConfidenceLevel {
  String get label {
    switch (this) {
      case ConfidenceLevel.high:
        return 'Haute fiabilite';
      case ConfidenceLevel.medium:
        return 'Fiabilite moyenne';
      case ConfidenceLevel.low:
        return 'Fiabilite reduite';
    }
  }

  String get icon {
    switch (this) {
      case ConfidenceLevel.high:
        return 'check_circle';
      case ConfidenceLevel.medium:
        return 'warning_amber';
      case ConfidenceLevel.low:
        return 'info';
    }
  }
}

class StockPrediction {
  final double predictedHigh;
  final double lastKnownHigh;
  final DateTime lastKnownDate;
  final List<double> historicalHighs;
  final List<DateTime> historicalDates;
  final List<DayPrediction> multiDayPredictions;
  final int? selectedHorizon;
  final double mape;
  final double mae;
  final double rmse;
  final double valMse;
  final int bestEpoch;
  final DateTime computedAt;

  StockPrediction({
    required this.predictedHigh,
    required this.lastKnownHigh,
    required this.lastKnownDate,
    required this.historicalHighs,
    required this.historicalDates,
    this.multiDayPredictions = const [],
    this.selectedHorizon,
    required this.mape,
    required this.mae,
    required this.rmse,
    required this.valMse,
    required this.bestEpoch,
    required this.computedAt,
  });

  double get delta => predictedHigh - lastKnownHigh;
  double get deltaPercent =>
      ((predictedHigh - lastKnownHigh) / lastKnownHigh) * 100;

  DayPrediction? get selectedPrediction {
    if (multiDayPredictions.isEmpty) return null;
    final horizon = selectedHorizon ?? 1;
    try {
      return multiDayPredictions.firstWhere((p) => p.dayIndex == horizon);
    } catch (_) {
      return multiDayPredictions.first;
    }
  }

  StockPrediction copyWith({
    double? predictedHigh,
    double? lastKnownHigh,
    DateTime? lastKnownDate,
    List<double>? historicalHighs,
    List<DateTime>? historicalDates,
    List<DayPrediction>? multiDayPredictions,
    int? selectedHorizon,
    double? mape,
    double? mae,
    double? rmse,
    double? valMse,
    int? bestEpoch,
    DateTime? computedAt,
  }) {
    return StockPrediction(
      predictedHigh: predictedHigh ?? this.predictedHigh,
      lastKnownHigh: lastKnownHigh ?? this.lastKnownHigh,
      lastKnownDate: lastKnownDate ?? this.lastKnownDate,
      historicalHighs: historicalHighs ?? this.historicalHighs,
      historicalDates: historicalDates ?? this.historicalDates,
      multiDayPredictions: multiDayPredictions ?? this.multiDayPredictions,
      selectedHorizon: selectedHorizon ?? this.selectedHorizon,
      mape: mape ?? this.mape,
      mae: mae ?? this.mae,
      rmse: rmse ?? this.rmse,
      valMse: valMse ?? this.valMse,
      bestEpoch: bestEpoch ?? this.bestEpoch,
      computedAt: computedAt ?? this.computedAt,
    );
  }

  StockPrediction withHorizon(int horizon) {
    return copyWith(selectedHorizon: horizon);
  }

  StockPrediction withMultiDayPredictions(List<DayPrediction> predictions) {
    return copyWith(
      multiDayPredictions: predictions,
      selectedHorizon: selectedHorizon ?? 1,
    );
  }
}
