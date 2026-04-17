// lib/widgets/result_bar_widget.dart
// Barre de progression animee representant le score de confiance d'une classe.
// Utilisee dans l'ecran de resultat CNN pour afficher le top 10.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

class ConfidenceBarWidget extends StatelessWidget {
  final String className;
  final double score; // Valeur entre 0.0 et 1.0
  final bool isTopClass; // Met en evidence la classe gagnante

  const ConfidenceBarWidget({
    super.key,
    required this.className,
    required this.score,
    this.isTopClass = false,
  });

  @override
  Widget build(BuildContext context) {
    final color =
        isTopClass ? AppColors.confidenceColor(score) : AppColors.primaryLight;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          // Nom de la classe (largeur fixe pour aligner les barres)
          SizedBox(
            width: 110,
            child: Text(
              className,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: isTopClass ? FontWeight.w600 : FontWeight.w400,
                color: isTopClass ? AppColors.textPrimary : AppColors.textMuted,
              ),
            ),
          ),
          // Barre de progression animee (duree 600ms, ease-out)
          Expanded(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.0, end: score),
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeOut,
              builder: (context, value, child) {
                return LinearProgressIndicator(
                  value: value,
                  backgroundColor: AppColors.background,
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                  minHeight: isTopClass ? 8 : 6,
                  borderRadius: BorderRadius.circular(4),
                );
              },
            ),
          ),
          const SizedBox(width: 8),
          // Pourcentage
          SizedBox(
            width: 44,
            child: Text(
              '${(score * 100).toStringAsFixed(1)}%',
              textAlign: TextAlign.right,
              style: GoogleFonts.robotoMono(
                fontSize: 11,
                fontWeight: isTopClass ? FontWeight.w600 : FontWeight.w400,
                color: isTopClass ? color : AppColors.textMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Badge de confiance colore selon le score

class ConfidenceBadge extends StatelessWidget {
  final double score;
  final String? label;

  const ConfidenceBadge({super.key, required this.score, this.label});

  String get _levelLabel {
    if (score >= 0.70) return 'Haute confiance';
    if (score >= 0.50) return 'Confiance moyenne';
    return 'Faible confiance';
  }

  @override
  Widget build(BuildContext context) {
    final color = AppColors.confidenceColor(score);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        label ?? _levelLabel,
        style: GoogleFonts.poppins(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: color,
        ),
      ),
    );
  }
}

// ModuleCard - Carte d'acces rapide sur l'ecran d'accueil

class ModuleCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String description;
  final IconData icon;
  final Gradient gradient;
  final VoidCallback onTap;

  const ModuleCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.icon,
    required this.gradient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icone du module
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: Colors.white, size: 28),
            ),
            const SizedBox(height: 16),
            // Titre du module
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            Text(
              subtitle,
              style: GoogleFonts.poppins(fontSize: 11, color: Colors.white70),
            ),
            const SizedBox(height: 8),
            Text(
              description,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: Colors.white.withValues(alpha: 0.85),
              ),
            ),
            const SizedBox(height: 16),
            // Bouton CTA
            Row(
              children: [
                Text(
                  'Analyser une image',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(Icons.arrow_forward, color: Colors.white, size: 16),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// HistoryTile - Entree dans le journal des analyses

class HistoryTile extends StatelessWidget {
  final String moduleType; // 'CNN' ou 'LSTM'
  final String result; // Classe ou valeur predite
  final double score; // Score de confiance
  final DateTime timestamp;

  const HistoryTile({
    super.key,
    required this.moduleType,
    required this.result,
    required this.score,
    required this.timestamp,
  });

  String get _timeAgo {
    final diff = DateTime.now().difference(timestamp);
    if (diff.inMinutes < 60) return 'il y a ${diff.inMinutes} min';
    if (diff.inHours < 24) return 'il y a ${diff.inHours}h';
    return 'il y a ${diff.inDays}j';
  }

  @override
  Widget build(BuildContext context) {
    final isLstm = moduleType == 'LSTM';
    final badgeColor = isLstm ? AppColors.secondary : AppColors.primary;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 3),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        // Badge type module
        leading: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: badgeColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            moduleType,
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: badgeColor,
            ),
          ),
        ),
        // Resultat et barre de confiance
        title: Text(
          result,
          style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            LinearProgressIndicator(
              value: score,
              backgroundColor: AppColors.background,
              valueColor: AlwaysStoppedAnimation<Color>(
                AppColors.confidenceColor(score),
              ),
              borderRadius: BorderRadius.circular(4),
              minHeight: 4,
            ),
          ],
        ),
        // Score et timestamp
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${(score * 100).toStringAsFixed(1)}%',
              style: GoogleFonts.robotoMono(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.confidenceColor(score),
              ),
            ),
            Text(
              _timeAgo,
              style: GoogleFonts.poppins(
                fontSize: 10,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// LoadingOverlay - Recouvrement semi-transparent pendant l'inference

class LoadingOverlay extends StatelessWidget {
  final String message;

  const LoadingOverlay({super.key, this.message = 'Analyse en cours...'});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withValues(alpha: 0.6),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(
              color: Colors.white,
              strokeWidth: 3,
            ),
            const SizedBox(height: 20),
            Text(
              message,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
