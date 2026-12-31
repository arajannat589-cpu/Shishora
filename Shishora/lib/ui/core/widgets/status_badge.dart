import 'package:material_ui/material_ui.dart';
import 'package:shishora/domain/models/child_report.dart';
import 'package:shishora/ui/core/theme/shishora_theme.dart';

/// Color mapping helper for report lifecycle statuses.
Color statusColor(ReportStatus status) => switch (status) {
  ReportStatus.pending => ShishoraColors.pending,
  ReportStatus.verified => ShishoraColors.verified,
  ReportStatus.found => ShishoraColors.found,
  ReportStatus.closed => ShishoraColors.closed,
};

IconData statusIcon(ReportStatus status) => switch (status) {
  ReportStatus.pending => Icons.hourglass_top_rounded,
  ReportStatus.verified => Icons.verified_rounded,
  ReportStatus.found => Icons.check_circle_rounded,
  ReportStatus.closed => Icons.inventory_2_rounded,
};

/// Compact pill displaying a report's tracking status.
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.status,
    this.compact = false,
  });

  final ReportStatus status;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final color = statusColor(status);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 4 : 5,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.55), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(statusIcon(status), size: compact ? 12 : 14, color: color),
          const SizedBox(width: 4),
          Text(
            status.label,
            style: TextStyle(
              color: color,
              fontSize: compact ? 10.5 : 11.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}

/// Pill highlighting whether a case is a Missing Child or Found Child report.
class ReportTypeBadge extends StatelessWidget {
  const ReportTypeBadge({super.key, required this.type});

  final ReportType type;

  @override
  Widget build(BuildContext context) {
    final isMissing = type == ReportType.missing;
    final color = isMissing
        ? ShishoraColors.urgent
        : ShishoraColors.foundChildTeal;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.6)),
      ),
      child: Text(
        isMissing ? 'MISSING' : 'FOUND CHILD',
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.7,
        ),
      ),
    );
  }
}
