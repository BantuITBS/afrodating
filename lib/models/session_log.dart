// lib/models/session_log.dart
class SessionLog {
  final String id;
  final String userId;
  final DateTime startTime;
  final DateTime? endTime;
  final String deviceInfo;
  final String appVersion;
  final List<UserInteraction> interactions;
  final Map<String, dynamic> metadata;

  SessionLog({
    required this.id,
    required this.userId,
    required this.startTime,
    this.endTime,
    required this.deviceInfo,
    required this.appVersion,
    this.interactions = const [],
    this.metadata = const {},
  });

  // Add the copyWith method
  SessionLog copyWith({
    String? id,
    String? userId,
    DateTime? startTime,
    DateTime? endTime,
    String? deviceInfo,
    String? appVersion,
    List<UserInteraction>? interactions,
    Map<String, dynamic>? metadata,
  }) {
    return SessionLog(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      deviceInfo: deviceInfo ?? this.deviceInfo,
      appVersion: appVersion ?? this.appVersion,
      interactions: interactions ?? this.interactions,
      metadata: metadata ?? this.metadata,
    );
  }

  factory SessionLog.fromJson(Map<String, dynamic> json) {
    return SessionLog(
      id: json['id'] as String,
      userId: json['userId'] as String,
      startTime: DateTime.parse(json['startTime'] as String),
      endTime: json['endTime'] != null 
          ? DateTime.parse(json['endTime'] as String)
          : null,
      deviceInfo: json['deviceInfo'] as String,
      appVersion: json['appVersion'] as String,
      interactions: (json['interactions'] as List<dynamic>?)
          ?.map((e) => UserInteraction.fromJson(e as Map<String, dynamic>))
          .toList() ?? [],
      metadata: json['metadata'] as Map<String, dynamic>? ?? {},
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'deviceInfo': deviceInfo,
      'appVersion': appVersion,
      'interactions': interactions.map((e) => e.toJson()).toList(),
      'metadata': metadata,
    };
  }

  Duration get duration => endTime != null 
      ? endTime!.difference(startTime)
      : Duration.zero;

  int get interactionCount => interactions.length;
}

class UserInteraction {
  final String type;
  final DateTime timestamp;
  final String target;
  final Map<String, dynamic>? details;

  UserInteraction({
    required this.type,
    required this.timestamp,
    required this.target,
    this.details,
  });

  factory UserInteraction.fromJson(Map<String, dynamic> json) {
    return UserInteraction(
      type: json['type'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      target: json['target'] as String,
      details: json['details'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'timestamp': timestamp.toIso8601String(),
      'target': target,
      'details': details,
    };
  }
}