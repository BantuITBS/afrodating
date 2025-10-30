// lib/widgets/home/success_stories.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:carousel_slider/carousel_slider.dart';

class SuccessStoriesSection extends StatefulWidget {
  const SuccessStoriesSection({super.key});

  @override
  State<SuccessStoriesSection> createState() => _SuccessStoriesSectionState();
}

class _SuccessStoriesSectionState extends State<SuccessStoriesSection> {
  // FIXED: Use CarouselSliderController (not CarouselController)
  final CarouselSliderController _controller = CarouselSliderController();
  int _currentIndex = 0;

  final List<Map<String, String>> _stories = [
    {
      'image': 'assets/images/ad5.jpeg',
      'name': 'Aisha & Kofi',
      'location': 'Kumasi, Ghana',
      'story': 'A late-night chat about jollof turned into sunrise walks in Kejetia Market. Kofi proposed under the baobab tree where we first met.',
    },
    {
      'image': 'assets/images/ad4.jpeg',
      'name': 'Zara & Tunde',
      'location': 'Lagos, Nigeria',
      'story': 'From Afrobeat playlists to dancing at Felabration — Tunde\'s laugh became my favorite song. AfroDating wrote our first verse.',
    },
    {
      'image': 'assets/images/ad3.jpeg',
      'name': 'Nia & Juma',
      'location': 'Nairobi, Kenya',
      'story': 'We bonded over chapati and stories. Our first date? Rooftop under Nairobi\'s stars. One swipe, one lifetime.',
    },
    {
      'image': 'assets/images/ad1.jpeg',
      'name': 'Fatima & Amara',
      'location': 'Cape Town, South Africa',
      'story': 'Table Mountain sunsets sparked our first hike. From strangers to life partners — love speaks every African language.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isMobile = screenWidth < 768;

    return Transform.translate(
      offset: const Offset(0, -200), // Changed from -100 to -200 (moved 200px up)
      child: Container(
        width: screenWidth * 0.95,
        margin: EdgeInsets.symmetric(horizontal: screenWidth * 0.025, vertical: 40),
        child: Column(
          children: [
            _buildHeader(),
            const SizedBox(height: 30),
            _buildCarousel(isMobile),
            const SizedBox(height: 20),
            _buildDots(),
          ],
        ),
      ).animate().fadeIn(duration: 800.ms).slideY(begin: 0.2, end: 0),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        const Text(
          'Love Found Here',
          style: TextStyle(
            fontFamily: 'PlayfairDisplay',
            fontSize: 36,
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Container(
          width: 80,
          height: 4,
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFFE52D71), Color(0xFFFFD700)]),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Real couples. Real connections. Real African love.',
          style: TextStyle(fontFamily: 'DancingScript', fontSize: 18, color: Colors.white70),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  // FIXED: carouselController now accepts CarouselSliderController
  Widget _buildCarousel(bool isMobile) {
    return CarouselSlider(
      carouselController: _controller,
      items: _stories.map((s) => _buildStoryCard(s, isMobile)).toList(),
      options: CarouselOptions(
        height: isMobile ? 380 : 420,
        viewportFraction: 0.85,
        enlargeCenterPage: true,
        autoPlay: true,
        autoPlayInterval: const Duration(seconds: 7),
        onPageChanged: (index, reason) => setState(() => _currentIndex = index),
      ),
    );
  }

  Widget _buildStoryCard(Map<String, String> story, bool isMobile) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                story['image']!,
                fit: BoxFit.cover,
                color: Colors.black.withOpacity(0.5),
                colorBlendMode: BlendMode.darken,
              ),
            ),
            Positioned.fill(
              child: Container(
                padding: EdgeInsets.all(isMobile ? 16 : 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundImage: AssetImage(story['image']!),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                story['name']!,
                                style: const TextStyle(
                                  fontFamily: 'PlayfairDisplay',
                                  fontSize: 18,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                story['location']!,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.favorite, color: Color(0xFFE52D71), size: 20),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: Text(
                        story['story']!,
                        style: const TextStyle(
                          fontFamily: 'DancingScript',
                          fontSize: 15,
                          color: Colors.white,
                          height: 1.4,
                        ),
                      ),
                    ),
                    const Row(
                      children: [
                        Icon(Icons.star, color: Color(0xFFFFD700), size: 16),
                        Icon(Icons.star, color: Color(0xFFFFD700), size: 16),
                        Icon(Icons.star, color: Color(0xFFFFD700), size: 16),
                        Icon(Icons.star, color: Color(0xFFFFD700), size: 16),
                        Icon(Icons.star, color: Color(0xFFFFD700), size: 16),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 600.ms)
        .scale(begin: const Offset(0.95, 0.95), end: const Offset(1.0, 1.0));
  }

  Widget _buildDots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        _stories.length,
        (i) => AnimatedContainer(
          duration: 300.ms,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: _currentIndex == i ? 24 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: _currentIndex == i ? const Color(0xFFE52D71) : Colors.white.withOpacity(0.5),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ),
    );
  }
}