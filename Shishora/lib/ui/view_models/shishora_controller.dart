import 'dart:async';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:shishora/data/repositories/shishora_repository.dart';
import 'package:shishora/data/services/demo_seed_data.dart';
import 'package:shishora/domain/models/app_notification.dart';
import 'package:shishora/domain/models/child_report.dart';
import 'package:shishora/domain/models/user_account.dart';

/// Filter categories for the Home search and browse feed.
enum HomeFilter {
  all('All'),
  missing('Missing'),
  foundChild('Found Child'),
  verified('Verified'),
  nearby('Nearby (<5 km)');

  const HomeFilter(this.label);

  final String label;
}

/// Central MVVM controller coordinating navigation, reports, search/filtering,
/// real-time notifications, auth state, privacy rules, and admin verification.
class ShishoraController extends ChangeNotifier {
  ShishoraController({ShishoraRepository? repository})
    : _repository = repository ?? ShishoraRepository() {
    _reports = buildSeedReports();
    _notifications = buildSeedNotifications();
    _user = buildDemoUser();
    _selectedReportId = _reports.first.id;
  }

  final ShishoraRepository _repository;

  bool _isHydrated = false;
  bool get isHydrated => _isHydrated;

  int _currentTab = 0;
  int get currentTab => _currentTab;

  ReportType _reportFormMode = ReportType.missing;
  ReportType get reportFormMode => _reportFormMode;

  late List<ChildReport> _reports;
  List<ChildReport> get allReports => List.unmodifiable(_reports);

  late List<AppNotification> _notifications;
  List<AppNotification> get notifications => List.unmodifiable(_notifications);

  late UserAccount _user;
  UserAccount get user => _user;

  bool _isSignedIn = true;
  bool get isSignedIn => _isSignedIn;

  late String _selectedReportId;
  ChildReport get selectedReport {
    return _reports.firstWhere(
      (r) => r.id == _selectedReportId,
      orElse: () => _reports.first,
    );
  }

  // Search & filter state
  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  HomeFilter _homeFilter = HomeFilter.all;
  HomeFilter get homeFilter => _homeFilter;

  ChildGender? _genderFilter;
  ChildGender? get genderFilter => _genderFilter;

  bool _nearbyOnlyWithinRadius = false;
  bool get nearbyOnlyWithinRadius => _nearbyOnlyWithinRadius;

  // Cross-platform in-memory bytes for newly uploaded photos.
  final Map<String, Uint8List> _uploadedPhotos = {};
  Uint8List? uploadedPhotoFor(String reportId) => _uploadedPhotos[reportId];

  // Live banner alert state
  AppNotification? _activeLiveAlert;
  AppNotification? get activeLiveAlert => _activeLiveAlert;

  Future<void> initialize() async {
    try {
      final state = await _repository.hydrate();
      _reports = state.reports;
      _notifications = state.notifications;
      _user = state.user;
      _isSignedIn = state.isSignedIn;
      if (_reports.isNotEmpty) {
        _selectedReportId = _reports.first.id;
      }
    } catch (_) {
      // Keep pre-seeded demo state if storage is unavailable.
    } finally {
      _isHydrated = true;
      notifyListeners();
    }
  }

  // Derived collections
  int get unreadNotificationCount =>
      _notifications.where((n) => !n.isRead).length;

  List<ChildReport> get filteredReports {
    final query = _searchQuery.trim().toLowerCase();
    return _reports.where((report) {
      if (_nearbyOnlyWithinRadius &&
          report.distanceKm > _user.privacy.alertRadiusKm) {
        return false;
      }
      if (_genderFilter != null && report.gender != _genderFilter) {
        return false;
      }
      switch (_homeFilter) {
        case HomeFilter.all:
          break;
        case HomeFilter.missing:
          if (report.reportType != ReportType.missing) return false;
        case HomeFilter.foundChild:
          if (report.reportType != ReportType.foundChild) return false;
        case HomeFilter.verified:
          if (report.status != ReportStatus.verified) return false;
        case HomeFilter.nearby:
          if (report.distanceKm > 5.0) return false;
      }
      if (query.isEmpty) return true;
      return report.childName.toLowerCase().contains(query) ||
          report.lastSeenLocation.toLowerCase().contains(query) ||
          report.district.toLowerCase().contains(query) ||
          report.clothing.toLowerCase().contains(query) ||
          report.caseCode.toLowerCase().contains(query);
    }).toList();
  }

