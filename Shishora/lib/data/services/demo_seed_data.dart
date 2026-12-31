import 'package:shishora/domain/models/app_notification.dart';
import 'package:shishora/domain/models/child_report.dart';
import 'package:shishora/domain/models/user_account.dart';

/// Preset map neighborhoods used for fast selection on the interactive map.
class LocationPreset {
  const LocationPreset({
    required this.name,
    required this.district,
    required this.latitude,
    required this.longitude,
    required this.station,
  });

  final String name;
  final String district;
  final double latitude;
  final double longitude;
  final String station;
}

const List<LocationPreset> kLocationPresets = [
  LocationPreset(
    name: 'Dhanmondi Lake Park (Gate 2)',
    district: 'Dhaka',
    latitude: 23.7461,
    longitude: 90.3742,
    station: 'Dhanmondi Police Station',
  ),
  LocationPreset(
    name: 'Uttara Sector 7 Bus Stand',
    district: 'Dhaka',
    latitude: 23.8759,
    longitude: 90.3795,
    station: 'Uttara West Police Station',
  ),
  LocationPreset(
    name: 'Mirpur 10 Metro Plaza',
    district: 'Dhaka',
    latitude: 23.8069,
    longitude: 90.3687,
    station: 'Mirpur Model Police Station',
  ),
  LocationPreset(
    name: 'Gulshan 2 Circle',
    district: 'Dhaka',
    latitude: 23.7949,
    longitude: 90.4143,
    station: 'Gulshan Police Station',
  ),
  LocationPreset(
    name: 'Shahbagh Central Library',
    district: 'Dhaka',
    latitude: 23.7389,
    longitude: 90.3958,
    station: 'Shahbagh Police Station',
  ),
  LocationPreset(
    name: 'Banani Road 11 Bridge',
    district: 'Dhaka',
    latitude: 23.7937,
    longitude: 90.4066,
    station: 'Banani Police Station',
  ),
];

/// Sample local portrait choices for quick testing when uploading photos.
const List<({String label, String asset})> kSampleChildPhotos = [
  (label: 'Portrait A', asset: 'assets/images/child_nabila.jpg'),
  (label: 'Portrait B', asset: 'assets/images/child_rayan.jpg'),
  (label: 'Portrait C', asset: 'assets/images/child_tania.jpg'),
  (label: 'Portrait D', asset: 'assets/images/child_farhan.jpg'),
];

UserAccount buildDemoUser() {
  return UserAccount(
    id: 'user-guardian-01',
    fullName: 'Nusrat Jahan',
    email: 'nusrat.jahan@shishora.demo',
    phone: '+880 1711-842482',
    district: 'Dhanmondi, Dhaka',
    role: UserRole.guardian,
    avatarAsset: 'assets/images/guardian_avatar.jpg',
    isIdentityVerified: true,
    joinedAt: DateTime.now().subtract(const Duration(days: 142)),
    privacy: const PrivacySettings(
      maskContactDetails: true,
      blurUnverifiedPhotos: false,
      locationAlertsEnabled: true,
      alertRadiusKm: 12,
      instantSmsFallback: true,
      twoFactorEnabled: true,
      redactChildLastName: true,
    ),
  );
}

