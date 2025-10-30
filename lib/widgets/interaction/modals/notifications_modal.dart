// lib/widgets/interaction/modals/notifications_modal.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/colors.dart';
import '../../../providers/interaction_provider.dart';
import '../../../providers/theme_provider.dart';
import '../../../models/profile.dart';
import '../../../core/constants/app_theme.dart';

class NotificationsModal extends ConsumerWidget {
  const NotificationsModal({super.key});

  // Mock notifications data - in real app, this would come from backend
  // These are tailored to the current user (Simon Adinkra) and profiles in InteractionProvider
  static final List<Map<String, dynamic>> _mockNotifications = [
    {
      'id': '1',
      'title': 'New Match!', 
      'message': 'You and Sarah have a 92% match!', 
      'time': '10m ago',
      'profileId': '1',
      'type': 'match'
    },
    {
      'id': '2',
      'title': 'Message', 
      'message': 'Lisa sent you a message: "Hey Simon, loved your bio about Ghanaian culture!"', 
      'time': '1h ago',
      'profileId': '2',
      'type': 'message'
    },
    {
      'id': '3',
      'title': 'Profile View', 
      'message': 'David viewed your profile.', 
      'time': '2h ago',
      'profileId': '3',
      'type': 'view'
    },
    {
      'id': '4',
      'title': 'Like', 
      'message': 'Amina liked your photo.', 
      'time': '3h ago',
      'profileId': '5',
      'type': 'like'
    },
    {
      'id': '5',
      'title': 'Super Like!', 
      'message': 'Zahara super liked you!', 
      'time': '5h ago',
      'profileId': '6',
      'type': 'super_like'
    },
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final interactionNotifier = ref.read(interactionProvider.notifier);
    final interactionState = ref.watch(interactionProvider);
    final profiles = interactionState.profiles;
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return Container(
      width: MediaQuery.of(context).size.width * 0.5, // Half width
      height: MediaQuery.of(context).size.height * 0.8,
      decoration: BoxDecoration(
        color: isDarkMode 
            ? AppTheme.dark.scaffoldBackgroundColor 
            : AppTheme.light.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(25),
          bottomLeft: Radius.circular(25),
        ),
      ),
      child: Column(
        children: [
          _header(context, interactionNotifier, isDarkMode), // UPDATED: Added isDarkMode
          _notificationStats(isDarkMode), // UPDATED: Added isDarkMode
          Expanded(child: _list(interactionNotifier, profiles, isDarkMode)), // UPDATED: Added isDarkMode
        ],
      ),
    );
  }

  // UPDATED: Added isDarkMode parameter
  Widget _header(BuildContext context, InteractionProvider interactionNotifier, bool isDarkMode) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: isDarkMode
            ? AppColors.premiumGradient
            : const LinearGradient(
                colors: [Color(0xFFBA68C8), Color(0xFFAB47BC)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(25),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Notifications', 
            style: TextStyle(
              fontSize: 18, 
              fontWeight: FontWeight.bold, 
              color: Colors.white
            ),
          ),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${_mockNotifications.length}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 20), 
                // UPDATED: Use interactionNotifier to close modal without navigation
                onPressed: () => interactionNotifier.closeModal(),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // UPDATED: Added isDarkMode parameter
  Widget _notificationStats(bool isDarkMode) {
    final unreadCount = _mockNotifications.length;
    final primaryColor = isDarkMode ? AppColors.primary : Color(0xFF7B1FA2);
    final textColor = isDarkMode ? Colors.white70 : Color(0xFF4A4458).withOpacity(0.7);
    final borderColor = isDarkMode ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.1);
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isDarkMode ? Colors.black.withOpacity(0.3) : Colors.white.withOpacity(0.1),
        border: Border(
          bottom: BorderSide(color: borderColor),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '$unreadCount unread notifications',
            style: TextStyle(
              color: textColor,
              fontSize: 12,
            ),
          ),
          GestureDetector(
            onTap: () {
              // Mark all as read functionality (e.g., update mock data or API call)
            },
            child: Text(
              'Mark all as read',
              style: TextStyle(
                color: primaryColor,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // UPDATED: Added isDarkMode parameter
  Widget _list(InteractionProvider interactionNotifier, List<Profile> profiles, bool isDarkMode) {
    if (_mockNotifications.isEmpty) {
      final textColor = isDarkMode ? Colors.white54 : Color(0xFF4A4458).withOpacity(0.6);
      
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.notifications_none,
              color: textColor,
              size: 48,
            ),
            SizedBox(height: 16),
            Text(
              'No notifications yet',
              style: TextStyle(
                color: textColor,
                fontSize: 16,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _mockNotifications.length,
      itemBuilder: (context, index) {
        final notification = _mockNotifications[index];
        final profileId = notification['profileId'] as String;
        final profile = profiles.firstWhere(
          (p) => p.id == profileId,
          orElse: () => Profile.empty(),
        );

        return _notificationItem(
          notification,
          profile,
          interactionNotifier,
          isDarkMode, // UPDATED: Added isDarkMode parameter
        );
      },
    );
  }

  // UPDATED: Added isDarkMode parameter
  Widget _notificationItem(
    Map<String, dynamic> notification,
    Profile profile,
    InteractionProvider interactionNotifier,
    bool isDarkMode,
  ) {
    final type = notification['type'] as String;
    final isUnread = true;
    final primaryColor = isDarkMode ? AppColors.primary : Color(0xFF7B1FA2);
    final textColor = isDarkMode ? Colors.white : Color(0xFF4A4458);
    final secondaryTextColor = isDarkMode ? Colors.white70 : Color(0xFF4A4458).withOpacity(0.7);
    final tertiaryTextColor = isDarkMode ? Colors.white54 : Color(0xFF4A4458).withOpacity(0.6);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            _handleNotificationTap(notification, profile, interactionNotifier);
          },
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDarkMode ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.03),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isUnread ? primaryColor.withOpacity(0.3) : Colors.transparent,
                width: 1,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Profile Avatar with notification type indicator
                Stack(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundImage: AssetImage(
                        profile.profilePicture ?? 'assets/images/default_avatar.png',
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: _getNotificationColor(type, isDarkMode),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isDarkMode ? AppColors.backgroundDark : Colors.white,
                            width: 2,
                          ),
                        ),
                        child: Icon(
                          _getNotificationIcon(type),
                          color: Colors.white,
                          size: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 12),
                
                // Notification content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            notification['title'] as String,
                            style: TextStyle(
                              color: _getNotificationColor(type, isDarkMode),
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            notification['time'] as String,
                            style: TextStyle(
                              color: tertiaryTextColor,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        notification['message'] as String,
                        style: TextStyle(
                          color: secondaryTextColor,
                          fontSize: 13,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      if (profile.username != 'Loading...')
                        Text(
                          'From: ${profile.username}',
                          style: TextStyle(
                            color: tertiaryTextColor,
                            fontSize: 11,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                    ],
                  ),
                ),
                
                // Unread indicator
                if (isUnread)
                  Container(
                    width: 8,
                    height: 8,
                    margin: const EdgeInsets.only(left: 8),
                    decoration: BoxDecoration(
                      color: primaryColor,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // UPDATED: Removed context parameter and Navigator.pop
  void _handleNotificationTap(
    Map<String, dynamic> notification,
    Profile profile,
    InteractionProvider interactionNotifier,
  ) {
    final type = notification['type'] as String;
    
    // Always set the current profile for context (used in profile/chat modals)
    interactionNotifier.setCurrentProfile(profile);
    
    // Open appropriate modal based on notification type for response
    switch (type) {
      case 'message':
        // Open chat modal to respond directly
        interactionNotifier.openModal(InteractionModal.chat);
        break;
      case 'match':
      case 'like':
      case 'super_like':
      case 'view':
      default:
        // Open profile modal to view/respond (e.g., message or like back)
        interactionNotifier.openModal(InteractionModal.profileDetail);
        break;
    }
    
    // REMOVED: Navigator.pop(context) - the modal is closed by opening a new one
  }

  // UPDATED: Added isDarkMode parameter for consistent theming
  Color _getNotificationColor(String type, bool isDarkMode) {
    switch (type) {
      case 'match':
        return Colors.green;
      case 'message':
        return Colors.blue;
      case 'super_like':
        return Colors.purple;
      case 'like':
        return isDarkMode ? AppColors.primary : Color(0xFF7B1FA2);
      case 'view':
        return Colors.orange;
      default:
        return isDarkMode ? Colors.grey : Colors.grey.shade700;
    }
  }

  IconData _getNotificationIcon(String type) {
    switch (type) {
      case 'match':
        return Icons.favorite;
      case 'message':
        return Icons.chat;
      case 'super_like':
        return Icons.star;
      case 'like':
        return Icons.thumb_up;
      case 'view':
        return Icons.remove_red_eye;
      default:
        return Icons.notifications;
    }
  }
}