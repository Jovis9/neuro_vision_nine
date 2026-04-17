// lib/screens/history_screen.dart

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/prediction_result.dart';
import '../theme/app_theme.dart';
import '../theme/theme_notifier.dart';
import '../widgets/result_bar_widget.dart';

enum HistoryFilter { all, cnn, lstm }

class HistoryScreen extends ConsumerStatefulWidget {
  final VoidCallback onNavigateCnn;
  final VoidCallback onNavigateLstm;

  const HistoryScreen({
    super.key,
    required this.onNavigateCnn,
    required this.onNavigateLstm,
  });

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen>
    with SingleTickerProviderStateMixin {
  HistoryFilter _activeFilter = HistoryFilter.all;

  // Animation pour l'etat vide
  late AnimationController _emptyAnimController;
  late Animation<double> _emptyPulse;

  late final ValueListenable<Box<PredictionResult>> _historyListenable;

  // Callbacks de navigation
  late final VoidCallback _onNavigateCnn;
  late final VoidCallback _onNavigateLstm;

  _HistoryEntry? _lastDeletedEntry;

  List<_HistoryEntry> _entries = [];

  @override
  void initState() {
    super.initState();
    // Callbacks de navigation
    _onNavigateCnn = widget.onNavigateCnn;
    _onNavigateLstm = widget.onNavigateLstm;
    // Animation de pulsation pour l'etat vide
    _emptyAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
    _emptyPulse = Tween<double>(begin: 0.92, end: 1.0).animate(
      CurvedAnimation(parent: _emptyAnimController, curve: Curves.easeInOut),
    );
    _historyListenable = Hive.box<PredictionResult>('history').listenable();
    _historyListenable.addListener(_loadHistory);
    _loadHistory();
  }

  @override
  void dispose() {
    _emptyAnimController.dispose();
    _historyListenable.removeListener(_loadHistory);
    super.dispose();
  }

  List<_HistoryEntry> get _filteredEntries {
    switch (_activeFilter) {
      case HistoryFilter.all:
        return _entries;
      case HistoryFilter.cnn:
        return _entries.where((e) => e.type == 'CNN').toList();
      case HistoryFilter.lstm:
        return _entries.where((e) => e.type == 'LSTM').toList();
    }
  }

  // Charge l'historique depuis Hive (box 'history')
  Future<void> _loadHistory() async {
    final box = Hive.box<PredictionResult>('history');
    final entries = box.toMap().entries.map((entry) {
      final key = entry.key;
      final prediction = entry.value;
      return _HistoryEntry.fromPredictionResult(prediction, key);
    }).toList();

    entries.sort((a, b) => b.timestamp.compareTo(a.timestamp));

    setState(() {
      _entries = entries;
    });
  }

  // Supprime une entree par son id
  void _deleteEntry(String id) {
    final entry = _entries.firstWhere((e) => e.id == id);
    setState(() {
      _entries.removeWhere((e) => e.id == id);
      _lastDeletedEntry = entry;
    });

    if (entry.hiveKey != null) {
      Hive.box<PredictionResult>('history').delete(entry.hiveKey);
    }
  }

  // Annule la suppression
  void _undoDelete() {
    if (_lastDeletedEntry != null) {
      final restored = _lastDeletedEntry!;
      final box = Hive.box<PredictionResult>('history');
      final saved = box.add(restored.toPredictionResult());
      setState(() {
        _entries.add(_HistoryEntry.fromPredictionResult(
          restored.toPredictionResult(),
          saved,
        ));
        _lastDeletedEntry = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ref.watch(isDarkProvider);
    final entries = _filteredEntries;

    return Scaffold(
      // Pas d'AppBar : geree par MainShell
      body: Column(
        children: [
          _buildFilterBar(isDark),
          Expanded(
            child: entries.isEmpty
                ? _buildEmptyState(context, isDark)
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    itemCount: entries.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 4),
                    itemBuilder: (context, index) {
                      final entry = entries[index];
                      return _buildDismissibleTile(entry, isDark);
                    },
                  ),
          ),
          // Bouton vider tout (visible seulement si historique non vide)
          if (_entries.isNotEmpty) _buildClearAllButton(context, isDark),
        ],
      ),
    );
  }

  // Tile avec swipe-to-delete
  Widget _buildDismissibleTile(_HistoryEntry entry, bool isDark) {
    return Dismissible(
      key: Key(entry.id),
      direction: DismissDirection.endToStart,
      // Fond rouge revele au swipe
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: isDark ? AppColorsDark.error : AppColors.error,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.delete_outline_rounded, color: Colors.white, size: 22),
            SizedBox(height: 4),
            Text(
              'Supprimer',
              style: TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
      onDismissed: (_) {
        _deleteEntry(entry.id);
        ScaffoldMessenger.of(context)
            .showSnackBar(
              SnackBar(
                content: Text(
                  'Analyse supprimee',
                  style: GoogleFonts.poppins(fontSize: 13),
                ),
                backgroundColor: isDark ? AppColorsDark.error : AppColors.error,
                duration: const Duration(seconds: 1),
                // Option annuler
                action: SnackBarAction(
                  label: 'Annuler',
                  textColor: Colors.white,
                  onPressed: _undoDelete,
                ),
              ),
            )
            .closed
            .then((reason) {
          // Si le snackbar se ferme sans action, vider _lastDeletedEntry
          if (reason != SnackBarClosedReason.action) {
            setState(() => _lastDeletedEntry = null);
          }
        });
      },
      child: HistoryTile(
        moduleType: entry.type,
        result: entry.result,
        score: entry.score,
        timestamp: entry.timestamp,
      ),
    );
  }

  // Barre de filtres
  Widget _buildFilterBar(bool isDark) {
    return Container(
      color: isDark ? AppColorsDark.surface : AppColors.surface,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          _FilterChipWidget(
            label: 'Tout',
            isActive: _activeFilter == HistoryFilter.all,
            activeColor: isDark ? AppColorsDark.primary : AppColors.primary,
            isDark: isDark,
            onTap: () => setState(() => _activeFilter = HistoryFilter.all),
          ),
          const SizedBox(width: 8),
          _FilterChipWidget(
            label: 'CNN',
            isActive: _activeFilter == HistoryFilter.cnn,
            activeColor: isDark ? AppColorsDark.primary : AppColors.primary,
            isDark: isDark,
            onTap: () => setState(() => _activeFilter = HistoryFilter.cnn),
          ),
          const SizedBox(width: 8),
          _FilterChipWidget(
            label: 'LSTM',
            isActive: _activeFilter == HistoryFilter.lstm,
            activeColor: isDark ? AppColorsDark.secondary : AppColors.secondary,
            isDark: isDark,
            onTap: () => setState(() => _activeFilter = HistoryFilter.lstm),
          ),
          const Spacer(),
          // Compteur d'entrees
          Text(
            '${_filteredEntries.length} entree${_filteredEntries.length > 1 ? 's' : ''}',
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: isDark ? AppColorsDark.textMuted : AppColors.textMuted,
            ),
          ),
          // Bouton vider tout (si historique non vide)
          if (_entries.isNotEmpty) ...[
            const SizedBox(width: 12),
            IconButton(
              onPressed: () => _confirmClearAll(context, isDark),
              icon: Icon(
                Icons.delete_sweep_outlined,
                size: 18,
                color: isDark ? AppColorsDark.error : AppColors.error,
              ),
              tooltip: 'Vider tout l\'historique',
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ],
      ),
    );
  }

  // Etat vide divertissant avec animation de pulsation
  Widget _buildEmptyState(BuildContext context, bool isDark) {
    final primaryColor = isDark ? AppColorsDark.primary : AppColors.primary;
    final mutedColor = isDark ? AppColorsDark.textMuted : AppColors.textMuted;
    final surfaceColor =
        isDark ? AppColorsDark.surfaceVariant : AppColors.background;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icone animee avec pulsation
            ScaleTransition(
              scale: _emptyPulse,
              child: Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: primaryColor.withValues(alpha: 0.08),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: primaryColor.withValues(alpha: 0.15),
                    width: 2,
                  ),
                ),
                child: Icon(
                  Icons.search_off_rounded,
                  size: 44,
                  color: primaryColor.withValues(alpha: 0.5),
                ),
              ),
            ),

            const SizedBox(height: 24),

            Text(
              'Aucune analyse pour l\'instant',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color:
                    isDark ? AppColorsDark.textPrimary : AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 8),

            Text(
              'Vos classifications CNN et vos prédictions\nboursières LSTM apparaîtront ici.',
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: mutedColor,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 28),

            // CTA vers les modules
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: surfaceColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Text(
                    'Lancez votre premiere analyse',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? AppColorsDark.textPrimary
                          : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _onNavigateCnn,
                          icon:
                              const Icon(Icons.image_search_rounded, size: 15),
                          label: const Text('Classifier'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isDark
                                ? AppColorsDark.primary
                                : AppColors.primary,
                            minimumSize: const Size(0, 44),
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            textStyle: GoogleFonts.poppins(
                                fontSize: 12, fontWeight: FontWeight.w500),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _onNavigateLstm,
                          icon: const Icon(Icons.show_chart_outlined, size: 15),
                          label: const Text('Prédire'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: isDark
                                ? AppColorsDark.secondary
                                : AppColors.secondary,
                            side: BorderSide(
                              color: isDark
                                  ? AppColorsDark.secondary
                                  : AppColors.secondary,
                            ),
                            minimumSize: const Size(0, 44),
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            textStyle: GoogleFonts.poppins(
                                fontSize: 12, fontWeight: FontWeight.w500),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Bouton vider tout l'historique
  Widget _buildClearAllButton(BuildContext context, bool isDark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: TextButton.icon(
        onPressed: () => _confirmClearAll(context, isDark),
        icon: Icon(
          Icons.delete_sweep_outlined,
          size: 16,
          color: isDark ? AppColorsDark.error : AppColors.error,
        ),
        label: Text(
          'Vider tout l\'historique',
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: isDark ? AppColorsDark.error : AppColors.error,
          ),
        ),
      ),
    );
  }

  Future<void> _confirmClearAll(BuildContext context, bool isDark) async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Vider l\'historique',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        content: Text(
          'Cette action supprimera toutes les analyses sauvegardees. Elle est irreversible.',
          style: GoogleFonts.poppins(fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              'Vider',
              style: TextStyle(
                color: isDark ? AppColorsDark.error : AppColors.error,
              ),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await Hive.box<PredictionResult>('history').clear();
      setState(() => _entries.clear());
    }
  }
}

