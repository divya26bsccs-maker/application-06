import 'package:material_ui/material_ui.dart';

import '../services/bill_service.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_text_field.dart';
import '../widgets/budget_card.dart';

class BillsScreen extends StatefulWidget {
  const BillsScreen({super.key, required this.token});

  final String token;

  @override
  State<BillsScreen> createState() => _BillsScreenState();
}

class _BillsScreenState extends State<BillsScreen> {
  final _service = BillService();
  final _nameController = TextEditingController();
  final _amountController = TextEditingController();
  final _dueDayController = TextEditingController(text: '5');

  static const _types = ['rent', 'eb', 'water', 'internet', 'mobile', 'subscription', 'other'];
  static const _typeLabels = {
    'rent': 'Rent',
    'eb': 'EB / Electricity',
    'water': 'Water',
    'internet': 'Internet',
    'mobile': 'Mobile Recharge',
    'subscription': 'Subscription',
    'other': 'Other',
  };

  List<FixedBill> _bills = [];
  String _selectedType = 'rent';
  String _frequency = 'monthly';
  bool _reminderEnabled = true;
  bool _isLoading = true;
  String? _statusMessage;

  @override
  void initState() {
    super.initState();
    _loadBills();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    _dueDayController.dispose();
    super.dispose();
  }

  Future<void> _loadBills() async {
    try {
      final items = await _service.listBills(widget.token);
      if (mounted) setState(() => _bills = items);
    } catch (e) {
      if (mounted) {
        setState(() => _statusMessage = e.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _addBill() async {
    final name = _nameController.text.trim();
    final amount = double.tryParse(_amountController.text.trim());
    final dueDay = int.tryParse(_dueDayController.text.trim());

    if (name.isEmpty || amount == null || amount < 0 || dueDay == null || dueDay < 1 || dueDay > 31) {
      setState(() => _statusMessage = 'Enter a valid name, amount, and due day (1–31).');
      return;
    }

    try {
      await _service.createBill(
        token: widget.token,
        name: name,
        billType: _selectedType,
        amount: amount,
        dueDay: dueDay,
        frequency: _frequency,
        reminderEnabled: _reminderEnabled,
      );
      _nameController.clear();
      _amountController.clear();
      setState(() => _statusMessage = 'Recurring bill added.');
      await _loadBills();
    } catch (e) {
      if (mounted) {
        setState(() => _statusMessage = e.toString().replaceFirst('Exception: ', ''));
      }
    }
  }

  Future<void> _toggleStatus(FixedBill bill) async {
    final nextStatus = bill.status == 'paid' ? 'pending' : 'paid';
    try {
      await _service.updateStatus(token: widget.token, id: bill.id, status: nextStatus);
      await _loadBills();
    } catch (e) {
      if (mounted) {
        setState(() => _statusMessage = e.toString().replaceFirst('Exception: ', ''));
      }
    }
  }

  Future<void> _deleteBill(int id) async {
    try {
      await _service.deleteBill(token: widget.token, id: id);
      await _loadBills();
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
      appBar: AppBar(title: const Text('Fixed Bills')),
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
                            Text('Add Recurring Bill', style: theme.textTheme.titleMedium),
                            const SizedBox(height: 12),
                            DropdownButtonFormField<String>(
                              initialValue: _selectedType,
                              decoration: const InputDecoration(
                                labelText: 'Bill Type',
                                prefixIcon: Icon(Icons.receipt_outlined),
                              ),
                              items: _types
                                  .map(
                                    (t) => DropdownMenuItem(
                                      value: t,
                                      child: Text(_typeLabels[t] ?? t),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (val) {
                                if (val != null) setState(() => _selectedType = val);
                              },
                            ),
                            const SizedBox(height: 12),
                            AppTextField(
                              label: 'Bill Name',
                              hint: 'e.g., Home Rent, Fiber Internet',
                              controller: _nameController,
                              prefixIcon: Icons.label_outline,
                            ),
                            const SizedBox(height: 12),
                            AppTextField(
                              label: 'Amount',
                              hint: 'e.g., 12000',
                              controller: _amountController,
                              keyboardType: TextInputType.number,
                              prefixIcon: Icons.currency_rupee,
                            ),
                            const SizedBox(height: 12),
                            AppTextField(
                              label: 'Due Day (1–31)',
                              hint: 'e.g., 5',
                              controller: _dueDayController,
                              keyboardType: TextInputType.number,
                              prefixIcon: Icons.calendar_today_outlined,
                            ),
                            const SizedBox(height: 12),
                            DropdownButtonFormField<String>(
                              initialValue: _frequency,
                              decoration: const InputDecoration(
                                labelText: 'Schedule',
                                prefixIcon: Icon(Icons.repeat),
                              ),
                              items: const [
                                DropdownMenuItem(value: 'monthly', child: Text('Monthly')),
                                DropdownMenuItem(value: 'quarterly', child: Text('Quarterly')),
                                DropdownMenuItem(value: 'yearly', child: Text('Yearly')),
                              ],
                              onChanged: (val) {
                                if (val != null) setState(() => _frequency = val);
                              },
                            ),
                            const SizedBox(height: 8),
                            SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              title: const Text('Enable Due Date Reminders'),
                              value: _reminderEnabled,
                              onChanged: (val) => setState(() => _reminderEnabled = val),
                            ),
                            const SizedBox(height: 12),
                            PrimaryButton(
                              label: 'Add Fixed Bill',
                              icon: Icons.add,
                              isExpanded: true,
                              onPressed: _addBill,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text('Scheduled Bills', style: theme.textTheme.titleMedium),
                      const SizedBox(height: 8),
                      if (_bills.isEmpty)
                        const BudgetCard(
                          child: Text('No recurring bills added yet.'),
                        )
                      else
                        ..._bills.map(
                          (bill) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: BudgetCard(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                              child: ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: IconButton(
                                  tooltip: bill.status == 'paid' ? 'Mark Pending' : 'Mark Paid',
                                  icon: Icon(
                                    bill.status == 'paid'
                                        ? Icons.check_circle
                                        : Icons.radio_button_unchecked,
                                    color: bill.status == 'paid'
                                        ? Colors.green
                                        : theme.colorScheme.outline,
                                  ),
                                  onPressed: () => _toggleStatus(bill),
                                ),
                                title: Text('${bill.name} — ₹${bill.amount.toStringAsFixed(0)}'),
                                subtitle: Text(
                                  '${_typeLabels[bill.billType] ?? bill.billType} • Due day ${bill.dueDay} (${bill.frequency})'
                                  '${bill.reminderEnabled ? ' • Reminder On' : ''}',
                                ),
                                trailing: IconButton(
                                  tooltip: 'Delete',
                                  icon: const Icon(Icons.delete_outline),
                                  onPressed: () => _deleteBill(bill.id),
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
