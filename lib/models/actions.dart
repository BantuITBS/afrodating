// lib/models/actions.dart
class UserAction {
  final String id;
  final String userId;
  final String targetUserId;
  final ActionType actionType;
  final DateTime timestamp;
  final Map<String, dynamic>? metadata;

  UserAction({
    required this.id,
    required this.userId,
    required this.targetUserId,
    required this.actionType,
    required this.timestamp,
    this.metadata,
  });

  factory UserAction.fromJson(Map<String, dynamic> json) {
    return UserAction(
      id: json['id'] as String,
      userId: json['userId'] as String,
      targetUserId: json['targetUserId'] as String,
      actionType: ActionType.values.firstWhere(
        (e) => e.name == json['actionType'],
        orElse: () => ActionType.view,
      ),
      timestamp: DateTime.parse(json['timestamp'] as String),
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'targetUserId': targetUserId,
      'actionType': actionType.name,
      'timestamp': timestamp.toIso8601String(),
      'metadata': metadata,
    };
  }

  // Create action methods
  static UserAction view({
    required String userId,
    required String targetUserId,
    String? source,
  }) {
    return UserAction(
      id: '${DateTime.now().millisecondsSinceEpoch}_view',
      userId: userId,
      targetUserId: targetUserId,
      actionType: ActionType.view,
      timestamp: DateTime.now(),
      metadata: {
        'source': source ?? 'profile_card',
        'duration': 0,
      },
    );
  }

  static UserAction like({
    required String userId,
    required String targetUserId,
  }) {
    return UserAction(
      id: '${DateTime.now().millisecondsSinceEpoch}_like',
      userId: userId,
      targetUserId: targetUserId,
      actionType: ActionType.like,
      timestamp: DateTime.now(),
    );
  }

  static UserAction love({
    required String userId,
    required String targetUserId,
  }) {
    return UserAction(
      id: '${DateTime.now().millisecondsSinceEpoch}_love',
      userId: userId,
      targetUserId: targetUserId,
      actionType: ActionType.love,
      timestamp: DateTime.now(),
    );
  }

  static UserAction hot({
    required String userId,
    required String targetUserId,
  }) {
    return UserAction(
      id: '${DateTime.now().millisecondsSinceEpoch}_hot',
      userId: userId,
      targetUserId: targetUserId,
      actionType: ActionType.hot,
      timestamp: DateTime.now(),
    );
  }

  static UserAction chatInit({
    required String userId,
    required String targetUserId,
  }) {
    return UserAction(
      id: '${DateTime.now().millisecondsSinceEpoch}_chat_init',
      userId: userId,
      targetUserId: targetUserId,
      actionType: ActionType.chatInit,
      timestamp: DateTime.now(),
    );
  }

  static UserAction videoCall({
    required String userId,
    required String targetUserId,
    Duration? duration,
  }) {
    return UserAction(
      id: '${DateTime.now().millisecondsSinceEpoch}_video_call',
      userId: userId,
      targetUserId: targetUserId,
      actionType: ActionType.videoCall,
      timestamp: DateTime.now(),
      metadata: {
        'duration_seconds': duration?.inSeconds,
      },
    );
  }
}

enum ActionType {
  view,
  like,
  love,
  hot,
  chatInit,
  videoCall,
  profileClick,
  messageSent,
  paymentInitiated,
  upgradeRequested,
}