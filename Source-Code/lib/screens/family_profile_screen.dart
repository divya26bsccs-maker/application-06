import 'package:material_ui/material_ui.dart';

import '../services/household_service.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_text_field.dart';
import '../widgets/budget_card.dart';

class FamilyProfileScreen extends StatefulWidget {
  const FamilyProfileScreen({super.key, required this.token});

  final String token;

  @override
  State<FamilyProfileScreen> createState() => _FamilyProfileScreenState();
}

class _FamilyProfileScreenState extends State<FamilyProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _service = HouseholdService();
  final _nameController = TextEditingController();
  final _membersController = TextEditingController(text: '1');
  final _incomeController = TextEditingController(text: '0');
  final _currencyController = TextEditingController(text: 'INR');

  bool _festivalReminders = true;
  bool _isLoading = true;
  bool _isSaving = false;
  String? _statusMessage;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _membersController.dispose();
    _incomeController.dispose();
    _currencyController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    try {
      final profile = await _service.getProfile(widget.token);
      if (!mounted) return;
      _nameController.text = profile.name;
      _membersController.text = profile.membersCount.toString();
      _incomeController.text = profile.monthlyIncome.toStringAsFixed(0);
      _currencyController.text = profile.currency;
      _festivalReminders = (profile.preferences['festivalReminders'] as bool?) ?? true;
    } catch (e) {
      if (mounted) {
        _statusMessage = e.toString().replaceFirst('Exception: ', '');
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _saveProfile() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _isSaving = true;
      _statusMessage = null;
    });

    try {
      await _service.updateProfile(
        token: widget.token,
        name: _nameController.text,
        currency: _currencyController.text,
        membersCount: int.parse(_membersController.text.trim()),
        monthlyIncome: double.parse(_incomeController.text.trim()),
        preferences: {'festivalReminders': _festivalReminders},
      );
      if (mounted) {
        setState(() => _statusMessage = 'Family profile saved successfully.');
      }
    } catch (e) {
      if (mounted) {
        setState(() => _statusMessage = e.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Family Profile')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: Form(
                    key: _formKey,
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
                              Text('Household Details', style: theme.textTheme.titleMedium),
                              const SizedBox(height: 16),
                              AppTextField(
                                label: 'Family Name',
                                hint: 'e.g., Sharma Household',
                                controller: _nameController,
                                prefixIcon: Icons.family_restroom_outlined,
                                validator: (v) =>
                                    v == null || v.trim().length < 2 ? 'Enter a family name' : null,
                              ),
                              const SizedBox(height: 14),
                              AppTextField(
                                label: 'Family Members',
                                hint: 'Number of members',
                                controller: _membersController,
                                keyboardType: TextInputType.number,
                                prefixIcon: Icons.groups_outlined,
                                validator: (v) {
                                  final n = int.tryParse((v ?? '').trim());
                                  return n == null || n < 1 ? 'Enter at least 1 member' : null;
                                },
                              ),
                              const SizedBox(height: 14),
                              AppTextField(
                                label: 'Monthly Income',
                                hint: 'e.g., 85000',
                                controller: _incomeController,
                                keyboardType: TextInputType.number,
                                prefixIcon: Icons.payments_outlined,
                                validator: (v) {
                                  final n = double.tryParse((v ?? '').trim());
                                  return n == null || n < 0 ? 'Enter a valid amount' : null;
                                },
                              ),
                              const SizedBox(height: 14),
                              AppTextField(
                                label: 'Currency',
                                hint: 'e.g., INR',
                                controller: _currencyController,
                                prefixIcon: Icons.currency_exchange,
                              ),
                              const SizedBox(height: 12),
                              SwitchListTile(
                                contentPadding: EdgeInsets.zero,
                                title: const Text('Festival Planning Reminders'),
                                subtitle: const Text('Get reminders before upcoming festivals'),
                                value: _festivalReminders,
                                onChanged: (val) => setState(() => _festivalReminders = val),
                              ),
                              const SizedBox(height: 16),
                              PrimaryButton(
                                label: _isSaving ? 'Saving...' : 'Save Family Profile',
                                icon: Icons.save_outlined,
                                isExpanded: true,
                                onPressed: _isSaving ? null : _saveProfile,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}
