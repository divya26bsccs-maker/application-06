import 'package:material_ui/material_ui.dart';

import '../services/invitation_service.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_text_field.dart';
import '../widgets/budget_card.dart';

class SpouseInviteScreen extends StatefulWidget {
  const SpouseInviteScreen({super.key, required this.token});

  final String token;

  @override
  State<SpouseInviteScreen> createState() => _SpouseInviteScreenState();
}

class _SpouseInviteScreenState extends State<SpouseInviteScreen> {
  final _service = InvitationService();
  final _emailController = TextEditingController();
  final _tokenController = TextEditingController();

  bool _isLoading = false;
  String? _statusMessage;
  String? _generatedToken;

  @override
  void dispose() {
    _emailController.dispose();
    _tokenController.dispose();
    super.dispose();
  }

  Future<void> _sendInvite() async {
    final email = _emailController.text.trim();
    if (!email.contains('@')) {
      setState(() => _statusMessage = 'Please enter a valid spouse email address.');
      return;
    }

    setState(() {
      _isLoading = true;
      _statusMessage = null;
    });

    try {
      final invite = await _service.createInvitation(token: widget.token, email: email);
      if (mounted) {
        setState(() {
          _generatedToken = invite.token;
          _statusMessage = 'Invitation created (expires in 48 hours).';
          _emailController.clear();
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

  Future<void> _acceptInvite() async {
    final inviteToken = _tokenController.text.trim();
    if (inviteToken.isEmpty) {
      setState(() => _statusMessage = 'Please enter an invitation token.');
      return;
    }

    setState(() {
      _isLoading = true;
      _statusMessage = null;
    });

    try {
      final message = await _service.acceptInvitation(
        authToken: widget.token,
        inviteToken: inviteToken,
      );
      if (mounted) {
        setState(() {
          _statusMessage = message;
          _tokenController.clear();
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Spouse Invitation')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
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
                      Text('Invite Your Spouse', style: theme.textTheme.titleMedium),
                      const SizedBox(height: 6),
                      Text(
                        'Generate a secure, expiring invitation token (48 hours) to share your family budget.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 14),
                      AppTextField(
                        label: 'Spouse Email',
                        hint: 'spouse@example.com',
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        prefixIcon: Icons.email_outlined,
                      ),
                      const SizedBox(height: 14),
                      PrimaryButton(
                        label: _isLoading ? 'Please wait...' : 'Generate Invite Token',
                        icon: Icons.send_outlined,
                        isExpanded: true,
                        onPressed: _isLoading ? null : _sendInvite,
                      ),
                      if (_generatedToken != null) ...[
                        const SizedBox(height: 14),
                        SelectableText(
                          'Token: $_generatedToken',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                BudgetCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Join a Shared Household', style: theme.textTheme.titleMedium),
                      const SizedBox(height: 6),
                      Text(
                        'Have an invitation token? Enter it below to access the shared family budget.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 14),
                      AppTextField(
                        label: 'Invitation Token',
                        hint: 'Paste token here',
                        controller: _tokenController,
                        prefixIcon: Icons.vpn_key_outlined,
                      ),
                      const SizedBox(height: 14),
                      SecondaryButton(
                        label: 'Accept Invitation',
                        icon: Icons.group_add_outlined,
                        isExpanded: true,
                        onPressed: _isLoading ? null : _acceptInvite,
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
