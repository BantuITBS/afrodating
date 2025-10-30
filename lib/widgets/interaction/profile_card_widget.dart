// lib/widgets/interaction/profile_card_widget.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../models/profile.dart';
import '../../providers/interaction_provider.dart';
import '../../providers/premium_status_provider.dart';
import '../../services/video/video_modal.dart';

class ProfileCardWidget extends ConsumerStatefulWidget {
  final Profile profile;
  final VoidCallback? onTap;
  final VoidCallback? onLike;
  final VoidCallback? onLove;
  final VoidCallback? onHot;
  final VoidCallback? onChat;
  final VoidCallback? onVideo;
  final bool isListView;

  const ProfileCardWidget({
    super.key,
    required this.profile,
    this.onTap,
    this.onLike,
    this.onLove,
    this.onHot,
    this.onChat,
    this.onVideo,
    this.isListView = false,
  });

  @override
  ConsumerState<ProfileCardWidget> createState() => _ProfileCardWidgetState();
}

class _ProfileCardWidgetState extends ConsumerState<ProfileCardWidget> {
  int _likeCount = 0;
  int _loveCount = 0;
  int _hotCount = 0;

  void _handleReaction(String type) {
    setState(() {
      switch (type) {
        case 'like':
          _likeCount++;
          widget.onLike?.call();
          break;
        case 'love':
          _loveCount++;
          widget.onLove?.call();
          break;
        case 'hot':
          _hotCount++;
          widget.onHot?.call();
          break;
      }
    });
  }

  void _handleProfileTap() {
    ref.read(interactionProvider.notifier)
      ..setCurrentProfile(widget.profile)
      ..openModal(InteractionModal.profile);
    
    widget.onTap?.call();
  }

