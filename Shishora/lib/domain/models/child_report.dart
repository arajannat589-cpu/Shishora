/// Lifecycle status for a missing or found child report.
enum ReportStatus {
  pending('Pending', 'Awaiting verification'),
  verified('Verified', 'Verified by safety team'),
  found('Found', 'Child located safely'),
  closed('Closed', 'Case closed & archived');

  const ReportStatus(this.label, this.description);

  final String label;
  final String description;

  ReportStatus? get nextStatus => switch (this) {
    ReportStatus.pending => ReportStatus.verified,
    ReportStatus.verified => ReportStatus.found,
    ReportStatus.found => ReportStatus.closed,
    ReportStatus.closed => null,
  };
}

/// Whether the report is for a missing child or a found child awaiting reunion.
enum ReportType {
  missing('Missing Child', 'Missing'),
  foundChild('Found Child', 'Found Child');

  const ReportType(this.label, this.shortLabel);

  final String label;
  final String shortLabel;
}

/// Gender option for child profile reports.
enum ChildGender {
  boy('Boy'),
  girl('Girl'),
  other('Other / Prefer not to say');

  const ChildGender(this.label);

  final String label;
}

/// A verified or pending sighting tip submitted by a community member.
class SightingTip {
  const SightingTip({
    required this.id,
    required this.reporterName,
    required this.isAnonymous,
    required this.locationLabel,
    required this.latitude,
    required this.longitude,
    required this.sightedAt,
    required this.details,
    required this.contactMethod,
    this.isVerified = false,
  });

  final String id;
  final String reporterName;
  final bool isAnonymous;
  final String locationLabel;
  final double latitude;
  final double longitude;
  final DateTime sightedAt;
  final String details;
  final String contactMethod;
  final bool isVerified;

  SightingTip copyWith({bool? isVerified}) {
    return SightingTip(
      id: id,
      reporterName: reporterName,
      isAnonymous: isAnonymous,
      locationLabel: locationLabel,
      latitude: latitude,
      longitude: longitude,
      sightedAt: sightedAt,
      details: details,
      contactMethod: contactMethod,
      isVerified: isVerified ?? this.isVerified,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'reporterName': reporterName,
    'isAnonymous': isAnonymous,
    'locationLabel': locationLabel,
    'latitude': latitude,
    'longitude': longitude,
    'sightedAt': sightedAt.toIso8601String(),
    'details': details,
    'contactMethod': contactMethod,
    'isVerified': isVerified,
  };

  factory SightingTip.fromJson(Map<String, dynamic> json) => SightingTip(
    id: json['id'] as String,
    reporterName: json['reporterName'] as String,
    isAnonymous: json['isAnonymous'] as bool? ?? false,
    locationLabel: json['locationLabel'] as String,
    latitude: (json['latitude'] as num).toDouble(),
    longitude: (json['longitude'] as num).toDouble(),
    sightedAt: DateTime.parse(json['sightedAt'] as String),
    details: json['details'] as String,
    contactMethod: json['contactMethod'] as String? ?? 'Authority Relay',
    isVerified: json['isVerified'] as bool? ?? false,
  );
}

/// Core domain model representing a missing or found child case in Shishora.
class ChildReport {
  const ChildReport({
    required this.id,
    required this.caseCode,
    required this.reportType,
    required this.status,
    required this.childName,
    required this.ageYears,
    required this.gender,
    required this.photoAsset,
    this.photoLocalPath,
    required this.heightCm,
    required this.clothing,
    required this.physicalMarks,
    required this.lastSeenLocation,
    required this.district,
    required this.latitude,
    required this.longitude,
    required this.distanceKm,
    required this.lastSeenAt,
    required this.reportedAt,
    required this.reporterUserId,
    required this.guardianName,
    required this.guardianPhone,
    required this.guardianEmail,
    required this.authorityStation,
    required this.additionalInfo,
    this.isUrgent = false,
    this.isIdentityVerified = false,
    this.hideExactAddress = true,
    this.sightings = const [],
  });

  final String id;
  final String caseCode;
  final ReportType reportType;
  final ReportStatus status;
  final String childName;
  final int ageYears;
  final ChildGender gender;
  final String photoAsset;
  final String? photoLocalPath;
  final int heightCm;
  final String clothing;
  final String physicalMarks;
  final String lastSeenLocation;
  final String district;
  final double latitude;
  final double longitude;
  final double distanceKm;
  final DateTime lastSeenAt;
  final DateTime reportedAt;
  final String reporterUserId;
  final String guardianName;
  final String guardianPhone;
  final String guardianEmail;
  final String authorityStation;
  final String additionalInfo;
  final bool isUrgent;
  final bool isIdentityVerified;
  final bool hideExactAddress;
  final List<SightingTip> sightings;

  String get maskedPhone {
    final cleaned = guardianPhone.trim();
    if (cleaned.length <= 5) return '•••••';
    final visibleEnd = cleaned.substring(cleaned.length - 3);
    final visibleStart = cleaned.length > 7 ? cleaned.substring(0, 6) : '';
    return '$visibleStart••-•••$visibleEnd';
  }

