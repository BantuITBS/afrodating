// lib/widgets/home/profiles_section.dart
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter_animate/flutter_animate.dart';

class ProfilesSection extends StatelessWidget {
  const ProfilesSection({super.key});

  final List<Map<String, String>> profiles = const [
    {
      'name': 'Aisha',
      'age': '28',
      'location': 'Lagos, Nigeria',
      'image': 'assets/images/ad13.jpeg',
      'bio': 'Loves Afrobeat and deep conversations',
    },
    {
      'name': 'Kwame',
      'age': '32',
      'location': 'Accra, Ghana',
      'image': 'assets/images/ad15.jpeg',
      'bio': 'Entrepreneur | Traveler | Foodie',
    },
    {
      'name': 'Zuri',
      'age': '26',
      'location': 'Nairobi, Kenya',
      'image': 'assets/images/ad17.jpeg',
      'bio': 'Artist painting the beauty of Africa',
    },
    {
      'name': 'Tunde',
      'age': '30',
      'location': 'Abuja, Nigeria',
      'image': 'assets/images/ad18.jpeg',
      'bio': 'Tech bro with a heart of gold',
    },
    {
      'name': 'Fatima',
      'age': '29',
      'location': 'Dakar, Senegal',
      'image': 'assets/images/ad23.jpeg',
      'bio': 'Fashion designer inspired by tradition',
    },
    {
      'name': 'Chidi',
      'age': '31',
      'location': 'Johannesburg, SA',
      'image': 'assets/images/ad6.jpeg',
      'bio': 'Musician | Poet | Dreamer',
    },
    {
      'name': 'Amara',
      'age': '27',
      'location': 'Addis Ababa, Ethiopia',
      'image': 'assets/images/ad7.jpeg',
      'bio': 'Coffee lover and sunrise chaser',
    },
    {
      'name': 'Ebo',
      'age': '33',
      'location': 'Kumasi, Ghana',
      'image': 'assets/images/ad8.jpeg',
      'bio': 'Teacher shaping young minds',
    },
    {
      'name': 'Nia',
      'age': '25',
      'location': 'Cape Town, SA',
      'image': 'assets/images/ad9.jpeg',
      'bio': 'Yoga instructor | Ocean soul',
    },
    {
      'name': 'Kofi',
      'age': '29',
      'location': 'Dar es Salaam, Tanzania',
      'image': 'assets/images/ad10.jpeg',
      'bio': 'Photographer capturing African stories',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: const Offset(0, -150), // Changed from -70 to -150 (moved 150px up)
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final crossAxisCount = constraints.maxWidth > 800
                  ? 5
                  : (constraints.maxWidth > 600 ? 4 : 2);

              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  childAspectRatio: 0.75,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                ),
                itemCount: profiles.length,
                itemBuilder: (context, index) {
                  return _buildProfileCard(
                    context: context,
                    profile: profiles[index],
                    index: index,
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  void _handleInteraction(BuildContext context, String action, String name) {
    const isLoggedIn = false;

    if (!isLoggedIn) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please log in to $action $name'),
          backgroundColor: const Color(0xFFE52D71),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  Widget _buildProfileCard({
    required BuildContext context,
    required Map<String, String> profile,
    required int index,
  }) {
    return GestureDetector(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please log in to view profile'),
            backgroundColor: Color(0xFFE52D71),
            duration: Duration(seconds: 2),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: const LinearGradient(
            colors: [Color(0xFFE52D71), Color(0xFF2C003E)],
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
            // Image section - Made background transparent
            Expanded(
              flex: 3,
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                child: Container(
                  color: Colors.transparent, // Transparent background
                  child: Image.asset(
                    profile['image']!,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.transparent, // Changed to transparent
                        child: const Icon(Icons.person, size: 40, color: Colors.white70),
                      );
                    },
                  ),
                ),
              ),
            ),
            // Content section
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${profile['name']}, ${profile['age']}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        fontSize: 16,
                      ),
                    ),
                    Row(
                      children: [
                        const Icon(FontAwesomeIcons.locationDot, size: 12, color: Colors.white70),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            profile['location']!,
                            style: const TextStyle(color: Colors.white70, fontSize: 12),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      profile['bio']!,
                      style: const TextStyle(color: Colors.white60, fontSize: 11),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    // Action buttons section
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        // Like button
                        GestureDetector(
                          onTap: () => _handleInteraction(context, 'like', profile['name']!),
                          child: const Icon(
                            FontAwesomeIcons.thumbsUp, 
                            size: 16, 
                            color: Colors.blue,
                          ),
                        ),
                        // Love button
                        GestureDetector(
                          onTap: () => _handleInteraction(context, 'love', profile['name']!),
                          child: const Icon(
                            FontAwesomeIcons.solidHeart, 
                            size: 16, 
                            color: Color(0xFFE52D71),
                          ),
                        ),
                        // Fire button
                        GestureDetector(
                          onTap: () => _handleInteraction(context, 'admire', profile['name']!),
                          child: const Icon(
                            FontAwesomeIcons.fire, 
                            size: 16, 
                            color: Colors.orange,
                          ),
                        ),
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
        .animate(delay: (100 * (index % 5)).ms)
        .scale(
          begin: const Offset(0.9, 0.9),
          end: const Offset(1.0, 1.0),
          duration: 400.ms,
          curve: Curves.easeOutCubic,
        )
        .fadeIn(duration: 500.ms);
  }
}