  List<ChildReport> get myMissingReports => _reports
      .where(
        (r) =>
            r.reporterUserId == _user.id && r.reportType == ReportType.missing,
      )
      .toList();

  List<ChildReport> get myFoundReports => _reports
      .where(
        (r) =>
            r.reporterUserId == _user.id &&
            r.reportType == ReportType.foundChild,
      )
      .toList();

  List<ChildReport> get pendingVerificationReports =>
      _reports.where((r) => r.status == ReportStatus.pending).toList();

  int get urgentActiveCount => _reports
      .where(
        (r) =>
            r.reportType == ReportType.missing &&
            (r.status == ReportStatus.pending ||
                r.status == ReportStatus.verified),
      )
      .length;

  int get reunitedCount => _reports
      .where(
        (r) =>
            r.status == ReportStatus.found || r.status == ReportStatus.closed,
      )
      .length;

  // Navigation helpers
  void setTab(int index) {
    _currentTab = index.clamp(0, 3);
    notifyListeners();
  }

  void openReportForm(ReportType mode) {
    _reportFormMode = mode;
    _currentTab = 1;
    notifyListeners();
  }

  void openChildDetails(String reportId) {
    _selectedReportId = reportId;
    _currentTab = 2;
    notifyListeners();
  }

  // Search & filtering
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setHomeFilter(HomeFilter filter) {
    _homeFilter = filter;
    notifyListeners();
  }

  void setGenderFilter(ChildGender? gender) {
    _genderFilter = gender;
    notifyListeners();
  }

  void toggleNearbyRadiusFilter(bool value) {
    _nearbyOnlyWithinRadius = value;
    notifyListeners();
  }

  void resetFilters() {
    _searchQuery = '';
    _homeFilter = HomeFilter.all;
    _genderFilter = null;
    _nearbyOnlyWithinRadius = false;
    notifyListeners();
  }

  // Privacy display helpers
  String displayChildName(ChildReport report) {
    if (!_user.privacy.redactChildLastName || _user.role == UserRole.admin) {
      return report.childName;
    }
    return report.privacySafeName;
  }

  bool canViewUnmaskedContact(ChildReport report) {
    return _user.role == UserRole.admin ||
        report.reporterUserId == _user.id ||
        !_user.privacy.maskContactDetails;
  }

