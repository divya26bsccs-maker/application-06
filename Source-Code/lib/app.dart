import 'package:material_ui/material_ui.dart';

import 'screens/dashboard_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/responsive_shell.dart';

class BudgetHeavenApp extends StatefulWidget {
  const BudgetHeavenApp({super.key});

  @override
  State<BudgetHeavenApp> createState() => _BudgetHeavenAppState();
}

class _BudgetHeavenAppState extends State<BudgetHeavenApp> {
  ThemeMode _themeMode = ThemeMode.system;
  int _selectedIndex = 0;

  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    final items = <NavItem>[
      NavItem(
        label: 'Home',
        icon: Icons.home_outlined,
        selectedIcon: Icons.home,
        page: DashboardScreen(onToggleTheme: _toggleTheme),
      ),
      const NavItem(
        label: 'Expenses',
        icon: Icons.receipt_long_outlined,
        selectedIcon: Icons.receipt_long,
        page: _PlaceholderScreen(
          title: 'Expenses',
          icon: Icons.receipt_long_outlined,
          subtitle: 'Track and categorize your daily spending.',
        ),
      ),
      const NavItem(
        label: 'Budgets',
        icon: Icons.pie_chart_outline,
        selectedIcon: Icons.pie_chart,
        page: _PlaceholderScreen(
          title: 'Budgets',
          icon: Icons.pie_chart_outline,
          subtitle: 'Set monthly limits and monitor progress.',
        ),
      ),
      const NavItem(
        label: 'Insights',
        icon: Icons.insights_outlined,
        selectedIcon: Icons.insights,
        page: _PlaceholderScreen(
          title: 'Insights',
          icon: Icons.insights_outlined,
          subtitle: 'Review savings trends and financial summaries.',
        ),
      ),
    ];

    return MaterialApp(
      title: 'Budget Heaven',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      home: ResponsiveShell(
        items: items,
        selectedIndex: _selectedIndex,
        onSelected: (index) => setState(() => _selectedIndex = index),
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
