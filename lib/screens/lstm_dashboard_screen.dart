// lib/screens/lstm_dashboard_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:neurovisionnine/services/lstm_predictor.dart';
import '../models/prediction_result.dart';
import '../models/stock_data.dart';
import '../services/global_services.dart';
import '../theme/app_theme.dart';
import '../theme/theme_notifier.dart';
import '../widgets/stock_chart_widget.dart';

class LstmDashboardScreen extends ConsumerStatefulWidget {
  const LstmDashboardScreen({super.key});

  @override
  ConsumerState<LstmDashboardScreen> createState() =>
      _LstmDashboardScreenState();
}

class _LstmDashboardScreenState extends ConsumerState<LstmDashboardScreen> {
  final LstmPredictor _predictor = globalLstmPredictor;
  StockPrediction? _prediction;
  bool _isLoading = true;
  bool _isPredicting = false;
  bool _isDemoMode = false;
  int _selectedHorizon = 1;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  // FIX BUG 1 : dispose() supprimé — ne pas détruire le singleton global

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      // Recharger le modèle si nécessaire
      if (!_predictor.isLoaded) {
        await _predictor.loadModel();
      }
      _prediction = await _predictor.buildLivePrediction(horizon: _selectedHorizon);
      _isDemoMode = false;
    } catch (_) {
      _prediction = _predictor.generateDemoPrediction();
      _isDemoMode = true;
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _runPrediction() async {
    if (_prediction == null) return;
    setState(() => _isPredicting = true);

    try {
      // Utilise les 60 derniers prix historiques comme fenêtre initiale
      final window = _prediction!.historicalHighs
          .skip((_prediction!.historicalHighs.length - 60)
              .clamp(0, _prediction!.historicalHighs.length))
          .toList();

      // FIX BUG 2 : appel réel au modèle LSTM via predictMultiStep()
      final predictions = await _predictor.predictMultiStep(
        realPriceSequence: window,
        horizon: _selectedHorizon,
        fromDate: _prediction!.lastKnownDate,
      );

      final newPred = _prediction!.copyWith(
        predictedHigh: predictions.first.predictedPrice,
        multiDayPredictions: predictions,
        selectedHorizon: _selectedHorizon,
        computedAt: DateTime.now(),
      );

      setState(() {
        _prediction = newPred;
      });

      await _saveLstmResultToHistory(newPred);
      _isDemoMode = false;
    } catch (e) {
      // En cas d'erreur on garde les données de démo
      _isDemoMode = true;
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Erreur de prédiction : ${e.toString()}',
              style: GoogleFonts.poppins(fontSize: 13),
            ),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isPredicting = false);
    }
  }

  Future<void> _saveLstmResultToHistory(StockPrediction pred) async {
    try {
      final box = Hive.box<PredictionResult>('history');
      final selected = pred.selectedPrediction;
      final resultName = selected != null
          ? 'TSLA J+${selected.dayIndex} → \$${selected.predictedPrice.toStringAsFixed(2)}'
          : 'TSLA J+${pred.selectedHorizon ?? 1}';

      // FIX PROBLÈME 6 : confidence normalisée [0-1], pas un prix brut
      final confidence =
          (1 - (pred.selectedHorizon ?? 1 - 1) * 0.08).clamp(0.0, 1.0);

      // Scores normalisés [0-1] pour compatibilité avec PredictionResult
      final normalizedScores = pred.multiDayPredictions
          .map((p) => ((p.predictedPrice - LstmPredictor.priceMin) /
                  (LstmPredictor.priceMax - LstmPredictor.priceMin))
              .clamp(0.0, 1.0))
          .toList();

      final entry = PredictionResult(
        predictedClass: resultName,
        confidence: confidence,
        allScores: normalizedScores,
        inferenceTimeMs: 0,
        timestamp: DateTime.now(),
        imagePath: null,
        moduleType: 'LSTM',
      );

      await box.add(entry);
    } catch (_) {
      // Ne pas bloquer l'utilisateur pour un échec d'enregistrement local
    }
  }

  String _dayLabel(int day) {
    switch (day) {
      case 1:
        return 'Demain';
      case 2:
        return 'Après-\ndemain';
      case 3:
        return 'J + 3';
      case 4:
        return 'J + 4';
      case 5:
        return 'J + 5';
      default:
        return 'J+$day';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ref.watch(isDarkProvider);

    if (_isLoading) {
      return Scaffold(
        body: Center(
          child: CircularProgressIndicator(
            color: isDark ? AppColorsDark.secondary : AppColors.secondary,
          ),
        ),
      );
    }

    final pred = _prediction!;
    final surfaceColor = isDark ? AppColorsDark.surface : AppColors.surface;
    final textColor =
        isDark ? AppColorsDark.textPrimary : AppColors.textPrimary;

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_isDemoMode) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: (isDark ? AppColorsDark.warning : AppColors.warning)
                      .withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'Mode démo actif: données live indisponibles, résultats simulés.',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: isDark ? AppColorsDark.warning : AppColors.warning,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            _buildPriceCard(pred, isDark),
            const SizedBox(height: 16),
            Card(
              color: surfaceColor,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Historique TSLA High — 120 derniers jours',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 14),
                    StockChartWidget(
                      prediction: pred,
                      showPrediction: false,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            _buildHorizonSelector(isDark, textColor,
                (isDark ? AppColorsDark.textMuted : AppColors.textMuted)),
            const SizedBox(height: 16),
            if (_prediction!.multiDayPredictions.isNotEmpty)
              _buildSelectedDayResult(_prediction!, isDark),
            const SizedBox(height: 16),
            _buildPredictButton(_prediction!, isDark),
            const SizedBox(height: 16),
            Text(
              'Performances du modèle StockLSTM',
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
            const SizedBox(height: 10),
            _buildMetricsGrid(pred, isDark),
          ],
        ),
      ),
    );
  }

  Widget _buildPriceCard(StockPrediction pred, bool isDark) {
    final deltaPositive = pred.delta >= 0;
    final deltaColor = deltaPositive ? AppColors.success : AppColors.error;
    final deltaSign = deltaPositive ? '+' : '';

    final selected = pred.selectedPrediction;
    final shownPrediction = selected?.predictedPrice ?? pred.predictedHigh;
    final horizonLabel = selected != null ? 'J+${selected.dayIndex}' : 'J+1';

    return Container(
      decoration: BoxDecoration(
        gradient: AppGradients.getLstmCard(isDark),
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x330D47A1),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'TSLA',
                  style: GoogleFonts.robotoMono(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Tesla, Inc.',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'DERNIER PRIX CONNU',
                    style: GoogleFonts.poppins(
                      fontSize: 9,
                      color: Colors.white60,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '\$${pred.lastKnownHigh.toStringAsFixed(2)}',
                    style: GoogleFonts.robotoMono(
                      fontSize: 32,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    '${pred.lastKnownDate.year}-${pred.lastKnownDate.month.toString().padLeft(2, '0')}-${pred.lastKnownDate.day.toString().padLeft(2, '0')}',
                    style: GoogleFonts.robotoMono(
                      fontSize: 11,
                      color: Colors.white60,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'PREDICTION $horizonLabel',
                    style: GoogleFonts.poppins(
                      fontSize: 9,
                      color: Colors.white60,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '\$${shownPrediction.toStringAsFixed(2)}',
                    style: GoogleFonts.robotoMono(
                      fontSize: 26,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: deltaColor.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '$deltaSign\$${pred.delta.abs().toStringAsFixed(2)} '
                      '($deltaSign${pred.deltaPercent.toStringAsFixed(2)}%)',
                      style: GoogleFonts.robotoMono(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricsGrid(StockPrediction pred, bool isDark) {
    final surfaceColor = isDark ? AppColorsDark.surface : AppColors.surface;

    final metrics = [
      (
        'MAPE',
        '${pred.mape.toStringAsFixed(2)}%',
        'Erreur relative moyenne',
        Icons.percent_rounded,
        isDark ? AppColorsDark.success : AppColors.success,
      ),
      (
        'MAE',
        '\$${pred.mae.toStringAsFixed(2)}/j',
        'Erreur absolue moyenne',
        Icons.show_chart_rounded,
        isDark ? AppColorsDark.secondary : AppColors.secondary,
      ),
      (
        'RMSE',
        '\$${pred.rmse.toStringAsFixed(2)}/j',
        'Racine erreur quadratique',
        Icons.analytics_outlined,
        isDark ? AppColorsDark.primaryLight : AppColors.primaryLight,
      ),
      (
        'Convergence',
        'Ep. ${pred.bestEpoch}/30',
        'EarlyStopping declenché',
        Icons.flag_outlined,
        isDark ? AppColorsDark.accent : AppColors.accent,
      ),
    ];

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      childAspectRatio: 2.0,
      children: metrics.map((m) {
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: m.$5.withValues(alpha: 0.2)),
          ),
          child: Row(
            children: [
              Icon(m.$4, color: m.$5, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      m.$2,
                      style: GoogleFonts.robotoMono(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: m.$5,
                      ),
                    ),
                    Text(
                      m.$3,
                      style: GoogleFonts.poppins(
                        fontSize: 8,
                        color: isDark
                            ? AppColorsDark.textMuted
                            : AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildHorizonSelector(bool isDark, Color textColor, Color mutedColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Choisissez le jour à prédire',
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Jours restreints car la fiabilité diminue avec l\'horizon',
          style: GoogleFonts.poppins(fontSize: 11, color: mutedColor),
        ),
        const SizedBox(height: 12),
        Row(
          children: List.generate(5, (index) {
            final day = index + 1;
            final isSelected = _selectedHorizon == day;

            Color dayColor;
            if (day == 1) {
              dayColor = isDark ? AppColorsDark.success : AppColors.success;
            } else if (day <= 3) {
              dayColor = isDark ? AppColorsDark.warning : AppColors.warning;
            } else {
              dayColor = isDark ? AppColorsDark.error : AppColors.error;
            }

            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: GestureDetector(
                  onTap: () => setState(() => _selectedHorizon = day),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? dayColor
                          : (isDark
                              ? AppColorsDark.surfaceVariant
                              : AppColors.background),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isSelected
                            ? dayColor
                            : dayColor.withValues(alpha: 0.3),
                        width: isSelected ? 2 : 1,
                      ),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: dayColor.withValues(alpha: 0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ]
                          : null,
                    ),
                    child: Column(
                      children: [
                        Text(
                          'J+$day',
                          style: GoogleFonts.robotoMono(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: isSelected ? Colors.white : dayColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _dayLabel(day),
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 8,
                            color: isSelected
                                ? Colors.white.withValues(alpha: 0.85)
                                : (isDark
                                    ? AppColorsDark.textMuted
                                    : AppColors.textMuted),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 10),
        _buildConfidenceIndicator(isDark),
      ],
    );
  }

  Widget _buildConfidenceIndicator(bool isDark) {
    Color color;
    String message;
    IconData icon;

    if (_selectedHorizon == 1) {
      color = isDark ? AppColorsDark.success : AppColors.success;
      message = 'Haute fiabilité — MAPE du modèle : 7.91%';
      icon = Icons.check_circle_outline_rounded;
    } else if (_selectedHorizon <= 3) {
      color = isDark ? AppColorsDark.warning : AppColors.warning;
      message = 'Fiabilité moyenne — l\'erreur s\'accumule au fil du temps';
      icon = Icons.warning_amber_outlined;
    } else {
      color = isDark ? AppColorsDark.error : AppColors.error;
      message = 'Fiabilité réduite — indicatif uniquement';
      icon = Icons.info_outline_rounded;
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: GoogleFonts.poppins(fontSize: 11, color: color),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectedDayResult(StockPrediction pred, bool isDark) {
    final selected = pred.selectedPrediction;
    if (selected == null) return const SizedBox();

    final delta = selected.predictedPrice - pred.lastKnownHigh;
    final deltaPositive = delta >= 0;
    final deltaColor = deltaPositive
        ? (isDark ? AppColorsDark.success : AppColors.success)
        : (isDark ? AppColorsDark.error : AppColors.error);
    final deltaSign = deltaPositive ? '+' : '';

    final dateStr = '${selected.predictedDate.day.toString().padLeft(2, '0')}/'
        '${selected.predictedDate.month.toString().padLeft(2, '0')}/'
        '${selected.predictedDate.year}';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: AppGradients.getLstmCard(isDark),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        selected.label,
                        style: GoogleFonts.robotoMono(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      dateStr,
                      style: GoogleFonts.robotoMono(
                        fontSize: 11,
                        color: Colors.white60,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '\$${selected.predictedPrice.toStringAsFixed(2)}',
                  style: GoogleFonts.robotoMono(
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'Prix High prédit TSLA',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: Colors.white60,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: deltaColor.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  children: [
                    Text(
                      '$deltaSign\$${delta.abs().toStringAsFixed(2)}',
                      style: GoogleFonts.robotoMono(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      '$deltaSign${((delta / pred.lastKnownHigh) * 100).toStringAsFixed(2)}%',
                      style: GoogleFonts.robotoMono(
                        fontSize: 12,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    deltaPositive
                        ? Icons.trending_up_rounded
                        : Icons.trending_down_rounded,
                    color: Colors.white,
                    size: 16,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    deltaPositive ? 'HAUSSE' : 'BAISSE',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPredictButton(StockPrediction pred, bool isDark) {
    return ElevatedButton.icon(
      onPressed: _isPredicting ? null : _runPrediction,
      icon: _isPredicting
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2,
              ),
            )
          : const Icon(Icons.bolt_rounded, size: 18),
      label: Text(
        _isPredicting
            ? 'Calcul en cours...'
            : 'Prédire J+$_selectedHorizon '
                '(${_dayLabel(_selectedHorizon).replaceAll('\n', ' ')})',
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: isDark ? AppColorsDark.secondary : AppColors.secondary,
        disabledBackgroundColor:
            isDark ? AppColorsDark.textMuted : AppColors.textMuted,
      ),
    );
  }
}
