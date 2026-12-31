import 'package:material_ui/material_ui.dart';

import '../services/grocery_service.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_text_field.dart';
import '../widgets/budget_card.dart';

class GroceryScreen extends StatefulWidget {
  const GroceryScreen({super.key, required this.token});

  final String token;

  @override
  State<GroceryScreen> createState() => _GroceryScreenState();
}

class _GroceryScreenState extends State<GroceryScreen> {
  final _service = GroceryService();
  final _itemController = TextEditingController();
  final _qtyController = TextEditingController(text: '1');
  final _priceController = TextEditingController();
  final _storeController = TextEditingController();

  List<GroceryItem> _items = [];
  GrocerySummary _summary = const GrocerySummary(
    monthlyLimit: 8000,
    totalSpent: 0,
    remainingBudget: 8000,
  );
  bool _isShoppingList = false;
  bool _isLoading = true;
  String? _statusMessage;

  @override
  void initState() {
    super.initState();
    _loadGroceries();
  }

  @override
  void dispose() {
    _itemController.dispose();
    _qtyController.dispose();
    _priceController.dispose();
    _storeController.dispose();
    super.dispose();
  }

  Future<void> _loadGroceries() async {
    try {
      final res = await _service.fetchGroceries(widget.token);
      if (mounted) {
        setState(() {
          _items = res.items;
          _summary = res.summary;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _statusMessage = e.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _addItem() async {
    final name = _itemController.text.trim();
    final qty = double.tryParse(_qtyController.text.trim()) ?? 0;
    final price = double.tryParse(_priceController.text.trim()) ?? 0;
    if (name.isEmpty || qty <= 0 || price < 0) {
      setState(() => _statusMessage = 'Enter a valid item name, quantity, and unit price.');
      return;
    }

    final today = DateTime.now().toIso8601String().substring(0, 10);
    try {
      await _service.createGrocery(
        token: widget.token,
        itemName: name,
        quantity: qty,
        unitPrice: price,
        store: _storeController.text.trim(),
        purchaseDate: today,
        isShoppingList: _isShoppingList,
      );
      _itemController.clear();
      _priceController.clear();
      _storeController.clear();
      setState(() => _statusMessage = _isShoppingList ? 'Added to shopping list.' : 'Grocery expense added.');
      await _loadGroceries();
    } catch (e) {
      if (mounted) {
        setState(() => _statusMessage = e.toString().replaceFirst('Exception: ', ''));
      }
    }
  }

  Future<void> _togglePurchased(GroceryItem item) async {
    try {
      await _service.togglePurchased(
        token: widget.token,
        id: item.id,
        purchased: !item.purchased,
      );
      await _loadGroceries();
    } catch (e) {
      if (mounted) {
        setState(() => _statusMessage = e.toString().replaceFirst('Exception: ', ''));
      }
    }
  }

  Future<void> _deleteItem(int id) async {
    try {
      await _service.deleteGrocery(token: widget.token, id: id);
      await _loadGroceries();
    } catch (e) {
      if (mounted) {
        setState(() => _statusMessage = e.toString().replaceFirst('Exception: ', ''));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final qty = double.tryParse(_qtyController.text.trim()) ?? 0;
    final price = double.tryParse(_priceController.text.trim()) ?? 0;
    final previewTotal = qty * price;

    return Scaffold(
      appBar: AppBar(title: const Text('Grocery Management')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      BudgetCard(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _SummaryMetric(
                              label: 'Monthly Limit',
                              value: '₹${_summary.monthlyLimit.toStringAsFixed(0)}',
                            ),
                            _SummaryMetric(
                              label: 'Spent',
                              value: '₹${_summary.totalSpent.toStringAsFixed(0)}',
                            ),
                            _SummaryMetric(
                              label: 'Remaining',
                              value: '₹${_summary.remainingBudget.toStringAsFixed(0)}',
                              highlight: true,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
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
                            Text('Add Grocery Entry', style: theme.textTheme.titleMedium),
                            const SizedBox(height: 12),
                            AppTextField(
                              label: 'Item Name',
                              hint: 'e.g., Rice, Milk, Vegetables',
                              controller: _itemController,
                              prefixIcon: Icons.shopping_basket_outlined,
                            ),
                            const SizedBox(height: 12),
                            AppTextField(
                              label: 'Quantity',
                              hint: 'e.g., 2',
                              controller: _qtyController,
                              keyboardType: TextInputType.number,
                              prefixIcon: Icons.numbers,
                            ),
                            const SizedBox(height: 12),
                            AppTextField(
                              label: 'Unit Price',
                              hint: 'e.g., 65',
                              controller: _priceController,
                              keyboardType: TextInputType.number,
                              prefixIcon: Icons.currency_rupee,
                            ),
                            const SizedBox(height: 12),
                            AppTextField(
                              label: 'Store',
                              hint: 'e.g., D-Mart, Local Market',
                              controller: _storeController,
                              prefixIcon: Icons.store_outlined,
                            ),
                            const SizedBox(height: 8),
                            SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              title: const Text('Add to Shopping List (not yet purchased)'),
                              value: _isShoppingList,
                              onChanged: (val) => setState(() => _isShoppingList = val),
                            ),
                            Text(
                              'Estimated Total: ₹${previewTotal.toStringAsFixed(2)}',
                              style: theme.textTheme.labelLarge,
                            ),
                            const SizedBox(height: 12),
                            PrimaryButton(
                              label: _isShoppingList ? 'Add to Shopping List' : 'Add Expense',
                              icon: Icons.add,
                              isExpanded: true,
                              onPressed: _addItem,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text('Grocery Items & Shopping List', style: theme.textTheme.titleMedium),
                      const SizedBox(height: 8),
                      if (_items.isEmpty)
                        const BudgetCard(child: Text('No grocery items recorded yet.'))
                      else
                        ..._items.map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: BudgetCard(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                              child: ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: IconButton(
                                  tooltip: item.purchased ? 'Mark Pending' : 'Mark Purchased',
                                  icon: Icon(
                                    item.purchased
                                        ? Icons.check_circle
                                        : Icons.shopping_cart_outlined,
                                    color: item.purchased ? Colors.green : theme.colorScheme.primary,
                                  ),
                                  onPressed: () => _togglePurchased(item),
                                ),
                                title: Text('${item.itemName} — ₹${item.totalCost.toStringAsFixed(2)}'),
                                subtitle: Text(
                                  '${item.quantity} × ₹${item.unitPrice.toStringAsFixed(2)}'
                                  '${item.store.isNotEmpty ? ' • ${item.store}' : ''}'
                                  ' • ${item.purchaseDate}',
                                ),
                                trailing: IconButton(
                                  tooltip: 'Delete',
                                  icon: const Icon(Icons.delete_outline),
                                  onPressed: () => _deleteItem(item.id),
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

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.bodySmall),
        const SizedBox(height: 4),
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            color: highlight ? theme.colorScheme.primary : null,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
