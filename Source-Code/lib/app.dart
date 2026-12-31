import 'package:material_ui/material_ui.dart';

import 'models/rewrite_history_entry.dart';
import 'screens/calculator_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/guide_screen.dart';
import 'screens/history_screen.dart';
import 'theme/app_theme.dart';

class RainWaterApp extends StatefulWidget {
  const RainWaterApp({super.key});

  @override
  State<RainWaterApp> createState() => _RainWaterAppState();
}

class _RainWaterAppState extends State<RainWaterApp> {
  final ThemeMode _themeMode = ThemeMode.system;
  int _selectedIndex = 0;
  final List<RewriteHistoryEntry> _rewriteHistory = [];

  @override
  Widget build(BuildContext context) {
    final destinations = <Widget>[
      DashboardScreen(
        onCalculate: () => setState(() => _selectedIndex = 1),
        onHistory: () => setState(() => _selectedIndex = 2),
        onGuide: () => setState(() => _selectedIndex = 3),
        rewriteHistory: _rewriteHistory,
        onRewriteRecorded: (entry) => setState(() => _rewriteHistory.insert(0, entry)),
        onClearRewriteHistory: () => setState(() => _rewriteHistory.clear()),
      ),
      const CalculatorScreen(),
      HistoryScreen(
        rewriteHistory: _rewriteHistory,
        onClearHistory: () => setState(() => _rewriteHistory.clear()),
      ),
      const GuideScreen(),
    ];

    return MaterialApp(
      title: 'Smartly',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      home: Scaffold(
        body: IndexedStack(index: _selectedIndex, children: destinations),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) => setState(() => _selectedIndex = index),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
            NavigationDestination(icon: Icon(Icons.calculate_outlined), selectedIcon: Icon(Icons.calculate), label: 'Calculate'),
            NavigationDestination(icon: Icon(Icons.history_outlined), selectedIcon: Icon(Icons.history), label: 'History'),
            NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book), label: 'Guide'),
          ],
        ),
      ),
    );
  }
}
