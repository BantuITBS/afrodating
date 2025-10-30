// lib/widgets/interaction/modals/filters_panel.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../providers/interaction_provider.dart';
import '../../../providers/theme_provider.dart';
import '../../../core/constants/app_theme.dart';
import '../../../core/constants/colors.dart';

class FiltersPanel extends ConsumerStatefulWidget {
  final Function(Map<String, dynamic>)? onFiltersApplied;
  
  const FiltersPanel({super.key, this.onFiltersApplied});

  @override
  ConsumerState<FiltersPanel> createState() => _FiltersPanelState();
}

class _FiltersPanelState extends ConsumerState<FiltersPanel> with TickerProviderStateMixin {
  // Animation Controller
  late AnimationController _animationController;
  
  // Basic Filters
  RangeValues _ageRange = const RangeValues(18, 60);
  double _maxDistance = 100;
  
  // Location Filters - UPDATED with origin and based in
  String? _selectedCountryOfOrigin;
  String? _selectedCityOfOrigin;
  String? _selectedCountryBasedIn;
  String? _selectedCityBasedIn;
  
  // Gender & Preferences
  String? _selectedGender;
  String? _selectedInterestedIn;
  
  // Profile Completion Filters
  String? _selectedReligion;
  String? _selectedEthnicity;
  String? _selectedTribe;
  String? _selectedTotem;
  String? _selectedBodyType;
  String? _selectedComplexion;
  RangeValues _attractivenessRange = const RangeValues(1, 10);
  String? _selectedRelationshipGoal;
  List<String> _selectedPreferredTribes = [];
  
  // Membership & Verification
  String? _selectedMembershipLevel;
  bool _verifiedOnly = false;
  
  // Match & Compatibility
  double _minMatchPercentage = 0;
  bool _hasVideo = false;
  bool _hasMultiplePhotos = false;
  
  // Common options for dropdowns
  final List<String> _countries = [
    'South Africa', 'Nigeria', 'Kenya', 'Ghana', 'Ethiopia', 
    'Tanzania', 'Uganda', 'Zimbabwe', 'United Kingdom', 
    'United States', 'Canada', 'Other'
  ];
  
  final Map<String, List<String>> _citiesByCountry = {
    'South Africa': ['Johannesburg', 'Cape Town', 'Durban', 'Pretoria', 'Port Elizabeth'],
    'Nigeria': ['Lagos', 'Abuja', 'Kano', 'Ibadan', 'Port Harcourt'],
    'Kenya': ['Nairobi', 'Mombasa', 'Kisumu', 'Nakuru', 'Eldoret'],
    'Ghana': ['Accra', 'Kumasi', 'Tamale', 'Sekondi-Takoradi', 'Sunyani'],
    'Ethiopia': ['Addis Ababa', 'Dire Dawa', 'Mekelle', 'Adama', 'Awassa'],
    'Tanzania': ['Dar es Salaam', 'Dodoma', 'Mwanza', 'Arusha', 'Mbeya'],
    'Uganda': ['Kampala', 'Gulu', 'Lira', 'Mbarara', 'Jinja'],
    'Zimbabwe': ['Harare', 'Bulawayo', 'Chitungwiza', 'Mutare', 'Gweru'],
    'United Kingdom': ['London', 'Manchester', 'Birmingham', 'Liverpool', 'Leeds'],
    'United States': ['New York', 'Los Angeles', 'Chicago', 'Houston', 'Phoenix'],
    'Canada': ['Toronto', 'Vancouver', 'Montreal', 'Calgary', 'Edmonton'],
    'Other': ['Select City']
  };
  
