// lib/services/analytics/analytics_service.dart
import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/actions.dart';
import '../../models/session_log.dart';

// Add missing enum definitions
enum MessageType {
  text,
  image,
  video,
  audio,
  location,
  system,
  other
}

enum VideoCallStatus {
  initiated,
  connected,
  completed,
  failed,
  rejected,
  timedOut,
}

class AnalyticsService {
  static final AnalyticsService _instance = AnalyticsService._internal();
  factory AnalyticsService() => _instance;
  AnalyticsService._internal();

  // Analytics configuration
  static const String _sessionKey = 'current_session';
  static const String _pendingEventsKey = 'pending_analytics_events';
  static const int _maxBatchSize = 50;
  static const Duration _flushInterval = Duration(minutes: 5);

  // Session management
  SessionLog? _currentSession;
  Timer? _flushTimer;
  final List<Map<String, dynamic>> _pendingEvents = [];

  // Initialize analytics service
  Future<void> initialize() async {
    await _loadPendingEvents();
    _startNewSession();
    _startFlushTimer();
  }

  // Start a new user session
  void _startNewSession() {
    _currentSession = SessionLog(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: _getCurrentUserId(),
      startTime: DateTime.now(),
      deviceInfo: _getDeviceInfo(),
      appVersion: _getAppVersion(),
      interactions: [],
      metadata: {
        'platform': defaultTargetPlatform.toString(),
        'is_web': kIsWeb,
        'timestamp': DateTime.now().toIso8601String(),
      },
    );
  }

  // Track screen views
  Future<void> trackScreenView(String screenName, {Map<String, dynamic>? parameters}) async {
    final event = {
      'event_type': 'screen_view',
      'screen_name': screenName,
      'timestamp': DateTime.now().toIso8601String(),
      'user_id': _getCurrentUserId(),
      'session_id': _currentSession?.id,
      'parameters': parameters ?? {},
    };

    await _queueEvent(event);
    
    if (_currentSession != null) {
      _currentSession!.interactions.add(
        UserInteraction(
          type: 'screen_view',
          timestamp: DateTime.now(),
          target: screenName,
          details: parameters,
        ),
      );
    }
  }

  // Track user actions (likes, loves, hot, etc.)
  Future<void> trackUserAction({
    required String actionType,
    required String target,
    String? targetId,
    Map<String, dynamic>? metadata,
  }) async {
    final event = {
      'event_type': 'user_action',
      'action_type': actionType,
      'target': target,
      'target_id': targetId,
      'timestamp': DateTime.now().toIso8601String(),
      'user_id': _getCurrentUserId(),
      'session_id': _currentSession?.id,
      'metadata': metadata ?? {},
    };

    await _queueEvent(event);

    // Create UserAction model for backend
    final userAction = UserAction(
      id: '${DateTime.now().millisecondsSinceEpoch}_$actionType',
      userId: _getCurrentUserId(),
      targetUserId: targetId ?? target,
      actionType: _mapActionType(actionType),
      timestamp: DateTime.now(),
      metadata: metadata,
    );

    // Send to backend immediately for critical actions
    if (_isCriticalAction(actionType)) {
      await _sendUserActionToBackend(userAction);
    }

    // Update session log
    if (_currentSession != null) {
      _currentSession!.interactions.add(
        UserInteraction(
          type: actionType,
          timestamp: DateTime.now(),
          target: target,
          details: {
            'target_id': targetId,
            ...?metadata,
          },
        ),
      );
    }
  }

  // Track chat/message events
  Future<void> trackMessageEvent({
    required String eventType,
    required String conversationId,
    required String messageId,
    String? recipientId,
    int? messageLength,
    MessageType? messageType, // Now using the defined enum
  }) async {
    final event = {
      'event_type': 'message_event',
      'message_event_type': eventType,
      'conversation_id': conversationId,
      'message_id': messageId,
      'recipient_id': recipientId,
      'message_length': messageLength,
      'message_type': messageType?.name,
      'timestamp': DateTime.now().toIso8601String(),
      'user_id': _getCurrentUserId(),
      'session_id': _currentSession?.id,
    };

    await _queueEvent(event);
  }

  // Track payment events
  Future<void> trackPaymentEvent({
    required String eventType,
    required String paymentType,
    double? amount,
    String? currency,
    bool? success,
    String? errorMessage,
    String? membershipLevel, // Changed from MembershipLevel to String
  }) async {
    final event = {
      'event_type': 'payment_event',
      'payment_event_type': eventType,
      'payment_type': paymentType,
      'amount': amount,
      'currency': currency,
      'success': success,
      'error_message': errorMessage,
      'membership_level': membershipLevel,
      'timestamp': DateTime.now().toIso8601String(),
      'user_id': _getCurrentUserId(),
      'session_id': _currentSession?.id,
    };

    await _queueEvent(event);

    // Payment events are critical - send immediately
    await _flushEvents();
  }

