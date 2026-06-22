import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:provider/provider.dart';

import '../../services/auth_service.dart';

/// Shown right after a phone number verifies for the first time — creates
/// the client's `users/{uid}` profile doc. (The barber's account is the same
/// flow, just manually flagged `role: "barber"` afterwards in Firestore.)
class NameEntryScreen extends StatefulWidget {
  const NameEntryScreen({super.key, required this.uid, required this.phone});

  final String uid;
  final String phone;

  @override
  State<NameEntryScreen> createState() => _NameEntryScreenState();
}

class _NameEntryScreenState extends State<NameEntryScreen> {
  final _nameController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;
    setState(() => _isSubmitting = true);
    await context.read<AuthService>().createClientProfile(uid: widget.uid, phone: widget.phone, name: name);
    // AuthGate's profile listener picks up the new doc and navigates onward.
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.nameEntryTitle, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 16),
              TextField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(hintText: l10n.nameEntryHint, border: const OutlineInputBorder()),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _isSubmitting ? null : _continue,
                child: _isSubmitting
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : Text(l10n.nameEntryContinue),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
