import 'package:material_ui/material_ui.dart';

import '../services/school_fee_service.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_text_field.dart';
import '../widgets/budget_card.dart';

class SchoolFeesScreen extends StatefulWidget {
  const SchoolFeesScreen({super.key, required this.token});

  final String token;

  @override
  State<SchoolFeesScreen> createState() => _SchoolFeesScreenState();
}

class _SchoolFeesScreenState extends State<SchoolFeesScreen> {
  final _service = SchoolFeeService();
  final _childController = TextEditingController();
  final _yearController = TextEditingController(text: '2026-27');
  final _amountController = TextEditingController();
  final _dueDateController = TextEditingController(
    text: DateTime.now().toIso8601String().substring(0, 10),
  );
  final _notesController = TextEditingController();

  static const _feeTypes = ['tuition', 'books', 'uniform', 'transport', 'exam', 'other'];
  static const _feeLabels = {
    'tuition': 'Tuition Fee',
    'books': 'Books & Stationery',
    'uniform': 'Uniform',
    'transport': 'School Transport',
    'exam': 'Exam Fee',
    'other': 'Other',
  };
  static const _terms = ['term_1', 'term_2', 'term_3', 'annual'];
  static const _termLabels = {
    'term_1': 'Term 1',
    'term_2': 'Term 2',
    'term_3': 'Term 3',
    'annual': 'Annual',
  };

  List<SchoolFeeRecord> _items = [];
  SchoolFeeSummary _summary = const SchoolFeeSummary(
    totalFees: 0,
    totalPaid: 0,
    totalPending: 0,
  );
  String _selectedFeeType = 'tuition';
  String _selectedTerm = 'term_1';
  String _filterYear = '';
  bool _isLoading = true;
  String? _statusMessage;

  @override
  void initState() {
    super.initState();
    _loadFees();
  }