  final List<String> _genders = ['Male', 'Female', 'Non-binary', 'Other'];
  final List<String> _interestedInOptions = ['Men', 'Women', 'Both'];
  final List<String> _religions = ['Christian', 'Muslim', 'Traditional', 'Spiritual', 'Atheist', 'Other'];
  final List<String> _ethnicities = ['African', 'African American', 'Caribbean', 'Mixed', 'Other'];
  final List<String> _tribes = ['Zulu', 'Xhosa', 'Sotho', 'Tswana', 'Shona', 'Yoruba', 'Igbo', 'Hausa', 'Kikuyu', 'Luo', 'Other'];
  final List<String> _totems = ['Lion', 'Elephant', 'Crocodile', 'Eagle', 'Snake', 'Leopard', 'Buffalo', 'Other'];
  final List<String> _bodyTypes = ['Slim', 'Athletic', 'Average', 'Curvy', 'Heavy'];
  final List<String> _complexions = ['Dark', 'Brown', 'Light', 'Olive'];
  final List<String> _relationshipGoals = ['Marriage', 'Long-term', 'Short-term', 'Friendship', 'Casual'];
  final List<String> _membershipLevels = ['free', 'gold', 'platinum'];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _closePanel() {
    ref.read(interactionProvider.notifier).closeModal();
    _animationController.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    
    return GestureDetector(
      onTap: _closePanel,
      child: Container(
        color: Colors.black.withOpacity(0.5),
        child: Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.only(right: 0),
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(1.0, 0.0),
                end: Offset.zero,
              ).animate(CurvedAnimation(
                parent: _animationController,
                curve: Curves.easeOutCubic,
              )),
              child: ScaleTransition(
                scale: Tween<double>(
                  begin: 0.9,
                  end: 1.0,
                ).animate(CurvedAnimation(
                  parent: _animationController,
                  curve: Curves.easeOutBack,
                )),
                child: Container(
                  width: MediaQuery.of(context).size.width * 0.5,
                  height: MediaQuery.of(context).size.height,
                  decoration: BoxDecoration(
                    gradient: isDarkMode
                        ? const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Color(0xFF1A1A2E),
                              Color(0xFF16213E),
                              Color(0xFF0F3460),
                            ],
                          )
                        : const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Color(0xFFF3E5F5),
                              Color(0xFFE1BEE7),
                              Color(0xFFCE93D8),
                            ],
                          ),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(30),
                      bottomLeft: Radius.circular(30),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.5),
                        blurRadius: 20,
                        spreadRadius: 5,
                        offset: const Offset(-5, 0),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Animated Header with Glass Morphism
                      _buildAnimatedHeader(isDarkMode),
                      
                      // Filter Content with Staggered Animations
                      Expanded(
                        child: _buildAnimatedContent(isDarkMode),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedHeader(bool isDarkMode) {
    return Container(
      decoration: BoxDecoration(
        gradient: isDarkMode
            ? const LinearGradient(
                colors: [Color(0xFFE52D71), Color(0xFFB3125D), Color(0xFF2C003E)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : const LinearGradient(
                colors: [Color(0xFFBA68C8), Color(0xFFAB47BC), Color(0xFF8E24AA)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(30),
        ),
        boxShadow: [
          BoxShadow(
            color: (isDarkMode ? Color(0xFFE52D71) : Color(0xFFBA68C8)).withOpacity(0.3),
            blurRadius: 15,
            spreadRadius: 2,
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(Icons.filter_alt_rounded, color: Colors.white, size: 28),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Advanced Filters',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'PlayfairDisplay',
                    ),
                  ),
                  Text(
                    'Refine your perfect match',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.close, color: Colors.white, size: 20),
            ),
            onPressed: _closePanel,
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).slideX(
      begin: 0.5,
      duration: 500.ms,
      curve: Curves.easeOutCubic,
    );
  }

  Widget _buildAnimatedContent(bool isDarkMode) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Basic Filters Section
          _buildAnimatedSection('Basic Filters', 0, isDarkMode),
          _buildAgeRangeFilter(isDarkMode).animate(delay: 100.ms).fadeIn().slideX(begin: 0.3),
          const SizedBox(height: 20),
          _buildDistanceFilter(isDarkMode).animate(delay: 200.ms).fadeIn().slideX(begin: 0.3),
          const SizedBox(height: 20),
          
          // Location Filters Section - UPDATED
          _buildAnimatedSection('Geographical Background', 300, isDarkMode),
          _buildLocationFilters(isDarkMode).animate(delay: 400.ms).fadeIn().slideX(begin: 0.3),
          const SizedBox(height: 20),
          
          // Gender & Preferences Section
          _buildAnimatedSection('Gender & Preferences', 500, isDarkMode),
          _buildGenderFilters(isDarkMode).animate(delay: 600.ms).fadeIn().slideX(begin: 0.3),
          const SizedBox(height: 20),
          
          // Profile Details Section
          _buildAnimatedSection('Profile Details', 700, isDarkMode),
          _buildProfileDetailFilters(isDarkMode).animate(delay: 800.ms).fadeIn().slideX(begin: 0.3),
          const SizedBox(height: 20),
          
          // Tribe & Heritage Section
          _buildAnimatedSection('Tribe & Heritage', 900, isDarkMode),
          _buildTribeFilters(isDarkMode).animate(delay: 1000.ms).fadeIn().slideX(begin: 0.3),
          const SizedBox(height: 20),
          
          // Appearance Section
          _buildAnimatedSection('Appearance', 1100, isDarkMode),
          _buildAppearanceFilters(isDarkMode).animate(delay: 1200.ms).fadeIn().slideX(begin: 0.3),
          const SizedBox(height: 20),
          
          // Relationship & Goals Section
          _buildAnimatedSection('Relationship Goals', 1300, isDarkMode),
          _buildRelationshipFilters(isDarkMode).animate(delay: 1400.ms).fadeIn().slideX(begin: 0.3),
          const SizedBox(height: 20),
          
          // Membership & Verification Section
          _buildAnimatedSection('Membership & Verification', 1500, isDarkMode),
          _buildMembershipFilters(isDarkMode).animate(delay: 1600.ms).fadeIn().slideX(begin: 0.3),
          const SizedBox(height: 20),
          
          // Media & Content Section
          _buildAnimatedSection('Media & Content', 1700, isDarkMode),
          _buildMediaFilters(isDarkMode).animate(delay: 1800.ms).fadeIn().slideX(begin: 0.3),
          const SizedBox(height: 30),
          
          // Animated Action Buttons
          _buildAnimatedActionButtons(isDarkMode),
        ],
      ),
    );
  }

