// lib/providers/messaging_service_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/messaging/messaging_service.dart';

final messagingServiceProvider = Provider<MessagingService>((ref) {
  return MessagingService();
});