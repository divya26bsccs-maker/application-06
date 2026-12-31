import 'package:material_ui/material_ui.dart';

import '../services/category_service.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_text_field.dart';
import '../widgets/budget_card.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key, required this.token});

  final String token;

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final _service = CategoryService();
  final _nameController = TextEditingController();
  final _limitController = TextEditingController();

  List<ExpenseCategory> _categories = [];
  String _selectedIcon = 'category';
  bool _isLoading = true;
  String? _statusMessage;

  static const _iconMap = <String, IconData>{
    'shopping_cart': Icons.shopping_cart_outlined,
    'bolt': Icons.bolt_outlined,
    'water_drop': Icons.water_drop_outlined,
    'home': Icons.home_outlined,
    'directions_car': Icons.directions_car_outlined,
    'local_hospital': Icons.local_hospital_outlined,
    'school': Icons.school_outlined,
    'movie': Icons.movie_outlined,
    'category': Icons.category_outlined,
  };

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _limitController.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    try {
      final items = await _service.listCategories(widget.token);
      if (mounted) setState(() => _categories = items);
    } catch (e) {
      if (mounted) {
        setState(() => _statusMessage = e.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _addCategory() async {
    final name = _nameController.text.trim();
    final limit = double.tryParse(_limitController.text.trim()) ?? 0;
    if (name.length < 2) {
      setState(() => _statusMessage = 'Enter a valid category name.');
      return;
    }

    try {
      await _service.createCategory(
        token: widget.token,
        name: name,
        icon: _selectedIcon,
        color: '#6B21A8',
        budgetLimit: limit,
      );
      _nameController.clear();
      _limitController.clear();
      setState(() => _statusMessage = 'Category added.');
      await _loadCategories();
    } catch (e) {
      if (mounted) {
        setState(() => _statusMessage = e.toString().replaceFirst('Exception: ', ''));
      }
    }
  }

  Future<void> _deleteCategory(int id) async {
    try {
      await _service.deleteCategory(token: widget.token, id: id);
      await _loadCategories();
    } catch (e) {
      if (mounted) {
        setState(() => _statusMessage = e.toString().replaceFirst('Exception: ', ''));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Expense Categories')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      if (_statusMessage != null) ...[
                        BudgetCard(
                          padding: const EdgeInsets.all(14),
                          child: Text(_statusMessage!, style: theme.textTheme.bodyMedium),
                        ),
                        const SizedBox(height: 16),
                      ],
                      BudgetCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Add Custom Category', style: theme.textTheme.titleMedium),
                            const SizedBox(height: 12),
                            AppTextField(
                              label: 'Category Name',
                              hint: 'e.g., Groceries, Rent',
                              controller: _nameController,
                              prefixIcon: Icons.label_outline,
                            ),
                            const SizedBox(height: 12),
                            AppTextField(
                              label: 'Monthly Limit',
                              hint: 'e.g., 5000',
                              controller: _limitController,
                              keyboardType: TextInputType.number,
                              prefixIcon: Icons.currency_rupee,
                            ),
                            const SizedBox(height: 12),
                            DropdownButtonFormField<String>(
                              initialValue: _selectedIcon,
                              decoration: const InputDecoration(
                                labelText: 'Category Icon',
                                prefixIcon: Icon(Icons.apps_outlined),
                              ),
                              items: _iconMap.keys
                                  .map(
                                    (key) => DropdownMenuItem(
                                      value: key,
                                      child: Text(key.replaceAll('_', ' ')),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (val) {
                                if (val != null) setState(() => _selectedIcon = val);
                              },
                            ),
                            const SizedBox(height: 14),
                            PrimaryButton(
                              label: 'Add Category',
                              icon: Icons.add,
                              isExpanded: true,
                              onPressed: _addCategory,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text('Household Categories', style: theme.textTheme.titleMedium),
                      const SizedBox(height: 8),
                      ..._categories.map(
                        (cat) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: BudgetCard(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            child: ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: CircleAvatar(
                                child: Icon(_iconMap[cat.icon] ?? Icons.category_outlined),
                              ),
                              title: Text(cat.name),
                              subtitle: Text('Limit: ₹${cat.budgetLimit.toStringAsFixed(0)} / month'),
                              trailing: IconButton(
                                tooltip: 'Delete',
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () => _deleteCategory(cat.id),
                              ),
                            ),
                          ),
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