List<ChildReport> buildSeedReports() {
  final now = DateTime.now();
  return [
    ChildReport(
      id: 'rep-rayan-01',
      caseCode: 'SH-2026-1042',
      reportType: ReportType.missing,
      status: ReportStatus.verified,
      childName: 'Rayan Ahmed',
      ageYears: 5,
      gender: ChildGender.boy,
      photoAsset: 'assets/images/child_rayan.jpg',
      heightCm: 108,
      clothing: 'Orange and white striped hoodie, dark denim joggers, blue sneakers',
      physicalMarks: 'Curly dark hair, small dimple on left cheek, carrying a small blue toy airplane',
      lastSeenLocation: 'Dhanmondi Lake Park (Gate 2)',
      district: 'Dhaka',
      latitude: 23.7461,
      longitude: 90.3742,
      distanceKm: 1.4,
      lastSeenAt: now.subtract(const Duration(hours: 3, minutes: 20)),
      reportedAt: now.subtract(const Duration(hours: 2, minutes: 55)),
      reporterUserId: 'user-guardian-01',
      guardianName: 'Nusrat Jahan',
      guardianPhone: '+880 1711-842482',
      guardianEmail: 'nusrat.jahan@shishora.demo',
      authorityStation: 'Dhanmondi Police Station',
      additionalInfo:
          'Walked briefly ahead near the boat dock fountain while family packed picnic items. Responds gently to his nickname "Raju" and is shy around loud horns.',
      isUrgent: true,
      isIdentityVerified: true,
      hideExactAddress: true,
      sightings: [
        SightingTip(
          id: 'tip-101',
          reporterName: 'Rafiq H.',
          isAnonymous: false,
          locationLabel: 'Near Rabindra Sarobar Coffee Stall',
          latitude: 23.7478,
          longitude: 90.3765,
          sightedAt: now.subtract(const Duration(hours: 1, minutes: 45)),
          details:
              'Saw a boy matching the striped orange hoodie walking toward Road 8A beside an older shopkeeper asking if he lost his parents.',
          contactMethod: 'Authority Relay',
          isVerified: true,
        ),
      ],
    ),
    ChildReport(
      id: 'rep-nabila-02',
      caseCode: 'SH-2026-1039',
      reportType: ReportType.missing,
      status: ReportStatus.verified,
      childName: 'Nabila Karim',
      ageYears: 8,
      gender: ChildGender.girl,
      photoAsset: 'assets/images/child_nabila.jpg',
      heightCm: 126,
      clothing: 'Teal knitted school cardigan over white collared shirt, navy skirt, red hair ribbons',
      physicalMarks: 'Two neat dark braids tied with red ribbons, tiny birthmark above right eyebrow',
      lastSeenLocation: 'Mirpur 10 Metro Plaza',
      district: 'Dhaka',
      latitude: 23.8069,
      longitude: 90.3687,
      distanceKm: 4.8,
      lastSeenAt: now.subtract(const Duration(hours: 6, minutes: 10)),
      reportedAt: now.subtract(const Duration(hours: 5, minutes: 30)),
      reporterUserId: 'user-other-02',
      guardianName: 'Tariq Karim',
      guardianPhone: '+880 1819-405719',
      guardianEmail: 'tariq.karim@shishora.demo',
      authorityStation: 'Mirpur Model Police Station',
      additionalInfo:
          'Separated from school pickup line during heavy afternoon crowd outside Gate B. Knows her father’s mobile number by heart.',
      isUrgent: true,
      isIdentityVerified: true,
      hideExactAddress: true,
      sightings: const [],
    ),
    ChildReport(
      id: 'rep-tania-03',
      caseCode: 'SH-2026-1045',
      reportType: ReportType.foundChild,
      status: ReportStatus.pending,
      childName: 'Unidentified Toddler (Tania?)',
      ageYears: 4,
      gender: ChildGender.girl,
      photoAsset: 'assets/images/child_tania.jpg',
      heightCm: 98,
      clothing: 'Peach floral cotton frock with Peter Pan collar and white bow hairclip',
      physicalMarks: 'Soft wavy shoulder-length hair, wears small silver anklets',
      lastSeenLocation: 'Shahbagh Central Library',
      district: 'Dhaka',
      latitude: 23.7389,
      longitude: 90.3958,
      distanceKm: 2.3,
      lastSeenAt: now.subtract(const Duration(hours: 1, minutes: 15)),
      reportedAt: now.subtract(const Duration(minutes: 45)),
      reporterUserId: 'user-guardian-01',
      guardianName: 'Shishora Safe Shelter Desk',
      guardianPhone: '+880 1912-330908',
      guardianEmail: 'shelter.desk@shishora.demo',
      authorityStation: 'Shahbagh Police Station',
      additionalInfo:
          'Safely escorted to Shahbagh Women & Child Help Desk by campus security. Calm, had water and snacks, repeating the name "Tania" or "Dadu".',
      isUrgent: false,
      isIdentityVerified: false,
      hideExactAddress: true,
      sightings: const [],
    ),
    ChildReport(
      id: 'rep-farhan-04',
      caseCode: 'SH-2026-1028',
      reportType: ReportType.missing,
      status: ReportStatus.found,
      childName: 'Farhan Siddique',
      ageYears: 9,
      gender: ChildGender.boy,
      photoAsset: 'assets/images/child_farhan.jpg',
      heightCm: 134,
      clothing: 'Dark green football jersey with white V-neck trim, black athletic shorts',
      physicalMarks: 'Short neatly combed dark hair, small bandage on right knee',
      lastSeenLocation: 'Uttara Sector 7 Bus Stand',
      district: 'Dhaka',
      latitude: 23.8759,
      longitude: 90.3795,
      distanceKm: 9.6,
      lastSeenAt: now.subtract(const Duration(days: 1, hours: 5)),
      reportedAt: now.subtract(const Duration(days: 1, hours: 4)),
      reporterUserId: 'user-other-03',
      guardianName: 'Kamrul Siddique',
      guardianPhone: '+880 1670-928311',
      guardianEmail: 'kamrul.s@shishora.demo',
      authorityStation: 'Uttara West Police Station',
      additionalInfo:
          'Located safely at a community library near Sector 9 after a verified Shishora alert was shared by a local coach. Awaiting final family paperwork.',
      isUrgent: false,
      isIdentityVerified: true,
      hideExactAddress: true,
      sightings: [
        SightingTip(
          id: 'tip-201',
          reporterName: 'Anonymous Helper',
          isAnonymous: true,
          locationLabel: 'Sector 9 Community Park',
          latitude: 23.8731,
          longitude: 90.3881,
          sightedAt: now.subtract(const Duration(hours: 20)),
          details: 'Sitting with security guard near the cricket pitch entrance.',
          contactMethod: 'Encrypted Tip Line',
          isVerified: true,
        ),
      ],
    ),
    ChildReport(
      id: 'rep-nabila-05',
      caseCode: 'SH-2026-0994',
      reportType: ReportType.foundChild,
      status: ReportStatus.closed,
      childName: 'Amina Rahman',
      ageYears: 7,
      gender: ChildGender.girl,
      photoAsset: 'assets/images/child_nabila.jpg',
      heightCm: 120,
      clothing: 'Lavender raincoat over school uniform, yellow umbrella',
      physicalMarks: 'Braided hair, gentle smile; reunited safely with parents',
      lastSeenLocation: 'Banani Road 11 Bridge',
      district: 'Dhaka',
      latitude: 23.7937,
      longitude: 90.4066,
      distanceKm: 6.1,
      lastSeenAt: now.subtract(const Duration(days: 6)),
      reportedAt: now.subtract(const Duration(days: 6)),
      reporterUserId: 'user-guardian-01',
      guardianName: 'Verified Family Reunion',
      guardianPhone: '+880 1755-001122',
      guardianEmail: 'reunion@shishora.demo',
      authorityStation: 'Banani Police Station',
      additionalInfo:
          'Successfully reunited with parents within 3 hours. Case verified and archived with guardian consent.',
      isUrgent: false,
      isIdentityVerified: true,
      hideExactAddress: true,
      sightings: const [],
    ),
  ];
}

