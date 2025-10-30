// lib/models/message.dart
class ChatMessage {
  final String id;
  final String conversationId;
  final String senderId;
  final String receiverId;
  final String content;
  final MessageType messageType;
  final DateTime timestamp;
  final MessageStatus status;
  final Map<String, dynamic>? metadata;

  ChatMessage({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.receiverId,
    required this.content,
    required this.messageType,
    required this.timestamp,
    this.status = MessageStatus.sent,
    this.metadata,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] as String,
      conversationId: json['conversationId'] as String,
      senderId: json['senderId'] as String,
      receiverId: json['receiverId'] as String,
      content: json['content'] as String,
      messageType: MessageType.values.firstWhere(
        (e) => e.name == json['messageType'],
        orElse: () => MessageType.text,
      ),
      timestamp: DateTime.parse(json['timestamp'] as String),
      status: MessageStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => MessageStatus.sent,
      ),
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'conversationId': conversationId,
      'senderId': senderId,
      'receiverId': receiverId,
      'content': content,
      'messageType': messageType.name,
      'timestamp': timestamp.toIso8601String(),
      'status': status.name,
      'metadata': metadata,
    };
  }

  ChatMessage copyWith({
    String? id,
    String? conversationId,
    String? senderId,
    String? receiverId,
    String? content,
    MessageType? messageType,
    DateTime? timestamp,
    MessageStatus? status,
    Map<String, dynamic>? metadata,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      conversationId: conversationId ?? this.conversationId,
      senderId: senderId ?? this.senderId,
      receiverId: receiverId ?? this.receiverId,
      content: content ?? this.content,
      messageType: messageType ?? this.messageType,
      timestamp: timestamp ?? this.timestamp,
      status: status ?? this.status,
      metadata: metadata ?? this.metadata,
    );
  }
}

enum MessageType {
  text,
  image,
  video,
  audio,
  system,
  paymentRequired,
  safetyAlert,
  safetyHandleActivated,
}

enum MessageStatus {
  sent,
  delivered,
  read,
  failed,
}

// WebSocket message for Django Channels
class WebSocketMessage {
  final String type;
  final Map<String, dynamic> data;

  WebSocketMessage({required this.type, required this.data});

  factory WebSocketMessage.fromJson(Map<String, dynamic> json) {
    return WebSocketMessage(
      type: json['type'] as String,
      data: Map<String, dynamic>.from(json['data'] as Map),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'data': data,
    };
  }
}

// Safety Handle Model for Django Backend
class SafetyHandle {
  final String id;
  final String userId;
  final String targetUserId;
  final String conversationId;
  final DateTime activatedAt;
  final DateTime? deactivatedAt;
  final SafetyHandleStatus status;
  final Map<String, dynamic> settings;
  final Map<String, dynamic> meetupDetails;

  SafetyHandle({
    required this.id,
    required this.userId,
    required this.targetUserId,
    required this.conversationId,
    required this.activatedAt,
    this.deactivatedAt,
    required this.status,
    required this.settings,
    required this.meetupDetails,
  });

  factory SafetyHandle.fromJson(Map<String, dynamic> json) {
    return SafetyHandle(
      id: json['id'] as String,
      userId: json['userId'] as String,
      targetUserId: json['targetUserId'] as String,
      conversationId: json['conversationId'] as String,
      activatedAt: DateTime.parse(json['activatedAt'] as String),
      deactivatedAt: json['deactivatedAt'] != null 
          ? DateTime.parse(json['deactivatedAt'] as String)
          : null,
      status: SafetyHandleStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => SafetyHandleStatus.active,
      ),
      settings: Map<String, dynamic>.from(json['settings'] as Map),
      meetupDetails: Map<String, dynamic>.from(json['meetupDetails'] as Map),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'targetUserId': targetUserId,
      'conversationId': conversationId,
      'activatedAt': activatedAt.toIso8601String(),
      'deactivatedAt': deactivatedAt?.toIso8601String(),
      'status': status.name,
      'settings': settings,
      'meetupDetails': meetupDetails,
    };
  }
}

enum SafetyHandleStatus {
  active,
  inactive,
  suspended,
  emergency,
}