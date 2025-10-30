// lib/services/messaging/messaging_service.dart
import 'dart:convert';
import 'dart:async';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:http/http.dart' as http;
import '../../models/message.dart';
import '../../models/chat.dart';
import '../../config/environment.dart';

class MessagingService {
  late WebSocketChannel _channel;
  final String _baseUrl = Environment.apiUrl;
  bool _isConnected = false;
  final List<Function(ChatMessage)> _messageListeners = [];
  final List<Function(WebSocketEvent)> _eventListeners = [];
  final List<Function(SafetyHandle)> _safetyHandleListeners = [];
  final StreamController<ChatMessage> _messageStream = StreamController.broadcast();
  final StreamController<WebSocketEvent> _eventStream = StreamController.broadcast();
  
  // Connection management
  Future<void> connect({String? authToken}) async {
    try {
      final token = authToken ?? await _getAuthToken();
      final wsUrl = '${Environment.wsUrl}/ws/chat/?token=$token';
      
      _channel = WebSocketChannel.connect(Uri.parse(wsUrl));
      
      _channel.stream.listen(
        _handleIncomingMessage,
        onError: _handleWebSocketError,
        onDone: _handleWebSocketClosed,
      );
      
      _isConnected = true;
      print('✅ WebSocket connected to Django backend');
      
    } catch (e) {
      print('❌ Failed to connect to WebSocket: $e');
      _isConnected = false;
      throw Exception('Failed to connect to chat server');
    }
  }

  Future<void> disconnect() async {
    await _channel.sink.close();
    _isConnected = false;
    print('🔌 WebSocket disconnected');
  }

  // Message sending with Free tier constraint
  Future<void> sendMessage(ChatMessage message, {bool checkFreeLimit = true}) async {
    if (!_isConnected) {
      await connect();
    }

    // Create WebSocket event for Django Channels
    final wsEvent = WebSocketEvent(
      type: WebSocketEventType.messageSent,
      data: message.toJson(),
      conversationId: message.conversationId,
      timestamp: DateTime.now(),
    );

    try {
      // Send via WebSocket for real-time
      _channel.sink.add(json.encode(wsEvent.toJson()));
      
      // Also send via HTTP for reliability and free tier validation
      if (checkFreeLimit) {
        await _sendMessageViaHttp(message);
      }
      
      // Update message status to sent
      final sentMessage = message.copyWith(status: MessageStatus.sent);
      _notifyMessageListeners(sentMessage);
      
    } catch (e) {
      print('❌ Failed to send message: $e');
      final failedMessage = message.copyWith(status: MessageStatus.failed);
      _notifyMessageListeners(failedMessage);
      rethrow;
    }
  }

