// lib/providers/profile_completion_provider.dart
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/profile.dart';

final profileCompletionProvider = ChangeNotifierProvider<ProfileCompletionProvider>((ref) {
  return ProfileCompletionProvider();
});

class ProfileCompletionProvider extends ChangeNotifier {
  bool _isProfileCompletionModalOpen = false;
  Profile? _currentUserProfile;

  bool get isProfileCompletionModalOpen => _isProfileCompletionModalOpen;
  Profile? get currentUserProfile => _currentUserProfile;

  void openProfileCompletionModal(Profile currentUser) {
    _currentUserProfile = currentUser;
    _isProfileCompletionModalOpen = true;
    notifyListeners();
  }

  void closeProfileCompletionModal() {
    _isProfileCompletionModalOpen = false;
    notifyListeners();
  }

  void updateUserProfile(Profile updatedProfile) {
    _currentUserProfile = updatedProfile;
    notifyListeners();
  }

  // Simple completion percentage calculation
  double get completionPercentage {
    if (_currentUserProfile == null) return 0.0;
    
    int completedFields = 0;
    int totalFields = 0;

    // Basic info
    if (_currentUserProfile!.bio?.isNotEmpty == true) completedFields++;
    totalFields++;

    if (_currentUserProfile!.completion?.religion?.isNotEmpty == true) completedFields++;
    totalFields++;

    if (_currentUserProfile!.completion?.ethnicity?.isNotEmpty == true) completedFields++;
    totalFields++;

    // Physical attributes
    if (_currentUserProfile!.completion?.bodyType?.isNotEmpty == true) completedFields++;
    totalFields++;

    if (_currentUserProfile!.completion?.complexion?.isNotEmpty == true) completedFields++;
    totalFields++;

    // Cultural background
    if (_currentUserProfile!.completion?.tribe?.isNotEmpty == true) completedFields++;
    totalFields++;

    if (_currentUserProfile!.completion?.totem?.isNotEmpty == true) completedFields++;
    totalFields++;

    // Preferences
    if (_currentUserProfile!.completion?.relationshipGoal?.isNotEmpty == true) completedFields++;
    totalFields++;

    // Consent
    if (_currentUserProfile!.completion?.consentGiven == true) completedFields++;
    totalFields++;

    return totalFields > 0 ? completedFields / totalFields : 0.0;
  }

  bool get showCompletionIndicator => completionPercentage < 0.8;
}