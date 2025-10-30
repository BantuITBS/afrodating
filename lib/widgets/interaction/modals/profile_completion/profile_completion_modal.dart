import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'package:afrodating_flutter/models/profile.dart';
import 'package:afrodating_flutter/core/constants/app_theme.dart';
import 'package:afrodating_flutter/core/constants/colors.dart';
import 'sections/basic_info_modal.dart';
import 'sections/physical_attributes_modal.dart';
import 'sections/cultural_background_modal.dart';
import 'sections/preferences_modal.dart';
import 'sections/consent_modal.dart';

class ProfileCompletionModal extends ConsumerStatefulWidget {
  final Profile initialProfile;
  final Function(Profile) onProfileCompleted;
  final VoidCallback onClose;

  const ProfileCompletionModal({
    super.key,
    required this.initialProfile,
    required this.onProfileCompleted,
    required this.onClose,
  });

  @override
  ConsumerState<ProfileCompletionModal> createState() => _ProfileCompletionModalState();
}

class _ProfileCompletionModalState extends ConsumerState<ProfileCompletionModal> with SingleTickerProviderStateMixin {
  late Profile _currentProfile;
  late ProfileCompletionTracker _completionTracker;
  late AnimationController _glowController;
  
  final List<ProfileSection> _sections = [
    ProfileSection(
      id: 'basic_info',
      title: 'Basic Information',
      subtitle: 'Tell us about yourself',
      icon: Icons.person_outline_rounded,
      gradient: const LinearGradient(
        colors: [Color(0xFF8A6DA8), Color(0xFF6B4D8B)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      completionCriteria: (profile) => 
          profile.bio?.isNotEmpty == true &&
          profile.completion?.religion?.isNotEmpty == true &&
          profile.completion?.ethnicity?.isNotEmpty == true,
    ),
    ProfileSection(
      id: 'physical_attributes',
      title: 'Physical Attributes',
      subtitle: 'Describe your appearance',
      icon: Icons.fitness_center_rounded,
      gradient: const LinearGradient(
        colors: [Color(0xFF7EB3B8), Color(0xFF5D8F94)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      completionCriteria: (profile) =>
          profile.completion?.bodyType?.isNotEmpty == true &&
          profile.completion?.complexion?.isNotEmpty == true &&
          profile.completion?.attractiveness != null,
    ),
    ProfileSection(
      id: 'cultural_background',
      title: 'Cultural Background',
      subtitle: 'Share your heritage',
      icon: Icons.public_rounded,
      gradient: const LinearGradient(
        colors: [Color(0xFFD4A574), Color(0xFFB58A5A)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      completionCriteria: (profile) =>
          profile.completion?.tribe?.isNotEmpty == true &&
          profile.completion?.totem?.isNotEmpty == true,
    ),
    ProfileSection(
      id: 'preferences',
      title: 'Preferences & Goals',
      subtitle: 'What you\'re looking for',
      icon: Icons.favorite_rounded,
      gradient: const LinearGradient(
        colors: [Color(0xFFE68BB8), Color(0xFFC56A97)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      completionCriteria: (profile) {
        final completion = profile.completion;
        
        bool hasSexualOrientation() {
          final orientations = ['Heterosexual', 'Homosexual', 'Bisexual', 'Pansexual', 'Asexual'];
          return (completion?.sexualPreferences ?? []).any((pref) => orientations.contains(pref));
        }

        bool hasPreferredRole() {
          final roles = ['Dominant', 'Submissive', 'Switch', 'Vanilla'];
          return (completion?.preferredSexualPreferences ?? []).any((pref) => roles.contains(pref));
        }

        bool hasKinks() {
          final kinksList = [
            'Bondage', 'Role Play', 'Sensual Massage', 'Light Spanking', 'Sensory Play',
            'Power Exchange', 'Erotic Photography', 'Tantric Practices', 'Edging', 'Voyeurism'
          ];
          return (completion?.sexualPreferences ?? []).any((pref) => kinksList.contains(pref));
        }

        return completion?.relationshipGoal?.isNotEmpty == true &&
               (completion?.preferredTribes?.isNotEmpty == true ||
                completion?.preferredDistance != null) &&
               hasSexualOrientation() &&
               hasPreferredRole() &&
               hasKinks();
      },
    ),
    ProfileSection(
      id: 'consent',
      title: 'Consent & Agreements',
      subtitle: 'Review and accept terms',
      icon: Icons.verified_user_rounded,
      gradient: const LinearGradient(
        colors: [Color(0xFF9D7FC2), Color(0xFF7D5FA2)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      completionCriteria: (profile) {
        return profile.completion?.consentGiven == true;
      },
    ),
  ];

  @override
  void initState() {
    super.initState();
    _currentProfile = widget.initialProfile;
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
    _updateCompletionTracker();
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  void _updateCompletionTracker() {
    final completedSections = <String, bool>{};
    for (final section in _sections) {
      completedSections[section.id] = section.completionCriteria(_currentProfile);
    }
    
    _completionTracker = ProfileCompletionTracker(
      completedSections: completedSections,
      totalSections: _sections.length,
    );
  }

  void _onSectionCompleted(Profile updatedProfile) {
    setState(() {
      _currentProfile = updatedProfile;
      _updateCompletionTracker();
    });
    
    if (_completionTracker.completedCount == _sections.length) {
      widget.onProfileCompleted(_currentProfile);
      widget.onClose();
      _showCompletionSuccess();
    }
  }

  void _showCompletionSuccess() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.celebration_rounded, color: Colors.white),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'Profile completed successfully! 🎉',
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _openSectionModal(ProfileSection section, int stepIndex) {
    final modalProps = {
      'profile': _currentProfile,
      'onCompleted': _onSectionCompleted,
      'onNext': () => _openNextSection(stepIndex),
      'onBack': () => _openPreviousSection(stepIndex),
      'currentStep': stepIndex + 1,
      'totalSteps': _sections.length,
    };

    switch (section.id) {
      case 'basic_info':
        showDialog(
          context: context,
          builder: (context) => BasicInfoModal(
            profile: modalProps['profile'] as Profile,
            onCompleted: modalProps['onCompleted'] as Function(Profile),
            onNext: modalProps['onNext'] as VoidCallback,
            onBack: modalProps['onBack'] as VoidCallback,
            currentStep: modalProps['currentStep'] as int,
            totalSteps: modalProps['totalSteps'] as int,
          ),
        );
        break;
      case 'physical_attributes':
        showDialog(
          context: context,
          builder: (context) => PhysicalAttributesModal(
            profile: modalProps['profile'] as Profile,
            onCompleted: modalProps['onCompleted'] as Function(Profile),
            onNext: modalProps['onNext'] as VoidCallback,
            onBack: modalProps['onBack'] as VoidCallback,
            currentStep: modalProps['currentStep'] as int,
            totalSteps: modalProps['totalSteps'] as int,
          ),
        );
        break;
      case 'cultural_background':
        showDialog(
          context: context,
          builder: (context) => CulturalBackgroundModal(
            profile: modalProps['profile'] as Profile,
            onCompleted: modalProps['onCompleted'] as Function(Profile),
            onNext: modalProps['onNext'] as VoidCallback,
            onBack: modalProps['onBack'] as VoidCallback,
            currentStep: modalProps['currentStep'] as int,
            totalSteps: modalProps['totalSteps'] as int,
          ),
        );
        break;
      case 'preferences':
        showDialog(
          context: context,
          builder: (context) => PreferencesModal(
            profile: modalProps['profile'] as Profile,
            onCompleted: modalProps['onCompleted'] as Function(Profile),
            onNext: modalProps['onNext'] as VoidCallback,
            onBack: modalProps['onBack'] as VoidCallback,
            currentStep: modalProps['currentStep'] as int,
            totalSteps: modalProps['totalSteps'] as int,
          ),
        );
        break;
      case 'consent':
        showDialog(
          context: context,
          builder: (context) => ConsentModal(
            profile: modalProps['profile'] as Profile,
            onCompleted: modalProps['onCompleted'] as Function(Profile),
            onNext: modalProps['onNext'] as VoidCallback,
            onBack: modalProps['onBack'] as VoidCallback,
            currentStep: modalProps['currentStep'] as int,
            totalSteps: modalProps['totalSteps'] as int,
          ),
        );
        break;
    }
  }

  void _openNextSection(int currentIndex) {
    if (currentIndex < _sections.length - 1) {
      _openSectionModal(_sections[currentIndex + 1], currentIndex + 1);
    } else {
      // All sections completed
      Navigator.of(context).pop();
      _completeProfileNow();
    }
  }

  void _openPreviousSection(int currentIndex) {
    if (currentIndex > 0) {
      _openSectionModal(_sections[currentIndex - 1], currentIndex - 1);
    }
  }

  void _completeProfileNow() {
    widget.onProfileCompleted(_currentProfile);
    widget.onClose();
    _showCompletionSuccess();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    
    return Container(
      width: MediaQuery.of(context).size.width * 0.45,
      height: MediaQuery.of(context).size.height * 0.9,
      margin: const EdgeInsets.only(left: 20, top: 40, bottom: 40),
      decoration: BoxDecoration(
        color: isDarkMode ? AppTheme.dark.scaffoldBackgroundColor : AppTheme.light.scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDarkMode ? AppColors.divider : AppColors.neutralGrey.withOpacity(0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDarkMode ? 0.8 : 0.2),
            blurRadius: 40,
            spreadRadius: 5,
            offset: const Offset(10, 10),
          ),
          if (isDarkMode)
            BoxShadow(
              color: AppColors.primary.withOpacity(0.3),
              blurRadius: 20,
              spreadRadius: 2,
              offset: const Offset(-2, -2),
            ),
        ],
      ),
      child: Column(
        children: [
          // Extended Header with Progress and Message
          _buildExtendedHeader(isDarkMode),
          
          // Sections Grid (70% of modal space)
          _buildSectionsGrid(isDarkMode),
          
          // Bottom Action Buttons
          _buildBottomActions(isDarkMode),
        ],
      ),
    ).animate()
      .scaleXY(
        duration: 500.ms,
        curve: Curves.easeOutBack,
        begin: 0.9,
      )
      .fadeIn(duration: 400.ms);
  }

  Widget _buildExtendedHeader(bool isDarkMode) {
    final textColor = isDarkMode ? AppColors.textWhite : AppTheme.light.colorScheme.onBackground;
    final secondaryTextColor = isDarkMode ? AppColors.textLight : AppTheme.light.colorScheme.onBackground;
    
    return Container(
      height: MediaQuery.of(context).size.height * 0.9 * 0.3, // 30% of modal height
      child: Column(
        children: [
          // Main Header
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: AppColors.premiumGradient,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: AppColors.premiumGradient,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.4),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.person_rounded,
                        color: AppColors.textWhite,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Complete Your Profile',
                          style: TextStyle(
                            fontSize: 18,
                            color: AppColors.textWhite,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Find your perfect African match',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textLight,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        Colors.black.withOpacity(0.3),
                        Colors.black.withOpacity(0.1),
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 10,
                        offset: const Offset(2, 2),
                      ),
                    ],
                  ),
                  child: IconButton(
                    icon: Icon(Icons.close_rounded, color: AppColors.textWhite),
                    onPressed: widget.onClose,
                    style: IconButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.all(8),
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Progress and Message Section
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: isDarkMode ? AppColors.divider : AppColors.neutralGrey.withOpacity(0.3),
                    width: 1,
                  ),
                ),
              ),
              child: Row(
                children: [
                  // Circular Progress
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 80,
                        height: 80,
                        child: CircularProgressIndicator(
                          value: _completionTracker.completionPercentage,
                          backgroundColor: isDarkMode ? AppColors.divider : AppColors.neutralGrey.withOpacity(0.3),
                          color: AppColors.primary,
                          strokeWidth: 6,
                        ),
                      ),
                      AnimatedBuilder(
                        animation: _glowController,
                        builder: (context, child) {
                          return Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                colors: [
                                  AppColors.primary.withOpacity(0.8),
                                  AppColors.secondary.withOpacity(0.4),
                                ],
                                stops: const [0.3, 1.0],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primary.withOpacity(_glowController.value * 0.5),
                                  blurRadius: 10,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    '${(_completionTracker.completionPercentage * 100).round()}%',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textWhite,
                                    ),
                                  ),
                                  Text(
                                    'Complete',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.textLight,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  
                  const SizedBox(width: 20),
                  
                  // Progress Text and Message
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${_completionTracker.completedCount} of ${_sections.length} sections completed',
                          style: TextStyle(
                            color: secondaryTextColor,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isDarkMode ? AppColors.textWhite.withOpacity(0.05) : AppColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isDarkMode ? AppColors.divider : AppColors.primary.withOpacity(0.2),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Better Profile = Better Matching',
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'The more complete your profile is, the better your chances of being matched to your African flame.',
                                style: TextStyle(
                                  color: secondaryTextColor,
                                  fontSize: 11,
                                  height: 1.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionsGrid(bool isDarkMode) {
    final textColor = isDarkMode ? AppColors.textWhite : AppTheme.light.colorScheme.onBackground;
    final secondaryTextColor = isDarkMode ? AppColors.textLight : AppTheme.light.colorScheme.onBackground;
    
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.6,
          ),
          itemCount: _sections.length,
          itemBuilder: (context, index) {
            final section = _sections[index];
            final isCompleted = _completionTracker.completedSections[section.id] == true;
            
            return _buildSectionGridItem(section, index, isCompleted, isDarkMode);
          },
        ),
      ),
    );
  }

  Widget _buildSectionGridItem(ProfileSection section, int stepIndex, bool isCompleted, bool isDarkMode) {
    final textColor = isDarkMode ? AppColors.textWhite : AppTheme.light.colorScheme.onBackground;
    final secondaryTextColor = isDarkMode ? AppColors.textLight : AppTheme.light.colorScheme.onBackground;
    
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _openSectionModal(section, stepIndex),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: isCompleted
                ? LinearGradient(
                    colors: [
                      section.gradient.colors.first.withOpacity(0.2),
                      section.gradient.colors.last.withOpacity(0.1),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : LinearGradient(
                    colors: [
                      (isDarkMode ? AppColors.textWhite : AppColors.backgroundBlack).withOpacity(0.03),
                      (isDarkMode ? AppColors.textWhite : AppColors.backgroundBlack).withOpacity(0.01),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isCompleted
                  ? section.gradient.colors.first.withOpacity(0.4)
                  : (isDarkMode ? AppColors.divider : AppColors.neutralGrey).withOpacity(0.2),
              width: isCompleted ? 2 : 1,
            ),
            boxShadow: [
              if (isCompleted)
                BoxShadow(
                  color: section.gradient.colors.first.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              BoxShadow(
                color: Colors.black.withOpacity(isDarkMode ? 0.2 : 0.05),
                blurRadius: 5,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      gradient: section.gradient,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: section.gradient.colors.first.withOpacity(0.4),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(
                      section.icon,
                      color: AppColors.textWhite,
                      size: 16,
                    ),
                  ),
                  if (isCompleted)
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AppColors.success,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.check_rounded, color: AppColors.textWhite, size: 12),
                    )
                ],
              ),
              const SizedBox(height: 8),
              Text(
                section.title,
                style: TextStyle(
                  color: textColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  decoration: isCompleted ? TextDecoration.lineThrough : null,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                section.subtitle,
                style: TextStyle(
                  color: secondaryTextColor,
                  fontSize: 11,
                  decoration: isCompleted ? TextDecoration.lineThrough : null,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: isCompleted ? AppColors.success : null,
                  gradient: isCompleted ? null : section.gradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  isCompleted ? 'Completed' : 'Start',
                  style: TextStyle(
                    color: AppColors.textWhite,
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomActions(bool isDarkMode) {
    final allCompleted = _completionTracker.completedCount == _sections.length;
    final textColor = isDarkMode ? AppColors.textWhite : AppTheme.light.colorScheme.onBackground;
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: isDarkMode ? AppColors.textWhite.withOpacity(0.05) : AppColors.neutralGrey.withOpacity(0.1),
                border: Border.all(
                  color: isDarkMode ? AppColors.divider : AppColors.neutralGrey.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: widget.onClose,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Center(
                      child: Text(
                        'Complete Later',
                        style: TextStyle(
                          color: textColor,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: allCompleted
                    ? AppColors.premiumGradient
                    : LinearGradient(
                        colors: [
                          (isDarkMode ? AppColors.textWhite : AppColors.neutralGrey).withOpacity(0.2),
                          (isDarkMode ? AppColors.textWhite : AppColors.neutralGrey).withOpacity(0.1),
                        ],
                      ),
                boxShadow: allCompleted
                    ? [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.4),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : null,
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: allCompleted ? _completeProfileNow : null,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            allCompleted ? 'Finish Profile' : 'Complete All',
                            style: TextStyle(
                              color: allCompleted ? AppColors.textWhite : textColor,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (allCompleted) ...[
                            const SizedBox(width: 6),
                            Icon(Icons.celebration_rounded, size: 16, color: AppColors.textWhite),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Supporting Classes (unchanged)
class ProfileCompletionTracker {
  final Map<String, bool> completedSections;
  final int totalSections;
  
  ProfileCompletionTracker({
    required this.completedSections,
    required this.totalSections,
  });
  
  int get completedCount => completedSections.values.where((v) => v).length;
  double get completionPercentage => completedCount / totalSections;
  String get completionText => '$completedCount of $totalSections sections mastered';
  
  ProfileCompletionTracker markSectionCompleted(String section, bool completed) {
    return ProfileCompletionTracker(
      completedSections: {...completedSections, section: completed},
      totalSections: totalSections,
    );
  }
}

class ProfileSection {
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final Gradient gradient;
  final bool Function(Profile) completionCriteria;

  ProfileSection({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradient,
    required this.completionCriteria,
  });
}