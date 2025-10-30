// lib/widgets/interaction/modals/notifications_modal.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/colors.dart';
import '../../../providers/interaction_provider.dart';
import '../../../models/profile.dart';

class NotificationsModal extends ConsumerWidget {
  const NotificationsModal({super.key});

  // Mock notifications data - only using existing profile IDs (1-6)
  static final List<Map<String, dynamic>> _mockNotifications = [
    {
      'id': '1',
      'title': 'New Match!', 
      'message': 'You and Sarah have a 92% match!', 
      'time': '10m ago',
      'profileId': '1', // Sarah M.
      'type': 'match'
    },
    {
      'id': '2',
      'title': 'Message', 
      'message': 'Lisa sent you a message: "Hey Simon, loved your bio about Ghanaian culture!"', 
      'time': '1h ago',
      'profileId': '2', // Lisa T.
      'type': 'message'
    },
    {
      'id': '3',
      'title': 'Profile View', 
      'message': 'David viewed your profile.', 
      'time': '2h ago',
      'profileId': '3', // David K.
      'type': 'view'
    },
    {
      'id': '4',
      'title': 'Like', 
      'message': 'Amina liked your photo.', 
      'time': '3h ago',
      'profileId': '5', // Amina B.
      'type': 'like'
    },
    {
      'id': '5',
      'title': 'Super Like!', 
      'message': 'Zahara super liked you!', 
      'time': '5h ago',
      'profileId': '6', // Zahara W.
      'type': 'super_like'
    },
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final interactionNotifier = ref.read(interactionProvider.notifier);
    final interactionState = ref.watch(interactionProvider);
    final profiles = interactionState.profiles;

    return Container(
      width: MediaQuery.of(context).size.width * 0.5, // Half width
      height: MediaQuery.of(context).size.height * 0.8,
      decoration: BoxDecoration(
        color: AppColors.backgroundDark, 
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(25),
          bottomLeft: Radius.circular(25),
        ),
      ),
      child: Column(
        children: [
          _header(context),
          _notificationStats(),
          Expanded(child: _list(interactionNotifier, profiles)),
        ],
      ),
    );
  }

  Widget _header(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.premiumGradient, 
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(25),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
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
                // This only dismisses the modal without redirection.
                onPressed: () => Navigator.pop(context),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _notificationStats() {
    final unreadCount = _mockNotifications.length;
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        border: Border(
          bottom: BorderSide(color: Colors.white.withOpacity(0.1)),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '$unreadCount unread notifications',
            style: const TextStyle(
              color: Colors.white70,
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
                color: AppColors.primary,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _list(InteractionProvider interactionNotifier, List<Profile> profiles) {
    if (_mockNotifications.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.notifications_none,
              color: Colors.white54,
              size: 48,
            ),
            SizedBox(height: 16),
            Text(
              'No notifications yet',
              style: TextStyle(
                color: Colors.white54,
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
          context,
        );
      },
    );
  }

  Widget _notificationItem(
    Map<String, dynamic> notification,
    Profile profile,
    InteractionProvider interactionNotifier,
    BuildContext context,
  ) {
    final type = notification['type'] as String;
    final isUnread = true;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            _handleNotificationTap(notification, profile, interactionNotifier, context);
          },
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isUnread ? AppColors.primary.withOpacity(0.3) : Colors.transparent,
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
                          color: _getNotificationColor(type),
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.backgroundDark, width: 2),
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
                              color: _getNotificationColor(type),
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            notification['time'] as String,
                            style: const TextStyle(
                              color: Colors.white54,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        notification['message'] as String,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      if (profile.username != 'Loading...')
                        Text(
                          'From: ${profile.username}',
                          style: const TextStyle(
                            color: Colors.white54,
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
                      color: AppColors.primary,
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

  void _handleNotificationTap(
    Map<String, dynamic> notification,
    Profile profile,
    InteractionProvider interactionNotifier,
    BuildContext context,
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
        interactionNotifier.openModal(InteractionModal.profile);
        break;
    }
    
    // REMOVED: Navigator.pop(context) - let the interaction provider handle modal management
    // The modal will be replaced by the new modal (profile or chat) automatically
  }

  Color _getNotificationColor(String type) {
    switch (type) {
      case 'match':
        return Colors.green;
      case 'message':
        return Colors.blue;
      case 'super_like':
        return Colors.purple;
      case 'like':
        return AppColors.primary;
      case 'view':
        return Colors.orange;
      default:
        return Colors.grey;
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