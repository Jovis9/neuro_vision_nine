// lib/screens/home_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/prediction_result.dart';
import '../theme/app_theme.dart';
import '../theme/theme_notifier.dart';
import '../widgets/result_bar_widget.dart';

class HomeScreen extends ConsumerWidget {
  final VoidCallback onNavigateCnn;
  final VoidCallback onNavigateLstm;
  final String? lastResultType;
  final String? lastResultLabel;
  final double? lastResultScore;
  final DateTime? lastResultTime;

  const HomeScreen({
    super.key,
    required this.onNavigateCnn,
    required this.onNavigateLstm,
    this.lastResultType,
    this.lastResultLabel,
    this.lastResultScore,
    this.lastResultTime,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(isDarkProvider);

    return Scaffold(
      // Pas d'AppBar ici : elle est geree par le MainShell
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _buildWelcomeBanner(context, isDark),
            const SizedBox(height: 20),
            _buildMetricsRow(context, isDark),
            const SizedBox(height: 24),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Choisissez un module',
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: isDark
                      ? AppColorsDark.textPrimary
                      : AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Deux modules disponibles',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: isDark ? AppColorsDark.textMuted : AppColors.textMuted,
                ),
              ),
            ),
            const SizedBox(height: 14),
            ModuleCard(
              title: 'Classification CNN',
              subtitle: 'CIFAR-10 - 10 classes',
              description: 'Identifie avion, chat, chien, voiture et 6 autres '
                  'catégories avec un réseau convolutif.',
              icon: Icons.image_search_rounded,
              gradient: AppGradients.getCnnCard(isDark),
              onTap: onNavigateCnn,
            ),
            const SizedBox(height: 14),
            ModuleCard(
              title: 'Prédiction boursière',
              subtitle: 'LSTM - Actions TSLA',
              description: 'Prédit le prix J+X à partir des 120 derniers jours '
                  'en utilisant un réseau récurrent.',
              icon: Icons.show_chart_outlined,
              gradient: AppGradients.getLstmCard(isDark),
              onTap: onNavigateLstm,
            ),
            const SizedBox(height: 24),
            _buildLastAnalysisWidget(context, isDark),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeBanner(BuildContext context, bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark
            ? AppColorsDark.surfaceVariant
            : AppColors.primary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark
              ? AppColorsDark.border
              : AppColors.primary.withValues(alpha: 0.12),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tableau de bord',
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isDark ? AppColorsDark.primary : AppColors.primary,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Neuro Vision Nine — Classification CIFAR-10 & Prediction Boursière',
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: isDark ? AppColorsDark.textMuted : AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricsRow(BuildContext context, bool isDark) {
    final metrics = [
      _MetricData(
        label: 'Accuracy CNN',
        value: '84.83%',
        icon: Icons.trending_up_rounded,
        color: isDark ? AppColorsDark.success : AppColors.success,
      ),
      _MetricData(
        label: 'Loss CNN',
        value: '0.4599',
        icon: Icons.show_chart_rounded,
        color: isDark ? AppColorsDark.secondary : AppColors.secondary,
      ),
      _MetricData(
        label: 'Époques',
        value: '50',
        icon: Icons.loop_rounded,
        color: isDark ? AppColorsDark.primaryLight : AppColors.primaryLight,
      ),
      _MetricData(
        label: 'Paramètres',
        value: '1.5M',
        icon: Icons.memory_rounded,
        color: isDark ? AppColorsDark.accent : AppColors.accent,
      ),
    ];

    return Row(
      children: metrics.map((m) {
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: _MetricCard(data: m, isDark: isDark),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildLastAnalysisWidget(BuildContext context, bool isDark) {
    final box = Hive.box<PredictionResult>('history');
    PredictionResult? fallback;
    if (box.isNotEmpty) {
      fallback = box.getAt(box.length - 1);
    }
    final effectiveLabel = lastResultLabel ?? fallback?.predictedClass;
    final effectiveType = lastResultType ?? fallback?.moduleType;
    final effectiveScore = lastResultScore ?? fallback?.confidence;

    final surfaceColor = isDark ? AppColorsDark.surface : AppColors.surface;
    final mutedColor = isDark ? AppColorsDark.textMuted : AppColors.textMuted;
    final textColor =
        isDark ? AppColorsDark.textPrimary : AppColors.textPrimary;
    final borderColor = isDark ? AppColorsDark.border : AppColors.background;

    if (effectiveLabel == null) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: surfaceColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor, width: 1.5),
        ),
        child: Row(
          children: [
            Icon(Icons.history, color: mutedColor, size: 20),
            const SizedBox(width: 12),
            Text(
              'Aucune analyse precedente',
              style: GoogleFonts.poppins(fontSize: 13, color: mutedColor),
            ),
          ],
        ),
      );
    }

    final score = effectiveScore ?? 0.0;
    final isLstm = effectiveType == 'LSTM';
    final dotColor = isLstm
        ? (isDark ? AppColorsDark.secondary : AppColors.secondary)
        : (isDark ? AppColorsDark.primary : AppColors.primary);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Dernière analyse',
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: mutedColor,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: dotColor,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  effectiveLabel,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
              ),
              Text(
                '${(score * 100).toStringAsFixed(1)}%',
                style: GoogleFonts.robotoMono(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: (isDark
                      ? AppColorsDark.confidenceColor(score)
                      : AppColors.confidenceColor(score)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Donnee d'une metrique du modele
class _MetricData {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  _MetricData({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });
}

// Card compacte d'une metrique
class _MetricCard extends StatelessWidget {
  final _MetricData data;
  final bool isDark;

  const _MetricCard({required this.data, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final surfaceColor = isDark ? AppColorsDark.surface : AppColors.surface;
    final textColor =
        isDark ? AppColorsDark.textPrimary : AppColors.textPrimary;
    final mutedColor = isDark ? AppColorsDark.textMuted : AppColors.textMuted;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: data.color.withValues(alpha: 0.2),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(data.icon, size: 16, color: data.color),
          const SizedBox(height: 6),
          Text(
            data.value,
            style: GoogleFonts.robotoMono(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            data.label,
            style: GoogleFonts.poppins(
              fontSize: 8,
              color: mutedColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