  // Report creation
  ChildReport submitReport({
    required ReportType reportType,
    required String childName,
    required int ageYears,
    required ChildGender gender,
    required String photoAsset,
    Uint8List? uploadedPhotoBytes,
    required int heightCm,
    required String clothing,
    required String physicalMarks,
    required String lastSeenLocation,
    required String district,
    required double latitude,
    required double longitude,
    required DateTime lastSeenAt,
    required String guardianName,
    required String guardianPhone,
    required String guardianEmail,
    required String authorityStation,
    required String additionalInfo,
    required bool hideExactAddress,
    required bool isUrgent,
  }) {
    final id = 'rep-${DateTime.now().millisecondsSinceEpoch}';
    final codeSuffix = 1046 + _reports.length;
    final newReport = ChildReport(
      id: id,
      caseCode: 'SH-2026-$codeSuffix',
      reportType: reportType,
      status: ReportStatus.pending,
      childName: childName.trim(),
      ageYears: ageYears,
      gender: gender,
      photoAsset: photoAsset,
      heightCm: heightCm,
      clothing: clothing.trim(),
      physicalMarks: physicalMarks.trim(),
      lastSeenLocation: lastSeenLocation.trim(),
      district: district.trim(),
      latitude: latitude,
      longitude: longitude,
      distanceKm: 0.9,
      lastSeenAt: lastSeenAt,
      reportedAt: DateTime.now(),
      reporterUserId: _user.id,
      guardianName: guardianName.trim(),
      guardianPhone: guardianPhone.trim(),
      guardianEmail: guardianEmail.trim(),
      authorityStation: authorityStation.trim(),
      additionalInfo: additionalInfo.trim(),
      isUrgent: isUrgent,
      isIdentityVerified: _user.isIdentityVerified,
      hideExactAddress: hideExactAddress,
    );

    if (uploadedPhotoBytes != null) {
      _uploadedPhotos[id] = uploadedPhotoBytes;
    }

    _reports = [newReport, ..._reports];
    _selectedReportId = id;

    final notif = AppNotification(
      id: 'notif-${DateTime.now().millisecondsSinceEpoch}',
      title: reportType == ReportType.missing
          ? 'Missing Report Submitted • Pending Review'
          : 'Found Child Report Logged • Thank You',
      body:
          '${newReport.caseCode} (${newReport.privacySafeName}) routed to $authorityStation and the Shishora verification desk.',
      kind: NotificationKind.statusUpdate,
      timestamp: DateTime.now(),
      relatedReportId: id,
      distanceLabel: '0.9 km',
      isRead: false,
    );
    _notifications = [notif, ..._notifications];
    _activeLiveAlert = notif;

    unawaited(_repository.persistReports(_reports));
    unawaited(_repository.persistNotifications(_notifications));
    notifyListeners();
    return newReport;
  }

  // Sighting tip submission
  void addSightingTip({
    required String reportId,
    required String reporterName,
    required bool isAnonymous,
    required String locationLabel,
    required double latitude,
    required double longitude,
    required DateTime sightedAt,
    required String details,
    required String contactMethod,
  }) {
    final idx = _reports.indexWhere((r) => r.id == reportId);
    if (idx == -1) return;

    final tip = SightingTip(
      id: 'tip-${DateTime.now().millisecondsSinceEpoch}',
      reporterName: isAnonymous
          ? 'Anonymous Helper'
          : (reporterName.trim().isEmpty ? _user.fullName : reporterName.trim()),
      isAnonymous: isAnonymous,
      locationLabel: locationLabel.trim(),
      latitude: latitude,
      longitude: longitude,
      sightedAt: sightedAt,
      details: details.trim(),
      contactMethod: contactMethod,
      isVerified: _user.role == UserRole.admin,
    );

    final target = _reports[idx];
    final updated = target.copyWith(sightings: [tip, ...target.sightings]);
    _reports = List<ChildReport>.from(_reports)..[idx] = updated;

    final notif = AppNotification(
      id: 'notif-tip-${DateTime.now().millisecondsSinceEpoch}',
      title: 'New Sighting Information Received',
      body:
          'Tip added for ${target.caseCode} near ${tip.locationLabel}. Routed securely via $contactMethod.',
      kind: NotificationKind.sightingTip,
      timestamp: DateTime.now(),
      relatedReportId: reportId,
      isRead: false,
    );
    _notifications = [notif, ..._notifications];
    _activeLiveAlert = notif;

    unawaited(_repository.persistReports(_reports));
    unawaited(_repository.persistNotifications(_notifications));
    notifyListeners();
  }

  // Admin verification & lifecycle tracking
  void updateReportStatus(
    String reportId,
    ReportStatus status, {
    bool? verifyIdentity,
  }) {
    final idx = _reports.indexWhere((r) => r.id == reportId);
    if (idx == -1) return;

    final target = _reports[idx];
    final updated = target.copyWith(
      status: status,
      isIdentityVerified: verifyIdentity ?? target.isIdentityVerified,
    );
    _reports = List<ChildReport>.from(_reports)..[idx] = updated;

    final notif = AppNotification(
      id: 'notif-stat-${DateTime.now().millisecondsSinceEpoch}',
      title: 'Case ${target.caseCode} Marked ${status.label}',
      body: status == ReportStatus.verified
          ? 'Safety team verified ${target.privacySafeName}. Nearby community alerts are now active.'
          : status == ReportStatus.found
          ? 'Wonderful news! ${target.privacySafeName} has been located safely.'
          : 'Report status moved to ${status.label}.',
      kind: status == ReportStatus.found
          ? NotificationKind.reunion
          : status == ReportStatus.verified
          ? NotificationKind.safetyVerification
          : NotificationKind.statusUpdate,
      timestamp: DateTime.now(),
      relatedReportId: reportId,
      isRead: false,
    );
    _notifications = [notif, ..._notifications];
    _activeLiveAlert = notif;

    unawaited(_repository.persistReports(_reports));
    unawaited(_repository.persistNotifications(_notifications));
    notifyListeners();
  }

