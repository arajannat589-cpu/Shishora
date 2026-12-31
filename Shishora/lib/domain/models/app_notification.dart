/// Category for real-time in-app notifications.
enum NotificationKind {
  nearbyAlert('Nearby Alert'),
  statusUpdate('Status Update'),
  sightingTip('Sighting Tip'),
  safetyVerification('Verification'),
  reunion('Reunited');

  const NotificationKind(this.label);

  final String label;
}

/// Real-time alert or status update delivered inside Shishora.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.kind,
    required this.timestamp,
    this.relatedReportId,
    this.distanceLabel,
    this.isRead = false,
  });

  final String id;
  final String title;
  final String body;
  final NotificationKind kind;
  final DateTime timestamp;
  final String? relatedReportId;
  final String? distanceLabel;
  final bool isRead;

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      title: title,
      body: body,
      kind: kind,
      timestamp: timestamp,
      relatedReportId: relatedReportId,
      distanceLabel: distanceLabel,
      isRead: isRead ?? this.isRead,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'body': body,
    'kind': kind.name,
    'timestamp': timestamp.toIso8601String(),
    'relatedReportId': relatedReportId,
    'distanceLabel': distanceLabel,
    'isRead': isRead,
  };

  factory AppNotification.fromJson(Map<String, dynamic> json) =>
      AppNotification(
        id: json['id'] as String,
        title: json['title'] as String,
        body: json['body'] as String,
        kind: NotificationKind.values.firstWhere(
          (e) => e.name == json['kind'],
          orElse: () => NotificationKind.statusUpdate,
        ),
        timestamp: DateTime.parse(json['timestamp'] as String),
        relatedReportId: json['relatedReportId'] as String?,
        distanceLabel: json['distanceLabel'] as String?,
        isRead: json['isRead'] as bool? ?? false,
      );
}
