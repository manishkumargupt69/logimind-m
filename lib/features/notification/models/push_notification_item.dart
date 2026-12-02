class PushNotificationItem {
  final String id;
  final String subject;
  final String message;
  final String createdAtRaw;
  final bool read;

  const PushNotificationItem({
    required this.id,
    required this.subject,
    required this.message,
    required this.createdAtRaw,
    required this.read,
  });

  factory PushNotificationItem.fromJson(Map<String, dynamic> json) {
    return PushNotificationItem(
      id: json['id']?.toString() ?? '',
      subject: json['subject']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      createdAtRaw: json['createdAt']?.toString() ?? '',
      read: json['read'] == true,
    );
  }

  DateTime? get createdAt {
    final raw = createdAtRaw.trim();
    if (raw.isEmpty) return null;
    final normalised = raw.contains(' ') && !raw.contains('T')
        ? raw.replaceFirst(' ', 'T')
        : raw;
    return DateTime.tryParse(normalised);
  }

  PushNotificationItem copyWith({bool? read}) {
    return PushNotificationItem(
      id: id,
      subject: subject,
      message: message,
      createdAtRaw: createdAtRaw,
      read: read ?? this.read,
    );
  }
}