  Future<void> _sendMessageViaHttp(ChatMessage message) async {
    try {
      final token = await _getAuthToken();
      final response = await http.post(
        Uri.parse('$_baseUrl/api/messages/send/'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode(message.toJson()),
      );

      if (response.statusCode == 402) {
        throw Exception('payment_required'); // Free tier limit reached
      } else if (response.statusCode != 201) {
        throw Exception('HTTP send failed: ${response.statusCode}');
      }

      // Parse response and update message with server ID if needed
      final responseData = json.decode(response.body);
      if (responseData['id'] != null) {
        final updatedMessage = message.copyWith(id: responseData['id'] as String);
        _notifyMessageListeners(updatedMessage);
      }
      
    } catch (e) {
      print('❌ HTTP message send failed: $e');
      rethrow;
    }
  }

  // Safety Handle Management
  Future<SafetyHandle> activateSafetyHandle(SafetyHandle safetyHandle) async {
    try {
      final token = await _getAuthToken();
      final response = await http.post(
        Uri.parse('$_baseUrl/api/safety/handle/activate/'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode(safetyHandle.toJson()),
      );

      if (response.statusCode == 201) {
        final responseData = json.decode(response.body);
        final activatedHandle = SafetyHandle.fromJson(responseData);
        
        // Send WebSocket event for real-time monitoring
        final wsEvent = WebSocketEvent(
          type: WebSocketEventType.safetyHandleActivated,
          data: activatedHandle.toJson(),
          conversationId: safetyHandle.conversationId,
          timestamp: DateTime.now(),
        );
        
        if (_isConnected) {
          _channel.sink.add(json.encode(wsEvent.toJson()));
        }
        
        print('✅ Safety Handle activated: ${activatedHandle.id}');
        return activatedHandle;
      } else {
        throw Exception('Failed to activate safety handle: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error activating safety handle: $e');
      rethrow;
    }
  }

  Future<void> deactivateSafetyHandle(String safetyHandleId, String conversationId) async {
    try {
      final token = await _getAuthToken();
      final response = await http.post(
        Uri.parse('$_baseUrl/api/safety/handle/deactivate/'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'safetyHandleId': safetyHandleId,
          'conversationId': conversationId,
        }),
      );

      if (response.statusCode == 200) {
        // Send WebSocket event
        final wsEvent = WebSocketEvent(
          type: WebSocketEventType.safetyHandleDeactivated,
          data: {'safetyHandleId': safetyHandleId},
          conversationId: conversationId,
          timestamp: DateTime.now(),
        );
        
        if (_isConnected) {
          _channel.sink.add(json.encode(wsEvent.toJson()));
        }
        
        print('✅ Safety Handle deactivated: $safetyHandleId');
      } else {
        throw Exception('Failed to deactivate safety handle: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error deactivating safety handle: $e');
      rethrow;
    }
  }

  // Safety Alert System
  Future<void> sendSafetyAlert(Map<String, dynamic> alertData) async {
    try {
      final token = await _getAuthToken();
      final response = await http.post(
        Uri.parse('$_baseUrl/api/safety/alerts/'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode(alertData),
      );

      if (response.statusCode == 201) {
        // Send WebSocket event for real-time safety team notification
        final wsEvent = WebSocketEvent(
          type: WebSocketEventType.safetyAlert,
          data: alertData,
          timestamp: DateTime.now(),
        );
        
        if (_isConnected) {
          _channel.sink.add(json.encode(wsEvent.toJson()));
        }
        
        print('✅ Safety alert sent successfully');
      } else {
        throw Exception('Failed to send safety alert: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error sending safety alert: $e');
      rethrow;
    }
  }

  // Chat History
  Future<List<ChatMessage>> getChatHistory(String conversationId) async {
    try {
      final token = await _getAuthToken();
      final response = await http.get(
        Uri.parse('$_baseUrl/api/messages/history/$conversationId/'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as List;
        return data.map((msg) => ChatMessage.fromJson(msg)).toList();
      } else {
        throw Exception('Failed to load chat history: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error loading chat history: $e');
      return [];
    }
  }

  // Conversation Management
  Future<ChatConversation> getOrCreateConversation(String user1Id, String user2Id) async {
    try {
      final token = await _getAuthToken();
      final response = await http.post(
        Uri.parse('$_baseUrl/api/conversations/get_or_create/'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'participants': [user1Id, user2Id],
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return ChatConversation.fromJson(data);
      } else {
        throw Exception('Failed to get/create conversation: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error getting/creating conversation: $e');
      rethrow;
    }
  }

// Add to lib/services/messaging/messaging_service.dart
Future<void> sendWebSocketEvent(WebSocketEvent event) async {
  if (!_isConnected) {
    await connect();
  }

  try {
    _channel.sink.add(json.encode(event.toJson()));
  } catch (e) {
    print('❌ Failed to send WebSocket event: $e');
    rethrow;
  }
}

  // WebSocket Message Handling
  void _handleIncomingMessage(dynamic message) {
    try {
      final decoded = json.decode(message);
      final wsEvent = WebSocketEvent.fromJson(decoded);

      _eventStream.add(wsEvent);
      _notifyEventListeners(wsEvent);

      switch (wsEvent.type) {
        case WebSocketEventType.messageReceived:
          final chatMessage = ChatMessage.fromJson(wsEvent.data);
          _messageStream.add(chatMessage);
          _notifyMessageListeners(chatMessage);
          break;
          
        case WebSocketEventType.safetyAlert:
          _handleSafetyAlert(wsEvent.data);
          break;
          
        case WebSocketEventType.safetyHandleActivated:
          final safetyHandle = SafetyHandle.fromJson(wsEvent.data);
          _notifySafetyHandleListeners(safetyHandle);
          break;
          
        case WebSocketEventType.userOnline:
          _handleUserOnlineStatus(wsEvent.data['userId'] as String, true);
          break;
          
        case WebSocketEventType.userOffline:
          _handleUserOnlineStatus(wsEvent.data['userId'] as String, false);
          break;
          
        case WebSocketEventType.messageDelivered:
          _handleMessageStatusUpdate(wsEvent.data['messageId'] as String, MessageStatus.delivered);
          break;
          
        case WebSocketEventType.messageRead:
          _handleMessageStatusUpdate(wsEvent.data['messageId'] as String, MessageStatus.read);
          break;
      }
    } catch (e) {
      print('❌ Error handling incoming WebSocket message: $e');
    }
  }

  void _handleSafetyAlert(Map<String, dynamic> alertData) {
    print('🚨 Safety Alert Received: $alertData');
    // This would trigger notifications, sounds, etc.
  }

  void _handleMessageStatusUpdate(String messageId, MessageStatus status) {
    // Update local message status
    for (final listener in _messageListeners) {
      // In a real app, you'd have a way to update specific messages
    }
  }

  void _handleUserOnlineStatus(String userId, bool isOnline) {
    // Update user online status in UI
  }

  void _handleWebSocketError(error) {
    print('❌ WebSocket error: $error');
    _isConnected = false;
    // Implement reconnection logic
    _attemptReconnection();
  }

  void _handleWebSocketClosed() {
    print('🔌 WebSocket connection closed');
    _isConnected = false;
    _attemptReconnection();
  }

  void _attemptReconnection() async {
    await Future.delayed(const Duration(seconds: 5));
    try {
      await connect();
    } catch (e) {
      print('❌ Reconnection failed: $e');
    }
  }

  // Listener Management
  void addMessageListener(Function(ChatMessage) listener) {
    _messageListeners.add(listener);
  }

  void removeMessageListener(Function(ChatMessage) listener) {
    _messageListeners.remove(listener);
  }

  void addEventListener(Function(WebSocketEvent) listener) {
    _eventListeners.add(listener);
  }

  void addSafetyHandleListener(Function(SafetyHandle) listener) {
    _safetyHandleListeners.add(listener);
  }

  void _notifyMessageListeners(ChatMessage message) {
    for (final listener in _messageListeners) {
      listener(message);
    }
  }

  void _notifyEventListeners(WebSocketEvent event) {
    for (final listener in _eventListeners) {
      listener(event);
    }
  }

  void _notifySafetyHandleListeners(SafetyHandle safetyHandle) {
    for (final listener in _safetyHandleListeners) {
      listener(safetyHandle);
    }
  }

  // Stream getters
  Stream<ChatMessage> get messageStream => _messageStream.stream;
  Stream<WebSocketEvent> get eventStream => _eventStream.stream;

  Future<String> _getAuthToken() async {
    // Implement your token retrieval logic
    // This should come from your auth provider or secure storage
    return 'your-auth-token-here';
  }

  bool get isConnected => _isConnected;
}