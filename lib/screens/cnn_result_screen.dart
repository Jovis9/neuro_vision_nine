// lib/screens/cnn_result_screen.dart
// Ecran de resultat CNN : affiche la classe predite, le score de confiance
// et les barres de progression pour les 10 classes CIFAR-10.
// La sauvegarde est connectee a Hive (persistante entre redemarrages).

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:share_plus/share_plus.dart';
import '../models/prediction_result.dart';
import '../theme/app_theme.dart';
import '../widgets/result_bar_widget.dart';

class CnnResultScreen extends StatefulWidget {
  final PredictionResult result;
  final File? imageFile;

  const CnnResultScreen({
    super.key,
    required this.result,
    this.imageFile,
  });

  @override
  State<CnnResultScreen> createState() => _CnnResultScreenState();
}

class _CnnResultScreenState extends State<CnnResultScreen> {
  // Suivi de l'etat de sauvegarde pour eviter les doublons
  // et donner un retour visuel a l'utilisateur
  bool _isSaved = false;
  bool _isSaving = false;

  void _shareResult() {
    final text = 'Neuro Vision Nine - Classification CNN\n'
        'Classe détectée : ${widget.result.predictedClass}\n'
        'Confiance : ${(widget.result.confidence * 100).toStringAsFixed(1)}%\n'
        'Temps d\'inférence : ${widget.result.inferenceTimeMs} ms';
    Share.share(text, subject: 'Résultat Neuro Vision Nine CNN');
  }

  // Sauvegarde dans Hive — persistante entre redemarrages
  Future<void> _saveToHistory() async {
    // Eviter un double clic ou une re-sauvegarde
    if (_isSaved || _isSaving) return;

    setState(() => _isSaving = true);

    try {
      final box = Hive.box<PredictionResult>('history');

      // Le PredictionResult est deja correctement construit par CnnClassifier
      // On l'ajoute directement dans la box Hive
      await box.add(widget.result);

      if (mounted) {
        setState(() {
          _isSaved = true;
          _isSaving = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Résultat sauvegardé dans l\'historique',
              style: GoogleFonts.poppins(fontSize: 13),
            ),
            backgroundColor: AppColors.success,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Erreur de sauvegarde : ${e.toString()}',
              style: GoogleFonts.poppins(fontSize: 13),
            ),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final confidenceColor = AppColors.confidenceColor(widget.result.confidence);
    final topClasses = widget.result.topClasses;
    final isUncertain = widget.result.predictedClass == unknownClassLabel;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Résultat CNN'),
        leading: const BackButton(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined, color: Colors.white),
            onPressed: _shareResult,
            tooltip: 'Partager',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Card de resultat principal
            _buildMainResultCard(confidenceColor, isUncertain),
            const SizedBox(height: 16),

            // Titre section barres
            Text(
              'Toutes les classes CIFAR-10',
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),

            // Barres de confiance animees pour les 10 classes
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: topClasses.map((entry) {
                    final isTop = entry.key == widget.result.predictedClass;
                    return ConfidenceBarWidget(
                      className: entry.key,
                      score: entry.value,
                      isTopClass: isTop,
                    );
                  }).toList(),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Temps d'inference
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.timer_outlined,
                    size: 14, color: AppColors.textMuted),
                const SizedBox(width: 4),
                Text(
                  'Inference : ${widget.result.inferenceTimeMs} ms',
                  style: GoogleFonts.robotoMono(
                    fontSize: 12,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Actions : Nouvelle analyse et Sauvegarder
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Nouvelle analyse'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildSaveButton(),
                ),
              ],
            ),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  // Bouton Sauvegarder avec 3 etats : normal / chargement / deja sauvegarde
  Widget _buildSaveButton() {
    if (_isSaved) {
      // Etat : deja sauvegarde — bouton desactive avec icone check
      return OutlinedButton.icon(
        onPressed: null,
        icon: const Icon(Icons.check_circle_outline_rounded,
            color: AppColors.success, size: 18),
        label: Text(
          'Sauvegarde',
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.success,
          ),
        ),
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: AppColors.success),
        ),
      );
    }

    if (_isSaving) {
      // Etat : sauvegarde en cours — spinner
      return OutlinedButton.icon(
        onPressed: null,
        icon: const SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: AppColors.primary,
          ),
        ),
        label: const Text('Sauvegarde...'),
      );
    }

    // Etat normal
    return OutlinedButton(
      onPressed: _saveToHistory,
      child: const Text('Sauvegarder'),
    );
  }

  // Card principale avec image, classe et badge de confiance
  Widget _buildMainResultCard(Color confidenceColor, bool isUncertain) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: confidenceColor.withValues(alpha: 0.4),
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          // Previsualisation de l'image analysee
          if (widget.imageFile != null)
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: Image.file(
                  widget.imageFile!,
                  fit: BoxFit.cover,
                ),
              ),
            ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    // Icone de classe
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.image_search_rounded,
                        color: AppColors.primary,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.result.predictedClass,
                            style: GoogleFonts.poppins(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            isUncertain
                                ? 'Le modele ne reconnait pas clairement cette image'
                                : 'Classe CIFAR-10 n°'
                                    '${cifarClasses.indexOf(widget.result.predictedClass) + 1}',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Score en %
                    Text(
                      '${(widget.result.confidence * 100).toStringAsFixed(1)}%',
                      style: GoogleFonts.robotoMono(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: confidenceColor,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Badge niveau de confiance
                ConfidenceBadge(score: widget.result.confidence),

                // Avertissement si score faible
                if (isUncertain || widget.result.confidence < 0.60) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.warning_amber_outlined,
                            size: 16, color: AppColors.warning),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            isUncertain
                                ? 'Prediction incertaine : essayez une image centree, nette et proche du style CIFAR-10.'
                                : 'Essayez une image plus nette pour de meilleurs resultats.',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: AppColors.warning,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
