// lib/screens/interaction/interaction_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../providers/interaction_provider.dart';
import '../../../providers/premium_status_provider.dart';
import '../../../providers/theme_provider.dart';
import '../../../providers/profile_completion_provider.dart';
import '../../../models/profile.dart';
import '../../../models/payment_models.dart';
import '../../../widgets/interaction/profile_card_widget.dart';
import '../../../widgets/interaction/modals/filters_panel.dart';
import '../../../widgets/interaction/modals/chat_modal.dart';
import '../../../widgets/interaction/modals/notifications_modal.dart';
import '../../../widgets/interaction/modals/profile_completion/profile_completion_modal.dart';
import '../../../widgets/interaction/modals/payment_modal.dart';
import '../../../services/payment/payment_modal.dart' as payment_processing;
import '../../../services/analytics/analytics_service.dart';
import '../../../widgets/interaction/modals/profile_detail_modal.dart';
import '../../../widgets/interaction/modals/settings_modal.dart';
import '../../../core/constants/app_theme.dart';
import '../../../core/constants/colors.dart';

class InteractionPage extends ConsumerStatefulWidget {
  const InteractionPage({super.key});

  @override
  ConsumerState<InteractionPage> createState() => _InteractionPageState();
}

class _InteractionPageState extends ConsumerState<InteractionPage> {
  final AnalyticsService _analytics = AnalyticsService();
  bool _isGridView = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(interactionProvider.notifier).loadProfiles();
      _syncPremiumStatus();
      _analytics.trackScreenView('interaction_page');
    });
  }

  void _syncPremiumStatus() {
    final interactionState = ref.read(interactionProvider);
    final currentUser = interactionState.currentUserProfile;
    if (currentUser != null) {
      final premiumNotifier = ref.read(premiumStatusProvider.notifier);
      final membershipLevel = _getMembershipLevelFromString(currentUser.membershipLevel);
      premiumNotifier.setLevel(membershipLevel);
    }
  }

  MembershipLevel _getMembershipLevelFromString(String level) {
    switch (level.toLowerCase()) {
      case 'platinum':
        return MembershipLevel.platinum;
      case 'gold':
        return MembershipLevel.gold;
      case 'free':
      default:
        return MembershipLevel.free;
    }
  }

  @override
  Widget build(BuildContext context) {
    final interactionState = ref.watch(interactionProvider);
    final profileCompletionState = ref.watch(profileCompletionProvider);
    final premium = ref.watch(premiumStatusProvider);
    final themeNotifier = ref.watch(themeProvider);
    final isDarkMode = themeNotifier.isDarkMode;
    final profiles = interactionState.profiles;
    final currentUser = interactionState.currentUserProfile;

    // Sync premium status when current user changes
    if (currentUser != null) {
      final currentMembershipLevel = _getMembershipLevelFromString(currentUser.membershipLevel);
      if (currentMembershipLevel != premium.level) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          ref.read(premiumStatusProvider.notifier).setLevel(currentMembershipLevel);
        });
      }
    }

    return Scaffold(
      // UPDATED: Use AppTheme colors
      backgroundColor: isDarkMode 
          ? AppTheme.dark.scaffoldBackgroundColor 
          : AppTheme.light.scaffoldBackgroundColor,
      body: Container(
        decoration: isDarkMode 
            ? const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFE52D71), Color(0xFF2C003E)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              )
            : BoxDecoration(
                color: AppTheme.light.colorScheme.background,
              ),
        child: Stack(
          children: [
            Column(
              children: [
                _buildHeader(context, premium, currentUser, profileCompletionState, isDarkMode),
                Expanded(
                  child: _buildMainContent(profiles, premium, interactionState, isDarkMode),
                ),
              ],
            ),
            
            // Modal stacking with proper positioning
            _buildModalStack(context, interactionState, profileCompletionState, themeNotifier),
          ],
        ),
      ),
    );
  }

  // Modal stacking system - UPDATED: Added settings modal
  Widget _buildModalStack(BuildContext context, InteractionProvider interactionState, ProfileCompletionProvider profileCompletionState, ThemeProvider theme) {
    return Stack(
      children: [
        // Profile Detail Modal (50% width, right aligned)
        if (interactionState.activeModal == InteractionModal.profileDetail)
          _buildProfileDetailModal(interactionState),

        // Payment Processing Modal (40% width, right aligned)
        if (interactionState.activeModal == InteractionModal.paymentProcessing)
          _buildPaymentProcessingModal(interactionState),

        // Payment Wall Modal (regular payment modal)
        if (interactionState.activeModal == InteractionModal.payment)
          _buildPaymentModal(interactionState),

        // Chat Modal (50% width, right aligned) - UPDATED: Added onClose
        if (interactionState.activeModal == InteractionModal.chat)
          _buildChatModal(interactionState),

        // Settings Modal (35% width, right aligned) - UPDATED: width and added onClose
        if (interactionState.activeModal == InteractionModal.settings)
          _buildSettingsModal(interactionState, theme),

        // Other modals (centered overlays)
        if (interactionState.activeModal == InteractionModal.filters ||
            interactionState.activeModal == InteractionModal.notifications)
          _buildCenteredModalOverlay(context, interactionState),

        // Profile Completion Modal (separate overlay)
        if (profileCompletionState.isProfileCompletionModalOpen)
          _buildProfileCompletionOverlay(context, profileCompletionState),
      ],
    );
  }

  // Profile Detail Modal (50% width, right aligned)
  Widget _buildProfileDetailModal(InteractionProvider interactionState) {
    final profile = interactionState.currentProfile;
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        width: MediaQuery.of(context).size.width * 0.5,
        height: MediaQuery.of(context).size.height,
        child: ProfileDetailModal(
          profile: profile ?? Profile.empty(),
        ),
      ),
    );
  }

  // Payment Processing Modal (40% width, right aligned)
  Widget _buildPaymentProcessingModal(InteractionProvider interactionState) {
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        width: MediaQuery.of(context).size.width * 0.4,
        height: MediaQuery.of(context).size.height,
        child: payment_processing.PaymentModal(
          feature: interactionState.paymentFeature ?? 'Premium Features',
          requiredLevel: interactionState.paymentRequiredLevel ?? MembershipLevel.gold,
          selectedPeriod: interactionState.paymentSelectedPeriod ?? PaymentPeriod.monthly,
        ),
      ),
    );
  }

  // Chat Modal (50% width, right aligned) - UPDATED: Added onClose parameter
  Widget _buildChatModal(InteractionProvider interactionState) {
    final profile = interactionState.currentProfile;
    final interactionNotifier = ref.read(interactionProvider.notifier);
    
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        width: MediaQuery.of(context).size.width * 0.5,
        height: MediaQuery.of(context).size.height,
        child: ChatModal(
          profile: profile ?? Profile.empty(),
          onPaymentRequired: () {
            interactionNotifier.openPaymentWallModal(
              feature: 'Unlimited Messaging',
              requiredLevel: MembershipLevel.gold,
            );
          },
          onClose: () => interactionNotifier.closeModal(), // ADDED: onClose callback
        ),
      ),
    );
  }

  // Settings Modal (35% width, right aligned) - UPDATED: width and added onClose
  Widget _buildSettingsModal(InteractionProvider interactionState, ThemeProvider theme) {
    final interactionNotifier = ref.read(interactionProvider.notifier);
    
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        width: MediaQuery.of(context).size.width * 0.35, // REDUCED: 35% width
        height: MediaQuery.of(context).size.height,
        child: SettingsModal(
          currentSettings: interactionState.geolocationSettings,
          onSettingsUpdated: (newSettings) {
            ref.read(interactionProvider.notifier).updateGeolocationSettings(newSettings);
          },
          theme: theme,
          onClose: () => interactionNotifier.closeModal(), // ADDED: onClose callback
        ),
      ),
    );
  }

  // Payment Wall Modal
  Widget _buildPaymentModal(InteractionProvider interactionState) {
    return GestureDetector(
      onTap: () => ref.read(interactionProvider.notifier).closeModal(),
      child: Container(
        color: Colors.black.withOpacity(0.85),
        child: Center(
          child: GestureDetector(
            onTap: () {},
            child: PaymentModal(
              feature: _getRequiredFeature(interactionState),
              requiredLevel: _getRequiredMembershipLevel(ref.read(premiumStatusProvider).level, interactionState),
            ),
          ),
        ),
      ),
    );
  }

  // Centered modal overlay for other modals
  Widget _buildCenteredModalOverlay(BuildContext context, InteractionProvider interactionState) {
    final interactionNotifier = ref.read(interactionProvider.notifier);

    return GestureDetector(
      onTap: () => interactionNotifier.closeModal(),
      child: Container(
        color: Colors.black.withOpacity(0.85),
        child: Center(
          child: GestureDetector(
            onTap: () {},
            child: _buildCenteredModalContent(interactionState),
          ),
        ),
      ),
    );
  }

  Widget _buildCenteredModalContent(InteractionProvider interactionState) {
    switch (interactionState.activeModal) {
      case InteractionModal.filters:
        return const FiltersPanel();
      case InteractionModal.notifications:
        return NotificationsModal();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildProfileCompletionOverlay(BuildContext context, ProfileCompletionProvider profileCompletionState) {
    final profileCompletionNotifier = ref.read(profileCompletionProvider.notifier);

    return GestureDetector(
      onTap: () => profileCompletionNotifier.closeProfileCompletionModal(),
      child: Container(
        color: Colors.black.withOpacity(0.85),
        child: Center(
          child: GestureDetector(
            onTap: () {},
            child: ProfileCompletionModal(
              initialProfile: profileCompletionState.currentUserProfile ?? Profile.empty(),
              onProfileCompleted: (completedProfile) {
                _handleProfileCompletion(completedProfile);
              },
              onClose: () => profileCompletionNotifier.closeProfileCompletionModal(),
            ),
          ),
        ),
      ),
    );
  }

  // UPDATED: Use new theme system
  Widget _buildHeader(BuildContext context, PremiumStatusProvider premium, Profile? currentUser, ProfileCompletionProvider profileCompletionState, bool isDarkMode) {
    final themeNotifier = ref.read(themeProvider.notifier);
    final interactionNotifier = ref.read(interactionProvider.notifier);
    final profileCompletionNotifier = ref.read(profileCompletionProvider.notifier);

    final currentUserMembershipLevel = currentUser != null 
        ? _getMembershipLevelFromString(currentUser.membershipLevel)
        : MembershipLevel.free;

    // UPDATED: Use AppTheme and AppColors for consistent theming
    final textColor = isDarkMode ? Colors.white : AppTheme.light.textTheme.bodyLarge!.color!;
    final iconColor = isDarkMode ? Colors.white : AppTheme.light.iconTheme.color!;

    return Container(
      padding: const EdgeInsets.only(top: 28, left: 16, right: 16, bottom: 16),
      decoration: BoxDecoration(
        color: Colors.transparent,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Profile section (non-clickable)
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isDarkMode ? Colors.white.withOpacity(0.1) : AppTheme.light.colorScheme.primary.withOpacity(0.7),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Stack(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundImage: currentUser?.profilePicture != null
                              ? AssetImage(currentUser!.profilePicture!)
                              : const AssetImage('assets/images/default_avatar.png') as ImageProvider,
                        ),
                        if (profileCompletionState.showCompletionIndicator)
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              width: 16,
                              height: 16,
                              decoration: BoxDecoration(
                                color: Colors.orange,
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 2),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          currentUser?.username ?? 'Loading...',
                          style: TextStyle(
                            color: textColor,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Row(
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: _getMembershipLevelColor(currentUserMembershipLevel),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              _getMembershipLevelName(currentUserMembershipLevel),
                              style: TextStyle(
                                color: textColor.withOpacity(0.8),
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Spacer(),
              
              // Right toolbar icons - UPDATED: Added settings button
              Row(
                children: [
                  // Theme toggle
                  Tooltip(
                    message: 'Toggle Theme',
                    child: IconButton(
                      icon: Icon(Icons.color_lens, color: iconColor, size: 22),
                      onPressed: () {
                        _analytics.trackUserAction(actionType: 'theme_change', target: 'theme_toggle');
                        themeNotifier.toggleTheme();
                      },
                    ),
                  ),
                  
                  // Settings button - NEW
                  Tooltip(
                    message: 'Settings',
                    child: IconButton(
                      icon: Icon(Icons.settings, color: iconColor, size: 22),
                      onPressed: () {
                        _analytics.trackUserAction(actionType: 'settings_open', target: 'settings_modal');
                        interactionNotifier.openModal(InteractionModal.settings);
                      },
                    ),
                  ),
                  
                  // Notifications
                  Tooltip(
                    message: 'Notifications',
                    child: IconButton(
                      icon: Stack(
                        children: [
                          Icon(Icons.notifications, color: iconColor, size: 22),
                          Positioned(
                            right: 0,
                            top: 0,
                            child: Container(
                              padding: const EdgeInsets.all(2),
                              decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                              child: const Text('3', style: TextStyle(color: Colors.white, fontSize: 8)),
                            ),
                          ),
                        ],
                      ),
                      onPressed: () {
                        _analytics.trackUserAction(actionType: 'notifications_open', target: 'notifications_modal');
                        interactionNotifier.openModal(InteractionModal.notifications);
                      },
                    ),
                  ),
                  
                  // Profile completion icon (clickable)
                  Tooltip(
                    message: 'Complete Your Profile',
                    child: Stack(
                      children: [
                        IconButton(
                          icon: Icon(Icons.assignment_turned_in, color: iconColor, size: 22),
                          onPressed: () {
                            if (currentUser != null) {
                              _analytics.trackUserAction(actionType: 'profile_completion_click', target: 'completion_modal');
                              profileCompletionNotifier.openProfileCompletionModal(currentUser);
                            }
                          },
                        ),
                        if (profileCompletionState.showCompletionIndicator)
                          Positioned(
                            right: 8,
                            top: 8,
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: Colors.orange,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  
                  // Layout toggle
                  Tooltip(
                    message: _isGridView ? 'Switch to List View' : 'Switch to Grid View',
                    child: IconButton(
                      icon: Icon(_isGridView ? Icons.list : Icons.grid_view, color: iconColor, size: 22),
                      onPressed: () {
                        setState(() => _isGridView = !_isGridView);
                        _analytics.trackUserAction(
                          actionType: 'layout_change',
                          target: _isGridView ? 'grid_view' : 'list_view',
                        );
                      },
                    ),
                  ),
                  
                  // Filters
                  Tooltip(
                    message: 'Filters',
                    child: IconButton(
                      icon: Icon(Icons.filter_list, color: iconColor, size: 22),
                      onPressed: () {
                        _analytics.trackUserAction(actionType: 'filters_open', target: 'filters_modal');
                        interactionNotifier.openModal(InteractionModal.filters);
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
          
          // Search bar and profile count
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: isDarkMode ? Colors.white.withOpacity(0.1) : AppTheme.light.colorScheme.primary.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.search, 
                        color: isDarkMode ? Colors.white54 : AppTheme.light.textTheme.bodyLarge!.color!.withOpacity(0.6), 
                        size: 20
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          style: TextStyle(color: textColor, fontSize: 14),
                          decoration: InputDecoration(
                            hintText: 'Search profiles...',
                            hintStyle: TextStyle(
                              color: isDarkMode ? Colors.white54 : AppTheme.light.textTheme.bodyLarge!.color!.withOpacity(0.6)
                            ),
                            border: InputBorder.none,
                            isDense: true,
                          ),
                          onChanged: (value) => ref.read(interactionProvider.notifier).searchProfiles(value),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: isDarkMode ? Colors.white.withOpacity(0.1) : AppTheme.light.colorScheme.primary.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.people, 
                      color: isDarkMode ? Colors.white54 : AppTheme.light.textTheme.bodyLarge!.color!.withOpacity(0.6), 
                      size: 16
                    ),
                    const SizedBox(width: 4),
                    Text('${ref.watch(interactionProvider).profiles.length}', 
                         style: TextStyle(color: textColor, fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // UPDATED: Use new theme system
  Widget _buildMainContent(List<Profile> profiles, PremiumStatusProvider premium, InteractionProvider interactionState, bool isDarkMode) {
    if (profiles.isEmpty) {
      return const Center(child: CircularProgressIndicator(color: Color(0xFFE52D71)));
    }

    // UPDATED: Use AppTheme for text colors
    final textColor = isDarkMode ? Colors.white : AppTheme.light.textTheme.bodyLarge!.color!;

    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Discover Your Matches',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: textColor, fontFamily: 'PlayfairDisplay'),
              ).animate().fadeIn().slideY(begin: 0.3, duration: 600.ms),
              
              const SizedBox(height: 8),
              Text(
                'Connect with authentic African singles who share your values',
                style: TextStyle(fontSize: 14, color: textColor.withOpacity(0.7), height: 1.4),
              ).animate().fadeIn(delay: 200.ms),
              
              const SizedBox(height: 20),
              Expanded(
                child: _isGridView 
                    ? _buildProfilesGrid(profiles, premium)
                    : _buildProfilesList(profiles, premium),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProfilesGrid(List<Profile> profiles, PremiumStatusProvider premium) {
    final interactionNotifier = ref.read(interactionProvider.notifier);

    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, childAspectRatio: 0.75, crossAxisSpacing: 16, mainAxisSpacing: 16,
      ),
      itemCount: profiles.length,
      itemBuilder: (context, index) {
        final profile = profiles[index];
        return ProfileCardWidget(
          profile: profile,
          onTap: () {
            _analytics.trackUserAction(actionType: 'profile_click', target: profile.id);
            _showProfileDetails(profile);
          },
          onLike: () => _handleReaction('like', profile, interactionNotifier),
          onLove: () => _handleReaction('love', profile, interactionNotifier),
          onHot: () => _handleReaction('hot', profile, interactionNotifier),
          onChat: () => _handleChat(profile, interactionNotifier, premium),
          onVideo: () => _handleVideoCall(profile, interactionNotifier, premium),
        ).animate(delay: (100 * (index % 4)).ms)
         .scale(begin: const Offset(0.9, 0.9), duration: 400.ms)
         .fadeIn(duration: 500.ms);
      },
    );
  }

  Widget _buildProfilesList(List<Profile> profiles, PremiumStatusProvider premium) {
    final interactionNotifier = ref.read(interactionProvider.notifier);

    return ListView.builder(
      itemCount: profiles.length,
      itemBuilder: (context, index) {
        final profile = profiles[index];
        return ProfileCardWidget(
          profile: profile,
          isListView: true,
          onTap: () {
            _analytics.trackUserAction(actionType: 'profile_click', target: profile.id);
            _showProfileDetails(profile);
          },
          onLike: () => _handleReaction('like', profile, interactionNotifier),
          onLove: () => _handleReaction('love', profile, interactionNotifier),
          onHot: () => _handleReaction('hot', profile, interactionNotifier),
          onChat: () => _handleChat(profile, interactionNotifier, premium),
          onVideo: () => _handleVideoCall(profile, interactionNotifier, premium),
        ).animate(delay: (50 * index).ms)
         .slideX(begin: 0.5, duration: 400.ms)
         .fadeIn(duration: 500.ms);
      },
    );
  }

  void _showProfileDetails(Profile profile) {
    final interactionNotifier = ref.read(interactionProvider.notifier);
    interactionNotifier.setCurrentProfile(profile);
    interactionNotifier.openModal(InteractionModal.profileDetail);
  }

  void _handleReaction(String type, Profile profile, InteractionProvider interactionNotifier) {
    _analytics.trackUserAction(actionType: 'reaction', target: profile.id, metadata: {'reaction_type': type});
    interactionNotifier.recordReaction(profile.id, type);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('You ${type}d ${profile.username}!'), 
        backgroundColor: AppColors.primary, // Use AppColors.primary for consistency
        duration: const Duration(seconds: 1)
      ),
    );
  }

  void _handleChat(Profile profile, InteractionProvider interactionNotifier, PremiumStatusProvider premium) {
    _analytics.trackUserAction(actionType: 'chat_init', target: profile.id);
    
    if (premium.isFree && !premium.canSendFreeMessage) {
      interactionNotifier.openPaymentWallModal(
        feature: 'Unlimited Messaging',
        requiredLevel: MembershipLevel.gold,
      );
      return;
    }
    
    if (premium.isFree) {
      ref.read(premiumStatusProvider.notifier).incrementMessageCount();
    }
    
    interactionNotifier.setCurrentProfile(profile);
    interactionNotifier.openModal(InteractionModal.chat);
  }

  void _handleVideoCall(Profile profile, InteractionProvider interactionNotifier, PremiumStatusProvider premium) {
    _analytics.trackUserAction(actionType: 'video_call_init', target: profile.id);
    
    MembershipLevel requiredLevel;
    String paymentContext;
    
    if (premium.isFree) {
      requiredLevel = MembershipLevel.gold;
      paymentContext = 'video_call_access';
    } else if (premium.isGold) {
      requiredLevel = MembershipLevel.platinum;
      paymentContext = 'extended_video_call';
    } else {
      requiredLevel = MembershipLevel.platinum;
      paymentContext = 'extended_video_call';
    }
    
    interactionNotifier.setPaymentContext(paymentContext, requiredLevel: requiredLevel);
    
    if (!premium.canAccessVideoCall()) {
      interactionNotifier.openModal(InteractionModal.payment);
      return;
    }
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Starting video call with ${profile.username}...'), 
        backgroundColor: AppColors.primary // Use AppColors.primary for consistency
      ),
    );
  }

  void _handleProfileCompletion(Profile completedProfile) {
    ref.read(interactionProvider.notifier).updateCurrentUserProfile(completedProfile);
    ref.read(profileCompletionProvider.notifier).updateUserProfile(completedProfile);
    
    final membershipLevel = _getMembershipLevelFromString(completedProfile.membershipLevel);
    ref.read(premiumStatusProvider.notifier).setLevel(membershipLevel);
    
    _analytics.trackUserAction(
      actionType: 'profile_completed',
      target: 'profile_completion_modal',
    );
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Profile updated successfully!'),
        backgroundColor: Colors.green,
      ),
    );
    
    ref.read(profileCompletionProvider.notifier).closeProfileCompletionModal();
  }

  // Helper methods
  MembershipLevel _getRequiredMembershipLevel(MembershipLevel currentLevel, InteractionProvider interactionState) {
    if (interactionState.requiredLevel != null) {
      return interactionState.requiredLevel!;
    }
    
    switch (currentLevel) {
      case MembershipLevel.free:
        return MembershipLevel.gold;
      case MembershipLevel.gold:
        return MembershipLevel.platinum;
      case MembershipLevel.platinum:
        return MembershipLevel.platinum;
    }
  }

  String _getRequiredFeature(InteractionProvider interactionState) {
    final paymentContext = interactionState.paymentContext;
    
    switch (paymentContext) {
      case 'chat_access':
        return 'Unlimited Messaging';
      case 'video_call_access':
        return 'Video Calls';
      case 'extended_video_call':
        return 'Unlimited Video Calls';
      case 'ai_footprint':
        return 'AI Safety Features';
      case 'gold_upgrade':
        return 'Gold Premium Features';
      case 'platinum_upgrade':
        return 'Platinum Premium Features';
      default:
        return 'Premium Features';
    }
  }

  String _getMembershipLevelName(MembershipLevel level) {
    switch (level) {
      case MembershipLevel.free:
        return 'FREE';
      case MembershipLevel.gold:
        return 'GOLD';
      case MembershipLevel.platinum:
        return 'PLATINUM';
    }
  }

  Color _getMembershipLevelColor(MembershipLevel level) {
    switch (level) {
      case MembershipLevel.free:
        return Colors.grey;
      case MembershipLevel.gold:
        return AppColors.gold;
      case MembershipLevel.platinum:
        return AppColors.platinum;
    }
  }
}