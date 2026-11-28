import 'package:flutter/material.dart';
import '../../core/localization/app_locale.dart';
import 'calculator_screen.dart';
import 'history_screen.dart';
import 'settings_screen.dart';
import 'tools_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  final GlobalKey<HistoryScreenState> _historyKey = GlobalKey<HistoryScreenState>();

  late final List<Widget> _screens = [
    const CalculatorScreen(),
    HistoryScreen(key: _historyKey),
    const ToolsScreen(),
    const SettingsScreen(),
  ];

  void _select(int idx) {
    setState(() => _currentIndex = idx);
    // History may have changed since it was first built (a bill was saved).
    if (idx == 1) _historyKey.currentState?.reload();
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocaleScope.of(context);

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _select,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.calculate_outlined),
            selectedIcon: const Icon(Icons.calculate_rounded),
            label: locale.tr('tab_calculate'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.history_outlined),
            selectedIcon: const Icon(Icons.history_rounded),
            label: locale.tr('tab_history'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.handyman_outlined),
            selectedIcon: const Icon(Icons.handyman_rounded),
            label: locale.tr('tab_tools'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings_rounded),
            label: locale.tr('tab_settings'),
          ),
        ],
      ),
    );
  }
}
