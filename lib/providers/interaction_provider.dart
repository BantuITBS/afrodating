// lib/providers/interaction_provider.dart
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/profile.dart';
import '../models/payment_models.dart';
import '../providers/premium_status_provider.dart';

// UPDATED: Added settings modal
enum InteractionModal { 
  none, 
  filters, 
  chat, 
  notifications, 
  profile, 
  payment, 
  theme, 
  layout, 
  paymentProcessing,
  profileDetail,
  settings  // NEW: Added settings modal
}

final interactionProvider = ChangeNotifierProvider<InteractionProvider>((ref) {
  return InteractionProvider();
});

class InteractionProvider extends ChangeNotifier {
  InteractionModal _activeModal = InteractionModal.none;
  Profile? _currentProfile;
  Profile? _currentUserProfile;
  List<Profile> _profiles = [];
  List<Profile> _filteredProfiles = [];
  String _searchQuery = '';
  String? _paymentContext;
  MembershipLevel? _requiredLevel;
  
  // Filter state
  Map<String, dynamic> _activeFilters = {};
  Map<String, dynamic> get activeFilters => _activeFilters;
  
  // NEW: Geolocation filter settings
  Map<String, dynamic> _geolocationSettings = {
    'enabled': false,
    'selectedCountries': [],
    'selectedCities': [],
    'multipleSelection': true,
  };
  Map<String, dynamic> get geolocationSettings => _geolocationSettings;
  
  // Payment processing state
  String? _paymentFeature;
  MembershipLevel? _paymentRequiredLevel;
  PaymentPeriod? _paymentSelectedPeriod;

  InteractionModal get activeModal => _activeModal;
  Profile? get currentProfile => _currentProfile;
  Profile? get currentUserProfile => _currentUserProfile;
  List<Profile> get profiles => _searchQuery.isEmpty ? _filteredProfiles : _filteredProfiles.where(_matchesSearchQuery).toList();
  String? get paymentContext => _paymentContext;
  MembershipLevel? get requiredLevel => _requiredLevel;
  
  // Payment processing modal getters
  String? get paymentFeature => _paymentFeature;
  MembershipLevel? get paymentRequiredLevel => _paymentRequiredLevel;
  PaymentPeriod? get paymentSelectedPeriod => _paymentSelectedPeriod;

  void openModal(InteractionModal modal, {String? paymentContext, MembershipLevel? requiredLevel}) {
    _activeModal = modal;
    _paymentContext = paymentContext;
    _requiredLevel = requiredLevel;
    notifyListeners();
  }

  // NEW: Update geolocation settings
  void updateGeolocationSettings(Map<String, dynamic> newSettings) {
    _geolocationSettings = {..._geolocationSettings, ...newSettings};
    _applyGeolocationFilters();
    notifyListeners();
  }

  // NEW: Apply geolocation filters to profiles
  void _applyGeolocationFilters() {
    if (!_geolocationSettings['enabled'] || 
        (_geolocationSettings['selectedCountries'].isEmpty && 
         _geolocationSettings['selectedCities'].isEmpty)) {
      _filteredProfiles = _profiles;
      return;
    }

    final selectedCountries = List<String>.from(_geolocationSettings['selectedCountries'] ?? []);
    final selectedCities = List<String>.from(_geolocationSettings['selectedCities'] ?? []);

    _filteredProfiles = _profiles.where((profile) {
      // Check country-based filters
      final bool matchesCountry = selectedCountries.isEmpty || 
          selectedCountries.contains(profile.countryOfOrigin) ||
          selectedCountries.contains(profile.countryBasedIn);

      // Check city-based filters  
      final bool matchesCity = selectedCities.isEmpty ||
          selectedCities.contains(profile.cityOfOrigin) ||
          selectedCities.contains(profile.cityBasedIn);

      return matchesCountry || matchesCity;
    }).toList();
  }

  // Method to open payment processing modal
  void openPaymentModal({
    required String feature,
    required MembershipLevel requiredLevel,
    required PaymentPeriod selectedPeriod,
  }) {
    _activeModal = InteractionModal.paymentProcessing;
    _paymentFeature = feature;
    _paymentRequiredLevel = requiredLevel;
    _paymentSelectedPeriod = selectedPeriod;
    notifyListeners();
  }

