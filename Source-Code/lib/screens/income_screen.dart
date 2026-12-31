import 'package:material_ui/material_ui.dart';

import '../services/income_service.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_text_field.dart';
import '../widgets/budget_card.dart';

class IncomeScreen extends StatefulWidget {
  const IncomeScreen({super.key, required this.token});

  final String token;

  @override
  State<IncomeScreen> createState() => _IncomeScreenState();
}

class _IncomeScreenState extends State<IncomeScreen> {
  final _service = IncomeService();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();

  static const _sources = ['salary', 'business', 'rental', 'additional'];
  static const _sourceLabels = {
    'salary': 'Salary',
    'business': 'Business Income',
    'rental': 'Rental Income',
    'additional': 'Additional Source',
  };

  List<IncomeEntry> _entries = [];
  String _selectedSource = 'salary';
  bool _isRecurring = true;
  bool _isLoading = true;
  int? _editingId;
  String? _statusMessage;

  @override
  void initState() {
    super.initState();
    _loadIncome();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _loadIncome() async {
    try {
      final items = await _service.listIncome(widget.token);
      if (mounted) setState(() => _entries = items);
    } catch (e) {
      if (mounted) {
        setState(() => _statusMessage = e.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _saveIncome() async {
    final amount = double.tryParse(_amountController.text.trim());
    if (amount == null || amount <= 0) {
      setState(() => _statusMessage = 'Enter a valid positive amount.');
      return;
    }

    final today = DateTime.now().toIso8601String().substring(0, 10);
    setState(() => _statusMessage = null);

    try {
      if (_editingId == null) {
        await _service.createIncome(
          token: widget.token,
          sourceType: _selectedSource,
          amount: amount,
          description: _descriptionController.text.trim(),
          incomeDate: today,
          isRecurring: _isRecurring,
        );
      } else {
        await _service.updateIncome(
          token: widget.token,
          id: _editingId!,
          sourceType: _selectedSource,
          amount: amount,
          description: _descriptionController.text.trim(),
          incomeDate: today,
          isRecurring: _isRecurring,
        );
      }
      _amountController.clear();
      _descriptionController.clear();
      _editingId = null;
      await _loadIncome();
    } catch (e) {
      if (mounted) {
        setState(() => _statusMessage = e.toString().replaceFirst('Exception: ', ''));
      }
    }
  }

  void _startEdit(IncomeEntry entry) {
    setState(() {
      _editingId = entry.id;
      _selectedSource = entry.sourceType;
      _amountController.text = entry.amount.toStringAsFixed(0);
      _descriptionController.text = entry.description;
      _isRecurring = entry.isRecurring;
    });
  }

  Future<void> _deleteIncome(int id) async {
    try {
      await _service.deleteIncome(token: widget.token, id: id);
      await _loadIncome();
    } catch (e) {
      if (mounted) {
        setState(() => _statusMessage = e.toString().replaceFirst('Exception: ', ''));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final totalIncome = _entries.fold<double>(0, (sum, e) => sum + e.amount);

    return Scaffold(
      appBar: AppBar(title: const Text('Income Management')),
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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Total Recorded Income', style: theme.textTheme.labelLarge),
                            const SizedBox(height: 6),
                            Text(
                              '₹${totalIncome.toStringAsFixed(2)}',
                              style: theme.textTheme.headlineMedium?.copyWith(
                                color: theme.colorScheme.primary,
                              ),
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
                            Text(
                              _editingId == null ? 'Add Income' : 'Edit Income',
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 12),
                            DropdownButtonFormField<String>(
                              initialValue: _selectedSource,
                              decoration: const InputDecoration(
                                labelText: 'Income Source',
                                prefixIcon: Icon(Icons.work_outline),
                              ),
                              items: _sources
                                  .map(
                                    (s) => DropdownMenuItem(
                                      value: s,
                                      child: Text(_sourceLabels[s] ?? s),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (val) {
                                if (val != null) setState(() => _selectedSource = val);
                              },
                            ),
                            const SizedBox(height: 12),
                            AppTextField(
                              label: 'Amount',
                              hint: 'e.g., 50000',
                              controller: _amountController,
                              keyboardType: TextInputType.number,
                              prefixIcon: Icons.currency_rupee,
                            ),
                            const SizedBox(height: 12),
                            AppTextField(
                              label: 'Description',
                              hint: 'Optional note',
                              controller: _descriptionController,
                              prefixIcon: Icons.notes_outlined,
                            ),
                            const SizedBox(height: 8),
                            SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              title: const Text('Monthly Recurring Income'),
                              value: _isRecurring,
                              onChanged: (val) => setState(() => _isRecurring = val),
                            ),
                            const SizedBox(height: 12),
                            PrimaryButton(
                              label: _editingId == null ? 'Add Income' : 'Update Income',
                              icon: _editingId == null ? Icons.add : Icons.save_outlined,
                              isExpanded: true,
                              onPressed: _saveIncome,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text('Income History', style: theme.textTheme.titleMedium),
                      const SizedBox(height: 8),
                      if (_entries.isEmpty)
                        const BudgetCard(
                          child: Text('No income records yet. Add your first source above.'),
                        )
                      else
                        ..._entries.map(
                          (entry) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: BudgetCard(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                              child: ListTile(
                                contentPadding: EdgeInsets.zero,
                                title: Text(
                                  '${_sourceLabels[entry.sourceType] ?? entry.sourceType} — ₹${entry.amount.toStringAsFixed(2)}',
                                ),
                                subtitle: Text(
                                  '${entry.incomeDate}${entry.isRecurring ? ' • Monthly Recurring' : ''}'
                                  '${entry.description.isNotEmpty ? '\n${entry.description}' : ''}',
                                ),
                                isThreeLine: entry.description.isNotEmpty,
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      tooltip: 'Edit',
                                      icon: const Icon(Icons.edit_outlined),
                                      onPressed: () => _startEdit(entry),
                                    ),
                                    IconButton(
                                      tooltip: 'Delete',
                                      icon: const Icon(Icons.delete_outline),
                                      onPressed: () => _deleteIncome(entry.id),
                                    ),
                                  ],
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
