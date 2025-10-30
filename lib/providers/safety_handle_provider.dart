// lib/providers/safety_handle_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/message.dart';
import '../services/messaging/messaging_service.dart';
import 'messaging_service_provider.dart'; // ADDED: Import the messaging service provider

class SafetyHandleState {
  final Map<String, SafetyHandle> activeSafetyHandles; // conversationId -> SafetyHandle
  final bool isLoading;
  final String? error;

  SafetyHandleState({
    required this.activeSafetyHandles,
    this.isLoading = false,
    this.error,
  });

  SafetyHandleState copyWith({
    Map<String, SafetyHandle>? activeSafetyHandles,
    bool? isLoading,
    String? error,
  }) {
    return SafetyHandleState(
      activeSafetyHandles: activeSafetyHandles ?? this.activeSafetyHandles,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }

  bool isActiveForConversation(String conversationId) {
    return activeSafetyHandles.containsKey(conversationId);
  }

  SafetyHandle? getSafetyHandleForConversation(String conversationId) {
    return activeSafetyHandles[conversationId];
  }
}

class SafetyHandleNotifier extends StateNotifier<SafetyHandleState> {
  final MessagingService _messagingService;

  SafetyHandleNotifier(this._messagingService) 
      : super(SafetyHandleState(activeSafetyHandles: {}));

  // Activate safety handle for a conversation
  Future<void> activateSafetyHandle({
    required String conversationId,
    required String targetUserId,
    required String targetUsername,
    required Map<String, dynamic> meetupDetails,
    required Map<String, dynamic> settings,
  }) async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      final safetyHandle = SafetyHandle(
        id: 'safety-${DateTime.now().millisecondsSinceEpoch}',
        userId: 'current_user_id', // This should come from auth
        targetUserId: targetUserId,
        conversationId: conversationId,
        activatedAt: DateTime.now(),
        status: SafetyHandleStatus.active,
        settings: settings,
        meetupDetails: meetupDetails,
      );

      final activatedHandle = await _messagingService.activateSafetyHandle(safetyHandle);

      // Update state with new active safety handle
      final updatedHandles = Map<String, SafetyHandle>.from(state.activeSafetyHandles);
      updatedHandles[conversationId] = activatedHandle;

      state = state.copyWith(
        activeSafetyHandles: updatedHandles,
        isLoading: false,
      );

      // Send safety alert to backend
      final safetyAlertData = {
        'event_type': 'safety_handle_activated',
        'safety_handle_id': activatedHandle.id,
        'user_id': 'current_user_id',
        'target_user_id': targetUserId,
        'conversation_id': conversationId,
        'timestamp': DateTime.now().toIso8601String(),
        'meetup_details': activatedHandle.meetupDetails,
        'settings': activatedHandle.settings,
        'message': 'Safety Handle activated for meetup with $targetUsername',
      };

      await _messagingService.sendSafetyAlert(safetyAlertData);

    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to activate Safety Handle: $e',
      );
      rethrow;
    }
  }

  // Deactivate safety handle for a conversation
  Future<void> deactivateSafetyHandle(String conversationId) async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      final safetyHandle = state.activeSafetyHandles[conversationId];
      if (safetyHandle != null) {
        // FIXED: Added conversationId as second required argument
        await _messagingService.deactivateSafetyHandle(safetyHandle.id, conversationId);
        
        // Remove from active handles
        final updatedHandles = Map<String, SafetyHandle>.from(state.activeSafetyHandles);
        updatedHandles.remove(conversationId);

        state = state.copyWith(
          activeSafetyHandles: updatedHandles,
          isLoading: false,
        );
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to deactivate Safety Handle: $e',
      );
      rethrow;
    }
  }

  // Check if safety handle is active for a conversation
  bool isSafetyHandleActive(String conversationId) {
    return state.isActiveForConversation(conversationId);
  }

  // Get safety handle for a conversation
  SafetyHandle? getSafetyHandle(String conversationId) {
    return state.getSafetyHandleForConversation(conversationId);
  }

  // Clear any error
  void clearError() {
    state = state.copyWith(error: null);
  }

  // Load active safety handles for current user
  Future<void> loadActiveSafetyHandles() async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      
      // This would typically fetch from backend
      // For now, we'll keep it empty and rely on activation
      state = state.copyWith(
        activeSafetyHandles: {},
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to load safety handles: $e',
      );
    }
  }
}

// Provider
final safetyHandleProvider = StateNotifierProvider<SafetyHandleNotifier, SafetyHandleState>((ref) {
  final messagingService = ref.watch(messagingServiceProvider);
  return SafetyHandleNotifier(messagingService);
});

// Helper providers
final safetyHandleActiveProvider = Provider.family<bool, String>((ref, conversationId) {
  final state = ref.watch(safetyHandleProvider);
  return state.isActiveForConversation(conversationId);
});

final safetyHandleForConversationProvider = Provider.family<SafetyHandle?, String>((ref, conversationId) {
  final state = ref.watch(safetyHandleProvider);
  return state.getSafetyHandleForConversation(conversationId);
});