  // Method to open payment wall modal
  void openPaymentWallModal({
    required String feature,
    required MembershipLevel requiredLevel,
  }) {
    _activeModal = InteractionModal.payment;
    _paymentFeature = feature;
    _paymentRequiredLevel = requiredLevel;
    notifyListeners();
  }

  void closeModal() {
    _activeModal = InteractionModal.none;
    _paymentContext = null;
    _requiredLevel = null;
    
    // Clear payment processing state
    _paymentFeature = null;
    _paymentRequiredLevel = null;
    _paymentSelectedPeriod = null;
    
    notifyListeners();
  }

  void setCurrentProfile(Profile profile) {
    _currentProfile = profile;
    notifyListeners();
  }

  void setCurrentUserProfile(Profile profile) {
    _currentUserProfile = profile;
    notifyListeners();
  }

  void updateCurrentUserProfile(Profile updatedProfile) {
    _currentUserProfile = updatedProfile;
    notifyListeners();
  }

  void setPaymentContext(String context, {MembershipLevel? requiredLevel}) {
    _paymentContext = context;
    _requiredLevel = requiredLevel;
    notifyListeners();
  }

  // Apply filters method
  void applyFilters(Map<String, dynamic> filters) {
    _activeFilters = filters;
    _filterProfiles();
    notifyListeners();
  }

  // Clear filters method
  void clearFilters() {
    _activeFilters = {};
    _filteredProfiles = _profiles;
    notifyListeners();
  }

