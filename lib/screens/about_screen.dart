// lib/screens/about_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../theme/theme_notifier.dart';

class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(isDarkProvider);
    final surfaceColor = isDark ? AppColorsDark.surface : AppColors.surface;
    final textColor =
        isDark ? AppColorsDark.textPrimary : AppColors.textPrimary;
    final mutedColor = isDark ? AppColorsDark.textMuted : AppColors.textMuted;

    return Scaffold(
      appBar: AppBar(
        title: const Text('A propos'),
        leading: const BackButton(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildHeader(isDark),
            const SizedBox(height: 20),
            _buildInfoCard(
              title: 'Projet',
              icon: Icons.school_outlined,
              isDark: isDark,
              surfaceColor: surfaceColor,
              children: [
                _InfoRow('Nom', 'Neuro Vision Nine', textColor, mutedColor),
                _InfoRow('Type', 'Application mobile Flutter', textColor,
                    mutedColor),
                _InfoRow('Établissement', 'ENSPD', textColor, mutedColor),
                _InfoRow('Filière', 'SDIA', textColor, mutedColor),
                _InfoRow('Année', '2024 - 2025', textColor, mutedColor),
                _InfoRow('Version', '1.0.0', textColor, mutedColor),
              ],
            ),
            const SizedBox(height: 12),
            _buildInfoCard(
              title: 'Supervision',
              icon: Icons.supervised_user_circle_outlined,
              isDark: isDark,
              surfaceColor: surfaceColor,
              children: [
                _InfoRow('Superviseur 1', 'Dr. NOULAPEU N. A.', textColor,
                    mutedColor),
                _InfoRow('Superviseur 2', 'M. FOFIE D.', textColor, mutedColor),
                _InfoRow('Cours', 'Deep Learning', textColor, mutedColor),
              ],
            ),
            const SizedBox(height: 12),
            _buildInfoCard(
              title: 'Modules IA',
              icon: Icons.psychology_outlined,
              isDark: isDark,
              surfaceColor: surfaceColor,
              children: [
                _InfoRow('Mission 1', 'CNN — Classification CIFAR-10',
                    textColor, mutedColor),
                _InfoRow(
                    'Mission 2',
                    'StockLSTM — Prediction TSLA (Yahoo Finance)',
                    textColor,
                    mutedColor),
                _InfoRow('Framework', 'TensorFlow 2.15 / Keras', textColor,
                    mutedColor),
                _InfoRow('Déploiement', 'TensorFlow Lite (TFLite)', textColor,
                    mutedColor),
                _InfoRow('Accuracy CNN', '84.83% sur jeu de test', textColor,
                    mutedColor),
                _InfoRow('MAPE LSTM', '7.91% — MAE \$11.04/j', textColor,
                    mutedColor),
              ],
            ),
            const SizedBox(height: 12),
            _buildInfoCard(
              title: 'Données',
              icon: Icons.dataset_outlined,
              isDark: isDark,
              surfaceColor: surfaceColor,
              children: [
                _InfoRow('CNN', 'CIFAR-10 — 60 000 images 32x32', textColor,
                    mutedColor),
                _InfoRow('LSTM', 'TSLA Yahoo Finance 2019–2024', textColor,
                    mutedColor),
                _InfoRow('Fenetre LSTM', '60 jours → prédiction J+X', textColor,
                    mutedColor),
                _InfoRow('Normalisation', 'MinMaxScaler [8.34, 222.21]',
                    textColor, mutedColor),
              ],
            ),
            const SizedBox(height: 12),
            _buildInfoCard(
              title: 'Technologies',
              icon: Icons.code_rounded,
              isDark: isDark,
              surfaceColor: surfaceColor,
              children: [
                _InfoRow(
                    'Frontend', 'Flutter 3.x / Dart', textColor, mutedColor),
                _InfoRow('Moteur IA', 'tflite_flutter', textColor, mutedColor),
                _InfoRow('Graphiques', 'fl_chart', textColor, mutedColor),
                _InfoRow('Etat global', 'Riverpod', textColor, mutedColor),
                _InfoRow('Stockage', 'Hive (local)', textColor, mutedColor),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              'Neuro Vision Nine © 2025\nTous droits réservés',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 11,
                color: mutedColor,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(bool isDark) {
    return Column(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            gradient: AppGradients.splash,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.3),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Image.asset(
              'assets/images/logo.png',
              fit: BoxFit.cover,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Neuro Vision Nine',
          style: GoogleFonts.poppins(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: isDark ? AppColorsDark.textPrimary : AppColors.textPrimary,
          ),
        ),
        Text(
          'Deep Learning Application',
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: isDark ? AppColorsDark.textMuted : AppColors.textMuted,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoCard({
    required String title,
    required IconData icon,
    required bool isDark,
    required Color surfaceColor,
    required List<Widget> children,
  }) {
    final primaryColor = isDark ? AppColorsDark.primary : AppColors.primary;
    return Container(
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColorsDark.border : AppColors.background,
        ),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Icon(icon, size: 18, color: primaryColor),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: primaryColor,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          ...children,
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Color textColor;
  final Color mutedColor;

  const _InfoRow(this.label, this.value, this.textColor, this.mutedColor);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label,
                style: GoogleFonts.poppins(fontSize: 12, color: mutedColor)),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: textColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
