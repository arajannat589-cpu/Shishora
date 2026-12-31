import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shishora/domain/models/app_notification.dart';
import 'package:shishora/domain/models/child_report.dart';
import 'package:shishora/domain/models/user_account.dart';
import 'package:shishora/ui/core/theme/shishora_theme.dart';
import 'package:shishora/ui/core/widgets/auth_sheet.dart';
import 'package:shishora/ui/core/widgets/child_avatar.dart';
import 'package:shishora/ui/core/widgets/status_badge.dart';
import 'package:shishora/ui/features/admin/views/admin_dashboard_screen.dart';
import 'package:shishora/ui/view_models/shishora_controller.dart';

/// Screen 4 – Profile & Reports: user profile, auth/role controls,
/// My Missing/Found reports, status tracking, notifications, privacy settings,
/// and Admin Verification Console access.
class ProfileReportsScreen extends StatefulWidget {
  const ProfileReportsScreen({super.key, required this.controller});

  final ShishoraController controller;

  @override
  State<ProfileReportsScreen> createState() => _ProfileReportsScreenState();
}

class _ProfileReportsScreenState extends State<ProfileReportsScreen> {
  int _selectedSegment = 0; // 0: Missing, 1: Found, 2: Alerts, 3: Privacy

  void _openAdminDashboard() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AdminDashboardScreen(controller: widget.controller),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final user = c.user;
    final privacy = user.privacy;

