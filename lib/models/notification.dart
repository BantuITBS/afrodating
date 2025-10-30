// lib/models/notification.dart
class AppNotification {
  final String id;
  final String userId;
  final NotificationType type;
  final String title;
  final String body;
  final Map<String, dynamic>? data;
  final DateTime createdAt;
  final bool isRead;
  final String? imageUrl;
  final String? actionUrl;

  AppNotification({
    required this.id,
    required this.userId,
    required this.type,
    required this.title,
    required this.body,
    this.data,
    required this.createdAt,
    this.isRead = false,
    this.imageUrl,
    this.actionUrl,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'] as String,
      userId: json['userId'] as String,
      type: NotificationType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => NotificationType.system,
      ),
      title: json['title'] as String,
      body: json['body'] as String,
      data: json['data'] as Map<String, dynamic>?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      isRead: json['isRead'] as bool? ?? false,
      imageUrl: json['imageUrl'] as String?,
      actionUrl: json['actionUrl'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'type': type.name,
      'title': title,
      'body': body,
      'data': data,
      'createdAt': createdAt.toIso8601String(),
      'isRead': isRead,
      'imageUrl': imageUrl,
      'actionUrl': actionUrl,
    };
  }

  // Factory methods for common notifications
  static AppNotification newMatch({
    required String userId,
    required String matchedUserId,
    required String matchedUserName,
    String? matchedUserPhoto,
    double matchPercentage = 0.0,
  }) {
    return AppNotification(
      id: '${DateTime.now().millisecondsSinceEpoch}_match',
      userId: userId,
      type: NotificationType.newMatch,
      title: 'New Match! 🎉',
      body: 'You matched with $matchedUserName ($matchPercentage% match)',
      data: {
        'matchedUserId': matchedUserId,
        'matchedUserName': matchedUserName,
        'matchedUserPhoto': matchedUserPhoto,
        'matchPercentage': matchPercentage,
      },
      createdAt: DateTime.now(),
      imageUrl: matchedUserPhoto,
    );
  }

  static AppNotification newMessage({
    required String userId,
    required String senderId,
    required String senderName,
    required String message,
    String? senderPhoto,
  }) {
    return AppNotification(
      id: '${DateTime.now().millisecondsSinceEpoch}_message',
      userId: userId,
      type: NotificationType.newMessage,
      title: 'New message from $senderName',
      body: message,
      data: {
        'senderId': senderId,
        'senderName': senderName,
        'senderPhoto': senderPhoto,
        'message': message,
      },
      createdAt: DateTime.now(),
      imageUrl: senderPhoto,
    );
  }

  static AppNotification reaction({
    required String userId,
    required String reactorId,
    required String reactorName,
    required String reactionType,
    String? reactorPhoto,
  }) {
    return AppNotification(
      id: '${DateTime.now().millisecondsSinceEpoch}_reaction',
      userId: userId,
      type: NotificationType.reaction,
      title: 'New Reaction',
      body: '$reactorName $reactionType your profile',
      data: {
        'reactorId': reactorId,
        'reactorName': reactorName,
        'reactionType': reactionType,
        'reactorPhoto': reactorPhoto,
      },
      createdAt: DateTime.now(),
      imageUrl: reactorPhoto,
    );
  }
}

enum NotificationType {
  system,
  newMatch,
  newMessage,
  reaction,
  profileView,
  premiumOffer,
  securityAlert,
}