// lib/config/environment.dart
class Environment {
  static const String apiUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'https://api.afrodating.com', // Replace with your Django backend URL
  );
  
  static const String wsUrl = String.fromEnvironment(
    'WS_URL',
    defaultValue: 'wss://api.afrodating.com', // Replace with your WebSocket URL
  );
  
  static const bool isProduction = bool.fromEnvironment('dart.vm.product');
}