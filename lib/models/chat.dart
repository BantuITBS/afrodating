// lib/models/chat.dart
import 'message.dart'; // Add this import

class ChatConversation {
  final String id;
  final List<String> participants;
  final DateTime createdAt;
  final DateTime updatedAt;
  final ChatMessage? lastMessage;
  final int unreadCount;
  final Map<String, dynamic>? metadata;

  ChatConversation({
    required this.id,
    required this.participants,
    required this.createdAt,
    required this.updatedAt,
    this.lastMessage,
    this.unreadCount = 0,
    this.metadata,
  });

  factory ChatConversation.fromJson(Map<String, dynamic> json) {
    return ChatConversation(
      id: json['id'] as String,
      participants: List<String>.from(json['participants'] as List),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      lastMessage: json['lastMessage'] != null
          ? ChatMessage.fromJson(Map<String, dynamic>.from(json['lastMessage'] as Map))
          : null,
      unreadCount: json['unreadCount'] as int? ?? 0,
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'participants': participants,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'lastMessage': lastMessage?.toJson(),
      'unreadCount': unreadCount,
      'metadata': metadata,
    };
  }
}

// Django WebSocket Event Types
class WebSocketEventType {
  static const String messageSent = 'message.sent';
  static const String messageReceived = 'message.received';
  static const String messageDelivered = 'message.delivered';
  static const String messageRead = 'message.read';
  static const String userTyping = 'user.typing';
  static const String userOnline = 'user.online';
  static const String userOffline = 'user.offline';
  static const String safetyHandleActivated = 'safety_handle.activated';
  static const String safetyHandleDeactivated = 'safety_handle.deactivated';
  static const String safetyAlert = 'safety.alert';
}

// WebSocket Event Model
class WebSocketEvent {
  final String type;
  final Map<String, dynamic> data;
  final String? conversationId;
  final DateTime timestamp;

  WebSocketEvent({
    required this.type,
    required this.data,
    this.conversationId,
    required this.timestamp,
  });

  factory WebSocketEvent.fromJson(Map<String, dynamic> json) {
    return WebSocketEvent(
      type: json['type'] as String,
      data: Map<String, dynamic>.from(json['data'] as Map),
      conversationId: json['conversationId'] as String?,
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'data': data,
      'conversationId': conversationId,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}