import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_text_field.dart';
import '../widgets/budget_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, this.onToggleTheme});

  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Budget Heaven'),
        actions: [
          if (onToggleTheme != null)
            IconButton(
              tooltip: isDark ? 'Switch to light theme' : 'Switch to dark theme',
              onPressed: onToggleTheme,
              icon: Icon(isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
            ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                BudgetCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Welcome to Budget Heaven',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Your personal space to plan budgets, track expenses, and grow savings.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          PrimaryButton(
                            label: 'Add Expense',
                            icon: Icons.add,
                            onPressed: () {},
                          ),
                          SecondaryButton(
                            label: 'Set Budget',
                            icon: Icons.pie_chart_outline,
                            onPressed: () {},
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                BudgetCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.auto_awesome, color: AppColors.accentGold),
                          const SizedBox(width: 8),
                          Text('Quick Budget Entry', style: theme.textTheme.titleMedium),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const AppTextField(
                        label: 'Category',
                        hint: 'e.g., Groceries',
                        prefixIcon: Icons.category_outlined,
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
