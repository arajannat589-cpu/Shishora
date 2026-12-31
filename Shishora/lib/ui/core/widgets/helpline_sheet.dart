import 'package:material_ui/material_ui.dart';
import 'package:shishora/ui/core/theme/shishora_theme.dart';

/// Opens the Shishora 24/7 Emergency Helpline modal sheet.
Future<void> showEmergencyHelplineSheet(
  BuildContext context, {
  String? caseCode,
  String? stationName,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: ShishoraColors.deepPurple,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (ctx) {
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
              const SizedBox(height: 18),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: ShishoraColors.urgent.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.emergency_rounded,
                      color: ShishoraColors.urgent,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '24/7 Emergency Helpline',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            color: ShishoraColors.white,
                          ),
                        ),
                        Text(
                          'Immediate police & child protection relay',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: ShishoraColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (caseCode != null) ...[
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: ShishoraColors.purpleSurface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: ShishoraColors.purpleBorder),
                  ),
                  child: Text(
                    'Reference Case: $caseCode${stationName != null ? ' • $stationName' : ''}',
                    style: const TextStyle(
                      color: ShishoraColors.orangeBright,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              _HelplineTile(
                number: '999',
                title: 'National Emergency Police',
                subtitle: 'Immediate dispatch for missing child emergencies',
                accent: ShishoraColors.urgent,
                onTap: () {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Demo mode: Dialing National Emergency 999 (secure priority line)...',
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
              _HelplineTile(
                number: '1098',
                title: 'Child Helpline (Toll-Free)',
                subtitle: '24/7 counselor & child protection team',
                accent: ShishoraColors.orange,
                onTap: () {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Demo mode: Connecting to Child Helpline 1098...',
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
              _HelplineTile(
                number: '109',
                title: 'Women & Child Support Desk',
                subtitle: 'Rapid shelter verification & family reunion help',
                accent: ShishoraColors.verified,
                onTap: () {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Demo mode: Connecting to Women & Child Support 109...',
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              const Row(
                children: [
                  Icon(
                    Icons.lock_outline_rounded,
                    size: 14,
                    color: ShishoraColors.foundChildTeal,
                  ),
                  SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Never share a child’s home address publicly. Relay sightings through verified authorities.',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: ShishoraColors.textMuted,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _HelplineTile extends StatelessWidget {
  const _HelplineTile({
    required this.number,
    required this.title,
    required this.subtitle,
    required this.accent,
    required this.onTap,
  });

  final String number;
  final String title;
  final String subtitle;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ShishoraColors.purpleSurface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: accent.withValues(alpha: 0.4)),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  number,
                  style: TextStyle(
                    color: accent,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: ShishoraColors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: ShishoraColors.textMuted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.call_rounded, color: accent, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
