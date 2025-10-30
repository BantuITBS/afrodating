// lib/widgets/interaction/modals/profile_detail_modal.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/profile.dart';
import '../../../providers/premium_status_provider.dart';
import '../../../providers/interaction_provider.dart';

class ProfileDetailModal extends ConsumerStatefulWidget {
  final Profile profile;
  
  const ProfileDetailModal({
    super.key,
    required this.profile,
  });

  @override
  ConsumerState<ProfileDetailModal> createState() => _ProfileDetailModalState();
}

class _ProfileDetailModalState extends ConsumerState<ProfileDetailModal> {
  Map<String, dynamic>? _aiFootprint;
  bool _isLoadingAi = false;
  bool _isPlayingVideo = false;

  void _loadAiFootprint() async {
    final premium = ref.read(premiumStatusProvider);
    
    if (!premium.isPlatinum) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('AI Footprint search is available for Platinum members only'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      _isLoadingAi = true;
    });

    try {
      // Simulate AI footprint loading
      await Future.delayed(const Duration(seconds: 2));
      setState(() {
        _aiFootprint = {
          'Identity Verified': true,
          'Social Media Linked': true,
          'Background Check Passed': true,
          'No Criminal Records': true,
        };
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to load AI footprint: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isLoadingAi = false;
      });
    }
  }

  void _toggleVideoPlay() {
    setState(() {
      _isPlayingVideo = !_isPlayingVideo;
    });
  }

  void _showZoomedMedia(String mediaPath, {bool isVideo = false}) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: Stack(
          children: [
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Center(
                child: Container(
                  width: MediaQuery.of(context).size.width * 0.5,
                  height: MediaQuery.of(context).size.height * 0.5,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    image: DecorationImage(
                      image: AssetImage(mediaPath),
                      fit: BoxFit.contain,
                    ),
                  ),
                  child: isVideo
                      ? Icon(
                          _isPlayingVideo ? Icons.pause_circle_filled : Icons.play_circle_filled,
                          color: Colors.white,
                          size: 60,
                        )
                      : null,
                ),
              ),
            ),
            Positioned(
              top: 40,
              right: 40,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 30),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final premium = ref.watch(premiumStatusProvider);
    
    return Container(
      width: MediaQuery.of(context).size.width * 0.5, // Half the current width
      height: MediaQuery.of(context).size.height * 0.9,
      margin: const EdgeInsets.only(right: 16), // Move to right margin
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E).withOpacity(0.7), // 30% transparent
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          bottomLeft: Radius.circular(20),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.5),
            blurRadius: 20,
            spreadRadius: 5,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFE52D71), Color(0xFF2C003E)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
              ),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundImage: AssetImage(widget.profile.profilePicture ?? 'assets/images/default_avatar.png'),
                  radius: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.profile.username ?? 'Unknown User',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${widget.profile.age ?? 0} years • ${widget.profile.distance ?? 0} km away',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Match percentage badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${widget.profile.matchPercentage ?? 0}% Match!',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                
                const SizedBox(width: 8),
                
                // Close Button
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => ref.read(interactionProvider.notifier).closeModal(),
                  tooltip: 'Close Modal',
                ),
              ],
            ),
          ),
          
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Main profile photo
                  Container(
                    height: 200,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      image: DecorationImage(
                        image: AssetImage(widget.profile.profilePicture ?? 'assets/images/default_avatar.png'),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  
                  // Sassy Personal Details Section
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'The Vibe Check 💫',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'PlayfairDisplay',
                      ),
                    ),
                  ),
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildJuicyDetail('🎯 Looking for', _getRelationshipGoal()),
                        _buildJuicyDetail('🌍 Connection Style', _getInterestedIn()),
                        _buildJuicyDetail('💃 Personality Vibe', _getPersonalityFromBio()),
                        _buildJuicyDetail('✨ What Makes Me Shine', _getUniqueTrait()),
                        _buildJuicyDetail('🌟 Perfect Date Night', _getDateIdea()),
                      ],
                    ),
                  ),
                  
                  // Combined Photos and Video Section - FIXED: Two photos left of video, clickable zoom
                  if ((widget.profile.extraPhotos != null && widget.profile.extraPhotos!.isNotEmpty) || 
                      (widget.profile.video != null && widget.profile.video!.isNotEmpty)) ...[
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'Glimpse of Magic ✨',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'PlayfairDisplay',
                        ),
                      ),
                    ),
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          // Two additional photos on left - clickable for zoom
                          Expanded(
                            flex: 1,
                            child: Column(
                              children: [
                                for (int i = 0; i < (widget.profile.extraPhotos != null && widget.profile.extraPhotos!.length > 2 ? 2 : widget.profile.extraPhotos!.length); i++)
                                  GestureDetector(
                                    onTap: () => _showZoomedMedia(widget.profile.extraPhotos![i]),
                                    child: Container(
                                      height: 80,
                                      margin: const EdgeInsets.only(bottom: 8),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(12),
                                        image: DecorationImage(
                                          image: AssetImage(widget.profile.extraPhotos![i]),
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          
                          const SizedBox(width: 12),
                          
                          // 30 seconds introduction video - clickable for zoom/play
                          if (widget.profile.video != null && widget.profile.video!.isNotEmpty)
                            Expanded(
                              flex: 1,
                              child: GestureDetector(
                                onTap: () {
                                  _toggleVideoPlay();
                                  if (_isPlayingVideo) {
                                    _showZoomedMedia(widget.profile.video!, isVideo: true);
                                  }
                                },
                                child: Container(
                                  height: 168,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    color: Colors.black,
                                    border: Border.all(color: const Color(0xFFE52D71), width: 2),
                                  ),
                                  child: Stack(
                                    children: [
                                      // Video player placeholder
                                      Center(
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                              _isPlayingVideo ? Icons.pause_circle_filled : Icons.play_circle_filled,
                                              color: const Color(0xFFE52D71),
                                              size: 40,
                                            ),
                                            const SizedBox(height: 8),
                                            const Text(
                                              '30 Second\nTeaser',
                                              style: TextStyle(color: Colors.white, fontSize: 12),
                                              textAlign: TextAlign.center,
                                            ),
                                            Text(
                                              _isPlayingVideo ? 'Pause the magic' : 'Play my story',
                                              style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 10),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Positioned(
                                        bottom: 8,
                                        right: 8,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: Colors.black.withOpacity(0.7),
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: const Text(
                                            '0:30',
                                            style: TextStyle(color: Colors.white, fontSize: 10),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                  
                  // Bio section with sassy title
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'My Story in a Nutshell 🥂',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'PlayfairDisplay',
                      ),
                    ),
                  ),
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      widget.profile.bio ?? 'Mysterious and intriguing... waiting for you to discover more! ✨',
                      style: const TextStyle(color: Colors.white, fontSize: 14, fontStyle: FontStyle.italic),
                    ),
                  ),
                  
                  // Interests with spicy title
                  if (widget.profile.interests != null && widget.profile.interests!.isNotEmpty) ...[
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'What Makes My Heart Race 💖',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'PlayfairDisplay',
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: widget.profile.interests!.map((interest) {
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFFE52D71), Color(0xFF2C003E)],
                              ),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              interest,
                              style: const TextStyle(color: Colors.white, fontSize: 12),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                  
                  // Deal Breakers section
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'My Non-Negotiables 🚫',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'PlayfairDisplay',
                      ),
                    ),
                  ),
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildDealBreaker('💔 Bad energy and negativity'),
                        _buildDealBreaker('⏰ Chronic lateness without notice'),
                        _buildDealBreaker('📱 Phone addiction during quality time'),
                        _buildDealBreaker('🤥 Lack of authenticity and honesty'),
                      ],
                    ),
                  ),
                  
                  // Turn Ons section
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'What Turns Me On 🔥',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'PlayfairDisplay',
                      ),
                    ),
                  ),
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildTurnOn('💬 Deep, meaningful conversations'),
                        _buildTurnOn('😂 Good sense of humor and laughter'),
                        _buildTurnOn('🎯 Ambition and passion for life'),
                        _buildTurnOn('🤝 Emotional intelligence and empathy'),
                      ],
                    ),
                  ),
                  
                  // AI Footprint Section (Platinum only)
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'Verified & Vetted ✅',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'PlayfairDisplay',
                      ),
                    ),
                  ),
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (premium.isPlatinum) ...[
                          if (_aiFootprint == null && !_isLoadingAi)
                            Column(
                              children: [
                                const Text(
                                  'Unlock my full verification story...',
                                  style: TextStyle(color: Colors.white70, fontStyle: FontStyle.italic),
                                ),
                                const SizedBox(height: 12),
                                ElevatedButton(
                                  onPressed: _loadAiFootprint,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFE52D71),
                                  ),
                                  child: const Text('Reveal My Verification'),
                                ),
                              ],
                            )
                          else if (_isLoadingAi)
                            const Center(
                              child: Column(
                                children: [
                                  CircularProgressIndicator(color: Color(0xFFE52D71)),
                                  SizedBox(height: 12),
                                  Text(
                                    'Uncovering the magic...',
                                    style: TextStyle(color: Colors.white70),
                                  ),
                                ],
                              ),
                            )
                          else if (_aiFootprint != null)
                            _buildAiFootprintResults(),
                        ] else
                          Column(
                            children: [
                              const Text(
                                'Want to see my full verification? Go Platinum!',
                                style: TextStyle(color: Colors.white70),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 12),
                              ElevatedButton(
                                onPressed: () {
                                  ref.read(interactionProvider.notifier).openModal(InteractionModal.payment);
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFE52D71),
                                ),
                                child: const Text('Unlock Platinum Access'),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Helper methods to create juicy content from existing data
  String _getRelationshipGoal() {
    return 'A genuine connection that could lead to something beautiful 🌹';
  }

  String _getInterestedIn() {
    return widget.profile.interestedIn?.isNotEmpty == true 
        ? 'Looking for ${widget.profile.interestedIn!.toLowerCase()} who value authenticity'
        : 'Open to meaningful connections with amazing people';
  }

  String _getPersonalityFromBio() {
    final bio = widget.profile.bio?.toLowerCase() ?? '';
    if (bio.contains('adventur') || bio.contains('travel')) return 'Adventurous explorer 🌍';
    if (bio.contains('creative') || bio.contains('art')) return 'Creative soul 🎨';
    if (bio.contains('ambitious') || bio.contains('career')) return 'Ambitious go-getter 💼';
    if (bio.contains('family') || bio.contains('home')) return 'Family-oriented heart ❤️';
    return 'Magnetic personality that draws people in ✨';
  }

  String _getUniqueTrait() {
    final interests = widget.profile.interests ?? [];
    if (interests.isNotEmpty) {
      return 'Passionate about ${interests.take(2).join(' and ').toLowerCase()}';
    }
    return 'My ability to find joy in the little moments of life';
  }

  String _getDateIdea() {
    return 'A cozy evening with great conversation, maybe some stargazing and shared dreams ✨';
  }

  Widget _buildJuicyDetail(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                color: Color(0xFFE52D71),
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDealBreaker(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          const Icon(Icons.close, color: Colors.red, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTurnOn(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          const Icon(Icons.favorite, color: Colors.pink, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ),
        ],
      )
    );
  }

  Widget _buildAiFootprintResults() {
    if (_aiFootprint == null) return const SizedBox();
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'My Verification Story:',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        ..._aiFootprint!.entries.map((entry) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Icon(
                  entry.value ? Icons.verified : Icons.cancel,
                  color: entry.value ? Colors.green : Colors.red,
                  size: 16,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    entry.key,
                    style: TextStyle(
                      color: entry.value ? Colors.green : Colors.red,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}