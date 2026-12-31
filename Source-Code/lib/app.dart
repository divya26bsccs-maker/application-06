import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screens/dashboard_screen.dart';
import 'screens/onboarding_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/app_buttons.dart';
import 'widgets/budget_card.dart';
import 'widgets/responsive_shell.dart';

class BudgetHeavenApp extends StatefulWidget {
  const BudgetHeavenApp({super.key, this.initialOnboardingComplete});

  final bool? initialOnboardingComplete;

  @override
  State<BudgetHeavenApp> createState() => _BudgetHeavenAppState();
}

class _BudgetHeavenAppState extends State<BudgetHeavenApp> {
  static const _onboardingKey = 'onboarding_complete';

  ThemeMode _themeMode = ThemeMode.system;
  int _selectedIndex = 0;
  bool _showOnboarding = true;

  @override
  void initState() {
    super.initState();
    if (widget.initialOnboardingComplete != null) {
      _showOnboarding = !widget.initialOnboardingComplete!;
    } else {
      _loadOnboardingState();
    }
  }

  Future<void> _loadOnboardingState() async {
    final prefs = await SharedPreferences.getInstance();
    final completed = prefs.getBool(_onboardingKey) ?? false;
    if (mounted) {
      setState(() => _showOnboarding = !completed);
    }
  }

  Future<void> _completeOnboarding() async {
    setState(() => _showOnboarding = false);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_onboardingKey, true);
  }

  void _replayOnboarding() {
    setState(() => _showOnboarding = true);
  }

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
        label: 'Budget',
        icon: Icons.pie_chart_outline,
        selectedIcon: Icons.pie_chart,
        page: _TabPlaceholderScreen(
          title: 'Budget',
          icon: Icons.pie_chart_outline,
          subtitle: 'Plan monthly limits and allocate household funds.',
        ),
      ),
      const NavItem(
        label: 'Expenses',
        icon: Icons.receipt_long_outlined,
        selectedIcon: Icons.receipt_long,
        page: _TabPlaceholderScreen(
          title: 'Expenses',
          icon: Icons.receipt_long_outlined,
          subtitle: 'Track and categorize daily household spending.',
        ),
      ),
      const NavItem(
        label: 'Goals',
        icon: Icons.flag_outlined,
        selectedIcon: Icons.flag,
        page: _TabPlaceholderScreen(
          title: 'Goals',
          icon: Icons.flag_outlined,
          subtitle: 'Save for emergencies, milestones, and festival planning.',
        ),
      ),
      NavItem(
        label: 'Profile',
        icon: Icons.person_outline,
        selectedIcon: Icons.person,
        page: _ProfilePlaceholderScreen(
          onToggleTheme: _toggleTheme,
          onReplayOnboarding: _replayOnboarding,
        ),
      ),
    ];

    return MaterialApp(
      title: 'Budget Heaven',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      home: _showOnboarding
          ? OnboardingScreen(onComplete: _completeOnboarding)
          : ResponsiveShell(
              items: items,
              selectedIndex: _selectedIndex,
              onSelected: (index) => setState(() => _selectedIndex = index),
            ),
    );
  }
}

class _TabPlaceholderScreen extends StatelessWidget {
  const _TabPlaceholderScreen({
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
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 52, color: theme.colorScheme.primary),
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
      ),
    );
  }
}

class _ProfilePlaceholderScreen extends StatelessWidget {
  const _ProfilePlaceholderScreen({
    required this.onToggleTheme,
    required this.onReplayOnboarding,
  });

  final VoidCallback onToggleTheme;
  final VoidCallback onReplayOnboarding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                BudgetCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Preferences', style: theme.textTheme.titleMedium),
                      const SizedBox(height: 16),
                      PrimaryButton(
                        label: 'Toggle Light / Dark Theme',
                        icon: Icons.brightness_6_outlined,
                        isExpanded: true,
                        onPressed: onToggleTheme,
                      ),
                      const SizedBox(height: 12),
                      SecondaryButton(
                        label: 'View Onboarding Again',
                        icon: Icons.replay,
                        isExpanded: true,
                        onPressed: onReplayOnboarding,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
