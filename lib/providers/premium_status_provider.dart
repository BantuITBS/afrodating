// lib/providers/premium_status_provider.dart
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Membership levels: free, gold, platinum
enum MembershipLevel {
  free,
  gold,
  platinum,
}

final premiumStatusProvider = ChangeNotifierProvider<PremiumStatusProvider>((ref) {
  return PremiumStatusProvider();
});

class PremiumStatusProvider extends ChangeNotifier {
  MembershipLevel _level = MembershipLevel.free;
  int _freeMessagesSent = 0;
  static const int _maxFreeMessages = 2;

  MembershipLevel get level => _level;

  /// Set membership level
  void setLevel(MembershipLevel level) {
    if (_level != level) {
      _level = level;
      notifyListeners();
    }
  }

  /// Convenience getters
  bool get isFree => _level == MembershipLevel.free;
  bool get isGold => _level == MembershipLevel.gold;
  bool get isPlatinum => _level == MembershipLevel.platinum;

  /// Message limits
  bool get canSendFreeMessage => _freeMessagesSent < _maxFreeMessages;
  int get remainingFreeMessages => _maxFreeMessages - _freeMessagesSent;
  
  void incrementMessageCount() {
    if (isFree) {
      _freeMessagesSent++;
      notifyListeners();
    }
  }

  void resetMessageCount() {
    _freeMessagesSent = 0;
    notifyListeners();
  }

  /// Feature access methods
  bool canAccessUnlimitedChat() => !isFree;
  bool canAccessVideoCall() => !isFree;
  bool canAccessExtendedVideoCall() => isPlatinum;
  bool canAccessAiFootprint() => isPlatinum;

  /// Video call duration limits
  Duration? get videoCallDurationLimit {
    if (isFree) return null; // No access
    if (isGold) return const Duration(minutes: 1);
    if (isPlatinum) return null; // Unlimited
    return null;
  }

  /// Upgrade logic
  void upgradeToGold() {
    setLevel(MembershipLevel.gold);
    resetMessageCount();
  }
  
  void upgradeToPlatinum() {
    setLevel(MembershipLevel.platinum);
    resetMessageCount();
  }
  
  void downgradeToFree() {
    setLevel(MembershipLevel.free);
    resetMessageCount();
  }

  /// Payment wall messaging
  String getPaymentWallMessage(String feature) {
    if (isFree) {
      return 'Upgrade to Gold to $feature';
    } else if (isGold) {
      return 'Upgrade to Platinum for enhanced $feature';
    }
    return '';
  }
}