  @override
  void dispose() {
    _childController.dispose();
    _yearController.dispose();
    _amountController.dispose();
    _dueDateController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadFees() async {
    try {
      final res = await _service.fetchSchoolFees(
        token: widget.token,
        academicYear: _filterYear,
      );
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

  Future<void> _addFee() async {
    final childName = _childController.text.trim();
    final academicYear = _yearController.text.trim();
    final amount = double.tryParse(_amountController.text.trim());
    final dueDate = _dueDateController.text.trim();

    if (childName.isEmpty || academicYear.isEmpty || amount == null || amount < 0 || dueDate.isEmpty) {
      setState(() => _statusMessage = 'Enter child name, academic year, valid amount, and due date.');
      return;
    }

    try {
      await _service.createSchoolFee(
        token: widget.token,
        childName: childName,
        feeType: _selectedFeeType,
        term: _selectedTerm,
        academicYear: academicYear,
        amount: amount,
        dueDate: dueDate,
        notes: _notesController.text.trim(),
      );
      _childController.clear();
      _amountController.clear();
      _notesController.clear();
      setState(() => _statusMessage = 'School fee record added.');
      await _loadFees();
    } catch (e) {
      if (mounted) {
        setState(() => _statusMessage = e.toString().replaceFirst('Exception: ', ''));
      }
    }
  }

  Future<void> _toggleStatus(SchoolFeeRecord item) async {
    final nextStatus = item.status == 'paid' ? 'pending' : 'paid';
    try {
      await _service.updateStatus(token: widget.token, id: item.id, status: nextStatus);
      await _loadFees();
    } catch (e) {
      if (mounted) {
        setState(() => _statusMessage = e.toString().replaceFirst('Exception: ', ''));
      }
    }
  }

  Future<void> _deleteFee(int id) async {
    try {
      await _service.deleteSchoolFee(token: widget.token, id: id);
      await _loadFees();
    } catch (e) {
      if (mounted) {
        setState(() => _statusMessage = e.toString().replaceFirst('Exception: ', ''));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final years = <String>{'', ..._items.map((e) => e.academicYear)}.toList()..sort();

    return Scaffold(
      appBar: AppBar(title: const Text('School Fee Management')),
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
                            _FeeMetric(
                              label: 'Total Fees',
                              value: '₹${_summary.totalFees.toStringAsFixed(0)}',
                            ),
                            _FeeMetric(
                              label: 'Paid',
                              value: '₹${_summary.totalPaid.toStringAsFixed(0)}',
                            ),
                            _FeeMetric(
                              label: 'Pending',
                              value: '₹${_summary.totalPending.toStringAsFixed(0)}',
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
                            Text('Add School Fee', style: theme.textTheme.titleMedium),
                            const SizedBox(height: 12),
                            AppTextField(
                              label: 'Child Name',
                              hint: 'e.g., Aarav',
                              controller: _childController,
                              prefixIcon: Icons.child_care_outlined,
                            ),
                            const SizedBox(height: 12),
                            DropdownButtonFormField<String>(
                              initialValue: _selectedFeeType,
                              decoration: const InputDecoration(
                                labelText: 'Fee Category',
                                prefixIcon: Icon(Icons.school_outlined),
                              ),
                              items: _feeTypes
                                  .map(
                                    (t) => DropdownMenuItem(
                                      value: t,
                                      child: Text(_feeLabels[t] ?? t),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (val) {
                                if (val != null) setState(() => _selectedFeeType = val);
                              },
                            ),
                            const SizedBox(height: 12),
                            DropdownButtonFormField<String>(
                              initialValue: _selectedTerm,
                              decoration: const InputDecoration(
                                labelText: 'Term Schedule',
                                prefixIcon: Icon(Icons.date_range_outlined),
                              ),
                              items: _terms
                                  .map(
                                    (t) => DropdownMenuItem(
                                      value: t,
                                      child: Text(_termLabels[t] ?? t),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (val) {
                                if (val != null) setState(() => _selectedTerm = val);
                              },
                            ),
                            const SizedBox(height: 12),
                            AppTextField(
                              label: 'Academic Year',
                              hint: 'e.g., 2026-27',
                              controller: _yearController,
                              prefixIcon: Icons.calendar_month_outlined,
                            ),
                            const SizedBox(height: 12),
                            AppTextField(
                              label: 'Amount',
                              hint: 'e.g., 15000',
                              controller: _amountController,
                              keyboardType: TextInputType.number,
                              prefixIcon: Icons.currency_rupee,
                            ),
                            const SizedBox(height: 12),
                            AppTextField(
                              label: 'Due Date (YYYY-MM-DD)',
                              hint: '2026-06-15',
                              controller: _dueDateController,
                              prefixIcon: Icons.event_outlined,
                            ),
                            const SizedBox(height: 12),
                            AppTextField(
                              label: 'Notes (Optional)',
                              hint: 'Receipt number or details',
                              controller: _notesController,
                              prefixIcon: Icons.notes_outlined,
                            ),
                            const SizedBox(height: 14),
                            PrimaryButton(
                              label: 'Add School Fee',
                              icon: Icons.add,
                              isExpanded: true,
                              onPressed: _addFee,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Academic-Year History', style: theme.textTheme.titleMedium),
                          if (years.length > 1)
                            DropdownButton<String>(
                              value: years.contains(_filterYear) ? _filterYear : '',
                              items: years
                                  .map(
                                    (y) => DropdownMenuItem(
                                      value: y,
                                      child: Text(y.isEmpty ? 'All Years' : y),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (val) {
                                setState(() => _filterYear = val ?? '');
                                _loadFees();
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (_items.isEmpty)
                        const BudgetCard(
                          child: Text('No school fee records added yet.'),
                        )
                      else
                        ..._items.map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: BudgetCard(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                              child: ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: IconButton(
                                  tooltip: item.status == 'paid' ? 'Mark Pending' : 'Mark Paid',
                                  icon: Icon(
                                    item.status == 'paid'
                                        ? Icons.check_circle
                                        : Icons.radio_button_unchecked,
                                    color: item.status == 'paid'
                                        ? Colors.green
                                        : theme.colorScheme.outline,
                                  ),
                                  onPressed: () => _toggleStatus(item),
                                ),
                                title: Text(
                                  '${item.childName} • ${_feeLabels[item.feeType] ?? item.feeType} — ₹${item.amount.toStringAsFixed(0)}',
                                ),
                                subtitle: Text(
                                  '${_termLabels[item.term] ?? item.term} • ${item.academicYear} • Due ${item.dueDate}'
                                  '${item.notes.isNotEmpty ? '\n${item.notes}' : ''}',
                                ),
                                isThreeLine: item.notes.isNotEmpty,
                                trailing: IconButton(
                                  tooltip: 'Delete',
                                  icon: const Icon(Icons.delete_outline),
                                  onPressed: () => _deleteFee(item.id),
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

class _FeeMetric extends StatelessWidget {
  const _FeeMetric({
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
