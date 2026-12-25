import 'package:flutter/material.dart';

import '../../core/error_report.dart';
import '../../l10n/app_localizations.dart';
import '../shared_widgets/nb_button.dart';
import '../shared_widgets/nb_feedback.dart';
import '../shared_widgets/nb_text_field.dart';
import '../theme/tokens.dart';

/// Prompts the signed-in user to set an email + password credential so they
/// can also log in with email and password for the same account.
Future<({String email, String password})?> showAddEmailMethodDialog(
  BuildContext context, {
  required String initialEmail,
}) =>
    showDialog<({String email, String password})>(
      context: context,
      builder: (_) => _AddEmailMethodDialog(initialEmail: initialEmail),
    );

class _AddEmailMethodDialog extends StatefulWidget {
  const _AddEmailMethodDialog({required this.initialEmail});

  final String initialEmail;

  @override
  State<_AddEmailMethodDialog> createState() => _AddEmailMethodDialogState();
}

class _AddEmailMethodDialogState extends State<_AddEmailMethodDialog> {
  late final _email = TextEditingController(text: widget.initialEmail);
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  ErrorNotice? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _submit() {
    final text = AppText.of(context);
    if (_password.text != _confirm.text) {
      setState(() => _error = ErrorNotice(text.hostSetupPasswordMismatch));
      return;
    }
    if (_password.text.length < 6) {
      setState(() => _error = ErrorNotice(text.errPasswordTooShort(6)));
      return;
    }
    Navigator.pop(
        context, (email: _email.text.trim(), password: _password.text));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final text = AppText.of(context);
    final hasEmail = widget.initialEmail.isNotEmpty;
    return AlertDialog(
      title: Text(text.addMethodEmail, style: t.text.heading),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (hasEmail) ...[
              Text(text.addMethodEmailBody(widget.initialEmail),
                  style: t.text.body),
              const SizedBox(height: NbSpace.md),
            ] else ...[
              NbTextField(
                label: text.onlineEmailLabel,
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autofocus: true,
              ),
              const SizedBox(height: NbSpace.sm),
            ],
            NbTextField(
              label: text.onlinePasswordLabel,
              hint: text.createPasswordHint,
              controller: _password,
              obscure: true,
              autofocus: hasEmail,
            ),
            const SizedBox(height: NbSpace.sm),
            NbTextField(
              label: text.hostSetupConfirmPasswordLabel,
              controller: _confirm,
              obscure: true,
            ),
            if (_error != null) ...[
              const SizedBox(height: NbSpace.sm),
              ErrorNoticeView(_error!),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(text.settingsScreenCancelButton),
        ),
        NbButton(
          label: text.addMethodEmail,
          onPressed: _submit,
        ),
      ],
    );
  }
}
