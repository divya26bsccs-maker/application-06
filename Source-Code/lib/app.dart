import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screens/auth_screen.dart';
import 'screens/bills_screen.dart';
import 'screens/categories_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/family_profile_screen.dart';
import 'screens/grocery_screen.dart';
import 'screens/income_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/school_fees_screen.dart';
import 'screens/spouse_invite_screen.dart';
import 'services/auth_service.dart';
import 'theme/app_theme.dart';
import 'widgets/app_buttons.dart';
import 'widgets/budget_card.dart';
import 'widgets/responsive_shell.dart';

class BudgetHeavenApp extends StatefulWidget {
  const BudgetHeavenApp({
    super.key,
    this.initialOnboardingComplete,
    this.initialAuthenticated,
  });

  final bool? initialOnboardingComplete;
  final bool? initialAuthenticated;

  @override
  State<BudgetHeavenApp> createState() => _BudgetHeavenAppState();
}

class _BudgetHeavenAppState extends State<BudgetHeavenApp> {
  static const _onboardingKey = 'onboarding_complete';
  final AuthService _authService = AuthService();

  ThemeMode _themeMode = ThemeMode.system;
  int _selectedIndex = 0;
  bool _showOnboarding = true;
  AuthSession? _session;

  @override
  void initState() {
    super.initState();
    if (widget.initialOnboardingComplete != null) {
      _showOnboarding = !widget.initialOnboardingComplete!;
    } else {
      _loadOnboardingState();
    }

    if (widget.initialAuthenticated == true) {
      _session = const AuthSession(
        token: 'preview-token',
        user: AuthUser(id: 0, name: 'Budget Heaven User', email: 'user@example.com'),
      );
    } else if (widget.initialAuthenticated == null) {
      _loadSession();
    }
  }

  Future<void> _loadOnboardingState() async {
    final prefs = await SharedPreferences.getInstance();
    final completed = prefs.getBool(_onboardingKey) ?? false;
    if (mounted) {
      setState(() => _showOnboarding = !completed);
    }
  }

  Future<void> _loadSession() async {
    final session = await _authService.loadSession();
    if (mounted && session != null) {
      setState(() => _session = session);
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

  void _onAuthenticated(AuthSession session) {
    setState(() => _session = session);
  }

  Future<void> _logout() async {
    final token = _session?.token;
    setState(() {
      _session = null;
      _selectedIndex = 0;
    });
    await _authService.logout(token: token);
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
      NavItem(
        label: 'Budget',
        icon: Icons.pie_chart_outline,
        selectedIcon: Icons.pie_chart,
        page: _session != null
            ? IncomeScreen(token: _session!.token)
            : const _TabPlaceholderScreen(
                title: 'Budget',
                icon: Icons.pie_chart_outline,
                subtitle: 'Plan monthly limits and allocate household funds.',
              ),
      ),
      NavItem(
        label: 'Expenses',
        icon: Icons.receipt_long_outlined,
        selectedIcon: Icons.receipt_long,
        page: _session != null
            ? CategoriesScreen(token: _session!.token)
            : const _TabPlaceholderScreen(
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
          user: _session?.user,
          token: _session?.token,
          onToggleTheme: _toggleTheme,
          onReplayOnboarding: _replayOnboarding,
          onLogout: _logout,
        ),
      ),
    ];

    Widget home;
    if (_showOnboarding) {
      home = OnboardingScreen(onComplete: _completeOnboarding);
    } else if (_session == null) {
      home = AuthScreen(
        authService: _authService,
        onAuthenticated: _onAuthenticated,
      );
    } else {
      home = ResponsiveShell(
        items: items,
        selectedIndex: _selectedIndex,
        onSelected: (index) => setState(() => _selectedIndex = index),
      );
    }

    return MaterialApp(
      title: 'Budget Heaven',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      home: home,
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
    this.user,
    this.token,
    required this.onToggleTheme,
    required this.onReplayOnboarding,
    required this.onLogout,
  });

  final AuthUser? user;
  final String? token;
  final VoidCallback onToggleTheme;
  final VoidCallback onReplayOnboarding;
  final VoidCallback onLogout;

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
                if (user != null) ...[
                  BudgetCard(
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        child: Text(user!.name.isNotEmpty ? user!.name[0].toUpperCase() : '?'),
                      ),
                      title: Text(user!.name),
                      subtitle: Text(user!.email),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                BudgetCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Preferences', style: theme.textTheme.titleMedium),
                      const SizedBox(height: 16),
                      if (token != null) ...[
                        PrimaryButton(
                          label: 'Manage Family Profile',
                          icon: Icons.family_restroom_outlined,
                          isExpanded: true,
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => FamilyProfileScreen(token: token!),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        SecondaryButton(
                          label: 'Invite / Join Spouse',
                          icon: Icons.group_add_outlined,
                          isExpanded: true,
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => SpouseInviteScreen(token: token!),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        SecondaryButton(
                          label: 'Manage Fixed Bills',
                          icon: Icons.event_repeat_outlined,
                          isExpanded: true,
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => BillsScreen(token: token!),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        SecondaryButton(
                          label: 'Grocery Tracker',
                          icon: Icons.shopping_cart_outlined,
                          isExpanded: true,
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => GroceryScreen(token: token!),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        SecondaryButton(
                          label: 'School Fee Tracker',
                          icon: Icons.school_outlined,
                          isExpanded: true,
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => SchoolFeesScreen(token: token!),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                      ],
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
                      const SizedBox(height: 12),
                      SecondaryButton(
                        label: 'Log Out',
                        icon: Icons.logout,
                        isExpanded: true,
                        onPressed: onLogout,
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