// Chip de filtre
class _FilterChipWidget extends StatelessWidget {
  final String label;
  final bool isActive;
  final Color activeColor;
  final bool isDark;
  final VoidCallback onTap;

  const _FilterChipWidget({
    required this.label,
    required this.isActive,
    required this.activeColor,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: isActive
              ? activeColor
              : (isDark ? AppColorsDark.surfaceVariant : AppColors.background),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive
                ? activeColor
                : (isDark
                    ? AppColorsDark.border
                    : AppColors.textMuted.withValues(alpha: 0.3)),
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: isActive
                ? Colors.white
                : (isDark ? AppColorsDark.textMuted : AppColors.textMuted),
          ),
        ),
      ),
    );
  }
}

// Modele de donnee pour l'historique
class _HistoryEntry {
  final dynamic hiveKey;
  final String id;
  final String type;
  final String result;
  final double score;
  final DateTime timestamp;

  _HistoryEntry({
    this.hiveKey,
    required this.id,
    required this.type,
    required this.result,
    required this.score,
    required this.timestamp,
  });

  factory _HistoryEntry.fromPredictionResult(
      PredictionResult prediction, dynamic hiveKey) {
    return _HistoryEntry(
      hiveKey: hiveKey,
      id: (hiveKey ?? DateTime.now().millisecondsSinceEpoch).toString(),
      type: prediction.moduleType,
      result: prediction.predictedClass,
      score: prediction.confidence,
      timestamp: prediction.timestamp,
    );
  }

  PredictionResult toPredictionResult() {
    return PredictionResult(
      predictedClass: result,
      confidence: score,
      allScores: [],
      inferenceTimeMs: 0,
      timestamp: timestamp,
      imagePath: null,
      moduleType: type,
    );
  }
}