  void _handleVideoCall() {
    final premium = ref.watch(premiumStatusProvider);
    
    if (premium.isPlatinum) {
      // Platinum members can access video - show as bottom sheet
      showModalBottomSheet(
        context: context,
        backgroundColor: Colors.transparent,
        isScrollControlled: true,
        builder: (context) => VideoModal(
          profile: widget.profile,
          maxDuration: premium.videoCallDurationLimit,
        ),
      );
      widget.onVideo?.call();
    } else if (premium.isGold) {
      // Gold members get limited video calls
      showModalBottomSheet(
        context: context,
        backgroundColor: Colors.transparent,
        isScrollControlled: true,
        builder: (context) => VideoModal(
          profile: widget.profile,
          maxDuration: premium.videoCallDurationLimit,
        ),
      );
      widget.onVideo?.call();
    } else {
      // Non-Platinum: Show payment modal or upgrade prompt
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Upgrade to Gold or Platinum for video calls!'),
          backgroundColor: Colors.orange,
          duration: Duration(seconds: 3),
        ),
      );
      // Open payment modal
      ref.read(interactionProvider.notifier).openModal(InteractionModal.payment);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isListView) {
      return _buildListCard();
    } else {
      return _buildGridCard();
    }
  }

  Widget _buildGridCard() {
    // Geolocation data - FIXED: Direct from Profile, not completion
    final originLocation = '${widget.profile.countryOfOrigin ?? ''}, ${widget.profile.cityOfOrigin ?? ''}';
    final basedLocation = '${widget.profile.countryBasedIn ?? ''}, ${widget.profile.cityBasedIn ?? ''}';
    final isAfrican = widget.profile.completion?.ethnicity?.toLowerCase() == 'african'; // Derived from completion.ethnicity
    final nonAfricanTag = isAfrican ? '' : 'Looking for an African flame';

    return GestureDetector(
      onTap: _handleProfileTap,
      child: Container(
        margin: const EdgeInsets.all(0), // Explicitly set non-negative margin
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: const LinearGradient(
            colors: [Color(0xFF8A6DA8), Color(0xFF4A2C5F)], // Subtle purple gradient
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image section - Increased space (flex: 5)
            Expanded(
              flex: 5,
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                    child: Image.asset(
                      widget.profile.profilePicture ?? 'assets/images/default_avatar.png',
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.grey[800],
                          child: const Icon(Icons.person, size: 40, color: Colors.white70),
                        );
                      },
                    ),
                  ),
                  // Match percentage badge
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.7),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.favorite, color: Colors.red, size: 12),
                          const SizedBox(width: 4),
                          Text(
                            '${widget.profile.matchPercentage ?? 0}%',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Details section - Wrapped in Container with border
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white.withOpacity(0.3)),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Expanded(
                flex: 1,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Profile details row
                      Row(
                        children: [
                          // Name and age
                          Expanded(
                            flex: 2,
                            child: Text(
                              '${widget.profile.username ?? 'Unknown User'}, ${widget.profile.age ?? 0}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                fontSize: 16,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Distance with icon
                          Expanded(
                            flex: 2,
                            child: Row(
                              children: [
                                const Icon(FontAwesomeIcons.locationDot, size: 12, color: Colors.white70),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    '${widget.profile.distance ?? 0} km away',
                                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Bio snippet wrapped in container
                          Expanded(
                            flex: 3,
                            child: Container(
                              constraints: const BoxConstraints(maxWidth: double.infinity),
                              child: Text(
                                widget.profile.bio ?? 'No bio',
                                style: const TextStyle(color: Colors.white60, fontSize: 12),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ],
                      ),
                      // Geolocation details - FIXED: Direct from Profile
                      if (widget.profile.countryOfOrigin != null || widget.profile.countryBasedIn != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Based: ${widget.profile.countryBasedIn ?? ''}, ${widget.profile.cityBasedIn ?? ''}',
                          style: const TextStyle(color: Colors.white70, fontSize: 10),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          'Origin: ${widget.profile.countryOfOrigin ?? ''}, ${widget.profile.cityOfOrigin ?? ''}',
                          style: const TextStyle(color: Colors.white70, fontSize: 10),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (widget.profile.completion?.ethnicity?.toLowerCase() != 'african') // Derived from completion.ethnicity
                          Text(
                            'Looking for an African flame',
                            style: const TextStyle(color: Color(0xFFD4B3E6), fontSize: 10, fontWeight: FontWeight.bold), // Soft lavender accent
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            // Reactions - 5px under details container
            const SizedBox(height: 5),
            // Reaction counters and action buttons
            Container(
              width: double.infinity,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Reaction counters - left aligned
                  Row(
                    children: [
                      _buildReactionCounter('👍', _likeCount),
                      const SizedBox(width: 6),
                      _buildReactionCounter('❤️', _loveCount),
                      const SizedBox(width: 6),
                      _buildReactionCounter('🔥', _hotCount),
                    ],
                  ),
                  // Action buttons - right aligned but with tooltips
                  Container(
                    constraints: const BoxConstraints(maxWidth: 120),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        // Like button with tooltip
                        _buildActionButton(
                          icon: FontAwesomeIcons.thumbsUp,
                          color: Color(0xFFA8C6FA), // Soft blue
                          tooltip: 'Like',
                          onTap: () => _handleReaction('like'),
                          size: 16,
                        ),
                        // Love button with tooltip
                        _buildActionButton(
                          icon: FontAwesomeIcons.solidHeart,
                          color: Color(0xFFE68BB8), // Soft pink
                          tooltip: 'Love',
                          onTap: () => _handleReaction('love'),
                          size: 16,
                        ),
                        // Fire button with tooltip
                        _buildActionButton(
                          icon: FontAwesomeIcons.fire,
                          color: Color(0xFFFFB74D), // Soft orange
                          tooltip: 'Hot',
                          onTap: () => _handleReaction('hot'),
                          size: 16,
                        ),
                        // Chat button with tooltip
                        _buildActionButton(
                          icon: FontAwesomeIcons.comment,
                          color: Color(0xFF81C784), // Soft green
                          tooltip: 'Chat',
                          onTap: widget.onChat,
                          size: 16,
                        ),
                        // Video button with tooltip
                        _buildActionButton(
                          icon: FontAwesomeIcons.video,
                          color: Color(0xFFBA68C8), // Soft purple
                          tooltip: 'Video Call',
                          onTap: _handleVideoCall,
                          size: 16,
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
    );
  }

  Widget _buildListCard() {
    // Geolocation data for list view
    final originLocation = '${widget.profile.countryOfOrigin ?? ''}, ${widget.profile.cityOfOrigin ?? ''}';
    final basedLocation = '${widget.profile.countryBasedIn ?? ''}, ${widget.profile.cityBasedIn ?? ''}';
    final isAfrican = widget.profile.completion?.ethnicity?.toLowerCase() == 'african';
    final nonAfricanTag = isAfrican ? '' : 'Looking for an African flame';

    return GestureDetector(
      onTap: _handleProfileTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: const LinearGradient(
            colors: [Color(0xFF8A6DA8), Color(0xFF4A2C5F)], // Subtle purple gradient
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            // Image section - Increased height
            Container(
              width: 120,
              height: 160,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(16),
                ),
                image: DecorationImage(
                  image: AssetImage(widget.profile.profilePicture ?? 'assets/images/default_avatar.png'),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Single row for profile details in list view
                    Row(
                      children: [
                        // Name and age
                        Expanded(
                          flex: 2,
                          child: Text(
                            '${widget.profile.username ?? 'Unknown User'}, ${widget.profile.age ?? 0}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              fontSize: 18,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Distance
                        Expanded(
                          flex: 2,
                          child: Row(
                            children: [
                              const Icon(FontAwesomeIcons.locationDot, size: 12, color: Colors.white70),
                              const SizedBox(width: 4),
                              Text(
                                '${widget.profile.distance ?? 0} km',
                                style: const TextStyle(color: Colors.white70, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    // Bio in single row
                    Text(
                      widget.profile.bio ?? 'No bio available',
                      style: const TextStyle(color: Colors.white60, fontSize: 13),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    // Details container with border
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.white.withOpacity(0.3)),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Geolocation details - FIXED: Direct from Profile
                            if (widget.profile.countryOfOrigin != null || widget.profile.countryBasedIn != null) ...[
                              Text(
                                'Based: ${widget.profile.countryBasedIn ?? ''}, ${widget.profile.cityBasedIn ?? ''}',
                                style: const TextStyle(color: Colors.white70, fontSize: 10),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                'Origin: ${widget.profile.countryOfOrigin ?? ''}, ${widget.profile.cityOfOrigin ?? ''}',
                                style: const TextStyle(color: Colors.white70, fontSize: 10),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (widget.profile.completion?.ethnicity?.toLowerCase() != 'african') // Derived from completion.ethnicity
                                Text(
                                  'Looking for an African flame',
                                  style: const TextStyle(color: Color(0xFFD4B3E6), fontSize: 10, fontWeight: FontWeight.bold), // Soft lavender accent
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    // 5px gap between details container and reactions
                    const SizedBox(height: 5),
                    // Action buttons with tooltips
                    Container(
                      width: double.infinity,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Reaction counters
                          Row(
                            children: [
                              _buildReactionCounter('👍', _likeCount),
                              const SizedBox(width: 6),
                              _buildReactionCounter('❤️', _loveCount),
                              const SizedBox(width: 6),
                              _buildReactionCounter('🔥', _hotCount),
                            ],
                          ),
                          // Action buttons with tooltips
                          Container(
                            constraints: const BoxConstraints(maxWidth: 100),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                _buildActionButton(
                                  icon: FontAwesomeIcons.thumbsUp,
                                  color: Color(0xFFA8C6FA), // Soft blue
                                  tooltip: 'Like',
                                  onTap: () => _handleReaction('like'),
                                  size: 14,
                                ),
                                _buildActionButton(
                                  icon: FontAwesomeIcons.solidHeart,
                                  color: Color(0xFFE68BB8), // Soft pink
                                  tooltip: 'Love',
                                  onTap: () => _handleReaction('love'),
                                  size: 14,
                                ),
                                _buildActionButton(
                                  icon: FontAwesomeIcons.fire,
                                  color: Color(0xFFFFB74D), // Soft orange
                                  tooltip: 'Hot',
                                  onTap: () => _handleReaction('hot'),
                                  size: 14,
                                ),
                                _buildActionButton(
                                  icon: FontAwesomeIcons.comment,
                                  color: Color(0xFF81C784), // Soft green
                                  tooltip: 'Chat',
                                  onTap: widget.onChat,
                                  size: 14,
                                ),
                                // Video button with tooltip
                                _buildActionButton(
                                  icon: FontAwesomeIcons.video,
                                  color: Color(0xFFBA68C8), // Soft purple
                                  tooltip: 'Video Call',
                                  onTap: _handleVideoCall,
                                  size: 14,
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
      ),
    );
  }

  Widget _buildReactionCounter(String emoji, int count) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(emoji, style: const TextStyle(fontSize: 12)),
        const SizedBox(width: 2),
        Text(
          count.toString(),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required Color color,
    required String tooltip,
    required VoidCallback? onTap,
    double size = 16,
  }) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: Icon(
            icon,
            size: size,
            color: color,
          ),
        ),
      ),
    );
  }
}