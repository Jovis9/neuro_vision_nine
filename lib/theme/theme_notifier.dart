// lib/theme/theme_notifier.dart
// Provider Riverpod gerant le basculement light / dark a l'echelle globale.
// Utilise par main.dart pour injecter le bon ThemeData dans MaterialApp.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app_theme.dart';
import 'package:flutter/material.dart';

// Notifier : gere l'etat du theme (clair ou sombre)

class ThemeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    // Demarre en theme clair par defaut
    return ThemeMode.light;
  }

  // Bascule entre clair et sombre
  void toggle() {
    state = state == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
  }

  bool get isDark => state == ThemeMode.dark;
}

// Provider global accessible depuis n'importe quel ecran

final themeProvider = NotifierProvider<ThemeNotifier, ThemeMode>(
  ThemeNotifier.new,
);

// Provider derive : retourne true si le theme actuel est sombre
final isDarkProvider = Provider<bool>((ref) {
  return ref.watch(themeProvider) == ThemeMode.dark;
});

// Provider derive : retourne le bon ThemeData selon le mode actuel
final currentThemeDataProvider = Provider<ThemeData>((ref) {
  final isDark = ref.watch(isDarkProvider);
  return isDark ? AppTheme.dark : AppTheme.light;
});
