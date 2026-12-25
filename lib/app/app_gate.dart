import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/role.dart';
import '../data/access.dart';
import '../l10n/app_localizations.dart';
import '../ui/admin/admin_dashboard.dart';
import '../ui/admin/system/open_backup_once.dart';
import '../ui/auth/device_setup_screen.dart';
import '../ui/auth/host_setup_screen.dart';
import '../ui/auth/login_screen.dart';
import '../ui/auth/waiting_screen.dart';
import '../ui/auth/welcome_screen.dart';
import '../ui/counter/counter_home.dart';
import '../ui/scanner/scanner_screen.dart';
import '../ui/shared_widgets/app_shell.dart';
import '../ui/shared_widgets/brand_splash.dart';
import '../ui/shared_widgets/nb_feedback.dart';
import '../ui/shared_widgets/notice_screen.dart';
import 'canteen_book.dart';
import 'providers.dart';

/// The single routing decision, kept flat (CLAUDE.md §3):
///
///  1. no active canteen               → welcome (create / join / switch)
///  2. this phone not part of it yet   → set up / waiting for approval
///  3. approved, cache warming         → splash
///  4. no accounts exist yet           → first-run setup (admin phones)
///  5. not signed in                   → sign-in
///  6. signed in                       → the role's home
class AppGate extends ConsumerWidget {
  const AppGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppText.of(context);
    final app = ref.watch(firebaseAppProvider);
    if (app.hasError) {
      return _Failed(
          error: app.error!,
          stack: app.stackTrace,
          onRetry: () => ref.invalidate(firebaseAppProvider));
    }
    if (!app.hasValue) return BrandSplash(message: text.splashPreparing);
    if (ref.watch(activeCanteenProvider) == null) return const WelcomeScreen();

    final access = ref.watch(accessProvider);
    if (access.hasError) {
      return _Failed(
          error: access.error!,
          stack: access.stackTrace,
          onRetry: () => ref.invalidate(accessProvider));
    }
    return switch (access.asData?.value) {
      null => BrandSplash(message: text.splashPreparing),
      SignedOut() || NotJoined() => const DeviceSetupScreen(),
      PendingApproval(:final device, :final delivered) =>
        WaitingScreen(device: device, delivered: delivered),
      Removed(:final device) => WaitingScreen(device: device, removed: true),
      OnlineRefused(:final email, :final pending, :final delivered) =>
        WaitingScreen.onlineRefused(
            email: email, pending: pending, delivered: delivered),
      ApprovedDevice() ||
      OnlineAccess() =>
        const WriteRejectionNotices(child: _SignedInGate()),
    };
  }
}

/// Steps 3–6, once the phone may read the canteen's data.
class _SignedInGate extends ConsumerWidget {
  const _SignedInGate();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppText.of(context);
    final ready = ref.watch(backendReadyProvider);
    if (ready.hasError) {
      return _Failed(
          error: ready.error!,
          stack: ready.stackTrace,
          onRetry: () => ref.invalidate(cacheWarmerProvider));
    }
    if (!ready.hasValue) return BrandSplash(message: text.splashSyncing);

    final grant = ref.watch(grantProvider)!;
    final session = ref.watch(sessionProvider);
    if (!grant.online) {
      final setup = ref.watch(setupRequiredProvider).asData?.value;
      if (setup == null) return BrandSplash(message: text.splashSyncing);
      if (setup) {
        return grant.role == Role.admin
            ? const HostSetupScreen()
            : NoticeScreen(
                icon: Icons.person_off_outlined,
                title: text.noAccountsTitle,
                body: text.noAccountsBody);
      }
      if (session == null) return const LoginScreen();
    }
    if (session == null) return BrandSplash(message: text.splashPreparing);
    return switch (session.role) {
      Role.scanner => const ScannerScreen(isRoleHome: true),
      Role.counter => const CounterHome(),
      Role.admin => const OpenBackupOnce(child: AdminDashboard()),
    };
  }
}

class _Failed extends StatelessWidget {
  const _Failed({required this.error, this.stack, required this.onRetry});

  final Object error;
  final StackTrace? stack;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: ErrorPanel(error: error, stack: stack, onRetry: onRetry),
            ),
          ),
        ),
      );
}
