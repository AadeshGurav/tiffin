import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/error_report.dart';
import '../../data/online_auth.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/messages.dart';
import '../shared_widgets/nb_feedback.dart';
import '../shared_widgets/nb_group.dart';
import '../theme/tokens.dart';
import 'add_email_method_dialog.dart';

/// Opens the Sign-in methods sheet for the currently signed-in online user,
/// letting them view, add (Google, Microsoft, Apple, Email & password), or
/// remove linked login methods for the same account.
Future<void> showSignInMethodsSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _SignInMethodsSheet(),
    );

class _SignInMethodsSheet extends ConsumerStatefulWidget {
  const _SignInMethodsSheet();

  @override
  ConsumerState<_SignInMethodsSheet> createState() =>
      _SignInMethodsSheetState();
}

class _SignInMethodsSheetState extends ConsumerState<_SignInMethodsSheet> {
  bool _busy = false;
  ErrorNotice? _error;
  String? _notice;

  Future<void> _run(Future<void> Function() action, String successText) async {
    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
    });
    try {
      await action();
      if (mounted) setState(() => _notice = successText);
    } catch (e, st) {
      if (mounted) {
        setState(() => _error = AppText.of(context).describeError(e, st));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _addProvider(SignInProvider which) {
    final text = AppText.of(context);
    return _run(
      () => ref.read(canteenServiceProvider).addSignInMethod(which),
      text.addMethodDone,
    );
  }

  Future<void> _addEmail(User user) async {
    final creds = await showAddEmailMethodDialog(
      context,
      initialEmail: userEmailLabel(user),
    );
    if (creds == null || !mounted) return;
    final text = AppText.of(context);
    await _run(
      () => ref
          .read(canteenServiceProvider)
          .addEmailSignInMethod(creds.email, creds.password),
      text.addMethodDone,
    );
  }

  Future<void> _unlink(String providerId) {
    final text = AppText.of(context);
    return _run(
      () => ref.read(canteenServiceProvider).unlinkSignInMethod(providerId),
      text.methodUnlinked,
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final text = AppText.of(context);
    final user = ref.watch(identityChangesProvider).asData?.value ??
        ref.read(identityProvider).currentUser;
    if (user == null || user.isAnonymous) return const SizedBox.shrink();

    final linked = _uniqueProviders(user.providerData);
    final linkedIds = {for (final p in linked) p.providerId};
    final canUnlink = linked.length > 1;
    final email = userEmailLabel(user);
    final availableProviders = [
      for (final p in enabledSignInProviders)
        if (!linkedIds.contains(p.providerId)) p,
    ];
    final canAddEmail = !linkedIds.contains(EmailAuthProvider.PROVIDER_ID);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
            NbSpace.lg, NbSpace.lg, NbSpace.lg, NbSpace.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(text.settingsScreenAddMethodTitle, style: t.text.heading),
            if (email.isNotEmpty) ...[
              const SizedBox(height: NbSpace.xs),
              Text(email, style: t.text.body.copyWith(color: t.color.inkMuted)),
            ],
            const SizedBox(height: NbSpace.md),
            NbGroup(
              title: text.signInMethodsLinkedGroup,
              children: [
                for (final info in linked)
                  ListTile(
                    minTileHeight: 56,
                    leading:
                        Icon(_iconForId(info.providerId), color: t.color.ink),
                    title: Text(
                      text.signInMethodLabel(_labelKey(info.providerId)),
                      style: t.text.label,
                    ),
                    subtitle: info.email != null && info.email!.isNotEmpty
                        ? Text(info.email!,
                            style:
                                t.text.body.copyWith(color: t.color.inkMuted))
                        : null,
                    trailing: canUnlink
                        ? IconButton(
                            icon: const Icon(Icons.close),
                            tooltip: text.methodUnlinkTooltip,
                            constraints: const BoxConstraints(
                                minWidth: 48, minHeight: 48),
                            onPressed:
                                _busy ? null : () => _unlink(info.providerId),
                          )
                        : null,
                  ),
              ],
            ),
            if (availableProviders.isNotEmpty || canAddEmail) ...[
              const SizedBox(height: NbSpace.md),
              NbGroup(
                title: text.signInMethodsAddGroup,
                children: [
                  for (final p in availableProviders)
                    NbListRow(
                      icon: _iconForProvider(p),
                      title: _addLabel(text, p),
                      onTap: () {
                        if (!_busy) _addProvider(p);
                      },
                    ),
                  if (canAddEmail)
                    NbListRow(
                      icon: Icons.password_outlined,
                      title: text.addMethodEmail,
                      onTap: () {
                        if (!_busy) _addEmail(user);
                      },
                    ),
                ],
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: NbSpace.sm),
              ErrorNoticeView(_error!),
            ],
            if (_notice != null) ...[
              const SizedBox(height: NbSpace.sm),
              Text(_notice!,
                  style: t.text.label.copyWith(color: t.color.accept)),
            ],
          ],
        ),
      ),
    );
  }

  static List<UserInfo> _uniqueProviders(List<UserInfo> raw) {
    final seen = <String>{};
    final out = <UserInfo>[];
    for (final info in raw) {
      if (info.providerId == 'firebase' || info.providerId == 'anonymous') {
        continue;
      }
      if (seen.add(info.providerId)) out.add(info);
    }
    return out;
  }

  static String _labelKey(String providerId) => switch (providerId) {
        'google.com' => 'google',
        'microsoft.com' => 'microsoft',
        'apple.com' => 'apple',
        'password' => 'password',
        _ => providerId,
      };

  static IconData _iconForId(String providerId) => switch (providerId) {
        'google.com' => Icons.g_mobiledata,
        'microsoft.com' => Icons.window,
        'apple.com' => Icons.apple,
        'password' => Icons.password_outlined,
        _ => Icons.verified_user_outlined,
      };

  static IconData _iconForProvider(SignInProvider p) => switch (p) {
        SignInProvider.google => Icons.g_mobiledata,
        SignInProvider.microsoft => Icons.window,
        SignInProvider.apple => Icons.apple,
      };

  static String _addLabel(AppText text, SignInProvider p) => switch (p) {
        SignInProvider.google => text.addMethodGoogle,
        SignInProvider.microsoft => text.addMethodMicrosoft,
        SignInProvider.apple => text.addMethodApple,
      };
}
