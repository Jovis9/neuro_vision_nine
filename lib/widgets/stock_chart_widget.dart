// lib/widgets/stock_chart_widget.dart

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/stock_data.dart';
import '../theme/app_theme.dart';

class StockChartWidget extends StatelessWidget {
  final StockPrediction prediction;
  final bool showPrediction;
  final int daysToShow;

  const StockChartWidget({
    super.key,
    required this.prediction,
    this.showPrediction = true,
    this.daysToShow = 120,
  });

  @override
  Widget build(BuildContext context) {
    final highs = prediction.historicalHighs
        .skip((prediction.historicalHighs.length - daysToShow)
            .clamp(0, prediction.historicalHighs.length))
        .toList();
    final dates = prediction.historicalDates
        .skip((prediction.historicalDates.length - daysToShow)
            .clamp(0, prediction.historicalDates.length))
        .toList();

    final additionalDates =
        prediction.multiDayPredictions.map((p) => p.predictedDate).toList();
    final allDates = [...dates, ...additionalDates];

    final predictionPoints = showPrediction
        ? prediction.multiDayPredictions.map((p) => p.predictedPrice).toList()
        : [];
    final allValues = [
      ...highs,
      ...predictionPoints,
      if (showPrediction && predictionPoints.isEmpty) prediction.predictedHigh,
    ];
    final minY = (allValues.reduce((a, b) => a < b ? a : b) - 10)
        .clamp(0.0, double.infinity);
    final maxY = allValues.reduce((a, b) => a > b ? a : b) + 10;

    return Column(
      children: [
        // Legende
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const _LegendItem(
              color: AppColors.secondary,
              label: 'Prix High journalier (\$)',
            ),
            if (showPrediction) ...[
              const SizedBox(width: 20),
              const _LegendItem(
                color: AppColors.success,
                label: 'Prédiction J+1',
                isDot: true,
              ),
            ],
          ],
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 220,
          child: LineChart(
            LineChartData(
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: 20,
                getDrawingHorizontalLine: (_) => const FlLine(
                  color: Color(0xFF1E2A3A),
                  strokeWidth: 1,
                ),
              ),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 44,
                    interval: 40,
                    getTitlesWidget: (v, _) => Text(
                      '\$${v.toStringAsFixed(0)}',
                      style: GoogleFonts.robotoMono(
                        fontSize: 9,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    interval: allDates.length <= 4
                        ? 1.0
                        : (allDates.length / 4).floorToDouble(),
                    getTitlesWidget: (v, _) {
                      final idx = v.toInt();
                      if (idx < 0 || idx >= allDates.length) {
                        return const SizedBox();
                      }
                      final d = allDates[idx];
                      return Text(
                        '${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}',
                        style: GoogleFonts.robotoMono(
                          fontSize: 8,
                          color: AppColors.textMuted,
                        ),
                      );
                    },
                  ),
                ),
                rightTitles:
                    const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles:
                    const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              ),
              minY: minY,
              maxY: maxY,
              lineTouchData: LineTouchData(
                touchTooltipData: LineTouchTooltipData(
                  getTooltipColor: (_) => const Color(0xFF0D47A1),
                  getTooltipItems: (spots) => spots.map((spot) {
                    return LineTooltipItem(
                      '\$${spot.y.toStringAsFixed(2)}',
                      GoogleFonts.robotoMono(
                        fontSize: 12,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    );
                  }).toList(),
                ),
              ),
              lineBarsData: [
                LineChartBarData(
                  spots: List.generate(
                    highs.length,
                    (i) => FlSpot(i.toDouble(), highs[i]),
                  ),
                  isCurved: true,
                  curveSmoothness: 0.3,
                  color: AppColors.secondary,
                  barWidth: 2,
                  dotData: const FlDotData(show: false),
                  belowBarData: BarAreaData(
                    show: true,
                    color: AppColors.secondary.withValues(alpha: 0.06),
                  ),
                ),
                if (showPrediction && prediction.multiDayPredictions.isNotEmpty)
                  LineChartBarData(
                    spots: [
                      FlSpot((highs.length - 1).toDouble(), highs.last),
                      ...prediction.multiDayPredictions.map((p) {
                        final idx = highs.length + (p.dayIndex - 1);
                        return FlSpot(idx.toDouble(), p.predictedPrice);
                      }),
                    ],
                    isCurved: false,
                    color: AppColors.success,
                    barWidth: 1.5,
                    dashArray: [4, 3],
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, _, __, index) => FlDotCirclePainter(
                        radius: index == 0 ? 4 : 5,
                        color: AppColors.success,
                        strokeWidth: 2,
                        strokeColor: Colors.white,
                      ),
                    ),
                  )
                else if (showPrediction)
                  LineChartBarData(
                    spots: [
                      FlSpot((highs.length - 1).toDouble(), highs.last),
                      FlSpot(highs.length.toDouble(), prediction.predictedHigh),
                    ],
                    isCurved: false,
                    color: AppColors.success,
                    barWidth: 1.5,
                    dashArray: [4, 3],
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, _, __, index) => FlDotCirclePainter(
                        radius: index == 1 ? 6 : 3,
                        color: AppColors.success,
                        strokeWidth: 2,
                        strokeColor: Colors.white,
                      ),
                    ),
                  ),
              ],
            ),
            duration: const Duration(milliseconds: 400),
          ),
        ),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  final bool isDot;

  const _LegendItem({
    required this.color,
    required this.label,
    this.isDot = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        isDot
            ? Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color,
                ),
              )
            : Container(width: 20, height: 2, color: color),
        const SizedBox(width: 6),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 11,
            color: AppColors.textMuted,
          ),
        ),
      ],
    );
  }
}
