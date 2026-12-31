/// Role assigned to a Shishora account for access control and verification.
enum UserRole {
  guardian('Guardian', 'Parent or caregiver'),
  volunteer('Volunteer', 'Verified community helper'),
  admin('Safety Admin', 'Authority & verification desk');

  const UserRole(this.label, this.description);

  final String label;
  final String description;
}

/// Privacy preferences controlling how personal and child information is exposed.
class PrivacySettings {
  const PrivacySettings({
    this.maskContactDetails = true,
    this.blurUnverifiedPhotos = false,
    this.locationAlertsEnabled = true,
    this.alertRadiusKm = 10,
    this.instantSmsFallback = true,
    this.twoFactorEnabled = true,
    this.redactChildLastName = true,
  });

  final bool maskContactDetails;
  final bool blurUnverifiedPhotos;
  final bool locationAlertsEnabled;
  final int alertRadiusKm;
  final bool instantSmsFallback;
  final bool twoFactorEnabled;
  final bool redactChildLastName;

  PrivacySettings copyWith({
    bool? maskContactDetails,
    bool? blurUnverifiedPhotos,
    bool? locationAlertsEnabled,
    int? alertRadiusKm,
    bool? instantSmsFallback,
    bool? twoFactorEnabled,
    bool? redactChildLastName,
  }) {
    return PrivacySettings(
      maskContactDetails: maskContactDetails ?? this.maskContactDetails,
      blurUnverifiedPhotos: blurUnverifiedPhotos ?? this.blurUnverifiedPhotos,
      locationAlertsEnabled:
          locationAlertsEnabled ?? this.locationAlertsEnabled,
      alertRadiusKm: alertRadiusKm ?? this.alertRadiusKm,
      instantSmsFallback: instantSmsFallback ?? this.instantSmsFallback,
      twoFactorEnabled: twoFactorEnabled ?? this.twoFactorEnabled,
      redactChildLastName: redactChildLastName ?? this.redactChildLastName,
    );
  }

  Map<String, dynamic> toJson() => {
    'maskContactDetails': maskContactDetails,
    'blurUnverifiedPhotos': blurUnverifiedPhotos,
    'locationAlertsEnabled': locationAlertsEnabled,
    'alertRadiusKm': alertRadiusKm,
    'instantSmsFallback': instantSmsFallback,
    'twoFactorEnabled': twoFactorEnabled,
    'redactChildLastName': redactChildLastName,
  };

  factory PrivacySettings.fromJson(Map<String, dynamic> json) =>
      PrivacySettings(
        maskContactDetails: json['maskContactDetails'] as bool? ?? true,
        blurUnverifiedPhotos: json['blurUnverifiedPhotos'] as bool? ?? false,
        locationAlertsEnabled: json['locationAlertsEnabled'] as bool? ?? true,
        alertRadiusKm: (json['alertRadiusKm'] as num?)?.toInt() ?? 10,
        instantSmsFallback: json['instantSmsFallback'] as bool? ?? true,
        twoFactorEnabled: json['twoFactorEnabled'] as bool? ?? true,
        redactChildLastName: json['redactChildLastName'] as bool? ?? true,
      );
}

/// Authenticated user account in Shishora.
class UserAccount {
  const UserAccount({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.district,
    required this.role,
    required this.avatarAsset,
    required this.isIdentityVerified,
    required this.joinedAt,
    this.privacy = const PrivacySettings(),
  });

  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String district;
  final UserRole role;
  final String avatarAsset;
  final bool isIdentityVerified;
  final DateTime joinedAt;
  final PrivacySettings privacy;

  UserAccount copyWith({
    String? fullName,
    String? phone,
    String? district,
    UserRole? role,
    bool? isIdentityVerified,
    PrivacySettings? privacy,
  }) {
    return UserAccount(
      id: id,
      fullName: fullName ?? this.fullName,
      email: email,
      phone: phone ?? this.phone,
      district: district ?? this.district,
      role: role ?? this.role,
      avatarAsset: avatarAsset,
      isIdentityVerified: isIdentityVerified ?? this.isIdentityVerified,
      joinedAt: joinedAt,
      privacy: privacy ?? this.privacy,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'fullName': fullName,
    'email': email,
    'phone': phone,
    'district': district,
    'role': role.name,
    'avatarAsset': avatarAsset,
    'isIdentityVerified': isIdentityVerified,
    'joinedAt': joinedAt.toIso8601String(),
    'privacy': privacy.toJson(),
  };

  factory UserAccount.fromJson(Map<String, dynamic> json) => UserAccount(
    id: json['id'] as String,
    fullName: json['fullName'] as String,
    email: json['email'] as String,
    phone: json['phone'] as String,
    district: json['district'] as String,
    role: UserRole.values.firstWhere(
      (e) => e.name == json['role'],
      orElse: () => UserRole.guardian,
    ),
    avatarAsset: json['avatarAsset'] as String,
    isIdentityVerified: json['isIdentityVerified'] as bool? ?? false,
    joinedAt: DateTime.parse(json['joinedAt'] as String),
    privacy: PrivacySettings.fromJson(
      json['privacy'] as Map<String, dynamic>? ?? const {},
    ),
  );
}