  Widget _buildAnimatedSection(String title, int delay, bool isDarkMode) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 20,
            decoration: BoxDecoration(
              gradient: isDarkMode
                  ? const LinearGradient(
                      colors: [Color(0xFFE52D71), Color(0xFFB3125D)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    )
                  : const LinearGradient(
                      colors: [Color(0xFFBA68C8), Color(0xFFAB47BC)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            title,
            style: TextStyle(
              color: isDarkMode ? Colors.white : Color(0xFF4A4458),
              fontSize: 16,
              fontWeight: FontWeight.bold,
              fontFamily: 'PlayfairDisplay',
            ),
          ),
        ],
      ),
    ).animate(delay: delay.ms).fadeIn().slideX(
      begin: 0.5,
      duration: 400.ms,
      curve: Curves.easeOutCubic,
    );
  }

  Widget _buildAgeRangeFilter(bool isDarkMode) {
    final primaryColor = isDarkMode ? Color(0xFFE52D71) : Color(0xFF7B1FA2);
    final textColor = isDarkMode ? Colors.white : Color(0xFF4A4458);
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: (isDarkMode ? Colors.white : Colors.black).withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: (isDarkMode ? Colors.white : Colors.black).withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.cake_rounded, color: primaryColor, size: 20),
              const SizedBox(width: 8),
              Text(
                'Age Range: ${_ageRange.start.round()} - ${_ageRange.end.round()}',
                style: TextStyle(color: textColor, fontWeight: FontWeight.w500),
              ),
            ],
          ),
          const SizedBox(height: 12),
          RangeSlider(
            values: _ageRange,
            min: 18,
            max: 80,
            divisions: 62,
            labels: RangeLabels(
              '${_ageRange.start.round()}',
              '${_ageRange.end.round()}',
            ),
            activeColor: primaryColor,
            inactiveColor: (isDarkMode ? Colors.white : Colors.black).withOpacity(0.3),
            onChanged: (RangeValues values) {
              setState(() => _ageRange = values);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDistanceFilter(bool isDarkMode) {
    final primaryColor = isDarkMode ? Color(0xFFE52D71) : Color(0xFF7B1FA2);
    final textColor = isDarkMode ? Colors.white : Color(0xFF4A4458);
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: (isDarkMode ? Colors.white : Colors.black).withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: (isDarkMode ? Colors.white : Colors.black).withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.location_on_rounded, color: primaryColor, size: 20),
              const SizedBox(width: 8),
              Text(
                'Max Distance: ${_maxDistance.toInt()} km',
                style: TextStyle(color: textColor, fontWeight: FontWeight.w500),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Slider(
            value: _maxDistance,
            min: 1,
            max: 500,
            divisions: 499,
            activeColor: primaryColor,
            inactiveColor: (isDarkMode ? Colors.white : Colors.black).withOpacity(0.3),
            onChanged: (value) => setState(() => _maxDistance = value),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationFilters(bool isDarkMode) {
    final textColor = isDarkMode ? Colors.white : Color(0xFF4A4458);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Origin Section
        Padding(
          padding: EdgeInsets.only(bottom: 8),
          child: Text(
            'Country & City of Origin',
            style: TextStyle(
              color: isDarkMode ? Colors.white70 : Color(0xFF4A4458).withOpacity(0.7),
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Row(
          children: [
            Expanded(
              child: _buildAnimatedDropdown(
                'Country of Origin', 
                _selectedCountryOfOrigin, 
                _countries, 
                (value) {
                  setState(() {
                    _selectedCountryOfOrigin = value;
                    _selectedCityOfOrigin = null;
                  });
                },
                isDarkMode: isDarkMode,
                delay: 400,
              ),
            ),
            const SizedBox(width: 12),
            if (_selectedCountryOfOrigin != null)
              Expanded(
                child: _buildAnimatedDropdown(
                  'City of Origin', 
                  _selectedCityOfOrigin, 
                  _citiesByCountry[_selectedCountryOfOrigin] ?? ['Select City'],
                  (value) => setState(() => _selectedCityOfOrigin = value),
                  isDarkMode: isDarkMode,
                  delay: 500,
                ),
              ),
          ],
        ),
        
        const SizedBox(height: 16),
        
        // Current Location Section
        Padding(
          padding: EdgeInsets.only(bottom: 8),
          child: Text(
            'Current Location',
            style: TextStyle(
              color: isDarkMode ? Colors.white70 : Color(0xFF4A4458).withOpacity(0.7),
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Row(
          children: [
            Expanded(
              child: _buildAnimatedDropdown(
                'Country Based In', 
                _selectedCountryBasedIn, 
                _countries, 
                (value) {
                  setState(() {
                    _selectedCountryBasedIn = value;
                    _selectedCityBasedIn = null;
                  });
                },
                isDarkMode: isDarkMode,
                delay: 600,
              ),
            ),
            const SizedBox(width: 12),
            if (_selectedCountryBasedIn != null)
              Expanded(
                child: _buildAnimatedDropdown(
                  'City Based In', 
                  _selectedCityBasedIn, 
                  _citiesByCountry[_selectedCountryBasedIn] ?? ['Select City'],
                  (value) => setState(() => _selectedCityBasedIn = value),
                  isDarkMode: isDarkMode,
                  delay: 700,
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildGenderFilters(bool isDarkMode) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        _buildAnimatedDropdown('Gender', _selectedGender, _genders, 
          (value) => setState(() => _selectedGender = value),
          isDarkMode: isDarkMode,
          width: 150,
          delay: 600,
        ),
        
        _buildAnimatedDropdown('Interested In', _selectedInterestedIn, _interestedInOptions, 
          (value) => setState(() => _selectedInterestedIn = value),
          isDarkMode: isDarkMode,
          width: 150,
          delay: 700,
        ),
      ],
    );
  }

  Widget _buildProfileDetailFilters(bool isDarkMode) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        _buildAnimatedDropdown('Religion', _selectedReligion, _religions, 
          (value) => setState(() => _selectedReligion = value),
          isDarkMode: isDarkMode,
          width: 180,
          delay: 800,
        ),
        
        _buildAnimatedDropdown('Ethnicity', _selectedEthnicity, _ethnicities, 
          (value) => setState(() => _selectedEthnicity = value),
          isDarkMode: isDarkMode,
          width: 180,
          delay: 900,
        ),
      ],
    );
  }

  Widget _buildTribeFilters(bool isDarkMode) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildAnimatedDropdown('Tribe', _selectedTribe, _tribes, 
          (value) => setState(() => _selectedTribe = value),
          isDarkMode: isDarkMode,
          delay: 1000,
        ),
        
        const SizedBox(height: 12),
        
        _buildAnimatedDropdown('Totem', _selectedTotem, _totems, 
          (value) => setState(() => _selectedTotem = value),
          isDarkMode: isDarkMode,
          delay: 1100,
        ),
        
        const SizedBox(height: 12),
        
        _buildMultiSelectTribes(isDarkMode),
      ],
    );
  }

  Widget _buildMultiSelectTribes(bool isDarkMode) {
    final primaryColor = isDarkMode ? Color(0xFFE52D71) : Color(0xFF7B1FA2);
    final textColor = isDarkMode ? Colors.white : Color(0xFF4A4458);
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: (isDarkMode ? Colors.white : Colors.black).withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: (isDarkMode ? Colors.white : Colors.black).withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.groups_rounded, color: primaryColor, size: 20),
              const SizedBox(width: 8),
              Text(
                'Preferred Tribes:',
                style: TextStyle(color: textColor, fontWeight: FontWeight.w500),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _tribes.map((tribe) {
              final isSelected = _selectedPreferredTribes.contains(tribe);
              return FilterChip(
                label: Text(
                  tribe,
                  style: TextStyle(
                    color: isSelected ? Colors.white : textColor,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
                selected: isSelected,
                onSelected: (selected) {
                  setState(() {
                    if (selected) {
                      _selectedPreferredTribes.add(tribe);
                    } else {
                      _selectedPreferredTribes.remove(tribe);
                    }
                  });
                },
                selectedColor: primaryColor,
                checkmarkColor: Colors.white,
                backgroundColor: (isDarkMode ? Colors.white : Colors.black).withOpacity(0.1),
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : textColor,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              );
            }).toList(),
          ),
        ],
      ),
    ).animate(delay: 1200.ms).fadeIn().slideX(begin: 0.3);
  }

  Widget _buildAppearanceFilters(bool isDarkMode) {
    final primaryColor = isDarkMode ? Color(0xFFE52D71) : Color(0xFF7B1FA2);
    final textColor = isDarkMode ? Colors.white : Color(0xFF4A4458);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildAnimatedDropdown('Body Type', _selectedBodyType, _bodyTypes, 
          (value) => setState(() => _selectedBodyType = value),
          isDarkMode: isDarkMode,
          delay: 1200,
        ),
        
        const SizedBox(height: 12),
        
        _buildAnimatedDropdown('Complexion', _selectedComplexion, _complexions, 
          (value) => setState(() => _selectedComplexion = value),
          isDarkMode: isDarkMode,
          delay: 1300,
        ),
        
        const SizedBox(height: 12),
        
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: (isDarkMode ? Colors.white : Colors.black).withOpacity(0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: (isDarkMode ? Colors.white : Colors.black).withOpacity(0.1)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.star_rounded, color: primaryColor, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Attractiveness Range',
                    style: TextStyle(color: textColor, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                '${_attractivenessRange.start.round()} - ${_attractivenessRange.end.round()}/10',
                style: TextStyle(color: textColor),
              ),
              RangeSlider(
                values: _attractivenessRange,
                min: 1,
                max: 10,
                divisions: 9,
                labels: RangeLabels(
                  '${_attractivenessRange.start.round()}',
                  '${_attractivenessRange.end.round()}',
                ),
                activeColor: primaryColor,
                inactiveColor: (isDarkMode ? Colors.white : Colors.black).withOpacity(0.3),
                onChanged: (RangeValues values) {
                  setState(() => _attractivenessRange = values);
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRelationshipFilters(bool isDarkMode) {
    return _buildAnimatedDropdown(
      'Relationship Goal', 
      _selectedRelationshipGoal, 
      _relationshipGoals, 
      (value) => setState(() => _selectedRelationshipGoal = value),
      isDarkMode: isDarkMode,
      delay: 1400,
    );
  }

  Widget _buildMembershipFilters(bool isDarkMode) {
    final primaryColor = isDarkMode ? Color(0xFFE52D71) : Color(0xFF7B1FA2);
    final textColor = isDarkMode ? Colors.white : Color(0xFF4A4458);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildAnimatedDropdown('Membership Level', _selectedMembershipLevel, _membershipLevels, 
          (value) => setState(() => _selectedMembershipLevel = value),
          isDarkMode: isDarkMode,
          delay: 1500,
        ),
        
        const SizedBox(height: 12),
        
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: (isDarkMode ? Colors.white : Colors.black).withOpacity(0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: (isDarkMode ? Colors.white : Colors.black).withOpacity(0.1)),
          ),
          child: Row(
            children: [
              Checkbox(
                value: _verifiedOnly,
                onChanged: (value) => setState(() => _verifiedOnly = value ?? false),
                activeColor: primaryColor,
                checkColor: Colors.white,
              ),
              const SizedBox(width: 8),
              Icon(Icons.verified_rounded, color: primaryColor, size: 20),
              const SizedBox(width: 8),
              Text(
                'Verified Profiles Only',
                style: TextStyle(color: textColor),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMediaFilters(bool isDarkMode) {
    final primaryColor = isDarkMode ? Color(0xFFE52D71) : Color(0xFF7B1FA2);
    final textColor = isDarkMode ? Colors.white : Color(0xFF4A4458);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: (isDarkMode ? Colors.white : Colors.black).withOpacity(0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: (isDarkMode ? Colors.white : Colors.black).withOpacity(0.1)),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Checkbox(
                    value: _hasVideo,
                    onChanged: (value) => setState(() => _hasVideo = value ?? false),
                    activeColor: primaryColor,
                    checkColor: Colors.white,
                  ),
                  Icon(Icons.videocam_rounded, color: primaryColor, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Has Intro Video',
                    style: TextStyle(color: textColor),
                  ),
                ],
              ),
              
              Row(
                children: [
                  Checkbox(
                    value: _hasMultiplePhotos,
                    onChanged: (value) => setState(() => _hasMultiplePhotos = value ?? false),
                    activeColor: primaryColor,
                    checkColor: Colors.white,
                  ),
                  Icon(Icons.photo_library_rounded, color: primaryColor, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Multiple Photos',
                    style: TextStyle(color: textColor),
                  ),
                ],
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 12),
        
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: (isDarkMode ? Colors.white : Colors.black).withOpacity(0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: (isDarkMode ? Colors.white : Colors.black).withOpacity(0.1)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.percent_rounded, color: primaryColor, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Minimum Match Percentage',
                    style: TextStyle(color: textColor, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                '${_minMatchPercentage.toInt()}%',
                style: TextStyle(color: textColor),
              ),
              Slider(
                value: _minMatchPercentage,
                min: 0,
                max: 100,
                divisions: 20,
                activeColor: primaryColor,
                inactiveColor: (isDarkMode ? Colors.white : Colors.black).withOpacity(0.3),
                onChanged: (value) => setState(() => _minMatchPercentage = value),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAnimatedDropdown(String label, String? value, List<String> items, 
      Function(String?) onChanged, {required bool isDarkMode, double width = double.infinity, int delay = 0}) {
    final primaryColor = isDarkMode ? Color(0xFFE52D71) : Color(0xFF7B1FA2);
    final textColor = isDarkMode ? Colors.white : Color(0xFF4A4458);
    final dropdownColor = isDarkMode ? Color(0xFF2A2A4A) : Color(0xFFF3E5F5);
    
    return SizedBox(
      width: width,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              (isDarkMode ? Colors.white : Colors.black).withOpacity(0.1),
              (isDarkMode ? Colors.white : Colors.black).withOpacity(0.05),
            ],
          ),
          border: Border.all(color: (isDarkMode ? Colors.white : Colors.black).withOpacity(0.2)),
        ),
        child: DropdownButtonFormField<String>(
          decoration: InputDecoration(
            labelText: label,
            labelStyle: TextStyle(color: isDarkMode ? Colors.white70 : Color(0xFF4A4458).withOpacity(0.7)),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          ),
          value: value,
          items: items.map((String item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(
                item,
                style: TextStyle(color: textColor),
              ),
            );
          }).toList(),
          onChanged: onChanged,
          dropdownColor: dropdownColor,
          style: TextStyle(color: textColor),
          icon: Icon(Icons.arrow_drop_down_rounded, color: primaryColor),
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ).animate(delay: delay.ms).fadeIn().slideX(begin: 0.3);
  }

  Widget _buildAnimatedActionButtons(bool isDarkMode) {
    final primaryColor = isDarkMode ? Color(0xFFE52D71) : Color(0xFF7B1FA2);
    final textColor = isDarkMode ? Colors.white : Color(0xFF4A4458);
    
    return Row(
      children: [
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  (isDarkMode ? Colors.white : Colors.black).withOpacity(0.1),
                  (isDarkMode ? Colors.white : Colors.black).withOpacity(0.05),
                ],
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: (isDarkMode ? Colors.white : Colors.black).withOpacity(0.2)),
            ),
            child: ElevatedButton(
              onPressed: _resetFilters,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                foregroundColor: textColor,
                shadowColor: Colors.transparent,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.refresh_rounded, size: 20),
                  const SizedBox(width: 8),
                  Text('Reset All'),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDarkMode
                    ? [Color(0xFFE52D71), Color(0xFFB3125D)]
                    : [Color(0xFFBA68C8), Color(0xFFAB47BC)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: primaryColor.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ElevatedButton(
              onPressed: _applyFilters,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                foregroundColor: Colors.white,
                shadowColor: Colors.transparent,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.check_rounded, size: 20),
                  const SizedBox(width: 8),
                  Text('Apply Filters'),
                ],
              ),
            ),
          ),
        ),
      ],
    ).animate(delay: 1900.ms).fadeIn().slideY(
      begin: 0.5,
      duration: 500.ms,
      curve: Curves.easeOutBack,
    );
  }

  void _resetFilters() {
    setState(() {
      _ageRange = const RangeValues(18, 60);
      _maxDistance = 100;
      
      // Reset location filters
      _selectedCountryOfOrigin = null;
      _selectedCityOfOrigin = null;
      _selectedCountryBasedIn = null;
      _selectedCityBasedIn = null;
      
      _selectedGender = null;
      _selectedInterestedIn = null;
      _selectedReligion = null;
      _selectedEthnicity = null;
      _selectedTribe = null;
      _selectedTotem = null;
      _selectedBodyType = null;
      _selectedComplexion = null;
      _attractivenessRange = const RangeValues(1, 10);
      _selectedRelationshipGoal = null;
      _selectedPreferredTribes.clear();
      _selectedMembershipLevel = null;
      _verifiedOnly = false;
      _minMatchPercentage = 0;
      _hasVideo = false;
      _hasMultiplePhotos = false;
    });
  }

  void _applyFilters() {
    final filters = {
      'minAge': _ageRange.start.round(),
      'maxAge': _ageRange.end.round(),
      'maxDistance': _maxDistance.round(),
      
      // Location filters
      if (_selectedCountryOfOrigin != null) 'countryOfOrigin': _selectedCountryOfOrigin,
      if (_selectedCityOfOrigin != null) 'cityOfOrigin': _selectedCityOfOrigin,
      if (_selectedCountryBasedIn != null) 'countryBasedIn': _selectedCountryBasedIn,
      if (_selectedCityBasedIn != null) 'cityBasedIn': _selectedCityBasedIn,
      
      if (_selectedGender != null) 'gender': _selectedGender,
      if (_selectedInterestedIn != null) 'interestedIn': _selectedInterestedIn,
      
      if (_selectedReligion != null) 'religion': _selectedReligion,
      if (_selectedEthnicity != null) 'ethnicity': _selectedEthnicity,
      if (_selectedTribe != null) 'tribe': _selectedTribe,
      if (_selectedTotem != null) 'totem': _selectedTotem,
      if (_selectedBodyType != null) 'bodyType': _selectedBodyType,
      if (_selectedComplexion != null) 'complexion': _selectedComplexion,
      'minAttractiveness': _attractivenessRange.start.round(),
      'maxAttractiveness': _attractivenessRange.end.round(),
      if (_selectedRelationshipGoal != null) 'relationshipGoal': _selectedRelationshipGoal,
      if (_selectedPreferredTribes.isNotEmpty) 'preferredTribes': _selectedPreferredTribes,
      
      if (_selectedMembershipLevel != null) 'membershipLevel': _selectedMembershipLevel,
      'verifiedOnly': _verifiedOnly,
      
      'minMatchPercentage': _minMatchPercentage.round(),
      'hasVideo': _hasVideo,
      'hasMultiplePhotos': _hasMultiplePhotos,
    };

    widget.onFiltersApplied?.call(filters);
    _closePanel();
  }
}