// lib/main.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'models/prediction_result.dart';
import 'screens/splash_screen.dart';
import 'screens/home_screen.dart';
import 'screens/cnn_input_screen.dart';
import 'screens/lstm_dashboard_screen.dart';
import 'screens/history_screen.dart';
import 'screens/model_stats_screen.dart';
import 'screens/model_summary_screen.dart';
import 'screens/about_screen.dart';
import 'services/global_services.dart';
import 'theme/app_theme.dart';
import 'theme/theme_notifier.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(PredictionResultAdapter());
  await Hive.openBox<PredictionResult>('history');

  runApp(const ProviderScope(
    child: NeuroVisionNineApp(),
  ));
}

class NeuroVisionNineApp extends ConsumerWidget {
  const NeuroVisionNineApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);

    return MaterialApp(
      title: 'Neuro Vision Nine',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      home: SplashScreen(onModelsLoaded: _loadModels),
      routes: {
        '/home': (context) => const MainShell(),
        '/model-stats': (context) => const ModelStatsScreen(),
        '/model-summary': (context) => const ModelSummaryScreen(),
        '/about': (context) => const AboutScreen(),
      },
    );
  }

  Future<void> _loadModels() async {
    await Future.wait([
      globalCnnClassifier.loadModel(),
      globalLstmPredictor.loadModel(),
    ]);
  }
}

class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key});

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  int _currentIndex = 0;

  String? _lastResultType;
  String? _lastResultLabel;
  double? _lastResultScore; // ✅ FIX BUG 3 : champ manquant ajouté
  DateTime? _lastResultTime;

  List<Widget> get _screens => [
        HomeScreen(
          onNavigateCnn: () => setState(() => _currentIndex = 1),
          onNavigateLstm: () => setState(() => _currentIndex = 2),
          lastResultType: _lastResultType,
          lastResultLabel: _lastResultLabel,
          lastResultScore: _lastResultScore, // ✅ transmis à HomeScreen
          lastResultTime: _lastResultTime,
        ),
        const CnnInputScreen(),
        const LstmDashboardScreen(),
        HistoryScreen(
          onNavigateCnn: () => setState(() => _currentIndex = 1),
          onNavigateLstm: () => setState(() => _currentIndex = 2),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final isDark = ref.watch(isDarkProvider);

    return Scaffold(
      drawer: _AppDrawer(isDark: isDark),
      appBar: _buildAppBar(isDark),
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home_rounded),
            label: 'Accueil',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.image_search_outlined),
            activeIcon: Icon(Icons.image_search_rounded),
            label: 'CNN',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.show_chart_outlined),
            activeIcon: Icon(Icons.show_chart_rounded),
            label: 'LSTM',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history_outlined),
            activeIcon: Icon(Icons.history_rounded),
            label: 'Historique',
          ),
        ],
      ),
    );
  }

  AppBar _buildAppBar(bool isDark) {
    return AppBar(
      leading: Builder(
        builder: (context) => IconButton(
          icon: const Icon(Icons.menu_rounded, color: Colors.white),
          onPressed: () => Scaffold.of(context).openDrawer(),
          tooltip: 'Menu',
        ),
      ),
      title: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Neuro Vision Nine'),
          Text(
            'Deep Learning',
            style: TextStyle(
              fontSize: 11,
              color: Colors.white70,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
      toolbarHeight: 64,
      actions: [
        IconButton(
          icon: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: Icon(
              isDark ? Icons.wb_sunny_outlined : Icons.nightlight_round,
              key: ValueKey(isDark),
              color: Colors.white,
            ),
          ),
          onPressed: () => ref.read(themeProvider.notifier).toggle(),
          tooltip: isDark ? 'Theme clair' : 'Theme sombre',
        ),
      ],
    );
  }
}

// Drawer
class _AppDrawer extends ConsumerWidget {
  final bool isDark;
  const _AppDrawer({required this.isDark});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Drawer(
      child: Column(
        children: [
          _buildHeader(context),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                const SizedBox(height: 8),
                _DrawerItem(
                  icon: Icons.analytics_outlined,
                  label: 'Performances modèles',
                  subtitle: 'Courbes loss, accuracy, confusion',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, '/model-stats');
                  },
                ),
                _DrawerItem(
                  icon: Icons.model_training_outlined,
                  label: 'Résumé technique',
                  subtitle: 'Architecture CNN & LSTM',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, '/model-summary');
                  },
                ),
                _DrawerItem(
                  icon: Icons.info_outline_rounded,
                  label: 'A propos',
                  subtitle: 'Projet, équipe, superviseurs',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, '/about');
                  },
                ),
                const Divider(),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isDark
                            ? Icons.wb_sunny_outlined
                            : Icons.nightlight_round,
                        color: isDark
                            ? AppColorsDark.secondary
                            : AppColors.primary,
                        size: 22,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          isDark ? 'Theme clair' : 'Thème sombre',
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ),
                      Switch(
                        value: isDark,
                        onChanged: (_) =>
                            ref.read(themeProvider.notifier).toggle(),
                        activeThumbColor: AppColorsDark.secondary,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Neuro Vision Nine v1.0.0\n© 2025',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      height: 180,
      decoration: const BoxDecoration(gradient: AppGradients.splash),
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.3),
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.asset(
                'assets/images/logo.png',
                fit: BoxFit.cover,
                width: 80,
                // height: 80,
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Neuro Vision Nine',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Text(
            'Projet Deep Learning',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xB3FFFFFF),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final VoidCallback onTap;

  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(
        label,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
      ),
      subtitle: Text(
        subtitle,
        style: Theme.of(context).textTheme.bodySmall,
      ),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: AppColors.textMuted,
        size: 20,
      ),
      onTap: onTap,
    );
  }
}