    return SafeArea(
      bottom: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Profile & Reports',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: () {
                        if (c.isSignedIn) {
                          c.signOut();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Signed out. You can still browse verified alerts safely.',
                              ),
                            ),
                          );
                        } else {
                          showAuthSheet(context, controller: c);
                        }
                      },
                      icon: Icon(
                        c.isSignedIn
                            ? Icons.logout_rounded
                            : Icons.login_rounded,
                        size: 16,
                      ),
                      label: Text(c.isSignedIn ? 'Sign Out' : 'Sign In'),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // User Profile Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF2B1E57), Color(0xFF1A1436)],
                    ),
                    border: Border.all(color: ShishoraColors.purpleBorder),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          ChildAvatar(
                            assetPath: user.avatarAsset,
                            width: 68,
                            height: 68,
                            borderRadius: 20,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        c.isSignedIn
                                            ? user.fullName
                                            : 'Guest Browser',
                                        style: const TextStyle(
                                          fontSize: 19,
                                          fontWeight: FontWeight.w800,
                                          color: ShishoraColors.white,
                                        ),
                                      ),
                                    ),
                                    if (c.isSignedIn &&
                                        user.isIdentityVerified) ...[
                                      const SizedBox(width: 6),
                                      const Icon(
                                        Icons.verified_rounded,
                                        color: ShishoraColors.verified,
                                        size: 18,
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  c.isSignedIn
                                      ? '${user.role.label} • ${user.district}'
                                      : 'Sign in to track & verify your reports',
                                  style: const TextStyle(
                                    color: ShishoraColors.textSecondary,
                                    fontSize: 12.5,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                if (c.isSignedIn)
                                  Text(
                                    user.email,
                                    style: const TextStyle(
                                      color: ShishoraColors.textMuted,
                                      fontSize: 11.5,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Switch account or edit login',
                            onPressed: () =>
                                showAuthSheet(context, controller: c),
                            icon: const Icon(
                              Icons.manage_accounts_rounded,
                              color: ShishoraColors.orangeBright,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      // Status Summary Strip
                      Row(
                        children: [
                          _CounterBox(
                            label: 'Pending',
                            count: c.allReports
                                .where((r) => r.status == ReportStatus.pending)
                                .length,
                            color: ShishoraColors.pending,
                          ),
                          const SizedBox(width: 8),
                          _CounterBox(
                            label: 'Verified',
                            count: c.allReports
                                .where((r) => r.status == ReportStatus.verified)
                                .length,
                            color: ShishoraColors.verified,
                          ),
                          const SizedBox(width: 8),
                          _CounterBox(
                            label: 'Found',
                            count: c.allReports
                                .where((r) => r.status == ReportStatus.found)
                                .length,
                            color: ShishoraColors.found,
                          ),
                          const SizedBox(width: 8),
                          _CounterBox(
                            label: 'Closed',
                            count: c.allReports
                                .where((r) => r.status == ReportStatus.closed)
                                .length,
                            color: ShishoraColors.closed,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Admin Verification Console Quick Access Card
                Material(
                  color: ShishoraColors.deepPurple,
                  borderRadius: BorderRadius.circular(18),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: _openAdminDashboard,
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: ShishoraColors.orange.withValues(alpha: 0.5),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: ShishoraColors.orangeSoft,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.admin_panel_settings_rounded,
                              color: ShishoraColors.orangeBright,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Admin Verification Dashboard',
                                  style: TextStyle(
                                    color: ShishoraColors.white,
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  '${c.pendingVerificationReports.length} pending report(s) awaiting approval',
                                  style: const TextStyle(
                                    color: ShishoraColors.textMuted,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right_rounded,
                            color: ShishoraColors.orangeBright,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Segment Tabs
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _SegmentChip(
                        label: 'My Missing (${c.myMissingReports.length})',
                        selected: _selectedSegment == 0,
                        onTap: () => setState(() => _selectedSegment = 0),
                      ),
                      const SizedBox(width: 8),
                      _SegmentChip(
                        label: 'My Found (${c.myFoundReports.length})',
                        selected: _selectedSegment == 1,
                        onTap: () => setState(() => _selectedSegment = 1),
                      ),
                      const SizedBox(width: 8),
                      _SegmentChip(
                        label: 'Alerts (${c.unreadNotificationCount})',
                        selected: _selectedSegment == 2,
                        onTap: () => setState(() => _selectedSegment = 2),
                      ),
                      const SizedBox(width: 8),
                      _SegmentChip(
                        label: 'Privacy & Account',
                        selected: _selectedSegment == 3,
                        onTap: () => setState(() => _selectedSegment = 3),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Active Tab Body
                if (_selectedSegment == 0)
                  _ReportsTrackingList(
                    reports: c.myMissingReports,
                    emptyTitle: 'No missing child reports yet',
                    emptySubtitle:
                        'Use "Report Missing Child" on Home to submit a verified case.',
                    controller: c,
                  )
                else if (_selectedSegment == 1)
                  _ReportsTrackingList(
                    reports: c.myFoundReports,
                    emptyTitle: 'No found child reports yet',
                    emptySubtitle:
                        'If you locate a lost child, report them safely to authorities.',
                    controller: c,
                  )
                else if (_selectedSegment == 2)
                  _NotificationsList(controller: c)
                else
                  _PrivacySettingsPanel(
                    user: user,
                    privacy: privacy,
                    controller: c,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CounterBox extends StatelessWidget {
  const _CounterBox({
    required this.label,
    required this.count,
    required this.color,
  });

  final String label;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.35)),
        ),
        child: Column(
          children: [
            Text(
              '$count',
              style: TextStyle(
                color: color,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                color: ShishoraColors.textSecondary,
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SegmentChip extends StatelessWidget {
  const _SegmentChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }
}

class _ReportsTrackingList extends StatelessWidget {
  const _ReportsTrackingList({
    required this.reports,
    required this.emptyTitle,
    required this.emptySubtitle,
    required this.controller,
  });

  final List<ChildReport> reports;
  final String emptyTitle;
  final String emptySubtitle;
  final ShishoraController controller;

  @override
  Widget build(BuildContext context) {
    if (reports.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: ShishoraColors.deepPurple,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: ShishoraColors.purpleBorder),
        ),
        child: Column(
          children: [
            const Icon(
              Icons.folder_open_rounded,
              size: 38,
              color: ShishoraColors.textMuted,
            ),
            const SizedBox(height: 8),
            Text(
              emptyTitle,
              style: const TextStyle(
                color: ShishoraColors.white,
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              emptySubtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: ShishoraColors.textMuted,
                fontSize: 12.5,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        for (final report in reports)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: ShishoraColors.deepPurple,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: ShishoraColors.purpleBorder),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => controller.openChildDetails(report.id),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      ChildAvatar(
                        assetPath: report.photoAsset,
                        uploadedBytes: controller.uploadedPhotoFor(report.id),
                        width: 58,
                        height: 64,
                        borderRadius: 14,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              report.childName,
                              style: const TextStyle(
                                color: ShishoraColors.white,
                                fontSize: 15.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${report.caseCode} • ${report.lastSeenLocation}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: ShishoraColors.textMuted,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 6),
                            StatusBadge(status: report.status, compact: true),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: ShishoraColors.textMuted,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // 4-step Status Tracker: Pending -> Verified -> Found -> Closed
                  _StatusProgressBar(current: report.status),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _StatusProgressBar extends StatelessWidget {
  const _StatusProgressBar({required this.current});

  final ReportStatus current;

  @override
  Widget build(BuildContext context) {
    final currentIndex = ReportStatus.values.indexOf(current);
    return Row(
      children: [
        for (var i = 0; i < ReportStatus.values.length; i++) ...[
          Expanded(
            child: Column(
              children: [
                Container(
                  height: 5,
                  decoration: BoxDecoration(
                    color: i <= currentIndex
                        ? statusColor(ReportStatus.values[i])
                        : ShishoraColors.purpleBorder,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  ReportStatus.values[i].label,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: i == currentIndex
                        ? FontWeight.w800
                        : FontWeight.w500,
                    color: i <= currentIndex
                        ? ShishoraColors.white
                        : ShishoraColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          if (i < ReportStatus.values.length - 1) const SizedBox(width: 6),
        ],
      ],
    );
  }
}

class _NotificationsList extends StatelessWidget {
  const _NotificationsList({required this.controller});

  final ShishoraController controller;

  IconData _iconFor(NotificationKind kind) => switch (kind) {
    NotificationKind.nearbyAlert => Icons.radar_rounded,
    NotificationKind.statusUpdate => Icons.update_rounded,
    NotificationKind.sightingTip => Icons.visibility_rounded,
    NotificationKind.safetyVerification => Icons.verified_rounded,
    NotificationKind.reunion => Icons.celebration_rounded,
  };

  Color _colorFor(NotificationKind kind) => switch (kind) {
    NotificationKind.nearbyAlert => ShishoraColors.orange,
    NotificationKind.statusUpdate => ShishoraColors.pending,
    NotificationKind.sightingTip => ShishoraColors.verified,
    NotificationKind.safetyVerification => ShishoraColors.verified,
    NotificationKind.reunion => ShishoraColors.found,
  };

  @override
  Widget build(BuildContext context) {
    final items = controller.notifications;
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Real-Time Alerts & Updates',
              style: TextStyle(
                color: ShishoraColors.white,
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
            TextButton(
              onPressed: controller.markAllNotificationsRead,
              child: const Text('Mark all read'),
            ),
          ],
        ),
        const SizedBox(height: 6),
        for (final n in items)
          Material(
            color: n.isRead
                ? ShishoraColors.deepPurple
                : ShishoraColors.purpleElevated,
            borderRadius: BorderRadius.circular(18),
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () {
                controller.markNotificationRead(n.id);
                if (n.relatedReportId != null) {
                  controller.openChildDetails(n.relatedReportId!);
                }
              },
              child: Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: n.isRead
                        ? ShishoraColors.purpleBorder
                        : _colorFor(n.kind).withValues(alpha: 0.6),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        color: _colorFor(n.kind).withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        _iconFor(n.kind),
                        color: _colorFor(n.kind),
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  n.title,
                                  style: const TextStyle(
                                    color: ShishoraColors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13.5,
                                  ),
                                ),
                              ),
                              if (!n.isRead)
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: const BoxDecoration(
                                    color: ShishoraColors.orange,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            n.body,
                            style: const TextStyle(
                              color: ShishoraColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            DateFormat('MMM d, h:mm a').format(n.timestamp),
                            style: const TextStyle(
                              color: ShishoraColors.textMuted,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _PrivacySettingsPanel extends StatelessWidget {
  const _PrivacySettingsPanel({
    required this.user,
    required this.privacy,
    required this.controller,
  });

  final UserAccount user;
  final PrivacySettings privacy;
  final ShishoraController controller;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ShishoraColors.deepPurple,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: ShishoraColors.purpleBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
          const Text(
            'Child Safety & Privacy Controls',
            style: TextStyle(
              color: ShishoraColors.white,
              fontSize: 15.5,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Personal data is encrypted and masked in public feeds.',
            style: TextStyle(
              color: ShishoraColors.textMuted,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 8),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            activeThumbColor: ShishoraColors.foundChildTeal,
            title: const Text('Mask guardian contact details'),
            subtitle: const Text(
              'Route calls/messages through Authority Relay',
              style: TextStyle(fontSize: 12, color: ShishoraColors.textMuted),
            ),
            value: privacy.maskContactDetails,
            onChanged: (v) => controller.updatePrivacy(
              privacy.copyWith(maskContactDetails: v),
            ),
          ),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            activeThumbColor: ShishoraColors.foundChildTeal,
            title: const Text('Redact child last names publicly'),
            subtitle: const Text(
              'Display "Rayan A." instead of full surname',
              style: TextStyle(fontSize: 12, color: ShishoraColors.textMuted),
            ),
            value: privacy.redactChildLastName,
            onChanged: (v) => controller.updatePrivacy(
              privacy.copyWith(redactChildLastName: v),
            ),
          ),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            activeThumbColor: ShishoraColors.orange,
            title: const Text('Blur unverified report photos'),
            subtitle: const Text(
              'Hide images until Safety Admin approves the case',
              style: TextStyle(fontSize: 12, color: ShishoraColors.textMuted),
            ),
            value: privacy.blurUnverifiedPhotos,
            onChanged: (v) => controller.updatePrivacy(
              privacy.copyWith(blurUnverifiedPhotos: v),
            ),
          ),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            activeThumbColor: ShishoraColors.orange,
            title: const Text('Location-based missing alerts'),
            subtitle: Text(
              'Notify within ${privacy.alertRadiusKm} km of last seen spot',
              style: const TextStyle(
                fontSize: 12,
                color: ShishoraColors.textMuted,
              ),
            ),
            value: privacy.locationAlertsEnabled,
            onChanged: (v) => controller.updatePrivacy(
              privacy.copyWith(locationAlertsEnabled: v),
            ),
          ),
          Slider(
            value: privacy.alertRadiusKm.toDouble(),
            min: 2,
            max: 30,
            divisions: 14,
            activeColor: ShishoraColors.orange,
            label: '${privacy.alertRadiusKm} km',
            onChanged: (v) => controller.updatePrivacy(
              privacy.copyWith(alertRadiusKm: v.round()),
            ),
          ),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            activeThumbColor: ShishoraColors.verified,
            title: const Text('Two-factor account protection'),
            subtitle: const Text(
              'Extra verification before changing contact numbers',
              style: TextStyle(fontSize: 12, color: ShishoraColors.textMuted),
            ),
            value: privacy.twoFactorEnabled,
            onChanged: (v) => controller.updatePrivacy(
              privacy.copyWith(twoFactorEnabled: v),
            ),
          ),
          const Divider(color: ShishoraColors.purpleBorder, height: 22),
          const Text(
            'Demo Role Access',
            style: TextStyle(
              color: ShishoraColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final role in UserRole.values)
                ChoiceChip(
                  label: Text(role.label),
                  selected: user.role == role,
                  onSelected: (_) => controller.switchRole(role),
                ),
            ],
          ),
        ],
      ),
      ),
    );
  }
}
