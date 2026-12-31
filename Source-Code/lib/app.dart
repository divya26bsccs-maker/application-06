import 'package:material_ui/material_ui.dart';

import 'screens/dashboard_screen.dart';
import 'theme/app_theme.dart';

class BudgetHeavenApp extends StatefulWidget {
  const BudgetHeavenApp({super.key});

  @override
  State<BudgetHeavenApp> createState() => _BudgetHeavenAppState();
}

class _BudgetHeavenAppState extends State<BudgetHeavenApp> {
  final ThemeMode _themeMode = ThemeMode.system;
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final destinations = <Widget>[
      const DashboardScreen(),
      const _PlaceholderScreen(
        title: 'Expenses',
        icon: Icons.receipt_long_outlined,
        subtitle: 'Track and categorize your daily spending.',
      ),
      const _PlaceholderScreen(
        title: 'Budgets',
        icon: Icons.pie_chart_outline,
        subtitle: 'Set monthly limits and monitor progress.',
      ),
      const _PlaceholderScreen(
        title: 'Insights',
        icon: Icons.insights_outlined,
        subtitle: 'Review savings trends and financial summaries.',
      ),
    ];

    return MaterialApp(
      title: 'Budget Heaven',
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
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long),
              label: 'Expenses',
            ),
            NavigationDestination(
              icon: Icon(Icons.pie_chart_outline),
              selectedIcon: Icon(Icons.pie_chart),
              label: 'Budgets',
            ),
            NavigationDestination(
              icon: Icon(Icons.insights_outlined),
              selectedIcon: Icon(Icons.insights),
              label: 'Insights',
            ),
          ],
        ),
      ),
    );
  }
}

class _PlaceholderScreen extends StatelessWidget {
  const _PlaceholderScreen({
    required this.title,
    required this.icon,
    required this.subtitle,
  });

  final String title;
  final IconData icon;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 48, color: theme.colorScheme.primary),
              const SizedBox(height: 16),
              Text(title, style: theme.textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text(
                subtitle,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