  // Filter profiles based on active filters
  void _filterProfiles() {
    if (_activeFilters.isEmpty) {
      _filteredProfiles = _profiles;
      return;
    }

    _filteredProfiles = _profiles.where((profile) {
      // Age filter
      if (_activeFilters.containsKey('minAge') || _activeFilters.containsKey('maxAge')) {
        final minAge = _activeFilters['minAge'] as int? ?? 0;
        final maxAge = _activeFilters['maxAge'] as int? ?? 100;
        if (profile.age == null || profile.age! < minAge || profile.age! > maxAge) {
          return false;
        }
      }

      // Distance filter
      if (_activeFilters.containsKey('maxDistance')) {
        final maxDistance = _activeFilters['maxDistance'] as int;
        if (profile.distance == null || profile.distance! > maxDistance) {
          return false;
        }
      }

      // Country of Origin filter
      if (_activeFilters.containsKey('countryOfOrigin')) {
        final country = _activeFilters['countryOfOrigin'] as String;
        if (profile.countryOfOrigin?.toLowerCase() != country.toLowerCase()) {
          return false;
        }
      }

      // City of Origin filter
      if (_activeFilters.containsKey('cityOfOrigin')) {
        final city = _activeFilters['cityOfOrigin'] as String;
        if (profile.cityOfOrigin?.toLowerCase() != city.toLowerCase()) {
          return false;
        }
      }

      // Country Based In filter
      if (_activeFilters.containsKey('countryBasedIn')) {
        final country = _activeFilters['countryBasedIn'] as String;
        if (profile.countryBasedIn?.toLowerCase() != country.toLowerCase()) {
          return false;
        }
      }

      // City Based In filter
      if (_activeFilters.containsKey('cityBasedIn')) {
        final city = _activeFilters['cityBasedIn'] as String;
        if (profile.cityBasedIn?.toLowerCase() != city.toLowerCase()) {
          return false;
        }
      }

      // Gender filter
      if (_activeFilters.containsKey('gender')) {
        final gender = _activeFilters['gender'] as String;
        if (profile.gender?.toLowerCase() != gender.toLowerCase()) {
          return false;
        }
      }

      // Membership level filter
      if (_activeFilters.containsKey('membershipLevel')) {
        final membershipLevel = _activeFilters['membershipLevel'] as String;
        if (profile.membershipLevel.toLowerCase() != membershipLevel.toLowerCase()) {
          return false;
        }
      }

      // Verified only filter
      if (_activeFilters.containsKey('verifiedOnly') && _activeFilters['verifiedOnly'] == true) {
        if (!profile.isVerified) {
          return false;
        }
      }

      // Match percentage filter
      if (_activeFilters.containsKey('minMatchPercentage')) {
        final minMatch = _activeFilters['minMatchPercentage'] as int;
        if (profile.matchPercentage == null || profile.matchPercentage! < minMatch) {
          return false;
        }
      }

      // Video filter
      if (_activeFilters.containsKey('hasVideo') && _activeFilters['hasVideo'] == true) {
        if (profile.video == null || profile.video!.isEmpty) {
          return false;
        }
      }

      // Multiple photos filter
      if (_activeFilters.containsKey('hasMultiplePhotos') && _activeFilters['hasMultiplePhotos'] == true) {
        if (profile.extraPhotos == null || profile.extraPhotos!.length < 2) {
          return false;
        }
      }

      // Profile completion filters
      if (_activeFilters.containsKey('minProfileCompletion')) {
        final minCompletion = _activeFilters['minProfileCompletion'] as int;
        final completion = _calculateProfileCompletion(profile);
        if (completion < minCompletion) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  // Calculate profile completion percentage
  int _calculateProfileCompletion(Profile profile) {
    int completedFields = 0;
    int totalFields = 0;

    // Basic info fields
    if (profile.bio?.isNotEmpty == true) completedFields++;
    totalFields++;

    if (profile.completion?.religion?.isNotEmpty == true) completedFields++;
    totalFields++;

    if (profile.completion?.ethnicity?.isNotEmpty == true) completedFields++;
    totalFields++;

    if (profile.completion?.tribe?.isNotEmpty == true) completedFields++;
    totalFields++;

    if (profile.completion?.totem?.isNotEmpty == true) completedFields++;
    totalFields++;

    // Physical attributes
    if (profile.completion?.bodyType?.isNotEmpty == true) completedFields++;
    totalFields++;

    if (profile.completion?.complexion?.isNotEmpty == true) completedFields++;
    totalFields++;

    if (profile.completion?.attractiveness != null) completedFields++;
    totalFields++;

    // Preferences
    if (profile.completion?.relationshipGoal?.isNotEmpty == true) completedFields++;
    totalFields++;

    if (profile.completion?.preferredTribes?.isNotEmpty == true) completedFields++;
    totalFields++;

    // Consent fields
    if (profile.completion?.consentGiven == true) completedFields++;
    totalFields++;

    return totalFields > 0 ? (completedFields / totalFields * 100).round() : 0;
  }

  // Helper method for search
  bool _matchesSearchQuery(Profile profile) {
    if (_searchQuery.isEmpty) return true;
    
    final query = _searchQuery.toLowerCase();
    return profile.username.toLowerCase().contains(query) ||
           profile.bio?.toLowerCase().contains(query) == true ||
           profile.interests?.any((interest) => interest.toLowerCase().contains(query)) == true ||
           profile.countryOfOrigin?.toLowerCase().contains(query) == true ||
           profile.cityOfOrigin?.toLowerCase().contains(query) == true ||
           profile.countryBasedIn?.toLowerCase().contains(query) == true ||
           profile.cityBasedIn?.toLowerCase().contains(query) == true;
  }

  void loadProfiles() {
    _profiles = [
      Profile.fromMap({
        'id': '1',
        'name': 'Sarah M.',
        'age': 24,
        'distance': 5,
        'photo': 'assets/images/ad17.jpeg',
        'bio': 'Love exploring new cultures and making meaningful connections.',
        'interests': ['Music', 'Travel', 'Art'],
        'extraPhotos': ['assets/images/ad1_1.jpeg', 'assets/images/ad1_2.jpeg'],
        'video': 'assets/videos/sarah_intro.mp4',
        'matchPercentage': 92,
        // Geopolitical: African origin, based in Africa (same)
        'countryOfOrigin': 'Nigeria',
        'cityOfOrigin': 'Lagos',
        'countryBasedIn': 'Nigeria',
        'cityBasedIn': 'Lagos',
        // Profile completion data
        'completion': ProfileCompletion(
          religion: 'Christian',
          ethnicity: 'African',
          tribe: 'Yoruba',
          totem: 'Lion',
          bodyType: 'Slim',
          complexion: 'Brown',
          attractiveness: 8,
          relationshipGoal: 'Long-term',
          preferredTribes: ['Igbo', 'Hausa'],
          preferredDistance: 100,
          consentGiven: true,
          consentTimestamp: DateTime.now(),
        ).toJson(),
      }),
      Profile.fromMap({
        'id': '2',
        'name': 'Lisa T.',
        'age': 26,
        'distance': 12,
        'photo': 'assets/images/ad19.jpeg',
        'bio': 'Food enthusiast and adventure seeker.',
        'interests': ['Cooking', 'Hiking', 'Reading'],
        'extraPhotos': ['assets/images/ad2_1.jpeg', 'assets/images/ad2_2.jpeg'],
        'video': 'assets/videos/lisa_intro.mp4',
        'matchPercentage': 88,
        // Geopolitical: Diaspora (African origin, based abroad)
        'countryOfOrigin': 'Ghana',
        'cityOfOrigin': 'Accra',
        'countryBasedIn': 'United Kingdom',
        'cityBasedIn': 'London',
        // Profile completion data
        'completion': ProfileCompletion(
          religion: 'Muslim',
          ethnicity: 'African',
          tribe: 'Akan',
          totem: 'Elephant',
          bodyType: 'Curvy',
          complexion: 'Dark',
          attractiveness: 7,
          relationshipGoal: 'Marriage',
          preferredTribes: ['Yoruba', 'Igbo'],
          preferredDistance: 200,
          consentGiven: true,
          consentTimestamp: DateTime.now(),
        ).toJson(),
      }),
      Profile.fromMap({
        'id': '3',
        'name': 'David K.',
        'age': 28,
        'distance': 8,
        'photo': 'assets/images/ad6.jpeg',
        'bio': 'Professional photographer and coffee lover. Always up for an adventure.',
        'interests': ['Photography', 'Coffee', 'Travel', 'Hiking'],
        'extraPhotos': ['assets/images/ad6_1.jpeg', 'assets/images/ad6_2.jpeg'],
        'video': 'assets/videos/david_intro.mp4',
        'matchPercentage': 85,
        // Geopolitical: Intra-Africa diaspora (origin different from based)
        'countryOfOrigin': 'Zimbabwe',
        'cityOfOrigin': 'Harare',
        'countryBasedIn': 'South Africa',
        'cityBasedIn': 'Johannesburg',
        // Profile completion data
        'completion': ProfileCompletion(
          religion: 'Christian',
          ethnicity: 'African',
          tribe: 'Shona',
          totem: 'Eagle',
          bodyType: 'Athletic',
          complexion: 'Brown',
          attractiveness: 9,
          relationshipGoal: 'Short-term',
          preferredTribes: ['Zulu', 'Xhosa'],
          preferredDistance: 50,
          consentGiven: true,
          consentTimestamp: DateTime.now(),
        ).toJson(),
      }),
      Profile.fromMap({
        'id': '4',
        'name': 'Marcus J.',
        'age': 31,
        'distance': 15,
        'photo': 'assets/images/ad7.jpeg',
        'bio': 'Fitness coach and mental health advocate. Let\'s grow together.',
        'interests': ['Fitness', 'Meditation', 'Reading', 'Cooking'],
        'extraPhotos': ['assets/images/ad7_1.jpeg', 'assets/images/ad7_2.jpeg'],
        'video': 'assets/videos/marcus_intro.mp4',
        'matchPercentage': 91,
        // Geopolitical: African origin, based in Africa (same country, different city)
        'countryOfOrigin': 'Kenya',
        'cityOfOrigin': 'Nairobi',
        'countryBasedIn': 'Kenya',
        'cityBasedIn': 'Mombasa',
        // Incomplete profile for testing
        'completion': ProfileCompletion(
          religion: 'Traditional',
          ethnicity: 'African',
          // Missing tribe and totem
          bodyType: 'Muscular',
          complexion: 'Dark',
          attractiveness: 8,
          // Missing relationship goal
          preferredTribes: ['Luo', 'Kikuyu'],
          preferredDistance: 100,
          consentGiven: false,
        ).toJson(),
      }),
      Profile.fromMap({
        'id': '5',
        'name': 'Amina B.',
        'age': 25,
        'distance': 6,
        'photo': 'assets/images/ad20.jpeg',
        'bio': 'Art curator and weekend painter. Looking for deep conversations.',
        'interests': ['Art', 'Museums', 'Painting', 'Wine'],
        'extraPhotos': ['assets/images/ad20_1.jpeg', 'assets/images/ad20_2.jpeg'],
        'video': 'assets/videos/amina_intro.mp4',
        'matchPercentage': 89,
        // Geopolitical: Non-African interested in Africans
        'countryOfOrigin': 'United States',
        'cityOfOrigin': 'New York',
        'countryBasedIn': 'United States',
        'cityBasedIn': 'New York',
        // Minimal completion for testing
        'completion': ProfileCompletion(
          religion: 'Atheist',
          ethnicity: 'African American',
          // Missing most fields
          consentGiven: false,
        ).toJson(),
      }),
      Profile.fromMap({
        'id': '6',
        'name': 'Zahara W.',
        'age': 27,
        'distance': 10,
        'photo': 'assets/images/ad18.jpeg',
        'bio': 'Software engineer who loves salsa dancing. Balance is everything.',
        'interests': ['Technology', 'Dancing', 'Yoga', 'Startups'],
        'extraPhotos': ['assets/images/ad30.jpeg', 'assets/images/ad27.jpeg'],
        'video': 'assets/videos/zahara_intro.mp4',
        'matchPercentage': 94,
        // Geopolitical: Diaspora (African origin, based abroad)
        'countryOfOrigin': 'Ethiopia',
        'cityOfOrigin': 'Addis Ababa',
        'countryBasedIn': 'Canada',
        'cityBasedIn': 'Toronto',
        // Fully completed profile
        'completion': ProfileCompletion(
          religion: 'Christian',
          ethnicity: 'African',
          tribe: 'Amhara',
          totem: 'Lion',
          bodyType: 'Average',
          complexion: 'Light',
          attractiveness: 8,
          relationshipGoal: 'Marriage',
          preferredTribes: ['Oromo', 'Somali'],
          preferredDistance: 150,
          consentGiven: true,
          consentTimestamp: DateTime.now(),
        ).toJson(),
      }),
    ];

    if (_profiles.isNotEmpty) {
      _currentUserProfile = _profiles.first.copyWith(
        username: 'Simon Adinkra',
        profilePicture: 'assets/images/ad10.jpeg',
        // Geopolitical for current user: African diaspora
        countryOfOrigin: 'Ghana',
        cityOfOrigin: 'Accra',
        countryBasedIn: 'United Kingdom',
        cityBasedIn: 'London',
        // UPDATED: Changed membership level to Gold
        membershipLevel: MembershipLevel.gold.name, // CHANGED: From platinum to gold
        // Add some completion data for the current user
        completion: ProfileCompletion(
          religion: 'Christian',
          ethnicity: 'African',
          tribe: 'Akan',
          // Missing totem for testing completion
          bodyType: 'Athletic',
          complexion: 'Brown',
          attractiveness: 7,
          relationshipGoal: 'Long-term',
          preferredTribes: ['Yoruba', 'Igbo'],
          preferredDistance: 100,
          consentGiven: false,
        ),
      );
    }

    _filteredProfiles = _profiles;
    notifyListeners();
  }

  void searchProfiles(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void recordReaction(String profileId, String reactionType) {
    print('Recording $reactionType for profile $profileId');
    
    final profileIndex = _profiles.indexWhere((p) => p.id == profileId);
    if (profileIndex != -1) {
      final profile = _profiles[profileIndex];
      notifyListeners();
    }
  }

  void loadRandomProfile() {
    if (_profiles.isNotEmpty) {
      _currentProfile = _profiles.first;
      notifyListeners();
    }
  }
}