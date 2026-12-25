import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/error_report.dart';
import '../../data/online_auth.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/messages.dart';
import '../shared_widgets/nb_button.dart';
import '../shared_widgets/nb_feedback.dart';
import '../shared_widgets/nb_text_field.dart';
import '../theme/tokens.dart';

/// Guides the person to verify their existing account when signing in with a
/// new OAuth [pending.provider] collides with an existing account, then links
/// the pending credential so both methods sign into the same Firebase user.
Future<bool> showLinkAccountDialog(
  BuildContext context,
  PendingCredentialLinkException pending,
) async {
  final linked = await showDialog<bool>(
    context: context,
    builder: (_) => _LinkAccountDialog(pending: pending),
  );
  return linked ?? false;
}

class _LinkAccountDialog extends ConsumerStatefulWidget {
  const _LinkAccountDialog({required this.pending});

  final PendingCredentialLinkException pending;

  @override
  ConsumerState<_LinkAccountDialog> createState() => _LinkAccountDialogState();
}

class _LinkAccountDialogState extends ConsumerState<_LinkAccountDialog> {
  late final _email = TextEditingController(text: widget.pending.email ?? '');
  final _password = TextEditingController();
  bool _busy = false;
  ErrorNotice? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _verify(Future<void> Function() signIn) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await signIn();
      final user = ref.read(identityProvider).currentUser;
      if (user == null || user.isAnonymous) return;
      await ref
          .read(canteenServiceProvider)
          .completePendingLink(widget.pending);
      if (mounted) Navigator.pop(context, true);
    } catch (e, st) {
      if (mounted) {
        setState(() => _error = AppText.of(context).describeError(e, st));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _verifyWithEmail() => _verify(() => ref
      .read(canteenServiceProvider)
      .signInWithExistingEmail(_email.text, _password.text));

  Future<void> _verifyWithProvider(SignInProvider provider) =>
      _verify(() => ref.read(canteenServiceProvider).signInWith(provider));

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final text = AppText.of(context);
    final providerName = text.signInMethodLabel(widget.pending.provider.name);
    final email = widget.pending.email?.trim() ?? '';
    final otherProviders = [
      for (final p in enabledSignInProviders)
        if (p != widget.pending.provider) p,
    ];

    return AlertDialog(
      title: Text(text.linkAccountTitle, style: t.text.heading),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              email.isNotEmpty
                  ? text.linkAccountBody(email, providerName)
                  : text.linkAccountBodyNoEmail(providerName),
              style: t.text.body,
            ),
            if (otherProviders.isNotEmpty) ...[
              const SizedBox(height: NbSpace.md),
              for (final p in otherProviders) ...[
                _providerButton(context, p),
                const SizedBox(height: NbSpace.sm),
              ],
            ],
            const SizedBox(height: NbSpace.sm),
            Text(text.linkAccountPasswordHint,
                style: t.text.label.copyWith(color: t.color.inkMuted)),
            const SizedBox(height: NbSpace.sm),
            NbTextField(
              label: text.onlineEmailLabel,
              controller: _email,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: NbSpace.sm),
            NbTextField(
              label: text.onlinePasswordLabel,
              controller: _password,
              obscure: true,
              autofocus: email.isNotEmpty,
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
          onPressed: _busy ? null : () => Navigator.pop(context, false),
          child: Text(text.settingsScreenCancelButton),
        ),
        NbButton(
          label: text.linkAccountSubmit,
          busy: _busy,
          onPressed: _busy ? null : _verifyWithEmail,
        ),
      ],
    );
  }

  Widget _providerButton(BuildContext context, SignInProvider which) {
    final text = AppText.of(context);
    final (label, icon) = switch (which) {
      SignInProvider.google => (text.signInGoogle, Icons.g_mobiledata),
      SignInProvider.microsoft => (text.signInMicrosoft, Icons.window),
      SignInProvider.apple => (text.signInApple, Icons.apple),
    };
    return NbButton.secondary(
      label: label,
      icon: icon,
      onPressed: _busy ? null : () => _verifyWithProvider(which),
    );
  }
}