  String get maskedEmail {
    final parts = guardianEmail.split('@');
    if (parts.length != 2 || parts.first.isEmpty) return '•••••@protected';
    final prefix = parts.first.substring(0, 1);
    return '$prefix•••••@${parts.last}';
  }

  String get privacySafeName {
    final parts = childName.trim().split(' ');
    if (parts.length <= 1) return childName;
    return '${parts.first} ${parts.last[0]}.';
  }

  ChildReport copyWith({
    ReportStatus? status,
    bool? isUrgent,
    bool? isIdentityVerified,
    bool? hideExactAddress,
    List<SightingTip>? sightings,
  }) {
    return ChildReport(
      id: id,
      caseCode: caseCode,
      reportType: reportType,
      status: status ?? this.status,
      childName: childName,
      ageYears: ageYears,
      gender: gender,
      photoAsset: photoAsset,
      photoLocalPath: photoLocalPath,
      heightCm: heightCm,
      clothing: clothing,
      physicalMarks: physicalMarks,
      lastSeenLocation: lastSeenLocation,
      district: district,
      latitude: latitude,
      longitude: longitude,
      distanceKm: distanceKm,
      lastSeenAt: lastSeenAt,
      reportedAt: reportedAt,
      reporterUserId: reporterUserId,
      guardianName: guardianName,
      guardianPhone: guardianPhone,
      guardianEmail: guardianEmail,
      authorityStation: authorityStation,
      additionalInfo: additionalInfo,
      isUrgent: isUrgent ?? this.isUrgent,
      isIdentityVerified: isIdentityVerified ?? this.isIdentityVerified,
      hideExactAddress: hideExactAddress ?? this.hideExactAddress,
      sightings: sightings ?? this.sightings,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'caseCode': caseCode,
    'reportType': reportType.name,
    'status': status.name,
    'childName': childName,
    'ageYears': ageYears,
    'gender': gender.name,
    'photoAsset': photoAsset,
    'photoLocalPath': photoLocalPath,
    'heightCm': heightCm,
    'clothing': clothing,
    'physicalMarks': physicalMarks,
    'lastSeenLocation': lastSeenLocation,
    'district': district,
    'latitude': latitude,
    'longitude': longitude,
    'distanceKm': distanceKm,
    'lastSeenAt': lastSeenAt.toIso8601String(),
    'reportedAt': reportedAt.toIso8601String(),
    'reporterUserId': reporterUserId,
    'guardianName': guardianName,
    'guardianPhone': guardianPhone,
    'guardianEmail': guardianEmail,
    'authorityStation': authorityStation,
    'additionalInfo': additionalInfo,
    'isUrgent': isUrgent,
    'isIdentityVerified': isIdentityVerified,
    'hideExactAddress': hideExactAddress,
    'sightings': sightings.map((s) => s.toJson()).toList(),
  };

  factory ChildReport.fromJson(Map<String, dynamic> json) => ChildReport(
    id: json['id'] as String,
    caseCode: json['caseCode'] as String,
    reportType: ReportType.values.firstWhere(
      (e) => e.name == json['reportType'],
      orElse: () => ReportType.missing,
    ),
    status: ReportStatus.values.firstWhere(
      (e) => e.name == json['status'],
      orElse: () => ReportStatus.pending,
    ),
    childName: json['childName'] as String,
    ageYears: (json['ageYears'] as num).toInt(),
    gender: ChildGender.values.firstWhere(
      (e) => e.name == json['gender'],
      orElse: () => ChildGender.other,
    ),
    photoAsset: json['photoAsset'] as String,
    photoLocalPath: json['photoLocalPath'] as String?,
    heightCm: (json['heightCm'] as num).toInt(),
    clothing: json['clothing'] as String,
    physicalMarks: json['physicalMarks'] as String,
    lastSeenLocation: json['lastSeenLocation'] as String,
    district: json['district'] as String,
    latitude: (json['latitude'] as num).toDouble(),
    longitude: (json['longitude'] as num).toDouble(),
    distanceKm: (json['distanceKm'] as num).toDouble(),
    lastSeenAt: DateTime.parse(json['lastSeenAt'] as String),
    reportedAt: DateTime.parse(json['reportedAt'] as String),
    reporterUserId: json['reporterUserId'] as String,
    guardianName: json['guardianName'] as String,
    guardianPhone: json['guardianPhone'] as String,
    guardianEmail: json['guardianEmail'] as String,
    authorityStation: json['authorityStation'] as String,
    additionalInfo: json['additionalInfo'] as String,
    isUrgent: json['isUrgent'] as bool? ?? false,
    isIdentityVerified: json['isIdentityVerified'] as bool? ?? false,
    hideExactAddress: json['hideExactAddress'] as bool? ?? true,
    sightings: (json['sightings'] as List<dynamic>? ?? const [])
        .map((e) => SightingTip.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
}