List<AppNotification> buildSeedNotifications() {
  final now = DateTime.now();
  return [
    AppNotification(
      id: 'notif-1',
      title: 'Nearby Urgent Alert • 1.4 km away',
      body:
          'Verified missing child report for Rayan A. (5 yrs) near Dhanmondi Lake Park Gate 2. Wearing orange striped hoodie.',
      kind: NotificationKind.nearbyAlert,
      timestamp: now.subtract(const Duration(minutes: 18)),
      relatedReportId: 'rep-rayan-01',
      distanceLabel: '1.4 km',
      isRead: false,
    ),
    AppNotification(
      id: 'notif-2',
      title: 'New Verified Sighting Tip',
      body:
          'A community member spotted a child matching case SH-2026-1042 near Rabindra Sarobar Coffee Stall.',
      kind: NotificationKind.sightingTip,
      timestamp: now.subtract(const Duration(hours: 1, minutes: 40)),
      relatedReportId: 'rep-rayan-01',
      distanceLabel: '1.8 km',
      isRead: false,
    ),
    AppNotification(
      id: 'notif-3',
      title: 'Found Child Report Submitted',
      body:
          'Your found child report SH-2026-1045 is pending safety team verification. Case routed to Shahbagh Help Desk.',
      kind: NotificationKind.statusUpdate,
      timestamp: now.subtract(const Duration(minutes: 45)),
      relatedReportId: 'rep-tania-03',
      isRead: false,
    ),
    AppNotification(
      id: 'notif-4',
      title: 'Child Located Safely!',
      body:
          'Farhan S. (SH-2026-1028) has been located in Uttara Sector 9. Thank you to the Shishora community.',
      kind: NotificationKind.reunion,
      timestamp: now.subtract(const Duration(hours: 19)),
      relatedReportId: 'rep-farhan-04',
      isRead: true,
    ),
  ];
}
