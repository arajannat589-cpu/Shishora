import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shishora/domain/models/child_report.dart';
import 'package:shishora/ui/core/theme/shishora_theme.dart';
import 'package:shishora/ui/core/widgets/child_avatar.dart';
import 'package:shishora/ui/core/widgets/helpline_sheet.dart';
import 'package:shishora/ui/core/widgets/shishora_logo.dart';
import 'package:shishora/ui/core/widgets/status_badge.dart';
import 'package:shishora/ui/features/admin/views/admin_dashboard_screen.dart';
import 'package:shishora/ui/view_models/shishora_controller.dart';

/// Screen 1 – Home: branding, search & filters, Report Missing/Found actions,
/// real-time alert banner, recent child cards, and emergency helpline card.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.controller});

  final ShishoraController controller;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final TextEditingController _searchCtrl;

  @override
  void initState() {
    super.initState();
    _searchCtrl = TextEditingController(text: widget.controller.searchQuery);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  String _relativeTime(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return DateFormat('MMM d').format(time);
  }

  void _openFilterSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: ShishoraColors.deepPurple,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) {
          final c = widget.controller;
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: ShishoraColors.purpleBorder,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Search Filters',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          color: ShishoraColors.white,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          _searchCtrl.clear();
                          c.resetFilters();
                        },
                        child: const Text('Reset All'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Gender',
                    style: TextStyle(
                      color: ShishoraColors.textSecondary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('Any'),
                        selected: c.genderFilter == null,
                        onSelected: (_) => c.setGenderFilter(null),
                      ),
                      for (final g in ChildGender.values)
                        ChoiceChip(
                          label: Text(g.label),
                          selected: c.genderFilter == g,
                          onSelected: (_) => c.setGenderFilter(g),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    activeThumbColor: ShishoraColors.orange,
                    title: Text(
                      'Within my alert radius (${c.user.privacy.alertRadiusKm} km)',
                      style: const TextStyle(
                        color: ShishoraColors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: const Text(
                      'Prioritize nearby missing child alerts',
                      style: TextStyle(
                        color: ShishoraColors.textMuted,
                        fontSize: 12,
                      ),
                    ),
                    value: c.nearbyOnlyWithinRadius,
                    onChanged: c.toggleNearbyRadiusFilter,
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: Text(
                        'Show ${c.filteredReports.length} Matching Reports',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final reports = c.filteredReports;

    return SafeArea(
      bottom: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 920),
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Brand Header
                      Row(
                        children: [
                          const Expanded(
                            child: ShishoraLogo(
                              size: 42,
                              subtitle: 'Safe Reunion Network',
                            ),
                          ),
                          _HeaderIconButton(
                            icon: Icons.admin_panel_settings_rounded,
                            tooltip: 'Admin Dashboard',
                            accent: ShishoraColors.verified,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      AdminDashboardScreen(controller: c),
                                ),
                              );
                            },
                          ),
                          const SizedBox(width: 8),
                          _HeaderIconButton(
                            icon: Icons.radar_rounded,
                            tooltip: 'Simulate live nearby alert',
                            accent: ShishoraColors.orange,
                            onTap: () {
                              c.triggerSimulatedNearbyAlert();
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Simulated real-time location alert broadcast nearby.',
                                  ),
                                ),
                              );
                            },
                          ),
                          const SizedBox(width: 8),
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              _HeaderIconButton(
                                icon: Icons.notifications_outlined,
                                tooltip: 'Notifications',
                                onTap: () => c.setTab(3),
                              ),
                              if (c.unreadNotificationCount > 0)
                                Positioned(
                                  right: -2,
                                  top: -2,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 5,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: ShishoraColors.orange,
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color: ShishoraColors.navyBackground,
                                        width: 1.5,
                                      ),
                                    ),
                                    child: Text(
                                      '${c.unreadNotificationCount}',
                                      style: const TextStyle(
                                        color: ShishoraColors.white,
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Live alert banner (when triggered or newly updated)
                      if (c.activeLiveAlert != null) ...[
                        _LiveAlertBanner(
                          title: c.activeLiveAlert!.title,
                          body: c.activeLiveAlert!.body,
                          onTap: () {
                            final id = c.activeLiveAlert!.relatedReportId;
                            c.markNotificationRead(c.activeLiveAlert!.id);
                            c.dismissLiveAlert();
                            if (id != null) c.openChildDetails(id);
                          },
                          onDismiss: c.dismissLiveAlert,
                        ),
                        const SizedBox(height: 14),
                      ],

                      // Hero mission strip with quick stats
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(22),
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0xFF2B1E57),
                              Color(0xFF1A1436),
                              Color(0xFF121A34),
                            ],
                          ),
                          border: Border.all(
                            color: ShishoraColors.purpleBorder,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Every minute matters.\nLet’s bring them home.',
                                        style: Theme.of(
                                          context,
                                        ).textTheme.headlineSmall,
                                      ),
                                      const SizedBox(height: 4),
                                      const Text(
                                        'Verified alerts • Privacy-first child protection',
                                        style: TextStyle(
                                          color: ShishoraColors.textMuted,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Column(
                                  children: [
                                    _QuickStatPill(
                                      value: '${c.urgentActiveCount}',
                                      label: 'Active',
                                      color: ShishoraColors.urgent,
                                    ),
                                    const SizedBox(height: 6),
                                    _QuickStatPill(
                                      value: '${c.reunitedCount}',
                                      label: 'Safe',
                                      color: ShishoraColors.found,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            // Prominent Report Missing Child Button
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: () =>
                                    c.openReportForm(ReportType.missing),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: ShishoraColors.orange,
                                  foregroundColor: ShishoraColors.white,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 15,
                                    horizontal: 18,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.campaign_rounded,
                                  size: 22,
                                ),
                                label: const Text(
                                  'Report Missing Child',
                                  style: TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            // Secondary Report Found Child Button
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: () =>
                                    c.openReportForm(ReportType.foundChild),
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: ShishoraColors.foundChildTeal
                                      .withValues(alpha: 0.1),
                                  foregroundColor: ShishoraColors.white,
                                  side: BorderSide(
                                    color: ShishoraColors.foundChildTeal
                                        .withValues(alpha: 0.55),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 13,
                                    horizontal: 16,
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.volunteer_activism_rounded,
                                  color: ShishoraColors.foundChildTeal,
                                  size: 20,
                                ),
                                label: const Text('Report Found Child'),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Search Bar
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _searchCtrl,
                              onChanged: c.setSearchQuery,
                              decoration: InputDecoration(
                                hintText:
                                    'Search by name, area, clothing, or case ID…',
                                prefixIcon: const Icon(
                                  Icons.search_rounded,
                                  color: ShishoraColors.orangeBright,
                                ),
                                suffixIcon: _searchCtrl.text.isNotEmpty
                                    ? IconButton(
                                        icon: const Icon(Icons.close_rounded),
                                        onPressed: () {
                                          _searchCtrl.clear();
                                          c.setSearchQuery('');
                                        },
                                      )
                                    : null,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Material(
                            color: ShishoraColors.purpleSurface,
                            borderRadius: BorderRadius.circular(16),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: _openFilterSheet,
                              child: Container(
                                width: 52,
                                height: 52,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color:
                                        (c.genderFilter != null ||
                                            c.nearbyOnlyWithinRadius)
                                        ? ShishoraColors.orange
                                        : ShishoraColors.purpleBorder,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.tune_rounded,
                                  color: ShishoraColors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Horizontal Filter Chips
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            for (final filter in HomeFilter.values)
                              Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: ChoiceChip(
                                  label: Text(filter.label),
                                  selected: c.homeFilter == filter,
                                  onSelected: (_) => c.setHomeFilter(filter),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Section Heading
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Recently Reported Children',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 17.5,
                                fontWeight: FontWeight.w800,
                                color: ShishoraColors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${reports.length} cases',
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: ShishoraColors.textMuted,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                    ],
                  ),
                ),
              ),

              // Responsive Grid / List of child cards
              if (reports.isEmpty)
                SliverPadding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 28,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: ShishoraColors.deepPurple,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: ShishoraColors.purpleBorder),
                      ),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.search_off_rounded,
                            size: 40,
                            color: ShishoraColors.textMuted,
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'No matching reports found',
                            style: TextStyle(
                              color: ShishoraColors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Try clearing filters or searching another neighborhood.',
                            style: TextStyle(color: ShishoraColors.textMuted),
                          ),
                          const SizedBox(height: 14),
                          OutlinedButton(
                            onPressed: () {
                              _searchCtrl.clear();
                              c.resetFilters();
                            },
                            child: const Text('Reset Search'),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverLayoutBuilder(
                    builder: (context, constraints) {
                      final useTwoColumns = constraints.crossAxisExtent >= 640;
                      if (useTwoColumns) {
                        return SliverGrid.builder(
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                mainAxisSpacing: 12,
                                crossAxisSpacing: 12,
                                mainAxisExtent: 176,
                              ),
                          itemCount: reports.length,
                          itemBuilder: (context, index) => _ChildReportCard(
                            report: reports[index],
                            displayName: c.displayChildName(reports[index]),
                            uploadedBytes: c.uploadedPhotoFor(
                              reports[index].id,
                            ),
                            blurUnverified:
                                c.user.privacy.blurUnverifiedPhotos &&
                                reports[index].status == ReportStatus.pending,
                            timeAgo: _relativeTime(reports[index].lastSeenAt),
                            onTap: () => c.openChildDetails(reports[index].id),
                          ),
                        );
                      }
                      return SliverList.separated(
                        itemCount: reports.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) => _ChildReportCard(
                          report: reports[index],
                          displayName: c.displayChildName(reports[index]),
                          uploadedBytes: c.uploadedPhotoFor(reports[index].id),
                          blurUnverified:
                              c.user.privacy.blurUnverifiedPhotos &&
                              reports[index].status == ReportStatus.pending,
                          timeAgo: _relativeTime(reports[index].lastSeenAt),
                          onTap: () => c.openChildDetails(reports[index].id),
                        ),
                      );
                    },
                  ),
                ),

              // Emergency Helpline Card at Bottom
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
                sliver: SliverToBoxAdapter(
                  child: _EmergencyHelplineCard(
                    onCallPressed: () => showEmergencyHelplineSheet(context),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.accent,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ShishoraColors.purpleSurface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Tooltip(
          message: tooltip,
          child: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: accent?.withValues(alpha: 0.45) ??
                    ShishoraColors.purpleBorder,
              ),
            ),
            child: Icon(
              icon,
              color: accent ?? ShishoraColors.white,
              size: 21,
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickStatPill extends StatelessWidget {
  const _QuickStatPill({
    required this.value,
    required this.label,
    required this.color,
  });

  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 68,
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Column(
        children: [
          Text(
            value,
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
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _LiveAlertBanner extends StatelessWidget {
  const _LiveAlertBanner({
    required this.title,
    required this.body,
    required this.onTap,
    required this.onDismiss,
  });

  final String title;
  final String body;
  final VoidCallback onTap;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: ShishoraColors.orange.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: ShishoraColors.orange, width: 1.2),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.notifications_active_rounded,
                color: ShishoraColors.orangeBright,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: ShishoraColors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 12.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      body,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: ShishoraColors.textSecondary,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: const Icon(
                  Icons.close_rounded,
                  size: 16,
                  color: ShishoraColors.textSecondary,
                ),
                onPressed: onDismiss,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChildReportCard extends StatelessWidget {
  const _ChildReportCard({
    required this.report,
    required this.displayName,
    required this.uploadedBytes,
    required this.blurUnverified,
    required this.timeAgo,
    required this.onTap,
  });

  final ChildReport report;
  final String displayName;
  final dynamic uploadedBytes;
  final bool blurUnverified;
  final String timeAgo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ShishoraColors.deepPurple,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: report.isUrgent && report.status == ReportStatus.verified
                  ? ShishoraColors.orange.withValues(alpha: 0.55)
                  : ShishoraColors.purpleBorder,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  ChildAvatar(
                    assetPath: report.photoAsset,
                    uploadedBytes: uploadedBytes,
                    width: 96,
                    height: 116,
                    borderRadius: 16,
                    blurForPrivacy: blurUnverified,
                  ),
                  if (report.isUrgent &&
                      report.status != ReportStatus.found &&
                      report.status != ReportStatus.closed)
                    Positioned(
                      left: 6,
                      top: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: ShishoraColors.orange,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'URGENT',
                          style: TextStyle(
                            color: ShishoraColors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ),
                    ),
                ],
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
                    const SizedBox(height: 7),
                    Text(
                      displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: ShishoraColors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${report.ageYears} yrs • ${report.gender.label} • ${report.caseCode}',
                      style: const TextStyle(
                        color: ShishoraColors.textMuted,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_rounded,
                          size: 14,
                          color: ShishoraColors.orangeBright,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            report.lastSeenLocation,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: ShishoraColors.textSecondary,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.schedule_rounded,
                          size: 13,
                          color: ShishoraColors.textMuted,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            '$timeAgo • ${report.distanceKm.toStringAsFixed(1)} km',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: ShishoraColors.textMuted,
                              fontSize: 11.5,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Text(
                          'View →',
                          style: TextStyle(
                            color: ShishoraColors.orangeBright,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmergencyHelplineCard extends StatelessWidget {
  const _EmergencyHelplineCard({required this.onCallPressed});

  final VoidCallback onCallPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [
            ShishoraColors.urgent.withValues(alpha: 0.2),
            ShishoraColors.purpleSurface,
          ],
        ),
        border: Border.all(
          color: ShishoraColors.urgent.withValues(alpha: 0.45),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: ShishoraColors.urgent.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.support_agent_rounded,
              color: ShishoraColors.urgent,
              size: 26,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Emergency Helpline 24/7',
                  style: TextStyle(
                    color: ShishoraColors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Police 999 • Childline 1098 • Support 109',
                  style: TextStyle(
                    color: ShishoraColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: onCallPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: ShishoraColors.urgent,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Call'),
          ),
        ],
      ),
    );
  }
}
