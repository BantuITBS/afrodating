import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'package:afrodating_flutter/models/profile.dart';
import 'package:afrodating_flutter/core/constants/app_theme.dart';
import 'package:afrodating_flutter/core/constants/colors.dart';

class ConsentModal extends ConsumerStatefulWidget {
  final Profile profile;
  final Function(Profile) onCompleted;
  final VoidCallback onNext;
  final VoidCallback onBack;
  final int currentStep;
  final int totalSteps;

  const ConsentModal({
    super.key,
    required this.profile,
    required this.onCompleted,
    required this.onNext,
    required this.onBack,
    required this.currentStep,
    required this.totalSteps,
  });

  @override
  ConsumerState<ConsentModal> createState() => _ConsentModalState();
}

class _ConsentModalState extends ConsumerState<ConsentModal> {
  bool _consentAIScraping = false;
  bool _consentProfileVerification = false;
  bool _consentLegalCompliance = false;

  void _saveAndContinue() {
    if (_consentAIScraping && _consentProfileVerification && _consentLegalCompliance) {
      final currentCompletion = widget.profile.completion ?? ProfileCompletion();
      final updatedCompletion = currentCompletion.copyWith(
        consentGiven: true,
        consentTimestamp: DateTime.now(),
      );
      final updatedProfile = widget.profile.copyWith(completion: updatedCompletion);
      
      widget.onCompleted(updatedProfile);
      widget.onNext();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please accept all consents to continue'),
          backgroundColor: AppColors.accentRed,
        ),
      );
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
                  child: Column(
                    children: [
                      _buildSectionHeader(
                        icon: Icons.security,
                        title: 'Consent & Agreements',
                        subtitle: 'Please review and accept our terms',
                        isDarkMode: isDarkMode,
                      ),
                      
                      _buildConsentCard(
                        title: 'AI Internet Scraping Consent',
                        content: 'I consent to AI-powered profile verification and safety monitoring.',
                        value: _consentAIScraping,
                        onChanged: (value) => setState(() => _consentAIScraping = value),
                        isDarkMode: isDarkMode,
                      ).animate(delay: 200.ms).fadeIn(duration: 500.ms).slideX(begin: -0.5, end: 0),
                      
                      const SizedBox(height: 16),
                      _buildConsentCard(
                        title: 'Profile Verification Consent',
                        content: 'I consent to profile verification and safety measures.',
                        value: _consentProfileVerification,
                        onChanged: (value) => setState(() => _consentProfileVerification = value),
                        isDarkMode: isDarkMode,
                      ).animate(delay: 400.ms).fadeIn(duration: 500.ms).slideX(begin: -0.5, end: 0),
                      
                      const SizedBox(height: 16),
                      _buildConsentCard(
                        title: 'Legal Compliance Consent',
                        content: 'I acknowledge legal compliance and law enforcement cooperation.',
                        value: _consentLegalCompliance,
                        onChanged: (value) => setState(() => _consentLegalCompliance = value),
                        isDarkMode: isDarkMode,
                      ).animate(delay: 600.ms).fadeIn(duration: 500.ms).slideX(begin: -0.5, end: 0),
                      
                      const SizedBox(height: 40),
                      _buildNavigationButtons(isDarkMode),
                    ],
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
            'Consent & Agreements',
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

  Widget _buildConsentCard({
    required String title,
    required String content,
    required bool value,
    required Function(bool) onChanged,
    required bool isDarkMode,
  }) {
    final backgroundColor = isDarkMode ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.03);
    final borderColor = isDarkMode ? AppColors.primary.withOpacity(0.3) : AppTheme.light.colorScheme.primary.withOpacity(0.3);
    final titleColor = isDarkMode ? Colors.white : Colors.black87;
    final contentColor = isDarkMode ? Colors.white70 : Colors.black54;
    final checkColor = isDarkMode ? AppColors.primary : AppTheme.light.colorScheme.primary;
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Checkbox(
            value: value,
            onChanged: (newValue) => onChanged(newValue ?? false),
            activeColor: checkColor,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: titleColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  content,
                  style: TextStyle(color: contentColor, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationButtons(bool isDarkMode) {
    final buttonColor = isDarkMode ? AppColors.primary : AppTheme.light.colorScheme.primary;
    final allAccepted = _consentAIScraping && _consentProfileVerification && _consentLegalCompliance;
    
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
            onPressed: allAccepted ? _saveAndContinue : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: allAccepted ? buttonColor : buttonColor.withOpacity(0.5),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(widget.currentStep == widget.totalSteps ? 'Complete Profile' : 'Accept All & Continue'),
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