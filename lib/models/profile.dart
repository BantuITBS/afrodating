// lib/models/profile.dart
class Profile {
  final String id;
  final String username;
  final String? email;
  final String? profilePicture;
  final String? bio;
  final int? age;
  final String? gender;
  final String? interestedIn;
  final bool isVerified;
  final String membershipLevel;
  final ProfileCompletion? completion;
  final List<ProfileMedia>? media;
  
  // NEW FIELDS for enhanced ProfileCardWidget
  final int? matchPercentage;
  final int? distance;
  final List<String>? interests;
  final List<String>? extraPhotos;
  final String? video;

  // GEOLOCATION FIELDS from signup modal
  final String? countryOfOrigin;
  final String? cityOfOrigin;
  final String? countryBasedIn;
  final String? cityBasedIn;
  final double? latitude;
  final double? longitude;

  Profile({
    required this.id,
    required this.username,
    this.email,
    this.profilePicture,
    this.bio,
    this.age,
    this.gender,
    this.interestedIn,
    this.isVerified = false,
    this.membershipLevel = 'free',
    this.completion,
    this.media,
    
    // New fields with default values
    this.matchPercentage,
    this.distance,
    this.interests,
    this.extraPhotos,
    this.video,

    // Geolocation fields
    this.countryOfOrigin,
    this.cityOfOrigin,
    this.countryBasedIn,
    this.cityBasedIn,
    this.latitude,
    this.longitude,
  });

  // Getter for name (compatibility with existing code)
  String get name => username;

  // Getter for photo (compatibility with existing code)
  String get photo => profilePicture ?? '';

  // MANUAL FROM JSON
  factory Profile.fromJson(Map<String, dynamic> json) {
    return Profile(
      id: json['id'] as String,
      username: json['username'] as String,
      email: json['email'] as String?,
      profilePicture: json['profilePicture'] as String?,
      bio: json['bio'] as String?,
      age: json['age'] as int?,
      gender: json['gender'] as String?,
      interestedIn: json['interestedIn'] as String?,
      isVerified: json['isVerified'] as bool? ?? false,
      membershipLevel: json['membershipLevel'] as String? ?? 'free',
      completion: json['completion'] != null
          ? ProfileCompletion.fromJson(json['completion'] as Map<String, dynamic>)
          : null,
      media: (json['media'] as List<dynamic>?)
          ?.map((e) => ProfileMedia.fromJson(e as Map<String, dynamic>))
          .toList(),
      
      // New fields
      matchPercentage: json['matchPercentage'] as int?,
      distance: json['distance'] as int?,
      interests: (json['interests'] as List<dynamic>?)?.cast<String>(),
      extraPhotos: (json['extraPhotos'] as List<dynamic>?)?.cast<String>(),
      video: json['video'] as String?,

      // Geolocation fields
      countryOfOrigin: json['countryOfOrigin'] as String?,
      cityOfOrigin: json['cityOfOrigin'] as String?,
      countryBasedIn: json['countryBasedIn'] as String?,
      cityBasedIn: json['cityBasedIn'] as String?,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
    );
  }

  // MANUAL TO JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'profilePicture': profilePicture,
      'bio': bio,
      'age': age,
      'gender': gender,
      'interestedIn': interestedIn,
      'isVerified': isVerified,
      'membershipLevel': membershipLevel,
      'completion': completion?.toJson(),
      'media': media?.map((e) => e.toJson()).toList(),
      
      // New fields
      'matchPercentage': matchPercentage,
      'distance': distance,
      'interests': interests,
      'extraPhotos': extraPhotos,
      'video': video,