  void verifySightingTip(String reportId, String tipId) {
    final idx = _reports.indexWhere((r) => r.id == reportId);
    if (idx == -1) return;
    final target = _reports[idx];
    final nextTips = target.sightings
        .map((t) => t.id == tipId ? t.copyWith(isVerified: true) : t)
        .toList();
    _reports = List<ChildReport>.from(_reports)
      ..[idx] = target.copyWith(sightings: nextTips);
    unawaited(_repository.persistReports(_reports));
    notifyListeners();
  }

  // Notifications
  void markNotificationRead(String id) {
    _notifications = _notifications
        .map((n) => n.id == id ? n.copyWith(isRead: true) : n)
        .toList();
    unawaited(_repository.persistNotifications(_notifications));
    notifyListeners();
  }

  void markAllNotificationsRead() {
    _notifications = _notifications
        .map((n) => n.copyWith(isRead: true))
        .toList();
    unawaited(_repository.persistNotifications(_notifications));
    notifyListeners();
  }

  void dismissLiveAlert() {
    _activeLiveAlert = null;
    notifyListeners();
  }

  void triggerSimulatedNearbyAlert() {
    final candidate = _reports.firstWhere(
      (r) =>
          r.reportType == ReportType.missing &&
          r.status == ReportStatus.verified,
      orElse: () => _reports.first,
    );
    final alert = AppNotification(
      id: 'notif-live-${DateTime.now().millisecondsSinceEpoch}',
      title: 'LIVE Location Alert • ${candidate.distanceKm} km from you',
      body:
          '${candidate.privacySafeName} (${candidate.ageYears} yrs) last seen at ${candidate.lastSeenLocation}. Tap to view details or share a safe tip.',
      kind: NotificationKind.nearbyAlert,
      timestamp: DateTime.now(),
      relatedReportId: candidate.id,
      distanceLabel: '${candidate.distanceKm} km',
      isRead: false,
    );
    _notifications = [alert, ..._notifications];
    _activeLiveAlert = alert;
    unawaited(_repository.persistNotifications(_notifications));
    notifyListeners();
  }

  // Auth & profile management
  void signIn({
    required String email,
    required String name,
    required String phone,
    required String district,
    required UserRole role,
  }) {
    _user = UserAccount(
      id: _user.id,
      fullName: name.trim().isEmpty ? _user.fullName : name.trim(),
      email: email.trim().isEmpty ? _user.email : email.trim(),
      phone: phone.trim().isEmpty ? _user.phone : phone.trim(),
      district: district.trim().isEmpty ? _user.district : district.trim(),
      role: role,
      avatarAsset: 'assets/images/guardian_avatar.jpg',
      isIdentityVerified: true,
      joinedAt: _user.joinedAt,
      privacy: _user.privacy,
    );
    _isSignedIn = true;
    unawaited(_repository.persistUser(_user, isSignedIn: true));
    notifyListeners();
  }

  void signOut() {
    _isSignedIn = false;
    unawaited(_repository.persistUser(_user, isSignedIn: false));
    notifyListeners();
  }

  void switchRole(UserRole role) {
    _user = _user.copyWith(role: role);
    unawaited(_repository.persistUser(_user, isSignedIn: _isSignedIn));
    notifyListeners();
  }

  void updatePrivacy(PrivacySettings next) {
    _user = _user.copyWith(privacy: next);
    unawaited(_repository.persistUser(_user, isSignedIn: _isSignedIn));
    notifyListeners();
  }
}
