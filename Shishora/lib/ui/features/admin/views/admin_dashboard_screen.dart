import 'package:material_ui/material_ui.dart';
import 'package:shishora/domain/models/child_report.dart';
import 'package:shishora/domain/models/user_account.dart';
import 'package:shishora/ui/core/theme/shishora_theme.dart';
import 'package:shishora/ui/core/widgets/child_avatar.dart';
import 'package:shishora/ui/core/widgets/status_badge.dart';
import 'package:shishora/ui/view_models/shishora_controller.dart';

/// Admin Verification Console for reviewing reports, verifying identities,
/// approving sightings, and advancing report tracking states.
class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key, required this.controller});

  final ShishoraController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final reports = controller.allReports;
        final pendingCount = reports
            .where((r) => r.status == ReportStatus.pending)
            .length;
        final verifiedCount = reports
            .where((r) => r.status == ReportStatus.verified)
            .length;
        final foundCount = reports
            .where((r) => r.status == ReportStatus.found)
            .length;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Admin Verification Desk'),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: ActionChip(
                  label: Text(
                    controller.user.role == UserRole.admin
                        ? 'Admin Active'
                        : 'Switch to Admin',
                    style: const TextStyle(fontSize: 11.5),
                  ),
                  avatar: Icon(
                    Icons.verified_user_rounded,
                    size: 16,
                    color: controller.user.role == UserRole.admin
                        ? ShishoraColors.found
                        : ShishoraColors.orange,
                  ),
                  onPressed: () => controller.switchRole(
                    controller.user.role == UserRole.admin
                        ? UserRole.guardian
                        : UserRole.admin,
                  ),
                ),
              ),
            ],
          ),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 820),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                  children: [
                    // KPI Summary
                    Row(
                      children: [
                        _KpiCard(
                          label: 'Pending Review',
                          value: '$pendingCount',
                          color: ShishoraColors.pending,
                        ),
                        const SizedBox(width: 10),
                        _KpiCard(
                          label: 'Active Verified',
                          value: '$verifiedCount',
                          color: ShishoraColors.verified,
                        ),
                        const SizedBox(width: 10),
                        _KpiCard(
                          label: 'Found Safe',
                          value: '$foundCount',
                          color: ShishoraColors.found,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Case Verification & Lifecycle Queue',
                      style: TextStyle(
                        color: ShishoraColors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Approve pending reports, verify identity documents, and advance statuses.',
                      style: TextStyle(
                        color: ShishoraColors.textMuted,
                        fontSize: 12.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    for (final report in reports)
                      _AdminReportCard(
                        report: report,
                        controller: controller,
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: color.withValues(alpha: 0.45)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                color: ShishoraColors.textSecondary,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdminReportCard extends StatelessWidget {
  const _AdminReportCard({
    required this.report,
    required this.controller,
  });

  final ChildReport report;
  final ShishoraController controller;

  @override
  Widget build(BuildContext context) {
    final next = report.status.nextStatus;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ShishoraColors.deepPurple,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: ShishoraColors.purpleBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ChildAvatar(
                assetPath: report.photoAsset,
                uploadedBytes: controller.uploadedPhotoFor(report.id),
                width: 58,
                height: 62,
                borderRadius: 14,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        ReportTypeBadge(type: report.reportType),
                        const Spacer(),
                        StatusBadge(status: report.status, compact: true),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      report.childName,
                      style: const TextStyle(
                        color: ShishoraColors.white,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      '${report.caseCode} • ${report.authorityStation}',
                      style: const TextStyle(
                        color: ShishoraColors.textMuted,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(
                report.isIdentityVerified
                    ? Icons.verified_user_rounded
                    : Icons.pending_actions_rounded,
                size: 16,
                color: report.isIdentityVerified
                    ? ShishoraColors.verified
                    : ShishoraColors.pending,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  report.isIdentityVerified
                      ? 'Guardian identity verified'
                      : 'Identity verification required',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: ShishoraColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (!report.isIdentityVerified)
                OutlinedButton.icon(
                  onPressed: () {
                    controller.updateReportStatus(
                      report.id,
                      ReportStatus.verified,
                      verifyIdentity: true,
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Verified ${report.caseCode} and activated nearby alerts.',
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.verified_rounded, size: 16),
                  label: const Text('Verify ID & Approve'),
                ),
              if (next != null)
                ElevatedButton.icon(
                  onPressed: () {
                    controller.updateReportStatus(
                      report.id,
                      next,
                      verifyIdentity: true,
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Moved ${report.caseCode} to ${next.label}.',
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                  label: Text('Mark ${next.label}'),
                ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  controller.openChildDetails(report.id);
                },
                child: const Text('Open Case'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
