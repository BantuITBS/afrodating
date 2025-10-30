// lib/widgets/home/app_download_and_footer.dart
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class AppDownloadAndFooter extends StatelessWidget {
  const AppDownloadAndFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final currentYear = DateTime.now().year; // Dynamic year

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(30), // Reduced overall padding
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFE52D71), Color(0xFF2C003E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min, // Takes minimum vertical space
        children: [
          // Combined App Download and Footer content
          Column(
            children: [
              // App Download Content
              const Column(
                children: [
                  Text(
                    'Download Our App',
                    style: TextStyle(
                      fontSize: 28, // Slightly smaller
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontFamily: 'PlayfairDisplay',
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 12), // Reduced spacing
                  Text(
                    'Connect with African singles wherever you are',
                    style: TextStyle(
                      fontSize: 16, // Slightly smaller
                      color: Colors.white70,
                      fontFamily: 'DancingScript',
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
              const SizedBox(height: 20), // Reduced spacing
              
              // App Store Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton.icon(
                    onPressed: () {},
                    icon: const FaIcon(FontAwesomeIcons.apple),
                    label: const Text('App Store'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12), // Reduced padding
                    ),
                  ),
                  const SizedBox(width: 15), // Reduced spacing
                  ElevatedButton.icon(
                    onPressed: () {},
                    icon: const FaIcon(FontAwesomeIcons.googlePlay),
                    label: const Text('Google Play'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12), // Reduced padding
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 25), // Reduced spacing before footer
              const Divider(color: Colors.white30, height: 1),
              const SizedBox(height: 20), // Reduced spacing
              
              // Footer Content
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Brand and tagline
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'AfroDating',
                          style: TextStyle(
                            fontFamily: 'DancingScript',
                            fontSize: 24, // Slightly smaller
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 4), // Reduced spacing
                        Text(
                          'Connecting African Hearts Worldwide',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 12, // Smaller font
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  // Social media icons
                  Row(
                    children: [
                      IconButton(
                        onPressed: () {},
                        icon: const FaIcon(FontAwesomeIcons.instagram, color: Colors.white70, size: 18), // Smaller icons
                        padding: const EdgeInsets.all(6), // Reduced padding
                      ),
                      IconButton(
                        onPressed: () {},
                        icon: const FaIcon(FontAwesomeIcons.xTwitter, color: Colors.white70, size: 18), // Updated to X icon
                        padding: const EdgeInsets.all(6), // Reduced padding
                      ),
                      IconButton(
                        onPressed: () {},
                        icon: const FaIcon(FontAwesomeIcons.facebook, color: Colors.white70, size: 18), // Smaller icons
                        padding: const EdgeInsets.all(6), // Reduced padding
                      ),
                    ],
                  ),
                ],
              ),
              
              const SizedBox(height: 15), // Reduced spacing
              
              // Copyright with dynamic year
              Text(
                '© $currentYear AfroDating. All rights reserved.',
                style: const TextStyle(
                  color: Colors.white60,
                  fontSize: 12, // Smaller font
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ],
      ),
    );
  }
}