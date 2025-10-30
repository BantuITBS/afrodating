import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'package:afrodating_flutter/models/profile.dart';
import 'package:afrodating_flutter/core/constants/app_theme.dart';
import 'package:afrodating_flutter/core/constants/colors.dart';

class BasicInfoModal extends ConsumerStatefulWidget {
  final Profile profile;
  final Function(Profile) onCompleted;
  final VoidCallback onNext;
  final VoidCallback onBack;
  final int currentStep;
  final int totalSteps;

  const BasicInfoModal({
    super.key,
    required this.profile,
    required this.onCompleted,
    required this.onNext,
    required this.onBack,
    required this.currentStep,
    required this.totalSteps,
  });

  @override
  ConsumerState<BasicInfoModal> createState() => _BasicInfoModalState();
}

class _BasicInfoModalState extends ConsumerState<BasicInfoModal> {
  final _formKey = GlobalKey<FormState>();
  late Profile _profile;
  String? _religion;
  String? _ethnicity;
  String? _tribe;
  String? _totem;

  @override
  void initState() {
    super.initState();
    _profile = widget.profile;
    final completion = _profile.completion ?? ProfileCompletion();
    _religion = completion.religion;
    _ethnicity = completion.ethnicity;
    _tribe = completion.tribe;
    _totem = completion.totem;
  }

  void _saveAndContinue() {
    if (_formKey.currentState!.validate()) {
      final currentCompletion = _profile.completion ?? ProfileCompletion();
      
      final updatedCompletion = currentCompletion.copyWith(
        religion: _religion,
        ethnicity: _ethnicity,
        tribe: _tribe,
        totem: _totem,
      );

      final updatedProfile = _profile.copyWith(completion: updatedCompletion);
      widget.onCompleted(updatedProfile);
      widget.onNext();
    }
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
          width: MediaQuery.of(context).size.width * 0.5,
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
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header with progress
              _buildHeader(context, isDarkMode),
              
              // Progress indicator
              _buildProgressIndicator(isDarkMode),
              
              // Scrollable content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionHeader(
                          icon: Icons.person,
                          title: 'Basic Information',
                          subtitle: 'Tell us more about yourself',
                          isDarkMode: isDarkMode,
                        ),
                        
                        _buildTextField(
                          label: 'Bio',
                          initialValue: _profile.bio,
                          onChanged: (value) => _profile = _profile.copyWith(bio: value),
                          maxLines: 3,
                          isDarkMode: isDarkMode,
                        ).animate(delay: 200.ms).fadeIn(duration: 500.ms).slideX(begin: -0.5, end: 0),
                        
                        _buildDropdown(
                          label: 'Religion',
                          value: _religion,
                          items: const ['Christian', 'Muslim', 'Traditional', 'Other'],
                          onChanged: (value) => setState(() => _religion = value),
                          isDarkMode: isDarkMode,
                        ).animate(delay: 400.ms).fadeIn(duration: 500.ms).slideX(begin: -0.5, end: 0),
                        
                        _buildTextField(
                          label: 'Ethnicity',
                          initialValue: _ethnicity,
                          onChanged: (value) => setState(() => _ethnicity = value),
                          isDarkMode: isDarkMode,
                        ).animate(delay: 600.ms).fadeIn(duration: 500.ms).slideX(begin: -0.5, end: 0),
                        
                        _buildTextField(
                          label: 'Tribe',
                          initialValue: _tribe,
                          onChanged: (value) => setState(() => _tribe = value),
                          isDarkMode: isDarkMode,
                        ).animate(delay: 800.ms).fadeIn(duration: 500.ms).slideX(begin: -0.5, end: 0),
                        
                        _buildTextField(
                          label: 'Totem',
                          initialValue: _totem,
                          onChanged: (value) => setState(() => _totem = value),
                          isDarkMode: isDarkMode,
                        ).animate(delay: 1000.ms).fadeIn(duration: 500.ms).slideX(begin: -0.5, end: 0),
                        
                        const SizedBox(height: 40),
                        _buildNavigationButtons(isDarkMode),
                      ],
                    ),
                  ),
                ),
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
            'Basic Information',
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

  Widget _buildTextField({
    required String label,
    required String? initialValue,
    required Function(String) onChanged,
    required bool isDarkMode,
    int maxLines = 1,
  }) {
    final labelColor = isDarkMode ? Colors.white70 : Colors.black54;
    final textColor = isDarkMode ? Colors.white : Colors.black;
    final borderColor = isDarkMode ? Colors.white.withOpacity(0.3) : Colors.grey.withOpacity(0.5);
    final focusedBorderColor = isDarkMode ? AppColors.primary : AppTheme.light.colorScheme.primary;
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        initialValue: initialValue,
        onChanged: onChanged,
        maxLines: maxLines,
        style: TextStyle(color: textColor),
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
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        ),
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required String? value,
    required List<String> items,
    required Function(String?) onChanged,
    required bool isDarkMode,
  }) {
    final labelColor = isDarkMode ? Colors.white70 : Colors.black54;
    final textColor = isDarkMode ? Colors.white : Colors.black;
    final borderColor = isDarkMode ? Colors.white.withOpacity(0.3) : Colors.grey.withOpacity(0.5);
    final focusedBorderColor = isDarkMode ? AppColors.primary : AppTheme.light.colorScheme.primary;
    final iconColor = isDarkMode ? Colors.white70 : Colors.black54;
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: DropdownButtonFormField<String>(
        value: value,
        onChanged: onChanged,
        items: items.map((item) {
          return DropdownMenuItem(
            value: item,
            child: Text(
              item, 
              style: TextStyle(color: Colors.black),
            ),
          );
        }).toList(),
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
                Text(widget.currentStep == widget.totalSteps ? 'Complete Profile' : 'Continue'),
                const SizedBox(width: 8),
                const Icon(Icons.arrow_forward, size: 16),
              ],
            ),
          ),
        ),
      ],
    );
  }
}