      // Geolocation fields
      'countryOfOrigin': countryOfOrigin,
      'cityOfOrigin': cityOfOrigin,
      'countryBasedIn': countryBasedIn,
      'cityBasedIn': cityBasedIn,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  // Copy with method for easy updates
  Profile copyWith({
    String? id,
    String? username,
    String? email,
    String? profilePicture,
    String? bio,
    int? age,
    String? gender,
    String? interestedIn,
    bool? isVerified,
    String? membershipLevel,
    ProfileCompletion? completion,
    List<ProfileMedia>? media,
    int? matchPercentage,
    int? distance,
    List<String>? interests,
    List<String>? extraPhotos,
    String? video,
    String? countryOfOrigin,
    String? cityOfOrigin,
    String? countryBasedIn,
    String? cityBasedIn,
    double? latitude,
    double? longitude,
  }) {
    return Profile(
      id: id ?? this.id,
      username: username ?? this.username,
      email: email ?? this.email,
      profilePicture: profilePicture ?? this.profilePicture,
      bio: bio ?? this.bio,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      interestedIn: interestedIn ?? this.interestedIn,
      isVerified: isVerified ?? this.isVerified,
      membershipLevel: membershipLevel ?? this.membershipLevel,
      completion: completion ?? this.completion,
      media: media ?? this.media,
      matchPercentage: matchPercentage ?? this.matchPercentage,
      distance: distance ?? this.distance,
      interests: interests ?? this.interests,
      extraPhotos: extraPhotos ?? this.extraPhotos,
      video: video ?? this.video,
      countryOfOrigin: countryOfOrigin ?? this.countryOfOrigin,
      cityOfOrigin: cityOfOrigin ?? this.cityOfOrigin,
      countryBasedIn: countryBasedIn ?? this.countryBasedIn,
      cityBasedIn: cityBasedIn ?? this.cityBasedIn,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }

  static Profile empty() => Profile(
    id: '', 
    username: 'Loading...',
    matchPercentage: 0,
    distance: 0,
    interests: [],
    extraPhotos: [],
  );

  // ADD THIS MISSING fromMap METHOD - Fixed to avoid loops
  factory Profile.fromMap(Map<String, dynamic> map) {
    return Profile(
      id: map['id'] as String? ?? '',
      username: map['name'] as String? ?? map['username'] as String? ?? 'Unknown',
      profilePicture: map['photo'] as String? ?? map['profilePicture'] as String?,
      bio: map['bio'] as String?,
      age: map['age'] as int?,
      matchPercentage: map['matchPercentage'] as int?,
      distance: map['distance'] as int?,
      interests: (map['interests'] as List<dynamic>?)?.cast<String>(),
      extraPhotos: (map['extraPhotos'] as List<dynamic>?)?.cast<String>(),
      video: map['video'] as String?,
      membershipLevel: map['membershipLevel'] as String? ?? 'free',
      // Geolocation fields
      countryOfOrigin: map['countryOfOrigin'] as String?,
      cityOfOrigin: map['cityOfOrigin'] as String?,
      countryBasedIn: map['countryBasedIn'] as String?,
      cityBasedIn: map['cityBasedIn'] as String?,
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
      // Set other fields to null/default
      email: null,
      gender: null,
      interestedIn: null,
      isVerified: map['isVerified'] as bool? ?? false,
      completion: null,
      media: null,
    );
  }

  // Helper method to convert to simple map for compatibility
  Map<String, dynamic> toSimpleMap() {
    return {
      'id': id,
      'name': username, // Map username to name for compatibility
      'username': username,
      'age': age,
      'distance': distance,
      'photo': profilePicture, // Map profilePicture to photo
      'profilePicture': profilePicture,
      'bio': bio,
      'interests': interests,
      'extraPhotos': extraPhotos,
      'video': video,
      'matchPercentage': matchPercentage,
      'membershipLevel': membershipLevel,
      'isVerified': isVerified,
      // Geolocation fields
      'countryOfOrigin': countryOfOrigin,
      'cityOfOrigin': cityOfOrigin,
      'countryBasedIn': countryBasedIn,
      'cityBasedIn': cityBasedIn,
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}

// UPDATED ProfileCompletion class with NEW FIELDS for enhanced preferences
class ProfileCompletion {
  // BASIC PROFILE FIELDS
  final String? religion;
  final String? ethnicity;
  final String? tribe;
  final String? totem;
  final String? bodyType;
  final String? physique;
  final String? complexion;
  final int? attractiveness;
  final String? personalityType;
  final String? income;
  final String? healthCondition;
  
  // CONSENT FIELDS
  final bool? consentGiven;
  final DateTime? consentTimestamp;

  // BASIC RELATIONSHIP PREFERENCES
  final String? relationshipGoal;
  final List<String>? preferredTribes;
  final List<String>? tabooTribes;
  final int preferredDistance;
  final Map<String, dynamic>? preferredAgeRange;
  
  // GEOGRAPHIC PREFERENCES
  final List<String>? preferredRegions;
  final List<String>? preferredCountries;
  
  // CULTURAL PREFERENCES - NEW FIELDS
  final List<String>? preferredReligions;
  final List<String>? preferredTotems;
  final List<String>? tabooTotems;
  final List<String>? languagesSpoken;
  final List<String>? preferredLanguages;
  
  // PHYSICAL ATTRIBUTE PREFERENCES
  final String? preferredBodyType;
  final String? preferredPhysique;
  final String? preferredComplexion;
  final int? preferredAttractiveness;
  final int? passionLevel;
  
  // INTIMATE PHYSICAL PREFERENCES (OWN) - UPDATED FIELDS
  final String? penisSize;
  final String? bumSize;
  final String? breastSize;
  final String? sixPack;
  final String? hasVaginalLips; // NEW: Yes/No for "Do you have vaginal lips?"
  final String? circumcision;
  
  // PREFERRED PARTNER PHYSICAL ATTRIBUTES - UPDATED FIELDS
  final String? preferredPenisSize;
  final String? preferredBumSize;
  final String? preferredBreastSize;
  final String? preferredSixPack;
  final String? preferredVaginalLips;
  final String? preferredCircumcision;
  
  // LIFESTYLE & PERSONALITY PREFERENCES
  final String? preferredPersonality;
  final String? preferredIncome;
  final int? preferredPassionLevel;
  
  // SPIRITUAL & CULTURAL PREFERENCES - NEW FIELDS
  final bool? hasSpiritualCalling;
  final String? preferredSpiritualCalling;
  final List<String>? spirituality;
  final List<String>? preferredSpirituality;
  final String? spiritualityDescription;
  final String? participatedInRites; // NEW: Yes/No for rites participation
  final List<String>? ritesOfPassage; // NEW: Which rites of passage
  final List<String>? preferredRitesOfPassage;
  
  // CULTURAL TRADITION FIELDS - NEW
  final String? openToPolygamy; // NEW: Yes/No for polygamy openness
  final List<String>? spiritualPractices; // NEW: Spiritual practices list
  
  // SEXUAL PREFERENCE QUESTIONS - NEW FIELDS
  final String? doesSizeMatter; // NEW: Yes/No for "Does size matter?"
  final String? interestedInVaginalLips; // NEW: Yes/No for interest in vaginal lips
  
  // SEXUAL PREFERENCES
  final List<String>? sexualPreferences;
  final List<String>? preferredSexualPreferences;

  // PREMIUM STATUS
  final bool? isPremiumProfile;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  ProfileCompletion({
    // Basic Profile
    this.religion,
    this.ethnicity,
    this.tribe,
    this.totem,
    this.bodyType,
    this.physique,
    this.complexion,
    this.attractiveness,
    this.personalityType,
    this.income,
    this.healthCondition,
    
    // Consent
    this.consentGiven,
    this.consentTimestamp,
    
    // Basic Relationship Preferences
    this.relationshipGoal,
    this.preferredTribes,
    this.tabooTribes,
    this.preferredDistance = 100,
    this.preferredAgeRange,
    
    // Geographic
    this.preferredRegions,
    this.preferredCountries,
    
    // Cultural
    this.preferredReligions,
    this.preferredTotems,
    this.tabooTotems,
    this.languagesSpoken,
    this.preferredLanguages,
    
    // Physical Attributes
    this.preferredBodyType,
    this.preferredPhysique,
    this.preferredComplexion,
    this.preferredAttractiveness,
    this.passionLevel,
    
    // Own Intimate Physical
    this.penisSize,
    this.bumSize,
    this.breastSize,
    this.sixPack,
    this.hasVaginalLips, // NEW
    this.circumcision,
    
    // Preferred Partner Physical
    this.preferredPenisSize,
    this.preferredBumSize,
    this.preferredBreastSize,
    this.preferredSixPack,
    this.preferredVaginalLips,
    this.preferredCircumcision,
    
    // Lifestyle & Personality
    this.preferredPersonality,
    this.preferredIncome,
    this.preferredPassionLevel,
    
    // Spiritual & Cultural
    this.hasSpiritualCalling,
    this.preferredSpiritualCalling,
    this.spirituality,
    this.preferredSpirituality,
    this.spiritualityDescription,
    this.participatedInRites, // NEW
    this.ritesOfPassage, // NEW
    this.preferredRitesOfPassage,
    
    // Cultural Tradition - NEW
    this.openToPolygamy, // NEW
    this.spiritualPractices, // NEW
    
    // Sexual Preference Questions - NEW
    this.doesSizeMatter, // NEW
    this.interestedInVaginalLips, // NEW
    
    // Sexual Preferences
    this.sexualPreferences,
    this.preferredSexualPreferences,
    
    // Premium
    this.isPremiumProfile,
    this.createdAt,
    this.updatedAt,
  });

  factory ProfileCompletion.fromJson(Map<String, dynamic> json) {
    return ProfileCompletion(
      // Basic Profile
      religion: json['religion'] as String?,
      ethnicity: json['ethnicity'] as String?,
      tribe: json['tribe'] as String?,
      totem: json['totem'] as String?,
      bodyType: json['bodyType'] as String?,
      physique: json['physique'] as String?,
      complexion: json['complexion'] as String?,
      attractiveness: json['attractiveness'] as int?,
      personalityType: json['personalityType'] as String?,
      income: json['income'] as String?,
      healthCondition: json['healthCondition'] as String?,
      
      // Consent
      consentGiven: json['consentGiven'] as bool?,
      consentTimestamp: json['consentTimestamp'] != null 
          ? DateTime.parse(json['consentTimestamp'] as String)
          : null,
      
      // Basic Relationship Preferences
      relationshipGoal: json['relationshipGoal'] as String?,
      preferredTribes: (json['preferredTribes'] as List<dynamic>?)?.cast<String>(),
      tabooTribes: (json['tabooTribes'] as List<dynamic>?)?.cast<String>(),
      preferredDistance: json['preferredDistance'] as int? ?? 100,
      preferredAgeRange: json['preferredAgeRange'] != null 
          ? Map<String, dynamic>.from(json['preferredAgeRange'] as Map)
          : {'min': 18, 'max': 45},
      
      // Geographic
      preferredRegions: (json['preferredRegions'] as List<dynamic>?)?.cast<String>(),
      preferredCountries: (json['preferredCountries'] as List<dynamic>?)?.cast<String>(),
      
      // Cultural
      preferredReligions: (json['preferredReligions'] as List<dynamic>?)?.cast<String>(),
      preferredTotems: (json['preferredTotems'] as List<dynamic>?)?.cast<String>(),
      tabooTotems: (json['tabooTotems'] as List<dynamic>?)?.cast<String>(),
      languagesSpoken: (json['languagesSpoken'] as List<dynamic>?)?.cast<String>(),
      preferredLanguages: (json['preferredLanguages'] as List<dynamic>?)?.cast<String>(),
      
      // Physical Attributes
      preferredBodyType: json['preferredBodyType'] as String?,
      preferredPhysique: json['preferredPhysique'] as String?,
      preferredComplexion: json['preferredComplexion'] as String?,
      preferredAttractiveness: json['preferredAttractiveness'] as int?,
      passionLevel: json['passionLevel'] as int?,
      
      // Own Intimate Physical
      penisSize: json['penisSize'] as String?,
      bumSize: json['bumSize'] as String?,
      breastSize: json['breastSize'] as String?,
      sixPack: json['sixPack'] as String?,
      hasVaginalLips: json['hasVaginalLips'] as String?, // NEW
      circumcision: json['circumcision'] as String?,
      
      // Preferred Partner Physical
      preferredPenisSize: json['preferredPenisSize'] as String?,
      preferredBumSize: json['preferredBumSize'] as String?,
      preferredBreastSize: json['preferredBreastSize'] as String?,
      preferredSixPack: json['preferredSixPack'] as String?,
      preferredVaginalLips: json['preferredVaginalLips'] as String?,
      preferredCircumcision: json['preferredCircumcision'] as String?,
      
      // Lifestyle & Personality
      preferredPersonality: json['preferredPersonality'] as String?,
      preferredIncome: json['preferredIncome'] as String?,
      preferredPassionLevel: json['preferredPassionLevel'] as int?,
      
      // Spiritual & Cultural
      hasSpiritualCalling: json['hasSpiritualCalling'] as bool?,
      preferredSpiritualCalling: json['preferredSpiritualCalling'] as String?,
      spirituality: (json['spirituality'] as List<dynamic>?)?.cast<String>(),
      preferredSpirituality: (json['preferredSpirituality'] as List<dynamic>?)?.cast<String>(),
      spiritualityDescription: json['spiritualityDescription'] as String?,
      participatedInRites: json['participatedInRites'] as String?, // NEW
      ritesOfPassage: (json['ritesOfPassage'] as List<dynamic>?)?.cast<String>(), // NEW
      preferredRitesOfPassage: (json['preferredRitesOfPassage'] as List<dynamic>?)?.cast<String>(),
      
      // Cultural Tradition - NEW
      openToPolygamy: json['openToPolygamy'] as String?, // NEW
      spiritualPractices: (json['spiritualPractices'] as List<dynamic>?)?.cast<String>(), // NEW
      
      // Sexual Preference Questions - NEW
      doesSizeMatter: json['doesSizeMatter'] as String?, // NEW
      interestedInVaginalLips: json['interestedInVaginalLips'] as String?, // NEW
      
      // Sexual Preferences
      sexualPreferences: (json['sexualPreferences'] as List<dynamic>?)?.cast<String>(),
      preferredSexualPreferences: (json['preferredSexualPreferences'] as List<dynamic>?)?.cast<String>(),
      
      // Premium
      isPremiumProfile: json['isPremiumProfile'] as bool?,
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt'] as String) : null,
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt'] as String) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      // Basic Profile
      'religion': religion,
      'ethnicity': ethnicity,
      'tribe': tribe,
      'totem': totem,
      'bodyType': bodyType,
      'physique': physique,
      'complexion': complexion,
      'attractiveness': attractiveness,
      'personalityType': personalityType,
      'income': income,
      'healthCondition': healthCondition,
      
      // Consent
      'consentGiven': consentGiven,
      'consentTimestamp': consentTimestamp?.toIso8601String(),
      
      // Basic Relationship Preferences
      'relationshipGoal': relationshipGoal,
      'preferredTribes': preferredTribes,
      'tabooTribes': tabooTribes,
      'preferredDistance': preferredDistance,
      'preferredAgeRange': preferredAgeRange,
      
      // Geographic
      'preferredRegions': preferredRegions,
      'preferredCountries': preferredCountries,
      
      // Cultural
      'preferredReligions': preferredReligions,
      'preferredTotems': preferredTotems,
      'tabooTotems': tabooTotems,
      'languagesSpoken': languagesSpoken,
      'preferredLanguages': preferredLanguages,
      
      // Physical Attributes
      'preferredBodyType': preferredBodyType,
      'preferredPhysique': preferredPhysique,
      'preferredComplexion': preferredComplexion,
      'preferredAttractiveness': preferredAttractiveness,
      'passionLevel': passionLevel,
      
      // Own Intimate Physical
      'penisSize': penisSize,
      'bumSize': bumSize,
      'breastSize': breastSize,
      'sixPack': sixPack,
      'hasVaginalLips': hasVaginalLips, // NEW
      'circumcision': circumcision,
      
      // Preferred Partner Physical
      'preferredPenisSize': preferredPenisSize,
      'preferredBumSize': preferredBumSize,
      'preferredBreastSize': preferredBreastSize,
      'preferredSixPack': preferredSixPack,
      'preferredVaginalLips': preferredVaginalLips,
      'preferredCircumcision': preferredCircumcision,
      
      // Lifestyle & Personality
      'preferredPersonality': preferredPersonality,
      'preferredIncome': preferredIncome,
      'preferredPassionLevel': preferredPassionLevel,
      
      // Spiritual & Cultural
      'hasSpiritualCalling': hasSpiritualCalling,
      'preferredSpiritualCalling': preferredSpiritualCalling,
      'spirituality': spirituality,
      'preferredSpirituality': preferredSpirituality,
      'spiritualityDescription': spiritualityDescription,
      'participatedInRites': participatedInRites, // NEW
      'ritesOfPassage': ritesOfPassage, // NEW
      'preferredRitesOfPassage': preferredRitesOfPassage,
      
      // Cultural Tradition - NEW
      'openToPolygamy': openToPolygamy, // NEW
      'spiritualPractices': spiritualPractices, // NEW
      
      // Sexual Preference Questions - NEW
      'doesSizeMatter': doesSizeMatter, // NEW
      'interestedInVaginalLips': interestedInVaginalLips, // NEW
      
      // Sexual Preferences
      'sexualPreferences': sexualPreferences,
      'preferredSexualPreferences': preferredSexualPreferences,
      
      // Premium
      'isPremiumProfile': isPremiumProfile,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  // COMPREHENSIVE CopyWith method for ProfileCompletion
  ProfileCompletion copyWith({
    // Basic Profile
    String? religion,
    String? ethnicity,
    String? tribe,
    String? totem,
    String? bodyType,
    String? physique,
    String? complexion,
    int? attractiveness,
    String? personalityType,
    String? income,
    String? healthCondition,
    
    // Consent
    bool? consentGiven,
    DateTime? consentTimestamp,
    
    // Basic Relationship Preferences
    String? relationshipGoal,
    List<String>? preferredTribes,
    List<String>? tabooTribes,
    int? preferredDistance,
    Map<String, dynamic>? preferredAgeRange,
    
    // Geographic
    List<String>? preferredRegions,
    List<String>? preferredCountries,
    
    // Cultural
    List<String>? preferredReligions,
    List<String>? preferredTotems,
    List<String>? tabooTotems,
    List<String>? languagesSpoken,
    List<String>? preferredLanguages,
    
    // Physical Attributes
    String? preferredBodyType,
    String? preferredPhysique,
    String? preferredComplexion,
    int? preferredAttractiveness,
    int? passionLevel,
    
    // Own Intimate Physical
    String? penisSize,
    String? bumSize,
    String? breastSize,
    String? sixPack,
    String? hasVaginalLips, // NEW
    String? circumcision,
    
    // Preferred Partner Physical
    String? preferredPenisSize,
    String? preferredBumSize,
    String? preferredBreastSize,
    String? preferredSixPack,
    String? preferredVaginalLips,
    String? preferredCircumcision,
    
    // Lifestyle & Personality
    String? preferredPersonality,
    String? preferredIncome,
    int? preferredPassionLevel,
    
    // Spiritual & Cultural
    bool? hasSpiritualCalling,
    String? preferredSpiritualCalling,
    List<String>? spirituality,
    List<String>? preferredSpirituality,
    String? spiritualityDescription,
    String? participatedInRites, // NEW
    List<String>? ritesOfPassage, // NEW
    List<String>? preferredRitesOfPassage,
    
    // Cultural Tradition - NEW
    String? openToPolygamy, // NEW
    List<String>? spiritualPractices, // NEW
    
    // Sexual Preference Questions - NEW
    String? doesSizeMatter, // NEW
    String? interestedInVaginalLips, // NEW
    
    // Sexual Preferences
    List<String>? sexualPreferences,
    List<String>? preferredSexualPreferences,
    
    // Premium
    bool? isPremiumProfile,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ProfileCompletion(
      // Basic Profile
      religion: religion ?? this.religion,
      ethnicity: ethnicity ?? this.ethnicity,
      tribe: tribe ?? this.tribe,
      totem: totem ?? this.totem,
      bodyType: bodyType ?? this.bodyType,
      physique: physique ?? this.physique,
      complexion: complexion ?? this.complexion,
      attractiveness: attractiveness ?? this.attractiveness,
      personalityType: personalityType ?? this.personalityType,
      income: income ?? this.income,
      healthCondition: healthCondition ?? this.healthCondition,
      
      // Consent
      consentGiven: consentGiven ?? this.consentGiven,
      consentTimestamp: consentTimestamp ?? this.consentTimestamp,
      
      // Basic Relationship Preferences
      relationshipGoal: relationshipGoal ?? this.relationshipGoal,
      preferredTribes: preferredTribes ?? this.preferredTribes,
      tabooTribes: tabooTribes ?? this.tabooTribes,
      preferredDistance: preferredDistance ?? this.preferredDistance,
      preferredAgeRange: preferredAgeRange ?? this.preferredAgeRange,
      
      // Geographic
      preferredRegions: preferredRegions ?? this.preferredRegions,
      preferredCountries: preferredCountries ?? this.preferredCountries,
      
      // Cultural
      preferredReligions: preferredReligions ?? this.preferredReligions,
      preferredTotems: preferredTotems ?? this.preferredTotems,
      tabooTotems: tabooTotems ?? this.tabooTotems,
      languagesSpoken: languagesSpoken ?? this.languagesSpoken,
      preferredLanguages: preferredLanguages ?? this.preferredLanguages,
      
      // Physical Attributes
      preferredBodyType: preferredBodyType ?? this.preferredBodyType,
      preferredPhysique: preferredPhysique ?? this.preferredPhysique,
      preferredComplexion: preferredComplexion ?? this.preferredComplexion,
      preferredAttractiveness: preferredAttractiveness ?? this.preferredAttractiveness,
      passionLevel: passionLevel ?? this.passionLevel,
      
      // Own Intimate Physical
      penisSize: penisSize ?? this.penisSize,
      bumSize: bumSize ?? this.bumSize,
      breastSize: breastSize ?? this.breastSize,
      sixPack: sixPack ?? this.sixPack,
      hasVaginalLips: hasVaginalLips ?? this.hasVaginalLips, // NEW
      circumcision: circumcision ?? this.circumcision,
      
      // Preferred Partner Physical
      preferredPenisSize: preferredPenisSize ?? this.preferredPenisSize,
      preferredBumSize: preferredBumSize ?? this.preferredBumSize,
      preferredBreastSize: preferredBreastSize ?? this.preferredBreastSize,
      preferredSixPack: preferredSixPack ?? this.preferredSixPack,
      preferredVaginalLips: preferredVaginalLips ?? this.preferredVaginalLips,
      preferredCircumcision: preferredCircumcision ?? this.preferredCircumcision,
      
      // Lifestyle & Personality
      preferredPersonality: preferredPersonality ?? this.preferredPersonality,
      preferredIncome: preferredIncome ?? this.preferredIncome,
      preferredPassionLevel: preferredPassionLevel ?? this.preferredPassionLevel,
      
      // Spiritual & Cultural
      hasSpiritualCalling: hasSpiritualCalling ?? this.hasSpiritualCalling,
      preferredSpiritualCalling: preferredSpiritualCalling ?? this.preferredSpiritualCalling,
      spirituality: spirituality ?? this.spirituality,
      preferredSpirituality: preferredSpirituality ?? this.preferredSpirituality,
      spiritualityDescription: spiritualityDescription ?? this.spiritualityDescription,
      participatedInRites: participatedInRites ?? this.participatedInRites, // NEW
      ritesOfPassage: ritesOfPassage ?? this.ritesOfPassage, // NEW
      preferredRitesOfPassage: preferredRitesOfPassage ?? this.preferredRitesOfPassage,
      
      // Cultural Tradition - NEW
      openToPolygamy: openToPolygamy ?? this.openToPolygamy, // NEW
      spiritualPractices: spiritualPractices ?? this.spiritualPractices, // NEW
      
      // Sexual Preference Questions - NEW
      doesSizeMatter: doesSizeMatter ?? this.doesSizeMatter, // NEW
      interestedInVaginalLips: interestedInVaginalLips ?? this.interestedInVaginalLips, // NEW
      
      // Sexual Preferences
      sexualPreferences: sexualPreferences ?? this.sexualPreferences,
      preferredSexualPreferences: preferredSexualPreferences ?? this.preferredSexualPreferences,
      
      // Premium
      isPremiumProfile: isPremiumProfile ?? this.isPremiumProfile,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class ProfileMedia {
  final String file;
  final bool isVideo;
  final bool isPrimary;
  final double? duration;

  ProfileMedia({
    required this.file,
    this.isVideo = false,
    this.isPrimary = false,
    this.duration,
  });

  factory ProfileMedia.fromJson(Map<String, dynamic> json) {
    return ProfileMedia(
      file: json['file'] as String,
      isVideo: json['isVideo'] as bool? ?? false,
      isPrimary: json['isPrimary'] as bool? ?? false,
      duration: (json['duration'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'file': file,
      'isVideo': isVideo,
      'isPrimary': isPrimary,
      'duration': duration,
    };
  }

  // ADDED: CopyWith method for ProfileMedia for consistency
  ProfileMedia copyWith({
    String? file,
    bool? isVideo,
    bool? isPrimary,
    double? duration,
  }) {
    return ProfileMedia(
      file: file ?? this.file,
      isVideo: isVideo ?? this.isVideo,
      isPrimary: isPrimary ?? this.isPrimary,
      duration: duration ?? this.duration,
    );
  }
}