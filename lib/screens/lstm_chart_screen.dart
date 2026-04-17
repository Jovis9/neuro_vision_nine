// lib/screens/lstm_chart_screen.dart

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/stock_data.dart';
import '../theme/app_theme.dart';
import '../theme/theme_notifier.dart';
import '../widgets/stock_chart_widget.dart';

class LstmChartScreen extends ConsumerWidget {
  final StockPrediction prediction;

  const LstmChartScreen({super.key, required this.prediction});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(isDarkProvider);
    final surfaceColor = isDark ? AppColorsDark.surface : AppColors.surface;
    final textColor =
        isDark ? AppColorsDark.textPrimary : AppColors.textPrimary;
    final mutedColor = isDark ? AppColorsDark.textMuted : AppColors.textMuted;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Analyse TSLA — LSTM'),
        leading: const BackButton(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'StockLSTM — Yahoo Finance TSLA',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isDark ? AppColorsDark.secondary : AppColors.secondary,
              ),
            ),
            Text(
              'Prix High reel vs prediction J+1 · Fenetre 60 jours',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: mutedColor,
              ),
            ),
            const SizedBox(height: 16),

            // Prediction J+1 mise en evidence
            _buildPredictionHighlight(prediction, isDark),
            const SizedBox(height: 16),

            // Graphique prix reel + prediction
            Card(
              color: surfaceColor,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Cours TSLA High — 120 derniers jours',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 14),
                    StockChartWidget(
                      prediction: prediction,
                      showPrediction: true,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Courbe MSE entrainement (reproduit "Courbes MSE - StockLSTM TSLA")
            _buildSectionTitle('Courbes MSE — StockLSTM TSLA', textColor),
            const SizedBox(height: 10),
            _buildMseChart(isDark, surfaceColor),
            const SizedBox(height: 16),

            // Metriques sur le jeu de test
            _buildSectionTitle(
                'Métriques sur le jeu de test (302 séquences)', textColor),
            const SizedBox(height: 10),
            _buildMetricsCards(isDark, surfaceColor),
            const SizedBox(height: 16),

            _buildMethodNote(isDark),
            const SizedBox(height: 24),

            // Bouton sauvegarder
            OutlinedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Prédiction sauvegardée dans l\'historique',
                      style: GoogleFonts.poppins(fontSize: 13),
                    ),
                    backgroundColor:
                        isDark ? AppColorsDark.success : AppColors.success,
                  ),
                );
              },
              child: const Text('Sauvegarder la prédiction'),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, Color color) {
    return Text(
      title,
      style: GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: color,
      ),
    );
  }

  Widget _buildPredictionHighlight(StockPrediction pred, bool isDark) {
    final deltaPositive = pred.delta >= 0;
    final deltaColor = deltaPositive ? AppColors.success : AppColors.error;
    final deltaSign = deltaPositive ? '+' : '';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: AppGradients.getLstmCard(isDark),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Prix High predit J+X',
                style: GoogleFonts.poppins(fontSize: 11, color: Colors.white70),
              ),
              Text(
                '\$${pred.predictedHigh.toStringAsFixed(2)}',
                style: GoogleFonts.robotoMono(
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              Text(
                'Dernier connu : \$${pred.lastKnownHigh.toStringAsFixed(2)}',
                style:
                    GoogleFonts.robotoMono(fontSize: 11, color: Colors.white60),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: deltaColor.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Text(
                  '$deltaSign\$${pred.delta.abs().toStringAsFixed(2)}',
                  style: GoogleFonts.robotoMono(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                Text(
                  '$deltaSign${pred.deltaPercent.toStringAsFixed(2)}%',
                  style: GoogleFonts.robotoMono(
                    fontSize: 12,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMseChart(bool isDark, Color surfaceColor) {
    final trainMse = [
      0.0023,
      0.0052,
      0.0025,
      0.0012,
      0.0009,
      0.0007,
      0.0008,
      0.0007,
      0.0006,
      0.0007,
      0.0006,
      0.0005,
      0.0005,
      0.0005,
      0.0004,
      0.0004,
      0.0003,
      0.0002,
      0.0001,
      0.0001,
    ];
    final valMse = [
      0.0019,
      0.0202,
      0.0025,
      0.0012,
      0.0010,
      0.0048,
      0.0009,
      0.0012,
      0.0041,
      0.0008,
      0.0009,
      0.0010,
      0.0007,
      0.0008,
      0.0010,
      0.0007,
      0.0007,
      0.0009,
      0.0005,
      0.0004,
    ];
    const bestEpoch = 16;

    const trainColor = AppColors.secondary;
    const valColor = AppColors.accent;
    const bestEpochColor = AppColors.success;

    return Card(
      color: surfaceColor,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Wrap(
              alignment: WrapAlignment.center,
              spacing: 16,
              children: [
                _LegendItem(color: trainColor, label: 'Train MSE'),
                _LegendItem(
                    color: valColor, label: 'Validation MSE', dashed: true),
                _LegendItem(
                    color: bestEpochColor,
                    label: 'Meilleure époque : 17',
                    dashed: true),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 180,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    getDrawingHorizontalLine: (_) => FlLine(
                      color: isDark
                          ? const Color(0xFF1E2A3A)
                          : AppColors.background,
                      strokeWidth: 1,
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 50,
                        getTitlesWidget: (v, _) => Text(
                          v.toStringAsFixed(4),
                          style: GoogleFonts.robotoMono(
                            fontSize: 8,
                            color: isDark
                                ? AppColorsDark.textMuted
                                : AppColors.textMuted,
                          ),
                        ),
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: 5,
                        getTitlesWidget: (v, _) => Text(
                          '${v.toInt() + 1}',
                          style: GoogleFonts.robotoMono(
                            fontSize: 9,
                            color: isDark
                                ? AppColorsDark.textMuted
                                : AppColors.textMuted,
                          ),
                        ),
                      ),
                    ),
                    rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                  ),
                  extraLinesData: ExtraLinesData(
                    verticalLines: [
                      VerticalLine(
                        x: bestEpoch.toDouble(),
                        color: bestEpochColor,
                        strokeWidth: 1.5,
                        dashArray: [4, 3],
                        label: VerticalLineLabel(
                          show: false,
                        ),
                      ),
                    ],
                  ),
                  lineBarsData: [
                    // Train MSE - cyan
                    LineChartBarData(
                      spots: List.generate(trainMse.length,
                          (i) => FlSpot(i.toDouble(), trainMse[i])),
                      isCurved: true,
                      color: trainColor,
                      barWidth: 2,
                      dotData: const FlDotData(show: false),
                    ),
                    // Val MSE - orange
                    LineChartBarData(
                      spots: List.generate(valMse.length,
                          (i) => FlSpot(i.toDouble(), valMse[i])),
                      isCurved: true,
                      color: valColor,
                      barWidth: 2,
                      dashArray: [5, 3],
                      dotData: const FlDotData(show: false),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 4 cards de metriques sur le jeu de test
  Widget _buildMetricsCards(bool isDark, Color surfaceColor) {
    final metrics = [
      (
        'MAPE',
        '${prediction.mape.toStringAsFixed(2)}%',
        'Erreur relative moyenne',
        AppColors.success
      ),
      (
        'MAE',
        '\$${prediction.mae.toStringAsFixed(2)}/j',
        'Erreur absolue par jour',
        AppColors.secondary
      ),
      (
        'RMSE',
        '\$${prediction.rmse.toStringAsFixed(2)}/j',
        'Racine err. quadratique',
        AppColors.primaryLight
      ),
      (
        'val_MSE',
        prediction.valMse.toStringAsFixed(6),
        'Sur donnees normalisees',
        AppColors.accent
      ),
    ];

    return Row(
      children: metrics.map((m) {
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: surfaceColor,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: m.$4.withValues(alpha: 0.2),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    m.$1,
                    style: GoogleFonts.poppins(
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                      color: m.$4,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    m.$2,
                    style: GoogleFonts.robotoMono(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: isDark
                          ? AppColorsDark.textPrimary
                          : AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    m.$3,
                    style: GoogleFonts.poppins(
                      fontSize: 7,
                      color: isDark
                          ? AppColorsDark.textMuted
                          : AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  // Note methodologique Sliding Window
  Widget _buildMethodNote(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: (isDark ? AppColorsDark.primary : AppColors.primary)
            .withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: (isDark ? AppColorsDark.primary : AppColors.primary)
              .withValues(alpha: 0.15),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Methodologie Sliding Window',
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isDark ? AppColorsDark.primary : AppColors.primary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Fenetre glissante de 60 jours sur le prix High TSLA. '
            'Architecture : LSTM(128) → LSTM(64) → Dense(32) → Dense(1). '
            'Convergence a l\'époque 17.',
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: isDark ? AppColorsDark.textMuted : AppColors.textMuted,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  final bool dashed;

  const _LegendItem({
    required this.color,
    required this.label,
    this.dashed = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 18,
          height: 2,
          decoration: BoxDecoration(
            color: dashed ? Colors.transparent : color,
            border: dashed
                ? Border(bottom: BorderSide(color: color, width: 2))
                : null,
          ),
        ),
        const SizedBox(width: 5),
        Text(label, style: GoogleFonts.poppins(fontSize: 10, color: color)),
      ],
    );
  }
}
