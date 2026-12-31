import 'package:material_ui/material_ui.dart';

import 'models/rewrite_history_entry.dart';
import 'screens/calculator_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/guide_screen.dart';
import 'screens/history_screen.dart';
import 'screens/settings_screen.dart';
import 'services/rephrase_service.dart';
import 'theme/app_theme.dart';

class RainWaterApp extends StatefulWidget {
  const RainWaterApp({super.key});

  @override
  State<RainWaterApp> createState() => _RainWaterAppState();
}

class _RainWaterAppState extends State<RainWaterApp> {
  ThemeMode _themeMode = ThemeMode.system;
  int _selectedIndex = 0;
  AppLanguage _selectedLanguage = AppLanguage.englishUS;
  bool _autoSaveHistory = true;
  final List<RewriteHistoryEntry> _rewriteHistory = [];

  void _toggleTheme(BuildContext context) {
    final isCurrentlyDark = _themeMode == ThemeMode.dark ||
        (_themeMode == ThemeMode.system &&
            MediaQuery.platformBrightnessOf(context) == Brightness.dark);
    setState(() {
      _themeMode = isCurrentlyDark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  static const _railDestinations = [
    NavigationRailDestination(
      icon: Icon(Icons.home_outlined),
      selectedIcon: Icon(Icons.home),
      label: Text('Home'),
    ),
    NavigationRailDestination(
      icon: Icon(Icons.calculate_outlined),
      selectedIcon: Icon(Icons.calculate),
      label: Text('Calculate'),
    ),
    NavigationRailDestination(
      icon: Icon(Icons.history_outlined),
      selectedIcon: Icon(Icons.history),
      label: Text('History'),
    ),
    NavigationRailDestination(
      icon: Icon(Icons.menu_book_outlined),
      selectedIcon: Icon(Icons.menu_book),
      label: Text('Guide'),
    ),
    NavigationRailDestination(
      icon: Icon(Icons.settings_outlined),
      selectedIcon: Icon(Icons.settings),
      label: Text('Settings'),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final destinations = <Widget>[
      Builder(
        builder: (context) => DashboardScreen(
          onCalculate: () => setState(() => _selectedIndex = 1),
          onHistory: () => setState(() => _selectedIndex = 2),
          onGuide: () => setState(() => _selectedIndex = 3),
          onToggleTheme: () => _toggleTheme(context),
          selectedLanguage: _selectedLanguage,
          onLanguageChanged: (lang) => setState(() => _selectedLanguage = lang),
          autoSaveHistory: _autoSaveHistory,
          rewriteHistory: _rewriteHistory,
          onRewriteRecorded: (entry) => setState(() => _rewriteHistory.insert(0, entry)),
          onClearRewriteHistory: () => setState(() => _rewriteHistory.clear()),
        ),
      ),
      const CalculatorScreen(),
      HistoryScreen(
        rewriteHistory: _rewriteHistory,
        onClearHistory: () => setState(() => _rewriteHistory.clear()),
      ),
      const GuideScreen(),
      SettingsScreen(
        themeMode: _themeMode,
        onThemeModeChanged: (mode) => setState(() => _themeMode = mode),
        selectedLanguage: _selectedLanguage,
        onLanguageChanged: (lang) => setState(() => _selectedLanguage = lang),
        autoSaveHistory: _autoSaveHistory,
        onAutoSaveHistoryChanged: (value) => setState(() => _autoSaveHistory = value),
        historyCount: _rewriteHistory.length,
        onClearHistory: () => setState(() => _rewriteHistory.clear()),
      ),
    ];

    return MaterialApp(
      title: 'Smartly',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      home: LayoutBuilder(
        builder: (context, constraints) {
          final useRail = constraints.maxWidth >= 600;
          final extendedRail = constraints.maxWidth >= 960;
          final colors = Theme.of(context).colorScheme;

          return Scaffold(
            body: Row(
              children: [
                if (useRail) ...[
                  NavigationRail(
                    extended: extendedRail,
                    selectedIndex: _selectedIndex,
                    onDestinationSelected: (index) => setState(() => _selectedIndex = index),
                    leading: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [colors.primary, colors.tertiary],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.bolt_rounded, color: Colors.white, size: 22),
                      ),
                    ),
                    destinations: _railDestinations,
                  ),
                  const VerticalDivider(width: 1),
                ],
                Expanded(
                  child: IndexedStack(index: _selectedIndex, children: destinations),
                ),
              ],
            ),
            bottomNavigationBar: useRail
                ? null
                : NavigationBar(
                    selectedIndex: _selectedIndex,
                    onDestinationSelected: (index) => setState(() => _selectedIndex = index),
                    destinations: const [
                      NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
                      NavigationDestination(icon: Icon(Icons.calculate_outlined), selectedIcon: Icon(Icons.calculate), label: 'Calculate'),
                      NavigationDestination(icon: Icon(Icons.history_outlined), selectedIcon: Icon(Icons.history), label: 'History'),
                      NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book), label: 'Guide'),
                      NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings), label: 'Settings'),
                    ],
                  ),
          );
        },
      ),
    );
  }
}
