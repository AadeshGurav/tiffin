import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/error_report.dart';
import '../../data/online_auth.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/messages.dart';
import '../shared_widgets/nb_button.dart';
import '../shared_widgets/nb_feedback.dart';
import '../theme/tokens.dart';
import 'link_account_dialog.dart';

/// "Continue with Google / Microsoft / Apple". [onSignedIn] runs once the
/// person is signed in, so each screen decides what happens next.
class ProviderButtons extends ConsumerStatefulWidget {
  const ProviderButtons({super.key, required this.onSignedIn});

  final Future<void> Function() onSignedIn;

  @override
  ConsumerState<ProviderButtons> createState() => _ProviderButtonsState();
}

class _ProviderButtonsState extends ConsumerState<ProviderButtons> {
  bool _busy = false;
  ErrorNotice? _error;

  Future<void> _go(SignInProvider which) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      try {
        await ref.read(canteenServiceProvider).signInWith(which);
      } on PendingCredentialLinkException catch (pending) {
        if (!mounted) return;
        final linked = await showLinkAccountDialog(context, pending);
        if (!linked || !mounted) return;
      }
      // Signing in can replace this screen; the access stream then asks.
      if (!mounted) return;
      final user = ref.read(identityProvider).currentUser;
      if (user != null && !user.isAnonymous) await widget.onSignedIn();
    } catch (e, st) {
      if (mounted) {
        setState(() => _error = AppText.of(context).describeError(e, st));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final providers = enabledSignInProviders;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < providers.length; i++) ...[
          if (i > 0) const SizedBox(height: NbSpace.sm),
          _button(text, providers[i]),
        ],
        if (_error != null) ...[
          const SizedBox(height: NbSpace.sm),
          ErrorNoticeView(_error!),
        ],
      ],
    );
  }

  Widget _button(AppText text, SignInProvider which) {
    final (label, icon) = switch (which) {
      SignInProvider.google => (text.signInGoogle, Icons.g_mobiledata),
      SignInProvider.microsoft => (text.signInMicrosoft, Icons.window),
      SignInProvider.apple => (text.signInApple, Icons.apple),
    };
    return NbButton.secondary(
      label: label,
      icon: icon,
      onPressed: _busy ? null : () => _go(which),
    );
  }
}
