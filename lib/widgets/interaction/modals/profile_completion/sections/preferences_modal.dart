import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'package:afrodating_flutter/models/profile.dart';
import 'package:afrodating_flutter/core/constants/app_theme.dart';
import 'package:afrodating_flutter/core/constants/colors.dart';

class PreferencesModal extends ConsumerStatefulWidget {
  final Profile profile;
  final Function(Profile) onCompleted;
  final VoidCallback onNext;
  final VoidCallback onBack;
  final int currentStep;
  final int totalSteps;

  const PreferencesModal({
    super.key,
    required this.profile,
    required this.onCompleted,
    required this.onNext,
    required this.onBack,
    required this.currentStep,
    required this.totalSteps,
  });

  @override
  ConsumerState<PreferencesModal> createState() => _PreferencesModalState();
}

class _PreferencesModalState extends ConsumerState<PreferencesModal> 
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  late Profile _profile;
  late ProfileCompletion _completion;
  late TabController _tabController;

  // Static data for all dropdowns
  static const List<String> relationshipGoals = [
    'Long-term relationship', 
    'Short-term relationship', 
    'Casual dating', 
    'Friendship first', 
    'Open relationship'
  ];

  static const List<String> tribeOptions = [
    'Zulu', 'Xhosa', 'Sotho', 'Yoruba', 'Igbo', 
    'Hausa', 'Amhara', 'Oromo', 'Shona', 'Akan', 'Wolof', 'Fulani'
  ];

  static const List<String> totemOptions = [
    'Lion', 'Elephant', 'Leopard', 'Crocodile', 'Eagle',
    'Snake', 'Buffalo', 'Monkey', 'Fish', 'Bird', 'Antelope'
  ];

  static const List<String> religions = [
    'Christian', 'Muslim', 'Traditional', 'Spiritual', 'Atheist', 'Other'
  ];

  static const List<String> spiritualPractices = [
    'Ancestral Worship', 'Divination', 'Herbalism', 'Meditation',
    'Prayer', 'Rituals', 'Sacrifice', 'Spiritual Cleansing', 'None'
  ];

  static const List<String> yesNoOptions = ['Yes', 'No'];
  static const List<String> yesNoPreference = ['Yes', 'No', 'No Preference'];

  // Sexual preferences
  static const List<String> penisSizes = ['Small', 'Medium', 'Large', 'Very Large'];
  static const List<String> bumSizes = ['Small', 'Medium', 'Large', 'Very Large', 'No Preference'];
  static const List<String> breastSizes = ['A Cup', 'B Cup', 'C Cup', 'D Cup', 'DD Cup', 'E Cup or larger', 'No Preference'];
  static const List<String> vaginalLipsOptions = ['Elongated', 'Not Elongated', 'No Preference'];
  static const List<String> circumcisionOptions = ['Circumcised', 'Uncircumcised', 'No Preference'];

  // Rites of passage
  static const List<String> ritesOfPassage = [
    'Initiation School',
    'Circumcision Ceremony',
    'Manhood/Womanhood Rituals',
    'Marriage Preparations',
    'Ancestral Blessing',
    'Traditional Healing',
    'Spiritual Calling',
    'Eldership Ceremony',
    'None'
  ];

  @override
  void initState() {
    super.initState();
    _profile = widget.profile;
    _completion = _profile.completion ?? ProfileCompletion();
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _saveAndContinue() {
    if (_formKey.currentState!.validate()) {
      final updatedProfile = _profile.copyWith(completion: _completion);
      widget.onCompleted(updatedProfile);
      widget.onNext();
    }
  }

  Widget _buildSectionHeader({
    required IconData icon, 
    required String title, 
    required String subtitle,
    required bool isDarkMode,
  }) {
    final iconColor = isDarkMode ? AppColors.primary : AppTheme.light.colorScheme.primary;
    final titleColor = isDarkMode ? Colors.white : AppTheme.light.colorScheme.onBackground;
    final subtitleColor = isDarkMode ? Colors.white70 : Colors.black54;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: iconColor, size: 24),
            const SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: titleColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: TextStyle(
            color: subtitleColor,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildDropdown({
    required String label,
    required String? value,
    required List<String> items,
    required Function(String?) onChanged,
    required bool isDarkMode,
    IconData? icon,
  }) {
    final validValue = items.contains(value) ? value : null;
    final labelColor = isDarkMode ? Colors.white70 : Colors.black54;
    final textColor = isDarkMode ? Colors.white : Colors.black;
    final borderColor = isDarkMode ? Colors.white.withOpacity(0.3) : Colors.grey.withOpacity(0.5);
    final focusedBorderColor = isDarkMode ? AppColors.primary : AppTheme.light.colorScheme.primary;
    final iconColor = isDarkMode ? Colors.white70 : Colors.black54;
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: DropdownButtonFormField<String>(
        value: validValue,
        onChanged: onChanged,
        items: [
          DropdownMenuItem<String>(
            value: null,
            child: Text('Select $label', style: TextStyle(color: Colors.grey)),
          ),
          ...items.map((item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(item, style: const TextStyle(color: Colors.black87)),
            );
          }),
        ],
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: labelColor),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: borderColor),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: borderColor),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: focusedBorderColor),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        ),
        dropdownColor: Colors.white,
        style: TextStyle(color: textColor),
        icon: Icon(Icons.arrow_drop_down, color: iconColor),
      ),
    ).animate(delay: 200.ms).fadeIn(duration: 500.ms).slideX(begin: -0.5, end: 0);
  }

  Widget _buildMultiSelect({
    required String label,
    required List<String>? values,
    required List<String> options,
    required Function(List<String>) onChanged,
    required bool isDarkMode,
    IconData? icon,
  }) {
    final currentValues = values ?? [];
    final labelColor = isDarkMode ? Colors.white : Colors.black87;
    final chipColor = isDarkMode ? AppColors.primary : AppTheme.light.colorScheme.primary;
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: labelColor,
              fontWeight: FontWeight.w500,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: options.map((option) {
              final isSelected = currentValues.contains(option);
              return FilterChip(
                label: Text(option),
                selected: isSelected,
                onSelected: (selected) {
                  final newValues = List<String>.from(currentValues);
                  if (selected) {
                    newValues.add(option);
                  } else {
                    newValues.remove(option);
                  }
                  onChanged(newValues);
                },
                selectedColor: chipColor,
                checkmarkColor: Colors.white,
                backgroundColor: isDarkMode ? Colors.white.withOpacity(0.1) : Colors.grey.withOpacity(0.1),
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : labelColor,
                  fontWeight: FontWeight.w500,
                ),
              );
            }).toList(),
          ),
        ],
      ),
    ).animate(delay: 300.ms).fadeIn(duration: 500.ms).slideX(begin: -0.5, end: 0);
  }

  Widget _buildTabContent(bool isDarkMode) {
    return TabBarView(
      controller: _tabController,
      children: [
        // Tab 1: Basic Preferences
        SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildSectionHeader(
                icon: Icons.person,
                title: 'Basic Profile',
                subtitle: 'Tell us about yourself and what makes you unique ✨',
                isDarkMode: isDarkMode,
              ),
              
              _buildDropdown(
                label: 'Relationship Goal',
                value: _completion.relationshipGoal,
                items: relationshipGoals,
                onChanged: (value) => setState(() {
                  _completion = _completion.copyWith(relationshipGoal: value);
                }),
                isDarkMode: isDarkMode,
                icon: Icons.favorite,
              ),
            ],
          ),
        ),

        // Tab 2: Culture & Tradition
        SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildSectionHeader(
                icon: Icons.people,
                title: 'Culture & Tradition',
                subtitle: 'Share your cultural background and traditions 🌍',
                isDarkMode: isDarkMode,
              ),
              
              _buildMultiSelect(
                label: 'Preferred Tribes',
                values: _completion.preferredTribes,
                options: tribeOptions,
                onChanged: (values) => setState(() {
                  _completion = _completion.copyWith(preferredTribes: values);
                }),
                isDarkMode: isDarkMode,
                icon: Icons.people,
              ),

              const SizedBox(height: 16),
              _buildMultiSelect(
                label: 'Preferred Totems',
                values: _completion.preferredTotems,
                options: totemOptions,
                onChanged: (values) => setState(() {
                  _completion = _completion.copyWith(preferredTotems: values);
                }),
                isDarkMode: isDarkMode,
                icon: Icons.nature,
              ),

              const SizedBox(height: 16),
              _buildDropdown(
                label: 'Did you participate in any rites of passage?',
                value: _completion.participatedInRites,
                items: yesNoOptions,
                onChanged: (value) => setState(() {
                  _completion = _completion.copyWith(participatedInRites: value);
                }),
                isDarkMode: isDarkMode,
                icon: Icons.celebration,
              ),

              if (_completion.participatedInRites == 'Yes') ...[
                const SizedBox(height: 16),
                _buildMultiSelect(
                  label: 'Which rites of passage?',
                  values: _completion.ritesOfPassage,
                  options: ritesOfPassage,
                  onChanged: (values) => setState(() {
                    _completion = _completion.copyWith(ritesOfPassage: values);
                  }),
                  isDarkMode: isDarkMode,
                  icon: Icons.emoji_events,
                ),
              ],

              const SizedBox(height: 16),
              _buildDropdown(
                label: 'Are you open to polygamy?',
                value: _completion.openToPolygamy,
                items: yesNoOptions,
                onChanged: (value) => setState(() {
                  _completion = _completion.copyWith(openToPolygamy: value);
                }),
                isDarkMode: isDarkMode,
                icon: Icons.diversity_3,
              ),
            ],
          ),
        ),

        // Tab 3: Religion & Spirituality
        SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildSectionHeader(
                icon: Icons.self_improvement,
                title: 'Religion & Spirituality',
                subtitle: 'Share your spiritual beliefs and practices 🙏',
                isDarkMode: isDarkMode,
              ),
              
              _buildDropdown(
                label: 'Religion',
                value: _completion.religion,
                items: religions,
                onChanged: (value) => setState(() {
                  _completion = _completion.copyWith(religion: value);
                }),
                isDarkMode: isDarkMode,
                icon: Icons.temple_buddhist,
              ),

              const SizedBox(height: 16),
              _buildMultiSelect(
                label: 'Preferred Religions',
                values: _completion.preferredReligions,
                options: religions,
                onChanged: (values) => setState(() {
                  _completion = _completion.copyWith(preferredReligions: values);
                }),
                isDarkMode: isDarkMode,
                icon: Icons.diversity_3,
              ),

              const SizedBox(height: 16),
              _buildMultiSelect(
                label: 'Spiritual Practices',
                values: _completion.spiritualPractices,
                options: spiritualPractices,
                onChanged: (values) => setState(() {
                  _completion = _completion.copyWith(spiritualPractices: values);
                }),
                isDarkMode: isDarkMode,
                icon: Icons.auto_awesome,
              ),

              const SizedBox(height: 16),
              _buildDropdown(
                label: 'Preferred Spiritual Calling',
                value: _completion.preferredSpiritualCalling,
                items: yesNoPreference,
                onChanged: (value) => setState(() {
                  _completion = _completion.copyWith(preferredSpiritualCalling: value);
                }),
                isDarkMode: isDarkMode,
                icon: Icons.psychology,
              ),
            ],
          ),
        ),

        // Tab 4: Physical Preferences
        SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildSectionHeader(
                icon: Icons.fitness_center,
                title: 'Physical Preferences',
                subtitle: 'Your physical characteristics and preferences 💪',
                isDarkMode: isDarkMode,
              ),

              _buildDropdown(
                label: 'Preferred Penis Size',
                value: _completion.preferredPenisSize,
                items: penisSizes,
                onChanged: (value) => setState(() {
                  _completion = _completion.copyWith(preferredPenisSize: value);
                }),
                isDarkMode: isDarkMode,
                icon: Icons.male,
              ),

              const SizedBox(height: 16),
              _buildDropdown(
                label: 'Preferred Bum Size',
                value: _completion.preferredBumSize,
                items: bumSizes,
                onChanged: (value) => setState(() {
                  _completion = _completion.copyWith(preferredBumSize: value);
                }),
                isDarkMode: isDarkMode,
                icon: Icons.people,
              ),

              const SizedBox(height: 16),
              _buildDropdown(
                label: 'Preferred Breast Size',
                value: _completion.preferredBreastSize,
                items: breastSizes,
                onChanged: (value) => setState(() {
                  _completion = _completion.copyWith(preferredBreastSize: value);
                }),
                isDarkMode: isDarkMode,
                icon: Icons.female,
              ),

              const SizedBox(height: 16),
              _buildDropdown(
                label: 'Preferred Vaginal Lips',
                value: _completion.preferredVaginalLips,
                items: vaginalLipsOptions,
                onChanged: (value) => setState(() {
                  _completion = _completion.copyWith(preferredVaginalLips: value);
                }),
                isDarkMode: isDarkMode,
                icon: Icons.favorite,
              ),

              const SizedBox(height: 16),
              _buildDropdown(
                label: 'Preferred Circumcision',
                value: _completion.preferredCircumcision,
                items: circumcisionOptions,
                onChanged: (value) => setState(() {
                  _completion = _completion.copyWith(preferredCircumcision: value);
                }),
                isDarkMode: isDarkMode,
                icon: Icons.medical_services,
              ),
            ],
          ),
        ),

        // Tab 5: Additional Preferences
        SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildSectionHeader(
                icon: Icons.tune,
                title: 'Additional Preferences',
                subtitle: 'Other important preferences and settings ⚙️',
                isDarkMode: isDarkMode,
              ),

              _buildDropdown(
                label: 'Six Pack Preference',
                value: _completion.preferredSixPack,
                items: yesNoPreference,
                onChanged: (value) => setState(() {
                  _completion = _completion.copyWith(preferredSixPack: value);
                }),
                isDarkMode: isDarkMode,
                icon: Icons.fitness_center,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTabHeader(bool isDarkMode) {
    final indicatorColor = isDarkMode ? AppColors.primary : AppTheme.light.colorScheme.primary;
    final labelColor = isDarkMode ? Colors.white : Colors.black87;
    final unselectedLabelColor = isDarkMode ? Colors.white70 : Colors.black54;
    
    return Container(
      decoration: BoxDecoration(
        color: isDarkMode ? Colors.white.withOpacity(0.05) : Colors.grey.withOpacity(0.1),
        borderRadius: BorderRadius.circular(25),
      ),
      margin: const EdgeInsets.all(16),
      child: TabBar(
        controller: _tabController,
        labelColor: labelColor,
        unselectedLabelColor: unselectedLabelColor,
        indicator: BoxDecoration(
          color: indicatorColor.withOpacity(0.2),
          borderRadius: BorderRadius.circular(25),
        ),
        tabs: const [
          Tab(icon: Icon(Icons.person), text: 'Basic'),
          Tab(icon: Icon(Icons.people), text: 'Culture'),
          Tab(icon: Icon(Icons.self_improvement), text: 'Spiritual'),
          Tab(icon: Icon(Icons.favorite), text: 'Physical'),
          Tab(icon: Icon(Icons.tune), text: 'More'),
        ],
      ),
    );
  }

  Widget _buildNavigationButtons(bool isDarkMode) {
    final buttonColor = isDarkMode ? AppColors.primary : AppTheme.light.colorScheme.primary;
    
    return Row(
      children: [
        if (widget.currentStep > 1)
          Expanded(
            child: OutlinedButton(
              onPressed: widget.onBack,
              style: OutlinedButton.styleFrom(
                foregroundColor: buttonColor,
                side: BorderSide(color: buttonColor),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: const Text('Back'),
            ),
          ),
        if (widget.currentStep > 1) const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: ElevatedButton(
            onPressed: _saveAndContinue,
            style: ElevatedButton.styleFrom(
              backgroundColor: buttonColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(widget.currentStep == widget.totalSteps ? 'Complete Profile' : 'Save All Preferences'),
                const SizedBox(width: 8),
                const Icon(Icons.arrow_forward, size: 16),
              ],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    
    return Dialog(
      alignment: Alignment.centerRight,
      insetPadding: const EdgeInsets.only(right: 20, top: 40, bottom: 40),
      backgroundColor: Colors.transparent,
      child: Animate(
        effects: [
          SlideEffect(
            begin: const Offset(1.0, 0.0),
            end: const Offset(0.0, 0.0),
            duration: 400.ms,
            curve: Curves.easeOutCubic,
          ),
        ],
        child: Container(
          width: MediaQuery.of(context).size.width * 0.65,
          decoration: BoxDecoration(
            color: isDarkMode ? AppTheme.dark.scaffoldBackgroundColor : AppTheme.light.scaffoldBackgroundColor,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              bottomLeft: Radius.circular(20),
            ),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.6),
                blurRadius: 25,
                spreadRadius: 3,
                offset: const Offset(5, 5),
              ),
            ],
          ),
          child: Column(
            children: [
              // Header with progress
              _buildHeader(context, isDarkMode),
              
              // Progress indicator
              _buildProgressIndicator(isDarkMode),
              
              // Tab Header
              _buildTabHeader(isDarkMode),
              
              // Tab Content
              Expanded(
                child: Form(
                  key: _formKey,
                  child: _buildTabContent(isDarkMode),
                ),
              ),
              
              // Navigation Buttons
              Container(
                padding: const EdgeInsets.all(20),
                child: _buildNavigationButtons(isDarkMode),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isDarkMode) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: isDarkMode ? AppColors.premiumGradient : LinearGradient(
          colors: [AppTheme.light.colorScheme.primary, AppTheme.light.colorScheme.secondary],
        ),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Love Preferences',
            style: TextStyle(
              fontSize: 18,
              color: Colors.white,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.5,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, color: Colors.white, size: 20),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator(bool isDarkMode) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: isDarkMode ? Colors.black.withOpacity(0.3) : Colors.grey.withOpacity(0.1),
        border: Border(
          bottom: BorderSide(color: isDarkMode ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.1)),
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Step ${widget.currentStep} of ${widget.totalSteps}',
                style: TextStyle(
                  color: isDarkMode ? Colors.white70 : Colors.black54,
                  fontSize: 12,
                ),
              ),
              Text(
                '${((widget.currentStep / widget.totalSteps) * 100).round()}% Complete',
                style: TextStyle(
                  color: isDarkMode ? Colors.white70 : Colors.black54,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: widget.currentStep / widget.totalSteps,
            backgroundColor: isDarkMode ? Colors.white.withOpacity(0.1) : Colors.grey.withOpacity(0.3),
            color: isDarkMode ? AppColors.primary : AppTheme.light.colorScheme.primary,
            minHeight: 4,
          ),
        ],
      ),
    );
  }
}