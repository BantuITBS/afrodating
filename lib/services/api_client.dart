// lib/services/api_client.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:web_socket_channel/web_socket_channel.dart';
import '../models/user.dart';
import '../models/profile.dart';
import '../models/message.dart';
import '../models/chat.dart';
import '../models/payment.dart';
import '../config/environment.dart';

class ApiClient {
  static const String baseUrl = Environment.apiUrl;
  static String? _authToken;
  
  // Headers for API requests
  static Map<String, String> get _headers {
    return {
      'Content-Type': 'application/json',
      if (_authToken != null) 'Authorization': 'Bearer $_authToken',
    };
  }

  // Authentication
  static Future<void> setAuthToken(String token) {
    _authToken = token;
    return Future.value();
  }

  static Future<String?> getAuthToken() async {
    return _authToken;
  }

  // User APIs
  static Future<User> getCurrentUser() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/users/me/'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return User.fromMap(data);
    } else {
      throw Exception('Failed to load current user');
    }
  }

  static Future<User> updateUser(User user) async {
    final response = await http.put(
      Uri.parse('$baseUrl/api/users/me/'),
      headers: _headers,
      body: json.encode(user.toMap()),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return User.fromMap(data);
    } else {
      throw Exception('Failed to update user');
    }
  }

  static Future<User> getUserById(String userId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/users/$userId/'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return User.fromMap(data);
    } else {
      throw Exception('Failed to load user');
    }
  }

  // Profile APIs
  static Future<Profile> getCurrentUserProfile() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/profiles/me/'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return Profile.fromJson(data);
    } else {
      throw Exception('Failed to load profile');
    }
  }

  static Future<Profile> updateProfile(Profile profile) async {
    final response = await http.put(
      Uri.parse('$baseUrl/api/profiles/me/'),
      headers: _headers,
      body: json.encode(profile.toJson()),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return Profile.fromJson(data);
    } else {
      throw Exception('Failed to update profile');
    }
  }

  static Future<Profile> getProfileByUserId(String userId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/profiles/user/$userId/'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return Profile.fromJson(data);
    } else {
      throw Exception('Failed to load user profile');
    }
  }

  // Chat Conversation APIs
  static Future<ChatConversation> getOrCreateConversation(String user1Id, String user2Id) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/chat/conversations/get_or_create/'),
      headers: _headers,
      body: json.encode({
        'participant_ids': [user1Id, user2Id],
      }),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return ChatConversation.fromJson(data);
    } else {
      throw Exception('Failed to get or create conversation');
    }
  }

  static Future<List<ChatConversation>> getUserConversations() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/chat/conversations/'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body) as List;
      return data.map((conv) => ChatConversation.fromJson(conv)).toList();
    } else {
      throw Exception('Failed to load conversations');
    }
  }

  static Future<ChatConversation> getConversationById(String conversationId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/chat/conversations/$conversationId/'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return ChatConversation.fromJson(data);
    } else {
      throw Exception('Failed to load conversation');
    }
  }

  // Message APIs
  static Future<List<ChatMessage>> getChatHistory(String conversationId, {int? limit, int? offset}) async {
    final params = <String, String>{};
    if (limit != null) params['limit'] = limit.toString();
    if (offset != null) params['offset'] = offset.toString();

    final response = await http.get(
      Uri.parse('$baseUrl/api/chat/conversations/$conversationId/messages/').replace(queryParameters: params),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body) as List;
      return data.map((msg) => ChatMessage.fromJson(msg)).toList();
    } else {
      throw Exception('Failed to load chat history');
    }
  }

  static Future<ChatMessage> sendMessage(ChatMessage message) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/chat/messages/send/'),
      headers: _headers,
      body: json.encode(message.toJson()),
    );

    if (response.statusCode == 201) {
      final data = json.decode(response.body);
      return ChatMessage.fromJson(data);
    } else if (response.statusCode == 402) {
      throw Exception('payment_required'); // Free tier limit reached
    } else {
      throw Exception('Failed to send message: ${response.statusCode}');
    }
  }

  static Future<void> markMessagesAsRead(String conversationId, List<String> messageIds) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/chat/messages/mark_read/'),
      headers: _headers,
      body: json.encode({
        'conversation_id': conversationId,
        'message_ids': messageIds,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to mark messages as read');
    }
  }

  static Future<void> markMessagesAsDelivered(List<String> messageIds) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/chat/messages/mark_delivered/'),
      headers: _headers,
      body: json.encode({
        'message_ids': messageIds,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to mark messages as delivered');
    }
  }

  // Safety Handle APIs
  static Future<SafetyHandle> activateSafetyHandle(SafetyHandle safetyHandle) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/safety/handle/activate/'),
      headers: _headers,
      body: json.encode(safetyHandle.toJson()),
    );

    if (response.statusCode == 201) {
      final data = json.decode(response.body);
      return SafetyHandle.fromJson(data);
    } else {
      throw Exception('Failed to activate safety handle');
    }
  }

  static Future<void> deactivateSafetyHandle(String safetyHandleId) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/safety/handle/$safetyHandleId/deactivate/'),
      headers: _headers,
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to deactivate safety handle');
    }
  }

  static Future<SafetyHandle> getActiveSafetyHandle(String conversationId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/safety/handle/conversation/$conversationId/active/'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return SafetyHandle.fromJson(data);
    } else if (response.statusCode == 404) {
      throw Exception('no_active_safety_handle');
    } else {
      throw Exception('Failed to get safety handle');
    }
  }

  static Future<void> sendSafetyAlert(Map<String, dynamic> alertData) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/safety/alerts/'),
      headers: _headers,
      body: json.encode(alertData),
    );

    if (response.statusCode != 201) {
      throw Exception('Failed to send safety alert');
    }
  }

  // Payment APIs
  static Future<Payment> createPaymentIntent(Payment payment) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/payments/create_intent/'),
      headers: _headers,
      body: json.encode(payment.toJson()),
    );

    if (response.statusCode == 201) {
      final data = json.decode(response.body);
      return Payment.fromJson(data);
    } else {
      throw Exception('Failed to create payment intent');
    }
  }

  static Future<Payment> confirmPayment(String paymentId, String paymentMethodId) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/payments/$paymentId/confirm/'),
      headers: _headers,
      body: json.encode({
        'payment_method_id': paymentMethodId,
      }),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return Payment.fromJson(data);
    } else {
      throw Exception('Failed to confirm payment');
    }
  }

  static Future<List<Payment>> getPaymentHistory() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/payments/history/'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body) as List;
      return data.map((payment) => Payment.fromJson(payment)).toList();
    } else {
      throw Exception('Failed to load payment history');
    }
  }

  static Future<UserMembership> getCurrentUserMembership() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/membership/current/'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return UserMembership.fromJson(data);
    } else {
      throw Exception('Failed to load membership');
    }
  }

  // WebSocket Connection for Real-time Chat
  static WebSocketChannel connectToChatWebSocket(String conversationId) {
    final wsUrl = '${Environment.wsUrl}/ws/chat/$conversationId/';
    return WebSocketChannel.connect(Uri.parse(wsUrl));
  }

  static WebSocketChannel connectToUserWebSocket(String userId) {
    final wsUrl = '${Environment.wsUrl}/ws/user/$userId/';
    return WebSocketChannel.connect(Uri.parse(wsUrl));
  }

  // Utility Methods
  static Future<bool> checkFreeMessageLimit() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/membership/message_limit/'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['can_send_message'] ?? false;
    } else {
      throw Exception('Failed to check message limit');
    }
  }

  static Future<Map<String, dynamic>> getFreeMessageUsage() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/membership/message_usage/'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to get message usage');
    }
  }

  // Error handling
  static void handleApiError(dynamic error) {
    if (error is http.Response) {
      final statusCode = error.statusCode;
      final errorBody = json.decode(error.body);
      
      switch (statusCode) {
        case 400:
          throw Exception(errorBody['error'] ?? 'Bad request');
        case 401:
          throw Exception('Authentication required');
        case 402:
          throw Exception('payment_required');
        case 403:
          throw Exception('Access denied');
        case 404:
          throw Exception('Resource not found');
        case 500:
          throw Exception('Server error');
        default:
          throw Exception('An error occurred: $statusCode');
      }
    } else {
      throw Exception('Network error: $error');
    }
  }
}