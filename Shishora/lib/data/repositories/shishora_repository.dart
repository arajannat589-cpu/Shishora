import 'package:shishora/data/services/demo_seed_data.dart';
import 'package:shishora/data/services/local_storage_service.dart';
import 'package:shishora/domain/models/app_notification.dart';
import 'package:shishora/domain/models/child_report.dart';
import 'package:shishora/domain/models/user_account.dart';

/// Snapshot returned when hydrating app state from local persistence.
class ShishoraHydratedState {
  const ShishoraHydratedState({
    required this.reports,
    required this.notifications,
    required this.user,
    required this.isSignedIn,
  });

  final List<ChildReport> reports;
  final List<AppNotification> notifications;
  final UserAccount user;
  final bool isSignedIn;
}

/// Single source of truth for Shishora reports, user sessions, privacy rules,
/// and notifications. Backed by [LocalStorageService] with demo seed fallback.
class ShishoraRepository {
  ShishoraRepository({LocalStorageService? storage})
    : _storage = storage ?? LocalStorageService();

  final LocalStorageService _storage;

  Future<ShishoraHydratedState> hydrate() async {
    final rawReports = await _storage.loadReports();
    final rawNotifications = await _storage.loadNotifications();
    final rawUser = await _storage.loadUser();
    final signedIn = await _storage.loadSignedIn();

    final reports = rawReports != null
        ? rawReports.map(ChildReport.fromJson).toList()
        : buildSeedReports();
    final notifications = rawNotifications != null
        ? rawNotifications.map(AppNotification.fromJson).toList()
        : buildSeedNotifications();
    final user = rawUser != null
        ? UserAccount.fromJson(rawUser)
        : buildDemoUser();

    return ShishoraHydratedState(
      reports: reports,
      notifications: notifications,
      user: user,
      isSignedIn: signedIn ?? true,
    );
  }

  Future<void> persistReports(List<ChildReport> reports) async {
    await _storage.saveReports(reports.map((r) => r.toJson()).toList());
  }

  Future<void> persistNotifications(List<AppNotification> items) async {
    await _storage.saveNotifications(items.map((n) => n.toJson()).toList());
  }

  Future<void> persistUser(UserAccount user, {required bool isSignedIn}) async {
    await _storage.saveUser(user.toJson());
    await _storage.saveSignedIn(isSignedIn);
  }
}