  // Track video call events
  Future<void> trackVideoCallEvent({
    required String eventType,
    required String callId,
    String? recipientId,
    Duration? duration,
    VideoCallStatus? status,
    String? errorReason,
  }) async {
    final event = {
      'event_type': 'video_call_event',
      'video_call_event_type': eventType,
      'call_id': callId,
      'recipient_id': recipientId,
      'duration_seconds': duration?.inSeconds,
      'call_status': status?.name,
      'error_reason': errorReason,
      'timestamp': DateTime.now().toIso8601String(),
      'user_id': _getCurrentUserId(),
      'session_id': _currentSession?.id,
    };

    await _queueEvent(event);

    // Video call events are critical - send immediately
    if (eventType != 'video_call_initiated') {
      await _flushEvents();
    }
  }

  // Track profile interaction events
  Future<void> trackProfileInteraction({
    required String profileId,
    required String interactionType,
    int? durationSeconds,
    int? scrollDepth,
    List<String>? sectionsViewed,
  }) async {
    final event = {
      'event_type': 'profile_interaction',
      'profile_id': profileId,
      'interaction_type': interactionType,
      'duration_seconds': durationSeconds,
      'scroll_depth': scrollDepth,
      'sections_viewed': sectionsViewed,
      'timestamp': DateTime.now().toIso8601String(),
      'user_id': _getCurrentUserId(),
      'session_id': _currentSession?.id,
    };

    await _queueEvent(event);
  }

  // Track error events
  Future<void> trackError({
    required String errorType,
    required String errorMessage,
    String? stackTrace,
    String? feature,
    Map<String, dynamic>? context,
  }) async {
    final event = {
      'event_type': 'error',
      'error_type': errorType,
      'error_message': errorMessage,
      'stack_trace': stackTrace,
      'feature': feature,
      'context': context,
      'timestamp': DateTime.now().toIso8601String(),
      'user_id': _getCurrentUserId(),
      'session_id': _currentSession?.id,
    };

    await _queueEvent(event);

    // Error events are critical - send immediately
    await _flushEvents();
  }

  // Track performance metrics
  Future<void> trackPerformance({
    required String metricName,
    required double value,
    String? unit,
    Map<String, dynamic>? metadata,
  }) async {
    final event = {
      'event_type': 'performance',
      'metric_name': metricName,
      'value': value,
      'unit': unit,
      'metadata': metadata,
      'timestamp': DateTime.now().toIso8601String(),
      'user_id': _getCurrentUserId(),
      'session_id': _currentSession?.id,
    };

    await _queueEvent(event);
  }

  // Queue event for batch processing
  Future<void> _queueEvent(Map<String, dynamic> event) async {
    _pendingEvents.add(event);
    
    // Save to local storage for offline persistence
    await _savePendingEvents();

    // Flush if we've reached batch size
    if (_pendingEvents.length >= _maxBatchSize) {
      await _flushEvents();
    }
  }

  // Flush events to backend
  Future<void> _flushEvents() async {
    if (_pendingEvents.isEmpty) return;

    try {
      final eventsToSend = List<Map<String, dynamic>>.from(_pendingEvents);
      
      // Send to backend
      final success = await _sendEventsToBackend(eventsToSend);
      
      if (success) {
        _pendingEvents.clear();
        await _savePendingEvents();
      }
    } catch (e) {
      // Log error but don't crash the app
      if (kDebugMode) {
        print('Failed to flush analytics events: $e');
      }
    }
  }

  // Send events to Django backend
  Future<bool> _sendEventsToBackend(List<Map<String, dynamic>> events) async {
    try {
      // TODO: Replace with your actual Django backend endpoint
      if (kDebugMode) {
        print('Sending ${events.length} analytics events to backend');
        for (final event in events) {
          print('Event: ${event['event_type']} - ${event['timestamp']}');
        }
      }

      await Future.delayed(const Duration(milliseconds: 100));
      return true;
    } catch (e) {
      if (kDebugMode) {
        print('Error sending analytics to backend: $e');
      }
      return false;
    }
  }

  // Send UserAction to backend
  Future<bool> _sendUserActionToBackend(UserAction userAction) async {
    try {
      // TODO: Replace with your actual Django backend endpoint
      if (kDebugMode) {
        print('Sending user action to backend: ${userAction.actionType}');
      }

      await Future.delayed(const Duration(milliseconds: 50));
      return true;
    } catch (e) {
      if (kDebugMode) {
        print('Error sending user action to backend: $e');
      }
      return false;
    }
  }

