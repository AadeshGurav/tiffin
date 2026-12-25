import '../core/role.dart';
import 'store.dart';

/// Where this phone stands with the canteen. Drives the whole routing
/// decision before anyone signs in (see `AppGate`).
sealed class Access {
  const Access();
}

/// No Firebase identity on this phone yet.
class SignedOut extends Access {
  const SignedOut();
}

/// Has an identity but no device record in this canteen — first join, or after starting over.
class NotJoined extends Access {
  const NotJoined();
}

class PendingApproval extends Access {
  const PendingApproval(this.device, {this.delivered = true});
  final Device device;

  /// False while the request exists only on this phone: the admin cannot
  /// see it until it reaches the server.
  final bool delivered;
}

class Removed extends Access {
  const Removed(this.device);
  final Device device;
}

/// An approved phone. Offline accounts sign in on it, capped at [Device.role].
class ApprovedDevice extends Access {
  const ApprovedDevice(this.device);
  final Device device;
}

/// Signed in with an online (email) account.
class OnlineAccess extends Access {
  const OnlineAccess(this.account);
  final OnlineAccount account;
}

/// Signed in with an online account the admin has not approved, or has turned off.
class OnlineRefused extends Access {
  const OnlineRefused(this.email,
      {this.pending = false, this.delivered = true});
  final String email;

  /// False while the admin cannot yet see the request.
  final bool delivered;

  /// Asked to join and not yet approved, as opposed to turned off.
  final bool pending;
}

class Device {
  const Device({
    required this.uid,
    required this.name,
    required this.status,
    required this.role,
    this.platform,
    this.requestedAt,
  });

  factory Device.fromJson(Json j) => Device(
        uid: j['id'] as String,
        name: j['name'] as String? ?? '?',
        status: j['status'] as String? ?? 'pending',
        role: Role.values.where((r) => r.wire == j['role']).firstOrNull ??
            Role.scanner,
        platform: j['platform'] as String?,
        requestedAt: DateTime.tryParse(j['requestedAt'] as String? ?? ''),
      );

  final String uid;
  final String name;
  final String status; // pending | approved | removed
  final Role role;
  final String? platform;
  final DateTime? requestedAt;

  /// What the admin matches against this phone's waiting screen.
  String get code => uid.substring(0, 6).toUpperCase();
}

class OnlineAccount {
  const OnlineAccount({
    required this.uid,
    required this.email,
    required this.role,
    required this.status,
  });

  factory OnlineAccount.fromJson(Json j) => OnlineAccount(
        uid: j['id'] as String,
        email: j['email'] as String? ?? '',
        role: Role.values.where((r) => r.wire == j['role']).firstOrNull ??
            Role.scanner,
        status: j['status'] as String? ?? 'inactive',
      );

  final String uid;
  final String email;
  final Role role;
  final String status;

  bool get isActive => status == 'active';
}
