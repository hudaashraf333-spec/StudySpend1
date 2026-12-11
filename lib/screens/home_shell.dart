import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_settings.dart';
import '../core/app_strings.dart';
import 'ai/ai_quick_add_screen.dart';
import 'dashboard/dashboard_screen.dart';
import 'insights/insights_screen.dart';
import 'transactions/transactions_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final settings = context.watch<AppSettings>();

    return Scaffold(
      appBar: AppBar(
        title: Text(_title(strings)),
        actions: [
          IconButton(
            tooltip: strings.themeTooltip,
            onPressed: settings.toggleThemeMode,
            icon: Icon(
              settings.isDark
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_rounded,
            ),
          ),
          IconButton(
            tooltip: strings.languageTooltip,
            onPressed: settings.toggleLocale,
            icon: const Icon(Icons.translate_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: IndexedStack(
          index: _index,
          children: const [
            DashboardScreen(),
            TransactionsScreen(),
            AiQuickAddScreen(),
            InsightsScreen(),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home_rounded),
            label: strings.navDashboard,
          ),
          NavigationDestination(
            icon: const Icon(Icons.receipt_long_outlined),
            selectedIcon: const Icon(Icons.receipt_long_rounded),
            label: strings.navTransactions,
          ),
          NavigationDestination(
            icon: const Icon(Icons.auto_awesome_outlined),
            selectedIcon: const Icon(Icons.auto_awesome_rounded),
            label: strings.navAi,
          ),
          NavigationDestination(
            icon: const Icon(Icons.insights_outlined),
            selectedIcon: const Icon(Icons.insights_rounded),
            label: strings.navInsights,
          ),
        ],
      ),
    );
  }

  String _title(AppStrings strings) {
    switch (_index) {
      case 0:
        return strings.appName;
      case 1:
        return strings.transactionsTitle;
      case 2:
        return strings.aiTitle;
      default:
        return strings.insightsTitle;
    }
  }
}
