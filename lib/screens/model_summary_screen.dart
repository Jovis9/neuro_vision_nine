// lib/screens/model_summary_screen.dart
// Resume technique des architectures CNN et LSTM.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../theme/theme_notifier.dart';

class ModelSummaryScreen extends ConsumerStatefulWidget {
  const ModelSummaryScreen({super.key});

  @override
  ConsumerState<ModelSummaryScreen> createState() => _ModelSummaryScreenState();
}

class _ModelSummaryScreenState extends ConsumerState<ModelSummaryScreen>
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
        title: const Text('Resume technique'),
        leading: const BackButton(color: Colors.white),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          labelStyle: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
          tabs: const [
            Tab(text: 'CustomCNN'),
            Tab(text: 'StockLSTM'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_buildCnnTab(isDark), _buildLstmTab(isDark)],
      ),
    );
  }

  // Onglet CNN — source : rapport_cnn_cifar10
  Widget _buildCnnTab(bool isDark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // En-tete du modele
          _buildModelHeader(
            name: 'CustomCNN — CIFAR-10',
            detail:
                'TensorFlow 2.15 · Keras API Subclassing · ~1 500 000 params',
            isDark: isDark,
          ),
          const SizedBox(height: 16),

          // Metriques finales (rapport page 1)
          _buildSectionTitle('Metriques finales', isDark),
          const SizedBox(height: 8),
          _buildKeyValueGrid([
            ('Test Accuracy', '84.83%', AppColors.success),
            ('Test Loss', '0.4599', AppColors.secondary),
            ('Macro F1', '84.6%', AppColors.primaryLight),
            ('Epoques', '50 / 50', AppColors.accent),
            ('Batch size', '64', AppColors.textMuted),
            ('Objectif', '+14.83 pts', AppColors.success),
          ], isDark),
          const SizedBox(height: 20),

          // Architecture complete (rapport page 2-3)
          _buildSectionTitle(
            'Architecture — forward pass',
            isDark,
          ),
          const SizedBox(height: 8),
          _buildLayerTable(
            isDark: isDark,
            headers: ['Couche / Bloc', 'Output Shape', 'Notes'],
            rows: [
              // Augmentation
              [
                'augmentation',
                '(B, 32, 32, 3)',
                'RandomFlip · RandomRotation(0.1) · RandomZoom(0.1)',
              ],
              // Bloc 1 - filters=32
              [
                'conv1',
                '(B, 32, 32, 32)',
                'filters=32, kernel=3x3, padding=same, relu',
              ],
              ['bn1', '(B, 32, 32, 32)', 'BatchNormalization'],
              [
                'conv2',
                '(B, 32, 32, 32)',
                'filters=32, kernel=3x3, padding=same, relu',
              ],
              ['bn2', '(B, 32, 32, 32)', 'BatchNormalization'],
              ['pool1', '(B, 16, 16, 32)', 'MaxPooling2D pool=2x2'],
              ['drop1', '(B, 16, 16, 32)', 'Dropout rate=0.25'],
              // Bloc 2 - filters=64
              [
                'conv3',
                '(B, 16, 16, 64)',
                'filters=64, kernel=3x3, padding=same, relu',
              ],
              ['bn3', '(B, 16, 16, 64)', 'BatchNormalization'],
              [
                'conv4',
                '(B, 16, 16, 64)',
                'filters=64, kernel=3x3, padding=same, relu',
              ],
              ['bn4', '(B, 16, 16, 64)', 'BatchNormalization'],
              ['pool2', '(B, 8, 8, 64)', 'MaxPooling2D pool=2x2'],
              ['drop2', '(B, 8, 8, 64)', 'Dropout rate=0.25'],
              // Bloc 3 - filters=128
              [
                'conv5',
                '(B, 8, 8, 128)',
                'filters=128, kernel=3x3, padding=same, relu',
              ],
              ['bn5', '(B, 8, 8, 128)', 'BatchNormalization'],
              [
                'conv6',
                '(B, 8, 8, 128)',
                'filters=128, kernel=3x3, padding=same, relu',
              ],
              ['bn6', '(B, 8, 8, 128)', 'BatchNormalization'],
              ['pool3', '(B, 4, 4, 128)', 'MaxPooling2D pool=2x2'],
              ['drop3', '(B, 4, 4, 128)', 'Dropout rate=0.25'],
              // Classificateur MLP
              ['flatten', '(B, 2048)', ''],
              ['dense1', '(B, 512)', 'units=512, relu'],
              ['bn7', '(B, 512)', 'BatchNormalization'],
              ['drop4', '(B, 512)', 'Dropout rate=0.50'],
              ['dense2', '(B, 256)', 'units=256, relu'],
              ['drop5', '(B, 256)', 'Dropout rate=0.50'],
              [
                'output',
                '(B, 10)',
                'Dense units=10, logits (from_logits=True, pas de softmax)',
              ],
            ],
          ),
          const SizedBox(height: 20),

          // Recapitulatif couches (rapport page 3)
          _buildSectionTitle(
            'Recapitulatif des couches',
            isDark,
          ),
          const SizedBox(height: 8),
          _buildLayerTable(
            isDark: isDark,
            headers: ['Type', 'Nombre', 'Role principal'],
            rows: [
              ['Conv2D', '6', 'Extraction de features spatiales'],
              ['BatchNormalization', '7', 'Stabilisation et acceleration'],
              ['MaxPooling2D', '3', 'Reduction spatiale (x2 chaque fois)'],
              ['Dropout', '5', 'Regularisation anti-overfitting'],
              ['Dense (cachees)', '2', 'Classification non-lineaire'],
              ['Flatten', '1', 'Transition conv → dense'],
              ['Dense (sortie)', '1', 'Logits 10 classes'],
              ['TOTAL', '25', '~1 500 000 parametres'],
            ],
          ),
          const SizedBox(height: 20),

          // Hyperparametres (rapport page 3-4)
          _buildSectionTitle(
            'Hyperparametres d\'entrainement (rapport page 3-4)',
            isDark,
          ),
          const SizedBox(height: 8),
          _buildLayerTable(
            isDark: isDark,
            headers: ['Hyperparametre', 'Valeur', 'Justification'],
            rows: [
              [
                'Optimiseur',
                'Adam',
                'Adaptation automatique du LR par parametre',
              ],
              [
                'Learning rate',
                '0.001 → 0.000125',
                'Reduit par ReduceLROnPlateau',
              ],
              [
                'Fonction de perte',
                'SparseCategoricalCrossentropy',
                'from_logits=True',
              ],
              ['Metrique', 'Accuracy', 'Taux de bonnes predictions'],
              ['Batch size', '64', 'Compromis memoire / gradient'],
              ['Epoques max', '50', 'EarlyStopping patience=8'],
            ],
          ),
          const SizedBox(height: 20),

          // Precision par classe (rapport page 4)
          _buildSectionTitle(
            'Precision par classe — jeu de test',
            isDark,
          ),
          const SizedBox(height: 8),
          _buildClassScoresTable(isDark),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  // Onglet LSTM — source : rapport_lstm_tsla.pdf pages 2-3

  Widget _buildLstmTab(bool isDark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // En-tete du modele
          _buildModelHeader(
            name: 'StockLSTM — TSLA Yahoo Finance',
            detail: 'TensorFlow 2.15 · Keras Subclassing · ~115 000 params',
            isDark: isDark,
          ),
          const SizedBox(height: 16),

          // Metriques finales (rapport page 1)
          _buildSectionTitle('Metriques finales', isDark),
          const SizedBox(height: 8),
          _buildKeyValueGrid([
            ('MAPE', '7.91%', AppColors.success),
            ('MAE reel', '\$11.04/j', AppColors.secondary),
            ('RMSE reel', '\$15.14/j', AppColors.primaryLight),
            ('val_MSE', '0.000693', AppColors.accent),
            ('val_MAE', '0.021578', AppColors.accent),
            ('Convergence', 'Ep. 17/30', AppColors.success),
          ], isDark),
          const SizedBox(height: 20),

          // Dataset (rapport page 2)
          _buildSectionTitle(
            'Dataset TSLA — Yahoo Finance',
            isDark,
          ),
          const SizedBox(height: 8),
          _buildLayerTable(
            isDark: isDark,
            headers: ['Parametre', 'Valeur', 'Detail'],
            rows: [
              ['Ticker', 'TSLA', 'Tesla, Inc. — Nasdaq'],
              ['Periode', '2019 → 2024', '1 566 jours de trading'],
              ['Colonne cible', 'High', 'Prix le plus haut de la journee'],
              ['Prix min', '\$8.34', 'Plus bas historique sur la periode'],
              ['Prix max', '\$222.21', 'Plus haut historique sur la periode'],
              ['Prix moyen', '\$48.95', 'Moyenne sur toute la periode'],
              [
                'Normalisation',
                'MinMaxScaler [0, 1]',
                'Bornes : [8.34, 222.21]',
              ],
              ['Fenetre', '60 jours', 'Sliding Window → prediction J+1'],
              ['Train', '1 054 seq. (70%)', 'Mise a jour des poids'],
              ['Validation', '150 seq. (10%)', 'Suivi EarlyStopping'],
              ['Test', '302 seq. (20%)', 'Evaluation finale + graphique'],
            ],
          ),
          const SizedBox(height: 20),

          // Architecture (rapport page 2-3)
          _buildSectionTitle(
            'Architecture StockLSTM ',
            isDark,
          ),
          const SizedBox(height: 8),
          _buildLayerTable(
            isDark: isDark,
            headers: ['Couche', 'Output Shape', 'Parametres cles'],
            rows: [
              ['Entree', '(B, 60, 1)', 'Sequence 60 jours, 1 feature (High)'],
              ['lstm1', '(B, 60, 128)', 'units=128, return_sequences=True'],
              ['drop1', '(B, 60, 128)', 'Dropout rate=0.3'],
              [
                'lstm2',
                '(B, 64)',
                'units=64, return_sequences=False — dernier etat cache',
              ],
              ['drop2', '(B, 64)', 'Dropout rate=0.3'],
              ['dense1', '(B, 32)', 'units=32, activation=relu'],
              ['drop3', '(B, 32)', 'Dropout rate=0.1'],
              ['output', '(B, 1)', 'units=1, activation=None (regression)'],
            ],
          ),
          const SizedBox(height: 20),

          // Recapitulatif couches (rapport page 3)
          _buildSectionTitle(
            'Recapitulatif des couches ',
            isDark,
          ),
          const SizedBox(height: 8),
          _buildLayerTable(
            isDark: isDark,
            headers: ['Type', 'Nombre', 'Role'],
            rows: [
              ['LSTM', '2', 'Extraction patterns temporels long-terme'],
              ['Dropout', '3', 'Regularisation anti-surapprentissage'],
              ['Dense', '2', 'Regression finale (32 → 1 neurone)'],
              ['TOTAL', '7 couches', '~115 000 parametres entrainables'],
            ],
          ),
          const SizedBox(height: 20),

          // Hyperparametres (rapport page 3)
          _buildSectionTitle(
            'Hyperparametres d\'entrainement ',
            isDark,
          ),
          const SizedBox(height: 8),
          _buildLayerTable(
            isDark: isDark,
            headers: ['Hyperparametre', 'Valeur', 'Justification'],
            rows: [
              ['Optimiseur', 'Adam', 'Adaptation automatique du learning rate'],
              ['Learning rate', '0.001', 'Reduit par ReduceLROnPlateau'],
              [
                'Fonction de perte',
                'MSE',
                'Mean Squared Error — regression continue',
              ],
              [
                'Metriques suivi',
                'MAE + MSE',
                'MAE plus interpretable en unites reelles',
              ],
              ['Batch size', '32', 'Adapte a 1 054 sequences d\'entrainement'],
              ['Epoques max', '30', 'EarlyStopping patience=8'],
              [
                'EarlyStopping',
                'patience=8, restore_best=True',
                'Arret epoque 17',
              ],
              [
                'ReduceLROnPlateau',
                'factor=0.5, patience=6',
                'LR divise par 2 si stagnation',
              ],
            ],
          ),
          const SizedBox(height: 20),

          // Pipeline Sliding Window (rapport page 4-5)
          _buildSectionTitle(
            'Pipeline Sliding Window ',
            isDark,
          ),
          const SizedBox(height: 8),
          _buildLayerTable(
            isDark: isDark,
            headers: ['Etape', 'Operation', 'Entree → Sortie'],
            rows: [
              ['1', 'Chargement CSV', '1566 lignes → DataFrame pandas'],
              ['2', 'Extraction High', 'DataFrame → Array (1566,)'],
              ['3', 'MinMaxScaler', 'Prix \$ → Valeurs [0.0, 1.0]'],
              [
                '4',
                'Sliding Window',
                'Array (1566,) → X:(1506,60,1) y:(1506,)',
              ],
              ['5', 'Decoupe chrono.', 'X, y → Train / Val / Test'],
              ['6', 'tf.data.Dataset', 'Arrays numpy → Pipelines batch=32'],
              ['7', 'LSTM forward', '(B, 60, 1) → Pred. normalisee (B,1)'],
              ['8', 'inverse_transform', 'Pred [0,1] → Prix en dollars \$'],
            ],
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  // Widgets helpers

  Widget _buildModelHeader({
    required String name,
    required String detail,
    required bool isDark,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: AppGradients.splash,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            name,
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            detail,
            style: GoogleFonts.robotoMono(fontSize: 10, color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, bool isDark) {
    return Text(
      title,
      style: GoogleFonts.poppins(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: isDark ? AppColorsDark.primary : AppColors.primary,
      ),
    );
  }

  // Grille de metriques cles (2 colonnes)
  Widget _buildKeyValueGrid(List<(String, String, Color)> items, bool isDark) {
    final surfaceColor = isDark ? AppColorsDark.surface : AppColors.surface;

    return LayoutBuilder(
      builder: (context, constraints) {
        // 3 colonnes, 2 espaces de 8px → largeur exacte sans espace résiduel
        final itemWidth = (constraints.maxWidth - 8 * 2) / 3;
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: items.map((item) {
            return SizedBox(
              width: itemWidth,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                decoration: BoxDecoration(
                  color: surfaceColor,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: item.$3.withValues(alpha: 0.2)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      item.$2,
                      style: GoogleFonts.robotoMono(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: item.$3,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.$1,
                      style: GoogleFonts.poppins(
                        fontSize: 9,
                        color: isDark
                            ? AppColorsDark.textMuted
                            : AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  // Table generique avec en-tetes et lignes
  Widget _buildLayerTable({
    required bool isDark,
    required List<String> headers,
    required List<List<String>> rows,
  }) {
    final bgColor =
        isDark ? AppColorsDark.surfaceVariant : const Color(0xFF0A0E1A);
    final headerColor = isDark ? AppColorsDark.textMuted : Colors.white54;
    final textColor = isDark ? AppColorsDark.textPrimary : Colors.white;
    final mutedColor = isDark ? AppColorsDark.textMuted : Colors.white60;
    final accentColor = isDark ? AppColorsDark.secondary : AppColors.secondary;
    final borderColor = isDark ? AppColorsDark.border : const Color(0xFF1E2A3A);

    // Flexes des colonnes selon le nombre
    final flexes = headers.length == 3 ? [3, 3, 4] : [3, 3, 3];

    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: [
          // En-tete
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: borderColor)),
            ),
            child: Row(
              children: headers.asMap().entries.map((e) {
                return Expanded(
                  flex: flexes[e.key],
                  child: Text(
                    e.value,
                    style: GoogleFonts.robotoMono(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      color: headerColor,
                      letterSpacing: 0.5,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          // Lignes
          ...rows.asMap().entries.map((entry) {
            final i = entry.key;
            final row = entry.value;
            final isTotal = row[0] == 'TOTAL';

            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: isTotal
                    ? accentColor.withValues(alpha: 0.08)
                    : (i.isEven
                        ? Colors.white.withValues(alpha: 0.02)
                        : Colors.transparent),
                border: Border(
                  bottom: BorderSide(
                    color: borderColor,
                    width: i < rows.length - 1 ? 0.5 : 0,
                  ),
                ),
              ),
              child: Row(
                children: row.asMap().entries.map((e) {
                  final isFirst = e.key == 0;
                  final isAccent = isTotal && isFirst;
                  return Expanded(
                    flex: flexes[e.key.clamp(0, flexes.length - 1)],
                    child: Text(
                      e.value,
                      style: GoogleFonts.robotoMono(
                        fontSize: 10,
                        fontWeight: isAccent || isFirst
                            ? FontWeight.w600
                            : FontWeight.w400,
                        color: isAccent
                            ? accentColor
                            : isFirst
                                ? textColor
                                : mutedColor,
                      ),
                    ),
                  );
                }).toList(),
              ),
            );
          }),
        ],
      ),
    );
  }

  // Table specifique precision par classe CNN (rapport page 4)
  Widget _buildClassScoresTable(bool isDark) {
    // Donnees exactes du rapport_cnn_cifar10.pdf page 4
    final rows = [
      ('Avion', 86.5, 86.2, 86.4, 'BON'),
      ('Automobile', 90.6, 94.0, 92.3, 'EXCELLENT'),
      ('Oiseau', 82.7, 78.3, 80.4, 'BON'),
      ('Chat', 78.0, 65.3, 71.1, 'MOYEN'),
      ('Cerf', 82.0, 85.1, 83.5, 'BON'),
      ('Chien', 84.3, 74.1, 78.9, 'BON'),
      ('Grenouille', 79.4, 93.1, 85.7, 'BON'),
      ('Cheval', 90.6, 87.2, 88.8, 'EXCELLENT'),
      ('Bateau', 91.3, 91.9, 91.6, 'EXCELLENT'),
      ('Camion', 82.9, 93.1, 87.7, 'BON'),
    ];

    final surfaceColor = isDark ? AppColorsDark.surface : AppColors.surface;
    final mutedColor = isDark ? AppColorsDark.textMuted : AppColors.textMuted;
    final textColor =
        isDark ? AppColorsDark.textPrimary : AppColors.textPrimary;
    final borderColor = isDark ? AppColorsDark.border : AppColors.background;

    return Card(
      color: surfaceColor,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            // En-tete
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Text(
                    'Classe',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                      color: mutedColor,
                    ),
                  ),
                ),
                ...['Precision', 'Recall', 'F1', 'Statut'].map(
                  (h) => Expanded(
                    child: Text(
                      h,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        color: mutedColor,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Divider(color: borderColor),
            // Lignes
            ...rows.map((r) {
              Color statusColor;
              switch (r.$5) {
                case 'EXCELLENT':
                  statusColor =
                      isDark ? AppColorsDark.success : AppColors.success;
                  break;
                case 'MOYEN':
                  statusColor =
                      isDark ? AppColorsDark.warning : AppColors.warning;
                  break;
                default:
                  statusColor = isDark
                      ? AppColorsDark.primaryLight
                      : AppColors.primaryLight;
              }

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Text(
                        r.$1,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: textColor,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        '${r.$2}%',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.robotoMono(
                          fontSize: 10,
                          color: textColor,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        '${r.$3}%',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.robotoMono(
                          fontSize: 10,
                          color: textColor,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        '${r.$4}%',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.robotoMono(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: statusColor,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          r.$5,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 8,
                            fontWeight: FontWeight.w600,
                            color: statusColor,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
            Divider(color: borderColor),
            // Ligne moyenne
            Row(
              children: [
                Expanded(
                  child: Text(
                    'MOYENNE',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: textColor,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    '84.8%',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.robotoMono(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: isDark ? AppColorsDark.success : AppColors.success,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    '84.8%',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.robotoMono(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: isDark ? AppColorsDark.success : AppColors.success,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    '84.6%',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.robotoMono(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: isDark ? AppColorsDark.success : AppColors.success,
                    ),
                  ),
                ),
                const Expanded(child: SizedBox()),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Chat : classe la plus difficile (F1=71.1%) — confusion chien/chat classique sur CIFAR-10.',
              style: GoogleFonts.poppins(
                fontSize: 10,
                color: mutedColor,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
