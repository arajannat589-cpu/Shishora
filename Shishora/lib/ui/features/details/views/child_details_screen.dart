import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shishora/domain/models/child_report.dart';
import 'package:shishora/ui/core/theme/shishora_theme.dart';
import 'package:shishora/ui/core/widgets/child_avatar.dart';
import 'package:shishora/ui/core/widgets/helpline_sheet.dart';
import 'package:shishora/ui/core/widgets/interactive_map_view.dart';
import 'package:shishora/ui/core/widgets/status_badge.dart';
import 'package:shishora/ui/view_models/shishora_controller.dart';

/// Screen 3 – Child Details: full profile, interactive map, secure guardian &
/// authority contact relay, "I Have Information" flow, and sighting timeline.
class ChildDetailsScreen extends StatelessWidget {
  const ChildDetailsScreen({super.key, required this.controller});

  final ShishoraController controller;

  void _openSightingSheet(BuildContext context, ChildReport report) {
    final formKey = GlobalKey<FormState>();
    final locationCtrl = TextEditingController();
    final detailsCtrl = TextEditingController();
    final nameCtrl = TextEditingController(text: controller.user.fullName);
    bool isAnonymous = false;
    String contactMethod = 'Authority Relay';

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: ShishoraColors.deepPurple,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
          return SafeArea(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, 14, 20, 24 + bottomInset),
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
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
                      const Text(
                        'Submit Sighting Information',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          color: ShishoraColors.white,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Case ${report.caseCode} • Encrypted relay to ${report.authorityStation}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: ShishoraColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 14),
                      SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        activeThumbColor: ShishoraColors.foundChildTeal,
                        title: const Text(
                          'Submit anonymously',
                          style: TextStyle(
                            color: ShishoraColors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: const Text(
                          'Your name will stay hidden from public view',
                          style: TextStyle(
                            color: ShishoraColors.textMuted,
                            fontSize: 12,
                          ),
                        ),
                        value: isAnonymous,
                        onChanged: (v) => setModalState(() => isAnonymous = v),
                      ),
                      if (!isAnonymous) ...[
                        TextFormField(
                          controller: nameCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Your Name',
                            prefixIcon: Icon(Icons.person_outline_rounded),
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                      TextFormField(
                        controller: locationCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Where did you see the child? *',
                          hintText: 'Street, shop, transit stop, landmark…',
                          prefixIcon: Icon(Icons.location_on_outlined),
                        ),
                        validator: (v) => (v == null || v.trim().length < 3)
                            ? 'Enter a location or landmark'
                            : null,
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: detailsCtrl,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'What did you notice? *',
                          hintText:
                              'Direction walking, clothing details, who they were with…',
                          prefixIcon: Icon(Icons.visibility_outlined),
                        ),
                        validator: (v) => (v == null || v.trim().length < 6)
                            ? 'Please provide brief helpful details'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Preferred Secure Contact Relay',
                        style: TextStyle(
                          color: ShishoraColors.textSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [
                          for (final m in const [
                            'Authority Relay',
                            'Encrypted Tip Line',
                            'In-App Callback',
                          ])
                            ChoiceChip(
                              label: Text(m),
                              selected: contactMethod == m,
                              onSelected: (_) =>
                                  setModalState(() => contactMethod = m),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            if (!(formKey.currentState?.validate() ?? false)) {
                              return;
                            }
                            controller.addSightingTip(
                              reportId: report.id,
                              reporterName: nameCtrl.text,
                              isAnonymous: isAnonymous,
                              locationLabel: locationCtrl.text,
                              latitude: report.latitude + 0.0028,
                              longitude: report.longitude + 0.0031,
                              sightedAt: DateTime.now(),
                              details: detailsCtrl.text,
                              contactMethod: contactMethod,
                            );
                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Sighting tip sent securely to guardian & authority desk!',
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.send_rounded, size: 18),
                          label: const Text('Submit Sighting Tip'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _openSecureMessageSheet(BuildContext context, ChildReport report) {
    final msgCtrl = TextEditingController();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: ShishoraColors.deepPurple,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        final bottomInset = MediaQuery.viewInsetsOf(ctx).bottom;
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(20, 14, 20, 24 + bottomInset),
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
                const Text(
                  'Secure Guardian Relay Message',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: ShishoraColors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Neither phone number is exposed. Routed through Shishora & ${report.authorityStation}.',
                  style: const TextStyle(
                    color: ShishoraColors.textMuted,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: msgCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Your message',
                    hintText: 'Share verified details or ask how to assist…',
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Encrypted relay message dispatched for ${report.caseCode}.',
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.lock_rounded, size: 18),
                    label: const Text('Send Encrypted Message'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final report = c.selectedReport;
    final displayName = c.displayChildName(report);
    final showUnmasked = c.canViewUnmaskedContact(report);
    final blurPhoto =
        c.user.privacy.blurUnverifiedPhotos &&
        report.status == ReportStatus.pending;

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
                // Top Bar
                Row(
                  children: [
                    IconButton.filledTonal(
                      style: IconButton.styleFrom(
                        backgroundColor: ShishoraColors.purpleSurface,
                        foregroundColor: ShishoraColors.white,
                      ),
                      onPressed: () => c.setTab(0),
                      icon: const Icon(Icons.arrow_back_rounded),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Child Details',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: ShishoraColors.white,
                            ),
                          ),
                          Text(
                            'Case ${report.caseCode} • ${report.district}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: ShishoraColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton.filledTonal(
                      style: IconButton.styleFrom(
                        backgroundColor: ShishoraColors.purpleSurface,
                        foregroundColor: ShishoraColors.orangeBright,
                      ),
                      tooltip: 'Share safe alert link',
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Privacy-safe alert card copied for ${report.caseCode}.',
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.share_rounded, size: 20),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Hero Child Photo Card
                Container(
                  decoration: BoxDecoration(
                    color: ShishoraColors.deepPurple,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: ShishoraColors.purpleBorder),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Stack(
                        children: [
                          AspectRatio(
                            aspectRatio: 16 / 11,
                            child: ChildAvatar(
                              assetPath: report.photoAsset,
                              uploadedBytes: c.uploadedPhotoFor(report.id),
                              borderRadius: 0,
                              blurForPrivacy: blurPhoto,
                            ),
                          ),
                          Positioned.fill(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.transparent,
                                    ShishoraColors.deepPurple.withValues(
                                      alpha: 0.92,
                                    ),
                                  ],
                                  stops: const [0.45, 1.0],
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            left: 14,
                            top: 14,
                            right: 14,
                            child: Row(
                              children: [
                                ReportTypeBadge(type: report.reportType),
                                const Spacer(),
                                StatusBadge(status: report.status),
                              ],
                            ),
                          ),
                          Positioned(
                            left: 16,
                            right: 16,
                            bottom: 14,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        displayName,
                                        style: const TextStyle(
                                          fontSize: 25,
                                          fontWeight: FontWeight.w800,
                                          color: ShishoraColors.white,
                                        ),
                                      ),
                                    ),
                                    if (report.isIdentityVerified) ...[
                                      const SizedBox(width: 6),
                                      const Tooltip(
                                        message: 'Identity verified report',
                                        child: Icon(
                                          Icons.verified_rounded,
                                          color: ShishoraColors.verified,
                                          size: 20,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${report.ageYears} years old • ${report.gender.label} • ${report.heightCm} cm',
                                  style: const TextStyle(
                                    color: ShishoraColors.textSecondary,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                        child: Row(
                          children: [
                            Expanded(
                              child: _MiniInfoTile(
                                icon: Icons.schedule_rounded,
                                label: 'Last Seen',
                                value: DateFormat('MMM d, h:mm a')
                                    .format(report.lastSeenAt),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _MiniInfoTile(
                                icon: Icons.near_me_rounded,
                                label: 'Distance',
                                value:
                                    '${report.distanceKm.toStringAsFixed(1)} km away',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Prominent "I Have Information" CTA
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _openSightingSheet(context, report),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: ShishoraColors.orange,
                    ),
                    icon: const Icon(Icons.campaign_rounded, size: 22),
                    label: const Text(
                      'I Have Information',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Physical Description & Clothing
                _DetailCard(
                  title: 'Physical Description & Clothing',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _DetailRow(
                        icon: Icons.checkroom_rounded,
                        label: 'Clothing',
                        value: report.clothing,
                      ),
                      const Divider(
                        color: ShishoraColors.purpleBorder,
                        height: 20,
                      ),
                      _DetailRow(
                        icon: Icons.face_retouching_natural,
                        label: 'Identifying Marks',
                        value: report.physicalMarks,
                      ),
                      const Divider(
                        color: ShishoraColors.purpleBorder,
                        height: 20,
                      ),
                      _DetailRow(
                        icon: Icons.notes_rounded,
                        label: 'Additional Context',
                        value: report.additionalInfo,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Interactive Last-Seen Map
                _DetailCard(
                  title: 'Last Seen Location',
                  subtitle: report.hideExactAddress
                      ? 'Exact address hidden for child safety'
                      : report.lastSeenLocation,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InteractiveMapView(
                        latitude: report.latitude,
                        longitude: report.longitude,
                        locationLabel: report.lastSeenLocation,
                        height: 230,
                        sightings: report.sightings,
                        showTiles: true,
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const Icon(
                            Icons.local_police_rounded,
                            size: 16,
                            color: ShishoraColors.foundChildTeal,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Coordinating station: ${report.authorityStation}',
                              style: const TextStyle(
                                color: ShishoraColors.textSecondary,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Secure Contact Options
                _DetailCard(
                  title: 'Secure Contact Options',
                  subtitle: showUnmasked
                      ? 'Authorized view — contact access logged for safety'
                      : 'Protected by Shishora Privacy Shield',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _DetailRow(
                        icon: Icons.shield_outlined,
                        label: 'Guardian / Desk',
                        value: report.guardianName,
                      ),
                      const SizedBox(height: 10),
                      _DetailRow(
                        icon: Icons.phone_locked_rounded,
                        label: 'Phone',
                        value: showUnmasked
                            ? report.guardianPhone
                            : report.maskedPhone,
                      ),
                      const SizedBox(height: 10),
                      _DetailRow(
                        icon: Icons.email_outlined,
                        label: 'Email',
                        value: showUnmasked
                            ? report.guardianEmail
                            : report.maskedEmail,
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () =>
                                  _openSecureMessageSheet(context, report),
                              icon: const Icon(Icons.lock_rounded, size: 17),
                              label: const Text('Relay Message'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => showEmergencyHelplineSheet(
                                context,
                                caseCode: report.caseCode,
                                stationName: report.authorityStation,
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: ShishoraColors.urgent,
                              ),
                              icon: const Icon(Icons.call_rounded, size: 17),
                              label: const Text('Call Helpline'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Sighting Reports Timeline
                _DetailCard(
                  title: 'Sighting Information (${report.sightings.length})',
                  subtitle: 'Tips submitted by verified community helpers',
                  trailing: TextButton.icon(
                    onPressed: () => _openSightingSheet(context, report),
                    icon: const Icon(Icons.add_rounded, size: 16),
                    label: const Text('Add Tip'),
                  ),
                  child: report.sightings.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            'No sighting tips logged yet. If you recognize this child, tap "I Have Information" to send a secure tip.',
                            style: TextStyle(color: ShishoraColors.textMuted),
                          ),
                        )
                      : Column(
                          children: [
                            for (final tip in report.sightings)
                              Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: ShishoraColors.purpleSurface,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: tip.isVerified
                                        ? ShishoraColors.verified.withValues(
                                            alpha: 0.45,
                                          )
                                        : ShishoraColors.purpleBorder,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(
                                          tip.isVerified
                                              ? Icons.verified_rounded
                                              : Icons.schedule_rounded,
                                          size: 15,
                                          color: tip.isVerified
                                              ? ShishoraColors.verified
                                              : ShishoraColors.pending,
                                        ),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            tip.locationLabel,
                                            style: const TextStyle(
                                              color: ShishoraColors.white,
                                              fontWeight: FontWeight.w700,
                                              fontSize: 13.5,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          DateFormat('h:mm a')
                                              .format(tip.sightedAt),
                                          style: const TextStyle(
                                            color: ShishoraColors.textMuted,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      tip.details,
                                      style: const TextStyle(
                                        color: ShishoraColors.textSecondary,
                                        fontSize: 12.5,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      'By ${tip.reporterName} • ${tip.contactMethod}',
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MiniInfoTile extends StatelessWidget {
  const _MiniInfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: ShishoraColors.purpleSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ShishoraColors.purpleBorder),
      ),
      child: Row(
        children: [
          Icon(icon, color: ShishoraColors.orangeBright, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: ShishoraColors.textMuted,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: ShishoraColors.white,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailCard extends StatelessWidget {
  const _DetailCard({
    required this.title,
    this.subtitle,
    this.trailing,
    required this.child,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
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
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: ShishoraColors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: const TextStyle(
                          color: ShishoraColors.textMuted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: ShishoraColors.orangeBright),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: ShishoraColors.textMuted,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  color: ShishoraColors.white,
                  fontSize: 13.5,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
