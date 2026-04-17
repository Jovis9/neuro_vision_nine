// lib/screens/model_stats_screen.dart

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../theme/theme_notifier.dart';

class ModelStatsScreen extends ConsumerStatefulWidget {
  const ModelStatsScreen({super.key});

  @override
  ConsumerState<ModelStatsScreen> createState() => _ModelStatsScreenState();
}

class _ModelStatsScreenState extends ConsumerState<ModelStatsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ref.watch(isDarkProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Performances des modèles'),
        leading: const BackButton(color: Colors.white),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          labelStyle:
              GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600),
          tabs: const [
            Tab(text: 'CNN — CIFAR-10'),
            Tab(text: 'LSTM — TSLA'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildCnnTab(isDark),
          _buildLstmTab(isDark),
        ],
      ),
    );
  }

  // Onglet CNN
  Widget _buildCnnTab(bool isDark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Metriques globales CNN
          _buildGlobalMetricsCnn(isDark),
          const SizedBox(height: 20),

          // Courbe Loss (train + validation sur 50 epoques)
          _buildSectionTitle('Courbe d\'entrainement — Loss', isDark),
          const SizedBox(height: 10),
          _buildCnnLossChart(isDark),
          const SizedBox(height: 20),

          // Courbe Accuracy
          _buildSectionTitle('Courbe d\'entrainement — Accuracy', isDark),
          const SizedBox(height: 10),
          _buildCnnAccuracyChart(isDark),
          const SizedBox(height: 20),

          // Matrice de confusion
          _buildSectionTitle(
              'Matrice de confusion — CIFAR-10 (précision par classe)', isDark),
          const SizedBox(height: 10),
          _buildConfusionMatrix(isDark),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  // Metriques globales CNN (issues du rapport)
  Widget _buildGlobalMetricsCnn(bool isDark) {
    final metrics = [
      ('Accuracy', '84.83%', AppColors.success, Icons.trending_up_rounded),
      ('Test Loss', '0.4599', AppColors.secondary, Icons.show_chart_rounded),
      ('Epoch', '50', AppColors.primaryLight, Icons.loop_rounded),
      ('Params', '~1.5M', AppColors.accent, Icons.memory_rounded),
    ];
    return _buildMetricsRow(metrics, isDark);
  }

  // Courbe Loss CNN sur 50 epoques (reproduit courbe du rapport)
  // Loss descend de ~1.43 a ~0.43, train et val tres proches (pas d'overfitting)
  Widget _buildCnnLossChart(bool isDark) {
    // 50 epoques de loss - train et validation proches (rapport page 5)
    final trainLoss = [
      1.43,
      1.28,
      1.15,
      1.20,
      1.05,
      0.88,
      0.94,
      0.82,
      0.75,
      0.79,
      0.72,
      0.68,
      0.65,
      0.63,
      0.61,
      0.78,
      0.63,
      0.60,
      0.60,
      0.58,
      0.58,
      0.56,
      0.56,
      0.55,
      0.54,
      0.55,
      0.54,
      0.53,
      0.53,
      0.52,
      0.51,
      0.52,
      0.51,
      0.51,
      0.50,
      0.50,
      0.50,
      0.49,
      0.49,
      0.49,
      0.49,
      0.49,
      0.48,
      0.48,
      0.48,
      0.47,
      0.47,
      0.47,
      0.46,
      0.46,
    ];
    final valLoss = [
      1.41,
      1.25,
      1.14,
      1.21,
      1.04,
      0.89,
      0.95,
      0.83,
      0.76,
      0.80,
      0.73,
      0.69,
      0.66,
      0.64,
      0.62,
      0.79,
      0.64,
      0.61,
      0.61,
      0.59,
      0.59,
      0.57,
      0.57,
      0.56,
      0.55,
      0.56,
      0.55,
      0.54,
      0.54,
      0.53,
      0.52,
      0.53,
      0.52,
      0.52,
      0.51,
      0.51,
      0.51,
      0.50,
      0.50,
      0.50,
      0.50,
      0.50,
      0.49,
      0.49,
      0.49,
      0.48,
      0.48,
      0.48,
      0.47,
      0.46,
    ];

    return _buildDualLineChart(
      isDark: isDark,
      line1: trainLoss,
      line2: valLoss,
      label1: 'Train Loss',
      label2: 'Validation Loss',
      color1: AppColors.primaryLight,
      color2: AppColors.accent,
      yInterval: 0.2,
      xInterval: 10,
      xLabel: 'Epoque',
      yLabel: '',
      line2Dashed: true,
    );
  }

  // Courbe Accuracy CNN (train monte de 30% a 84%, val similaire)
  Widget _buildCnnAccuracyChart(bool isDark) {
    final trainAcc = [
      0.30,
      0.42,
      0.52,
      0.48,
      0.57,
      0.64,
      0.62,
      0.67,
      0.70,
      0.69,
      0.71,
      0.73,
      0.74,
      0.75,
      0.76,
      0.71,
      0.75,
      0.76,
      0.76,
      0.77,
      0.77,
      0.78,
      0.78,
      0.79,
      0.79,
      0.78,
      0.79,
      0.80,
      0.80,
      0.80,
      0.80,
      0.80,
      0.81,
      0.81,
      0.81,
      0.81,
      0.81,
      0.82,
      0.82,
      0.82,
      0.82,
      0.82,
      0.82,
      0.83,
      0.83,
      0.83,
      0.83,
      0.83,
      0.84,
      0.84,
    ];
    final valAcc = [
      0.49,
      0.63,
      0.58,
      0.65,
      0.68,
      0.65,
      0.71,
      0.72,
      0.73,
      0.72,
      0.73,
      0.75,
      0.75,
      0.76,
      0.78,
      0.75,
      0.78,
      0.79,
      0.78,
      0.79,
      0.79,
      0.80,
      0.80,
      0.80,
      0.80,
      0.80,
      0.80,
      0.81,
      0.81,
      0.81,
      0.81,
      0.81,
      0.82,
      0.82,
      0.82,
      0.82,
      0.82,
      0.82,
      0.82,
      0.83,
      0.83,
      0.83,
      0.83,
      0.84,
      0.83,
      0.84,
      0.84,
      0.84,
      0.84,
      0.848,
    ];

    return _buildDualLineChart(
      isDark: isDark,
      line1: trainAcc,
      line2: valAcc,
      label1: 'Train Accuracy',
      label2: 'Validation Accuracy',
      color1: AppColors.primaryLight,
      color2: AppColors.accent,
      yInterval: 0.1,
      xInterval: 10,
      xLabel: 'Epoque',
      yLabel: '',
      line2Dashed: true,
      isPercent: true,
    );
  }

  // Matrice de confusion avec les vraies valeurs du rapport
  Widget _buildConfusionMatrix(bool isDark) {
    // Precision par classe issue du rapport (page 4)
    final classScores = [
      ('Avion', 0.862, 0.865, 0.864), // recall, precision, f1
      ('Automobile', 0.940, 0.906, 0.923),
      ('Oiseau', 0.783, 0.827, 0.804),
      ('Chat', 0.653, 0.780, 0.711),
      ('Cerf', 0.851, 0.820, 0.835),
      ('Chien', 0.741, 0.843, 0.789),
      ('Grenouille', 0.931, 0.794, 0.857),
      ('Cheval', 0.872, 0.906, 0.888),
      ('Bateau', 0.919, 0.913, 0.916),
      ('Camion', 0.931, 0.829, 0.877),
    ];

    final surfaceColor = isDark ? AppColorsDark.surface : AppColors.surface;

    return Card(
      color: surfaceColor,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // En-tete colonnes
            Row(
              children: [
                const SizedBox(width: 80),
                Expanded(
                  child: Text('Recall',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? AppColorsDark.textMuted
                              : AppColors.textMuted)),
                ),
                Expanded(
                  child: Text('Precision',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? AppColorsDark.textMuted
                              : AppColors.textMuted)),
                ),
                Expanded(
                  child: Text('F1',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? AppColorsDark.textMuted
                              : AppColors.textMuted)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...classScores.map((c) {
              final recall = c.$2;
              final precision = c.$3;
              final f1 = c.$4;
              final recallColor = isDark
                  ? AppColorsDark.confidenceColor(recall)
                  : AppColors.confidenceColor(recall);
              final precColor = isDark
                  ? AppColorsDark.confidenceColor(precision)
                  : AppColors.confidenceColor(precision);
              final f1Color = isDark
                  ? AppColorsDark.confidenceColor(f1)
                  : AppColors.confidenceColor(f1);

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    SizedBox(
                      width: 80,
                      child: Text(
                        c.$1,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: isDark
                              ? AppColorsDark.textPrimary
                              : AppColors.textPrimary,
                        ),
                      ),
                    ),
                    Expanded(
                        child: _ScoreBar(score: recall, color: recallColor)),
                    const SizedBox(width: 4),
                    Expanded(
                        child: _ScoreBar(score: precision, color: precColor)),
                    const SizedBox(width: 4),
                    Expanded(child: _ScoreBar(score: f1, color: f1Color)),
                  ],
                ),
              );
            }),
            const SizedBox(height: 12),
            Text(
              'Chat : classe la plus difficile (F1=71.1%) — confusion chien/chat classique sur CIFAR-10.',
              style: GoogleFonts.poppins(
                fontSize: 10,
                color: isDark ? AppColorsDark.textMuted : AppColors.textMuted,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Onglet LSTM TSLA
  Widget _buildLstmTab(bool isDark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Metriques globales LSTM
          _buildGlobalMetricsLstm(isDark),
          const SizedBox(height: 20),

          // Courbe MSE
          _buildSectionTitle(
              'Courbes MSE — StockLSTM TSLA (20 époques)', isDark),
          const SizedBox(height: 10),
          _buildLstmMseChart(isDark),
          const SizedBox(height: 20),

          // Tableau des 10 premieres predictions
          _buildSectionTitle(
              'Exemples de prédictions (10 premiers jours de test)', isDark),
          const SizedBox(height: 10),
          _buildPredictionsTable(isDark),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildGlobalMetricsLstm(bool isDark) {
    final metrics = [
      ('MAPE', '7.91%', AppColors.success, Icons.percent_rounded),
      ('MAE', '\$11.04/j', AppColors.secondary, Icons.show_chart_rounded),
      ('RMSE', '\$15.14/j', AppColors.primaryLight, Icons.analytics_outlined),
      ('val_MSE', '0.000693', AppColors.accent, Icons.memory_rounded),
    ];
    return _buildMetricsRow(metrics, isDark);
  }

  // Courbe MSE LSTM (reproduit "Courbes MSE - StockLSTM TSLA")
  Widget _buildLstmMseChart(bool isDark) {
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

    final surfaceColor = isDark ? AppColorsDark.surface : AppColors.surface;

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
                _LegendDot(color: AppColors.secondary, label: 'Train MSE'),
                _LegendDot(
                    color: AppColors.accent,
                    label: 'Validation MSE',
                    dashed: true),
                _LegendDot(
                    color: AppColors.success,
                    label: 'Meilleure epoque : 17',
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
                        x: 16,
                        color: AppColors.success,
                        strokeWidth: 1.5,
                        dashArray: [4, 3],
                      ),
                    ],
                  ),
                  lineBarsData: [
                    LineChartBarData(
                      spots: List.generate(trainMse.length,
                          (i) => FlSpot(i.toDouble(), trainMse[i])),
                      isCurved: true,
                      color: AppColors.secondary,
                      barWidth: 2,
                      dotData: const FlDotData(show: false),
                    ),
                    LineChartBarData(
                      spots: List.generate(valMse.length,
                          (i) => FlSpot(i.toDouble(), valMse[i])),
                      isCurved: true,
                      color: AppColors.accent,
                      barWidth: 2,
                      dashArray: [5, 3],
                      dotData: const FlDotData(show: false),
                    ),
                  ],
                ),
                duration: const Duration(milliseconds: 400),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Tableau des 10 premieres predictions (rapport page 4)
  Widget _buildPredictionsTable(bool isDark) {
    final data = [
      (1, 89.17, 85.46, -3.71),
      (2, 82.76, 85.80, 3.04),
      (3, 86.06, 85.66, -0.40),
      (4, 81.39, 85.47, 4.08),
      (5, 81.15, 84.92, 3.77),
      (6, 82.45, 84.18, 1.72),
      (7, 86.37, 83.46, -2.91),
      (8, 86.14, 83.10, -3.04),
      (9, 83.16, 82.98, -0.19),
      (10, 85.61, 82.81, -2.81),
    ];

    final surfaceColor = isDark ? AppColorsDark.surface : AppColors.surface;
    final textColor =
        isDark ? AppColorsDark.textPrimary : AppColors.textPrimary;
    final mutedColor = isDark ? AppColorsDark.textMuted : AppColors.textMuted;
    final borderColor = isDark ? AppColorsDark.border : AppColors.background;

    return Card(
      color: surfaceColor,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            // En-tete
            Row(
              children: ['Jour', 'Réel (\$)', 'Prédit (\$)', 'Ecart (\$)']
                  .map((h) => Expanded(
                        child: Text(
                          h,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: mutedColor,
                          ),
                        ),
                      ))
                  .toList(),
            ),
            Divider(color: borderColor),
            ...data.map((row) {
              final ecartColor = row.$4 >= 0
                  ? (isDark ? AppColorsDark.success : AppColors.success)
                  : (isDark ? AppColorsDark.error : AppColors.error);
              final ecartSign = row.$4 >= 0 ? '+' : '';
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${row.$1}',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.robotoMono(
                            fontSize: 11, color: mutedColor),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        '\$${row.$2.toStringAsFixed(2)}',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.robotoMono(
                            fontSize: 11, color: textColor),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        '\$${row.$3.toStringAsFixed(2)}',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.robotoMono(
                          fontSize: 11,
                          color: AppColors.secondary,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        '$ecartSign\$${row.$4.abs().toStringAsFixed(2)}',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.robotoMono(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: ecartColor,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  // Helpers partages

  Widget _buildSectionTitle(String title, bool isDark) {
    return Text(
      title,
      style: GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: isDark ? AppColorsDark.textPrimary : AppColors.textPrimary,
      ),
    );
  }

  Widget _buildMetricsRow(
      List<(String, String, Color, IconData)> metrics, bool isDark) {
    final surfaceColor = isDark ? AppColorsDark.surface : AppColors.surface;
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      childAspectRatio: 2.6,
      children: metrics.map((m) {
        return Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: m.$3.withValues(alpha: 0.2)),
          ),
          child: Row(
            children: [
              Icon(m.$4, color: m.$3, size: 18),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    m.$2,
                    style: GoogleFonts.robotoMono(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: m.$3,
                    ),
                  ),
                  Text(
                    m.$1,
                    style: GoogleFonts.poppins(
                      fontSize: 9,
                      color: isDark
                          ? AppColorsDark.textMuted
                          : AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  // Graphique double courbe generique
  Widget _buildDualLineChart({
    required bool isDark,
    required List<double> line1,
    required List<double> line2,
    required String label1,
    required String label2,
    required Color color1,
    required Color color2,
    required double yInterval,
    required double xInterval,
    required String xLabel,
    required String yLabel,
    bool line2Dashed = false,
    bool isPercent = false,
  }) {
    final surfaceColor = isDark ? AppColorsDark.surface : AppColors.surface;
    final allVals = [...line1, ...line2];
    final minY = (allVals.reduce((a, b) => a < b ? a : b) - yInterval / 2)
        .clamp(0.0, double.infinity);
    final maxY = allVals.reduce((a, b) => a > b ? a : b) + yInterval / 2;

    return Card(
      color: surfaceColor,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _LegendDot(color: color1, label: label1),
                const SizedBox(width: 20),
                _LegendDot(color: color2, label: label2, dashed: line2Dashed),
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
                    horizontalInterval: yInterval,
                    getDrawingHorizontalLine: (_) => FlLine(
                      color: isDark
                          ? const Color(0xFF1E2A3A)
                          : AppColors.background,
                      strokeWidth: 1,
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  minY: minY,
                  maxY: maxY,
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: yInterval,
                        reservedSize: 40,
                        getTitlesWidget: (v, _) => Text(
                          isPercent
                              ? '${(v * 100).toStringAsFixed(0)}%'
                              : v.toStringAsFixed(2),
                          style: GoogleFonts.robotoMono(
                            fontSize: 9,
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
                        interval: xInterval,
                        getTitlesWidget: (v, _) => Text(
                          '${v.toInt()}',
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
                  lineBarsData: [
                    LineChartBarData(
                      spots: List.generate(
                          line1.length, (i) => FlSpot(i.toDouble(), line1[i])),
                      isCurved: true,
                      color: color1,
                      barWidth: 2,
                      dotData: const FlDotData(show: false),
                    ),
                    LineChartBarData(
                      spots: List.generate(
                          line2.length, (i) => FlSpot(i.toDouble(), line2[i])),
                      isCurved: true,
                      color: color2,
                      barWidth: 2,
                      dashArray: line2Dashed ? [5, 3] : null,
                      dotData: const FlDotData(show: false),
                    ),
                  ],
                ),
                duration: const Duration(milliseconds: 400),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Barre de score compacte pour la matrice
class _ScoreBar extends StatelessWidget {
  final double score;
  final Color color;
  const _ScoreBar({required this.score, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: score),
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeOut,
          builder: (_, v, __) => LinearProgressIndicator(
            value: v,
            backgroundColor: AppColors.background,
            valueColor: AlwaysStoppedAnimation(color),
            minHeight: 6,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          '${(score * 100).toStringAsFixed(0)}%',
          style: GoogleFonts.robotoMono(
            fontSize: 9,
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  final bool dashed;
  const _LegendDot(
      {required this.color, required this.label, this.dashed = false});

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