  // End session and flush all data
  Future<void> endSession() async {
    if (_currentSession != null) {
      // Create a new session with end time instead of using copyWith
      final endedSession = SessionLog(
        id: _currentSession!.id,
        userId: _currentSession!.userId,
        startTime: _currentSession!.startTime,
        endTime: DateTime.now(), // Set end time
        deviceInfo: _currentSession!.deviceInfo,
        appVersion: _currentSession!.appVersion,
        interactions: _currentSession!.interactions,
        metadata: _currentSession!.metadata,
      );
      
      // Send session data to backend
      await _sendSessionToBackend(endedSession);
    }

    await _flushEvents();
    _flushTimer?.cancel();
  }

  // Send session data to backend
  Future<bool> _sendSessionToBackend(SessionLog session) async {
    try {
      // TODO: Replace with your actual Django backend endpoint
      if (kDebugMode) {
        print('Sending session data to backend: ${session.interactions.length} interactions');
      }

      return true;
    } catch (e) {
      if (kDebugMode) {
        print('Error sending session to backend: $e');
      }
      return false;
    }
  }

  // Local storage for offline persistence
  Future<void> _savePendingEvents() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_pendingEventsKey, jsonEncode(_pendingEvents));
    } catch (e) {
      if (kDebugMode) {
        print('Error saving pending events: $e');
      }
    }
  }

  Future<void> _loadPendingEvents() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final eventsJson = prefs.getString(_pendingEventsKey);
      
      if (eventsJson != null) {
        final List<dynamic> eventsList = jsonDecode(eventsJson);
        _pendingEvents.addAll(eventsList.cast<Map<String, dynamic>>());
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error loading pending events: $e');
      }
    }
  }

  // Helper methods
  String _getCurrentUserId() {
    // TODO: Replace with your actual user ID from auth system
    return 'user_${DateTime.now().millisecondsSinceEpoch}'; // Temporary
  }

  String _getDeviceInfo() {
    return '${defaultTargetPlatform} - ${_getPlatformVersion()}';
  }

  String _getPlatformVersion() {
    // TODO: Get actual platform version
    return '1.0.0';
  }

  String _getAppVersion() {
    // TODO: Get actual app version from package info
    return '1.0.0';
  }

  String? _getAuthToken() {
    // TODO: Get actual auth token from your auth system
    return null;
  }

  ActionType _mapActionType(String actionType) {
    switch (actionType) {
      case 'like':
        return ActionType.like;
      case 'love':
        return ActionType.love;
      case 'hot':
        return ActionType.hot;
      case 'chat_init':
        return ActionType.chatInit;
      case 'video_call_init':
        return ActionType.videoCall;
      case 'profile_click':
        return ActionType.profileClick;
      case 'message_sent':
        return ActionType.messageSent;
      case 'payment_initiated':
        return ActionType.paymentInitiated;
      case 'upgrade_requested':
        return ActionType.upgradeRequested;
      default:
        return ActionType.view;
    }
  }

  bool _isCriticalAction(String actionType) {
    return [
      'payment_initiated',
      'upgrade_requested',
      'video_call_init',
      'chat_init',
    ].contains(actionType);
  }

  void _startFlushTimer() {
    _flushTimer = Timer.periodic(_flushInterval, (timer) async {
      await _flushEvents();
    });
  }

  // Public getters for debugging
  int get pendingEventsCount => _pendingEvents.length;
  SessionLog? get currentSession => _currentSession;

  // Dispose method to clean up resources
  void dispose() {
    _flushTimer?.cancel();
  }
}

// Extension for easy tracking in widgets
extension AnalyticsExtension on AnalyticsService {
  Future<void> trackLike(String profileId) => trackUserAction(
        actionType: 'like',
        target: 'profile',
        targetId: profileId,
      );

  Future<void> trackLove(String profileId) => trackUserAction(
        actionType: 'love',
        target: 'profile',
        targetId: profileId,
      );

  Future<void> trackHot(String profileId) => trackUserAction(
        actionType: 'hot',
        target: 'profile',
        targetId: profileId,
      );

  Future<void> trackProfileView(String profileId) => trackUserAction(
        actionType: 'view',
        target: 'profile',
        targetId: profileId,
      );

  Future<void> trackChatOpen(String profileId) => trackUserAction(
        actionType: 'chat_init',
        target: 'profile',
        targetId: profileId,
      );

  Future<void> trackVideoCallOpen(String profileId) => trackUserAction(
        actionType: 'video_call_init',
        target: 'profile',
        targetId: profileId,
      );

  Future<void> trackPaymentInitiated(String level) => trackPaymentEvent(
        eventType: 'initiated',
        paymentType: 'membership_upgrade',
        membershipLevel: level,
      );

  Future<void> trackPaymentCompleted(String level, double amount) => trackPaymentEvent(
        eventType: 'completed',
        paymentType: 'membership_upgrade',
        amount: amount,
        currency: 'USD',
        success: true,
        membershipLevel: level,
      );

  Future<void> trackUpgradePrompt(String source) => trackUserAction(
        actionType: 'upgrade_prompt',
        target: 'premium_banner',
        metadata: {'source': source},
      );
}