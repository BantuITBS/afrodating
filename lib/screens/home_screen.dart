// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:ui' show ImageFilter;
import '../providers/theme_provider.dart';
import '../widgets/common/modal_shell.dart';
import '../widgets/home/hero_section.dart';
import '../widgets/home/profiles_section.dart' as profiles;
import '../widgets/home/success_stories.dart';
import '../widgets/home/app_download_and_footer.dart';
import './signup_page.dart'; // Import the new signup page

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final ScrollController _scrollController = ScrollController();
  String? _activeModal;

  void _openModal(String modalId) {
    setState(() => _activeModal = modalId);
  }

  void _closeModal() {
    setState(() => _activeModal = null);
  }

  void _navigateToSignup() {
    _closeModal();
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SignupPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: _buildAppBar(),
      body: Stack(
        children: [
          _buildBackground(),
          _buildContent(),
          if (_activeModal != null) _buildModalOverlay(context, _activeModal!),
        ],
      ),
    );
  }

  Widget _buildBackground() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFE52D71),
            Color(0xFF2C003E),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      flexibleSpace: ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(color: Colors.black.withOpacity(0.3)),
        ),
      ),
      title: Row(
        children: [
          Container(
            width: 35.2,
            height: 35.2,
            child: ShaderMask(
              shaderCallback: (Rect bounds) {
                return LinearGradient(
                  colors: [
                    Colors.red,
                    Colors.yellow,
                    Colors.green,
                  ],
                  stops: [0.0, 0.5, 1.0],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ).createShader(bounds);
              },
              child: Icon(Icons.favorite, color: Colors.white, size: 35.2)
                  .animate(onPlay: (c) => c.repeat(reverse: true))
                  .scaleXY(begin: 1.0, end: 1.15, duration: 2000.ms, curve: Curves.easeInOut),
            ),
          ),
          const SizedBox(width: 10),
          const Text(
            'AfroDating',
            style: TextStyle(fontFamily: 'DancingScript', fontSize: 30, fontWeight: FontWeight.w700, color: Colors.white),
          ),
        ],
      ),
      actions: [
        Stack(
          children: [
            IconButton(
              icon: const Icon(Icons.notifications_none, color: Colors.white, size: 24),
              onPressed: () => _openModal('promotions'),
            ),
            Positioned(
              right: 8,
              top: 8,
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFD700),
                  borderRadius: BorderRadius.circular(6),
                ),
                constraints: const BoxConstraints(
                  minWidth: 12,
                  minHeight: 12,
                ),
                child: const Text(
                  '!',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(width: 8),
        TextButton(
          onPressed: () => _openModal('login'), 
          child: const Text('Login', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600))
        ),
        const SizedBox(width: 8),
        ElevatedButton(
          onPressed: () => _openModal('signup'), // Updated to open modal instead of direct navigation
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFE52D71),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          ),
          child: const Text('Sign Up', style: TextStyle(fontWeight: FontWeight.w600)),
        ),
        const SizedBox(width: 8),
        ElevatedButton(
          onPressed: () => _openModal('safety'),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF2C003E),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          ),
          child: Row(
            children: [
              Icon(FontAwesomeIcons.shieldHalved, size: 16)
                  .animate(onPlay: (c) => c.repeat())
                  .shimmer(duration: 2000.ms, delay: 1000.ms)
                  .tint(color: const Color(0xFFFFD700)),
              const SizedBox(width: 6),
              const Text('Safety First', style: TextStyle(fontWeight: FontWeight.w600))
            ],
          ),
        ).animate(onPlay: (c) => c.repeat(reverse: true))
         .scaleXY(begin: 1.0, end: 1.05, duration: 1500.ms, curve: Curves.easeInOut)
         .fade(begin: 0.9, end: 1.0, duration: 1500.ms),
        const SizedBox(width: 16),
      ],
    );
  }

  Widget _buildContent() {
    return SingleChildScrollView(
      controller: _scrollController,
      child: Column(
        children: [
          // Hero Section - Full width (99%)
          Container(
            height: MediaQuery.of(context).size.height * 0.85,
            width: double.infinity,
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
              child: const HeroSection(),
            ),
          ),
         
          // Smart Love, Safe Connections Section
          _buildMergedFeaturesSection(),
         
          // Main Content with proper spacing
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
            child: Column(
              children: [
                // Featured Profiles Section
                Column(
                  children: [
                    _buildFeaturedProfilesHeader(),
                    const SizedBox(height: 10),
                    const profiles.ProfilesSection(),
                  ],
                ),
               
                // Success Stories Section - Moved up with 5px gap below
                Container(
                  margin: const EdgeInsets.only(top: 40, bottom: 5),
                  child: const SuccessStoriesSection(),
                ),
               
                // Motivational Section - MOVED UP
                Container(
                  margin: const EdgeInsets.only(top: 0), // CHANGED from 5 to 0
                  child: _buildMotivationalSection(),
                ),
               
                // Footer with 10px bottom clearance
                Container(
                  margin: const EdgeInsets.only(top: 0, bottom: 10), // CHANGED from 5 to 0
                  child: const AppDownloadAndFooter(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMotivationalSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 20),
      margin: EdgeInsets.zero,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFE52D71).withOpacity(0.15),
            Color(0xFF2C003E).withOpacity(0.25),
            Color(0xFF2C003E).withOpacity(0.4),
          ],
          stops: [0.0, 0.5, 1.0],
        ),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: Colors.white.withOpacity(0.2),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0xFFE52D71).withOpacity(0.3),
            blurRadius: 40,
            spreadRadius: 5,
            offset: Offset(0, 10),
          ),
          BoxShadow(
            color: Color(0xFF2C003E).withOpacity(0.4),
            blurRadius: 20,
            spreadRadius: -5,
            offset: Offset(0, -5),
          ),
        ],
      ),
      child: Column(
        children: [
          // Animated Title Section
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFFE52D71).withOpacity(0.2),
                  Color(0xFF2C003E).withOpacity(0.3),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.white.withOpacity(0.1),
                width: 1,
              ),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.star, color: Color(0xFFFFD700), size: 28)
                        .animate(onPlay: (c) => c.repeat(reverse: true))
                        .scaleXY(begin: 1, end: 1.2, duration: 2000.ms)
                        .shimmer(delay: 1000.ms, duration: 2000.ms),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Text(
                        'Your African Flame Awaits',
                        style: TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          fontFamily: 'PlayfairDisplay',
                          letterSpacing: 0.5,
                          shadows: [
                            Shadow(
                              color: Colors.black.withOpacity(0.3),
                              blurRadius: 10,
                              offset: Offset(2, 2),
                            ),
                          ],
                        ),
                        textAlign: TextAlign.center,
                      ).animate().fadeIn(duration: 800.ms).slideY(begin: 0.3, end: 0),
                    ),
                    Icon(Icons.star, color: Color(0xFFFFD700), size: 28)
                        .animate(onPlay: (c) => c.repeat(reverse: true))
                        .scaleXY(begin: 1.2, end: 1, duration: 2000.ms)
                        .shimmer(delay: 500.ms, duration: 2000.ms),
                  ],
                ),
               
                const SizedBox(height: 12),
               
                Text(
                  'From Cape Town to Cairo, Lagos to London, Nairobi to New York',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFFFFD700),
                    fontStyle: FontStyle.italic,
                    letterSpacing: 0.3,
                  ),
                  textAlign: TextAlign.center,
                ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.2, end: 0),
              ],
            ),
          ),
         
          const SizedBox(height: 30),
         
          // Simplified Feature Points - No Colorful Tiles
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > 768;
             
              if (isWide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _buildSimpleMotivationPoint(
                        icon: Icons.public,
                        title: 'Across the Continent',
                        description: 'Connect with authentic African singles in every corner of our beautiful continent, from vibrant cities to serene villages.',
                        color: const Color(0xFFE52D71),
                        delay: 0,
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: _buildSimpleMotivationPoint(
                        icon: Icons.flight_takeoff,
                        title: 'Around the World',
                        description: 'Find your perfect match among the African diaspora worldwide, building bridges across continents and cultures.',
                        color: const Color(0xFF2C003E),
                        delay: 200,
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: _buildSimpleMotivationPoint(
                        icon: Icons.celebration,
                        title: 'Your Love Story',
                        description: 'Begin your journey to finding meaningful connection, where every chapter leads to authentic African love.',
                        color: const Color(0xFFFFD700),
                        delay: 400,
                      ),
                    ),
                  ],
                );
              } else {
                return Column(
                  children: [
                    _buildSimpleMotivationPoint(
                      icon: Icons.public,
                      title: 'Across the Continent',
                      description: 'Connect with authentic African singles in every corner of our beautiful continent, from vibrant cities to serene villages.',
                      color: const Color(0xFFE52D71),
                      delay: 0,
                    ),
                    const SizedBox(height: 20),
                    _buildSimpleMotivationPoint(
                      icon: Icons.flight_takeoff,
                      title: 'Around the World',
                      description: 'Find your perfect match among the African diaspora worldwide, building bridges across continents and cultures.',
                      color: const Color(0xFF2C003E),
                      delay: 200,
                    ),
                    const SizedBox(height: 20),
                    _buildSimpleMotivationPoint(
                      icon: Icons.celebration,
                      title: 'Your Love Story',
                      description: 'Begin your journey to finding meaningful connection, where every chapter leads to authentic African love.',
                      color: const Color(0xFFFFD700),
                      delay: 400,
                    ),
                  ],
                );
              }
            },
          ),
         
          const SizedBox(height: 30),
         
          // Enhanced Call-to-Action Card
          Container(
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFFE52D71).withOpacity(0.8),
                  Color(0xFF2C003E).withOpacity(0.9),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(25),
              border: Border.all(
                color: Colors.white.withOpacity(0.3),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Color(0xFFE52D71).withOpacity(0.4),
                  blurRadius: 25,
                  spreadRadius: 5,
                  offset: Offset(0, 10),
                ),
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 15,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFFE52D71), Color(0xFFFD6E8A)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Color(0xFFE52D71).withOpacity(0.6),
                        blurRadius: 15,
                        offset: Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.favorite,
                    color: Colors.white,
                    size: 35,
                  ).animate(onPlay: (c) => c.repeat(reverse: true))
                   .scaleXY(begin: 1, end: 1.15, duration: 1500.ms, curve: Curves.easeInOut)
                   .fade(begin: 0.8, end: 1, duration: 1500.ms),
                ),
               
                const SizedBox(width: 20),
               
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Ready to Find Your Perfect Match?',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: 0.3,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Join thousands of authentic African singles finding meaningful connections and building lasting relationships in a safe, culturally-rich environment.',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white.withOpacity(0.9),
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
               
                const SizedBox(width: 20),
               
                ElevatedButton(
                  onPressed: () => _openModal('signup'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Color(0xFFE52D71),
                    padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 8,
                    shadowColor: Color(0xFFE52D71).withOpacity(0.5),
                  ),
                  child: const Text(
                    'Find Love Now',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      letterSpacing: 0.5,
                    ),
                  ),
                ).animate().scaleXY(begin: 0.9, end: 1.0, duration: 600.ms).shimmer(duration: 2000.ms),
              ],
            ),
          ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.3, end: 0),
        ],
      ),
    );
  }

  Widget _buildSimpleMotivationPoint({
    required IconData icon,
    required String title,
    required String description,
    required Color color,
    required int delay,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
              border: Border.all(
                color: color.withOpacity(0.3),
                width: 2,
              ),
            ),
            child: Icon(
              icon,
              color: color,
              size: 30,
            ),
          ).animate(delay: delay.ms)
           .scaleXY(begin: 0.5, end: 1, duration: 600.ms, curve: Curves.elasticOut)
           .fadeIn(duration: 800.ms),
         
          const SizedBox(width: 16),
         
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: color,
                    fontFamily: 'PlayfairDisplay',
                    letterSpacing: 0.3,
                  ),
                ).animate(delay: (delay + 200).ms)
                 .fadeIn(duration: 600.ms)
                 .slideY(begin: 0.2, end: 0),
               
                const SizedBox(height: 8),
               
                Text(
                  description,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    height: 1.5,
                    fontWeight: FontWeight.w400,
                  ),
                ).animate(delay: (delay + 400).ms)
                 .fadeIn(duration: 600.ms)
                 .slideY(begin: 0.1, end: 0),
              ],
            ),
          ),
        ],
      ),
    ).animate(delay: delay.ms)
     .fadeIn(duration: 800.ms);
  }

  Widget _buildMergedFeaturesSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
      child: Column(
        children: [
          Text(
            '✨ Smart Love, Safe Connections ✨',
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              fontFamily: 'PlayfairDisplay',
            ),
            textAlign: TextAlign.center,
          ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.3, end: 0),
         
          const SizedBox(height: 4),
         
          Text(
            'Powered by Advanced AI • Protected by Real Humans',
            style: TextStyle(
              fontSize: 16,
              color: Colors.white70,
              fontFamily: 'DancingScript',
            ),
            textAlign: TextAlign.center,
          ).animate().fadeIn(delay: 200.ms),
         
          const SizedBox(height: 15),
         
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > 768;
              final crossAxisCount = isWide ? 3 : 1;
             
              return Column(
                children: [
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: crossAxisCount,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: isWide ? 2.2 : 2.0,
                    children: [
                      _buildFeatureTile(
                        icon: Icons.psychology_alt,
                        title: '🤖 AI Matchmaking',
                        description: 'Our AI analyzes compatibility beyond surface level, learning your preferences for genuine compatibility.',
                        gradient: [const Color(0xFF667eea), const Color(0xFF764ba2)],
                        delay: 0,
                      ),
                      _buildFeatureTile(
                        icon: Icons.security,
                        title: '🛡️ Advanced Security',
                        description: 'Every profile undergoes AI-powered verification with zero tolerance for fraud, harassment, or criminal activity.',
                        gradient: [const Color(0xFFf093fb), const Color(0xFFf5576c)],
                        delay: 100,
                      ),
                      _buildFeatureTile(
                        icon: Icons.gpp_good,
                        title: '⚡ Safe Community',
                        description: 'We reserve the right to suspend, terminate, or report members when our systems detect harmful behavior.',
                        gradient: [const Color(0xFF4facfe), const Color(0xFF00f2fe)],
                        delay: 200,
                      ),
                    ],
                  ),
                 
                  const SizedBox(height: 8),
                 
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: crossAxisCount,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: isWide ? 2.2 : 2.0,
                    children: [
                      _buildFeatureTile(
                        icon: FontAwesomeIcons.heart,
                        title: '💖 Soulmate Matching',
                        description: 'Find your perfect match with our advanced compatibility algorithm and meaningful connection tools.',
                        gradient: [const Color(0xFFE52D71), const Color(0xFFFF6B6B)],
                        delay: 300,
                      ),
                      _buildFeatureTile(
                        icon: FontAwesomeIcons.lock,
                        title: '🔒 Private Connections',
                        description: 'Chat securely and build meaningful relationships in a safe, protected space designed for genuine connections.',
                        gradient: [const Color(0xFF2C003E), const Color(0xFF6A11CB)],
                        delay: 400,
                      ),
                      _buildFeatureTile(
                        icon: FontAwesomeIcons.star,
                        title: '⭐ Romantic Experiences',
                        description: 'Plan perfect dates and create unforgettable memories together with our curated dating experiences.',
                        gradient: [const Color(0xFFFFD700), const Color(0xFFFFA000)],
                        delay: 500,
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
         
          const SizedBox(height: 15),
         
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withOpacity(0.2)),
            ),
            child: Column(
              children: [
                Text(
                  '🚀 Join Thousands of African Singles',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
               
                const SizedBox(height: 10),
               
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFFE52D71).withOpacity(0.9),
                        const Color(0xFF2C003E).withOpacity(0.9),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFE52D71).withOpacity(0.4),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.celebration, color: Colors.white, size: 24),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Ready for Real Connections?',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Join authentic African singles finding love safely with advanced AI protection',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.white.withOpacity(0.9),
                              ),
                            ),
                          ],
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () => _openModal('signup'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFFE52D71),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                        ),
                        child: const Text(
                          'Get Started',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
                        ),
                      ),
                    ],
                  ),
                ).animate().scaleXY(begin: 0.95, end: 1.0, duration: 600.ms).shimmer(duration: 2000.ms),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // NEW SIGNUP MODAL METHOD
  Widget _buildSignupModal(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width * 0.4,
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3), // 30% transparent overlay
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Animated Heart Icon
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withOpacity(0.3),
                    width: 2,
                  ),
                ),
                child: Icon(
                  Icons.favorite,
                  color: Colors.white,
                  size: 40,
                ).animate(onPlay: (c) => c.repeat(reverse: true))
                 .scaleXY(begin: 1.0, end: 1.2, duration: 1500.ms)
                 .fade(begin: 0.7, end: 1.0, duration: 1500.ms),
              ),
              
              const SizedBox(height: 20),
              
              Text(
                'Ready to Find Your Perfect Match? 💕',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  fontStyle: FontStyle.italic,
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 15),
              
              Text(
                'Join thousands of African singles finding love and building meaningful connections in a safe, authentic environment.',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 14,
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 25),
              
              // Action Buttons
              Column(
                children: [
                  ElevatedButton(
                    onPressed: _navigateToSignup,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE52D71),
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                    ),
                    child: const Text(
                      'Start Your Love Journey',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 12),
                  
                  OutlinedButton(
                    onPressed: _closeModal,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white70),
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                    ),
                    child: const Text('Maybe Later'),
                  ),
                ],
              ),
              
              const SizedBox(height: 15),
              
              Text(
                'Your soulmate is waiting... ✨',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureTile({
    required IconData icon,
    required String title,
    required String description,
    required List<Color> gradient,
    required int delay,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
            spreadRadius: 1,
          ),
          BoxShadow(
            color: Colors.white.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -4),
            spreadRadius: 1,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.white.withOpacity(0.2),
                width: 1.5,
              ),
            ),
            child: Stack(
              children: [
                // Etched/Raised effect background
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.white.withOpacity(0.05),
                        Colors.white.withOpacity(0.02),
                        Colors.white.withOpacity(0.08),
                      ],
                    ),
                  ),
                ),
               
                // Content
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Icon with etched effect
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(25),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.3),
                            width: 2,
                          ),
                          boxShadow: [
                            // Raised shadow
                            BoxShadow(
                              color: Colors.white.withOpacity(0.1),
                              blurRadius: 4,
                              offset: const Offset(-2, -2),
                            ),
                            // Etched shadow
                            BoxShadow(
                              color: Colors.black.withOpacity(0.3),
                              blurRadius: 4,
                              offset: const Offset(2, 2),
                            ),
                          ],
                        ),
                        child: Icon(
                          icon,
                          size: 20,
                          color: Colors.white,
                          shadows: [
                            Shadow(
                              color: Colors.black.withOpacity(0.5),
                              blurRadius: 2,
                              offset: const Offset(1, 1),
                            ),
                            Shadow(
                              color: Colors.white.withOpacity(0.2),
                              blurRadius: 2,
                              offset: const Offset(-1, -1),
                            ),
                          ],
                        ),
                      ),
                     
                      const SizedBox(height: 8),
                     
                      // Title with etched/raised effect
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          fontFamily: 'PlayfairDisplay',
                          shadows: [
                            // Etched effect (dark shadow for depth)
                            Shadow(
                              color: Colors.black.withOpacity(0.8),
                              blurRadius: 2,
                              offset: const Offset(1, 1),
                            ),
                            // Raised effect (light highlight)
                            Shadow(
                              color: Colors.white.withOpacity(0.3),
                              blurRadius: 2,
                              offset: const Offset(-1, -1),
                            ),
                          ],
                        ),
                        textAlign: TextAlign.center,
                      ),
                     
                      const SizedBox(height: 4),
                     
                      // Description with etched/raised effect
                      Text(
                        description,
                        style: TextStyle(
                          color: Colors.white,
                          height: 1.4,
                          fontSize: 11,
                          shadows: [
                            // Etched effect
                            Shadow(
                              color: Colors.black.withOpacity(0.6),
                              blurRadius: 1,
                              offset: const Offset(0.5, 0.5),
                            ),
                            // Raised effect
                            Shadow(
                              color: Colors.white.withOpacity(0.2),
                              blurRadius: 1,
                              offset: const Offset(-0.5, -0.5),
                            ),
                          ],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ).animate(delay: delay.ms)
     .scaleXY(begin: 0.9, end: 1.0, duration: 500.ms)
     .fadeIn(duration: 600.ms);
  }

  Widget _buildFeaturedProfilesHeader() {
    return Column(
      children: [
        Text(
          '🌟 Featured Profiles',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            fontFamily: 'PlayfairDisplay',
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        Text(
          'Meet authentic African singles ready for meaningful connections',
          style: TextStyle(
            fontSize: 14,
            color: Colors.white70,
            fontFamily: 'DancingScript',
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildLoginModal(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    bool useEmailLogin = true;
    return StatefulBuilder(
      builder: (context, setState) {
        return Container(
          width: MediaQuery.of(context).size.width * 0.34,
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFFE52D71), Color(0xFF2C003E)]),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.withOpacity(0.3)),
          ),
          child: Form(
            key: formKey,
            child: ModalShell(
              title: 'Login to AfroDating',
              onClose: _closeModal,
              body: Column(mainAxisSize: MainAxisSize.min, children: [
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  ChoiceChip(
                    label: Row(
                      children: [
                        Icon(Icons.email_outlined, size: 16, color: useEmailLogin ? Colors.white : Colors.grey),
                        const SizedBox(width: 4),
                        Text('Email Login', style: TextStyle(color: useEmailLogin ? Colors.white : Colors.grey)),
                      ],
                    ),
                    selected: useEmailLogin,
                    onSelected: (_) => setState(() => useEmailLogin = true),
                    selectedColor: const Color(0xFFE52D71),
                  ).animate(delay: 100.ms).fadeIn(duration: 300.ms).scaleXY(begin: 0.95, end: 1.0),
                  const SizedBox(width: 10),
                  ChoiceChip(
                    label: Row(
                      children: [
                        Icon(Icons.person_outline, size: 16, color: !useEmailLogin ? Colors.white : Colors.grey),
                        const SizedBox(width: 4),
                        Text('Username/Password', style: TextStyle(color: !useEmailLogin ? Colors.white : Colors.grey)),
                      ],
                    ),
                    selected: !useEmailLogin,
                    onSelected: (_) => setState(() => useEmailLogin = false),
                    selectedColor: const Color(0xFFE52D71),
                  ).animate(delay: 200.ms).fadeIn(duration: 300.ms).scaleXY(begin: 0.95, end: 1.0),
                ]),
                const SizedBox(height: 20),
                if (useEmailLogin)
                  TextFormField(
                    decoration: const InputDecoration(
                      labelText: 'Email', 
                      labelStyle: TextStyle(color: Colors.white70),
                      prefixIcon: Icon(Icons.email_outlined, color: Colors.white70),
                    ),
                    style: const TextStyle(color: Colors.white),
                    validator: (v) => v!.isEmpty ? 'Email required' : !RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(v) ? 'Invalid email' : null,
                  ).animate(delay: 300.ms).fadeIn(duration: 400.ms).slideY(begin: 0.2, end: 0)
                else ...[
                  TextFormField(
                    decoration: const InputDecoration(
                      labelText: 'Username', 
                      prefixIcon: Icon(Icons.person_outline, color: Colors.white70),
                    ),
                    style: const TextStyle(color: Colors.white),
                  ).animate(delay: 300.ms).fadeIn(duration: 400.ms).slideY(begin: 0.2, end: 0),
                  const SizedBox(height: 16),
                  TextFormField(
                    decoration: const InputDecoration(
                      labelText: 'Password', 
                      prefixIcon: Icon(Icons.lock_outline, color: Colors.white70),
                    ),
                    obscureText: true, 
                    style: const TextStyle(color: Colors.white),
                  ).animate(delay: 400.ms).fadeIn(duration: 400.ms).slideY(begin: 0.2, end: 0),
                ],
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Login successful!'), backgroundColor: Colors.green),
                      );
                      _closeModal();
                      Navigator.pushNamed(context, '/interaction');
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE52D71).withOpacity(0.9),
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.login, color: Colors.white, size: 18),
                      const SizedBox(width: 8),
                      Text(useEmailLogin ? 'Send Magic Link' : 'Login', style: const TextStyle(fontWeight: FontWeight.w600)),
                    ],
                  ),
                ).animate(delay: 500.ms).fadeIn(duration: 400.ms).scaleXY(begin: 0.95, end: 1.0, curve: Curves.elasticOut),
                TextButton(
                  onPressed: () => _openModal('signup'),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.person_add, color: Colors.white70, size: 16),
                      const SizedBox(width: 4),
                      const Text('No account? Sign up', style: TextStyle(color: Colors.white70))
                    ],
                  ),
                ).animate(delay: 600.ms).fadeIn(duration: 300.ms),
                TextButton(
                  onPressed: () {}, 
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.key, color: Color(0xFFE52D71), size: 16),
                      const SizedBox(width: 4),
                      const Text('Forgot password?', style: TextStyle(color: Color(0xFFE52D71)))
                    ],
                  ),
                ).animate(delay: 700.ms).fadeIn(duration: 300.ms),
              ]),
            ),
          ),
        );
      },
    );
  }
  Widget _buildPromotionsModal(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width * 0.85,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFE52D71), Color(0xFF2C003E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.5),
            blurRadius: 30,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.3),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.local_offer, color: Color(0xFFFFD700), size: 24),
                const SizedBox(width: 12),
                const Text(
                  'Special Offers & Events',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    fontFamily: 'PlayfairDisplay',
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white70, size: 20),
                  onPressed: _closeModal,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ),
         
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildPromotionCard(
                    icon: Icons.workspace_premium,
                    title: '🌟 Premium Launch Offer',
                    subtitle: 'Limited Time Only',
                    description: 'Get 50% off on Premium Membership for the first 3 months. Access advanced features and priority matching!',
                    color: const Color(0xFFFFD700),
                    deadline: 'Ends in 7 days',
                  ),
                 
                  const SizedBox(height: 10),
                 
                  _buildPromotionCard(
                    icon: Icons.favorite,
                    title: '💖 Valentine\'s Special Event',
                    subtitle: 'February 14th',
                    description: 'Join our virtual speed dating event with African singles worldwide. Special gifts for matched couples!',
                    color: const Color(0xFFE52D71),
                    deadline: 'Registration open',
                  ),
                 
                  const SizedBox(height: 10),
                 
                  _buildPromotionCard(
                    icon: Icons.group_add,
                    title: '👥 Refer & Earn',
                    subtitle: 'Earn Rewards',
                    description: 'Refer friends and get premium features for free. Both you and your friend get 1 month premium!',
                    color: const Color(0xFF4CAF50),
                    deadline: 'Ongoing',
                  ),
                 
                  const SizedBox(height: 10),
                 
                  _buildPromotionCard(
                    icon: Icons.celebration,
                    title: '🎉 AfroCultural Mixer',
                    subtitle: 'Monthly Event',
                    description: 'Connect with singles who share your cultural background. Traditional games, music, and authentic cuisine!',
                    color: const Color(0xFF9C27B0),
                    deadline: 'Next: March 15th',
                  ),
                 
                  const SizedBox(height: 12),
                 
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: Colors.white.withOpacity(0.3)),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'Ready to Find Your Perfect Match?',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            fontFamily: 'PlayfairDisplay',
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Join thousands of successful couples who found love through AfroDating',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () => _openModal('signup'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFFFD700),
                                  foregroundColor: Colors.black,
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(25),
                                  ),
                                ),
                                child: const Text(
                                  'Join Now',
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton(
                                onPressed: _closeModal,
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.white,
                                  side: const BorderSide(color: Colors.white70),
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(25),
                                  ),
                                ),
                                child: const Text('Maybe Later', style: TextStyle(fontSize: 12)),
                              ),
                            ),
                          ],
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

  Widget _buildPromotionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required String description,
    required Color color,
    required String deadline,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: color),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  deadline,
                  style: TextStyle(
                    color: color,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSafetyModal(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width * 0.95,
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFFE52D71), Color(0xFF2C003E)]),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.withOpacity(0.3)),
      ),
      child: ModalShell(
        title: '🛡️ Safety First - Your Protection Matters',
        onClose: _closeModal,
        body: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.65,
          ),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.only(top: 0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 5),
                 
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth > 600;
                     
                      if (isWide) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                children: [
                                  _buildSafetyCard(
                                    icon: Icons.security,
                                    title: '🔒 Online Safety',
                                    color: Colors.blue,
                                    points: [
                                      _buildSafetyPoint('🚫 Never share passwords or banking info'),
                                      _buildSafetyPoint('💰 Never send money to other users'),
                                      _buildSafetyPoint('🎯 Be cautious with personal details'),
                                      _buildSafetyPoint('📱 Use our secure messaging system'),
                                      _buildSafetyPoint('🚩 Report suspicious behavior immediately'),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  _buildSafetyCard(
                                    icon: Icons.gavel,
                                    title: '📋 Platform Guidelines',
                                    color: Colors.orange,
                                    points: [
                                      _buildSafetyPoint('🎂 You must be 18+ years old'),
                                      _buildSafetyPoint('🤝 Respect all members equally'),
                                      _buildSafetyPoint('✅ Obtain clear consent always'),
                                      _buildSafetyPoint('🚫 No harassment or hate speech'),
                                      _buildSafetyPoint('🔍 Verify profiles (we cannot guarantee identities)'),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                           
                            const SizedBox(width: 8),
                           
                            Expanded(
                              child: Column(
                                children: [
                                  _buildSafetyCard(
                                    icon: Icons.people,
                                    title: '📍 Meeting In Person',
                                    color: Colors.green,
                                    points: [
                                      _buildSafetyPoint('🏙️ Always meet in public places'),
                                      _buildSafetyPoint('👨‍👩‍👧‍👦 Inform friends or family'),
                                      _buildSafetyPoint('🚗 Arrange your own transportation'),
                                      _buildSafetyPoint('🧠 Stay sober and aware'),
                                      _buildSafetyPoint('💭 Trust your instincts'),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  _buildSafetyCard(
                                    icon: Icons.help_center,
                                    title: '🆘 Get Help & Support',
                                    color: Colors.red,
                                    points: [
                                      _buildSafetyPoint('⛔ Use emergency block feature'),
                                      _buildSafetyPoint('📞 Report to moderation team'),
                                      _buildSafetyPoint('👮 Contact authorities if needed'),
                                      _buildSafetyPoint('🌙 Reach 24/7 support'),
                                      _buildSafetyPoint('💬 Use in-app reporting tools'),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      } else {
                        return Column(
                          children: [
                            _buildSafetyCard(
                              icon: Icons.security,
                              title: '🔒 Online Safety',
                              color: Colors.blue,
                              points: [
                                _buildSafetyPoint('🚫 Never share passwords or banking info'),
                                _buildSafetyPoint('💰 Never send money to other users'),
                                _buildSafetyPoint('🎯 Be cautious with personal details'),
                                _buildSafetyPoint('📱 Use our secure messaging system'),
                                _buildSafetyPoint('🚩 Report suspicious behavior immediately'),
                              ],
                            ),
                            const SizedBox(height: 8),
                            _buildSafetyCard(
                              icon: Icons.gavel,
                              title: '📋 Platform Guidelines',
                              color: Colors.orange,
                              points: [
                                _buildSafetyPoint('🎂 You must be 18+ years old'),
                                _buildSafetyPoint('🤝 Respect all members equally'),
                                _buildSafetyPoint('✅ Obtain clear consent always'),
                                _buildSafetyPoint('🚫 No harassment or hate speech'),
                                _buildSafetyPoint('🔍 Verify profiles (we cannot guarantee identities)'),
                              ],
                            ),
                            const SizedBox(height: 8),
                            _buildSafetyCard(
                              icon: Icons.people,
                              title: '📍 Meeting In Person',
                              color: Colors.green,
                              points: [
                                _buildSafetyPoint('🏙️ Always meet in public places'),
                                _buildSafetyPoint('👨‍👩‍👧‍👦 Inform friends or family'),
                                _buildSafetyPoint('🚗 Arrange your own transportation'),
                                _buildSafetyPoint('🧠 Stay sober and aware'),
                                _buildSafetyPoint('💭 Trust your instincts'),
                              ],
                            ),
                            const SizedBox(height: 8),
                            _buildSafetyCard(
                              icon: Icons.help_center,
                              title: '🆘 Get Help & Support',
                              color: Colors.red,
                              points: [
                                _buildSafetyPoint('⛔ Use emergency block feature'),
                                _buildSafetyPoint('📞 Report to moderation team'),
                                _buildSafetyPoint('👮 Contact authorities if needed'),
                                _buildSafetyPoint('🌙 Reach 24/7 support'),
                                _buildSafetyPoint('💬 Use in-app reporting tools'),
                              ],
                            ),
                          ],
                        );
                      }
                    },
                  ),
                 
                  const SizedBox(height: 12),
                 
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFFFD700).withOpacity(0.5)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.safety_check, color: Color(0xFFFFD700), size: 20),
                            const SizedBox(width: 6),
                            const Text(
                              '🛡️ Safety Handle',
                              style: TextStyle(
                                color: Color(0xFFFFD700),
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Travel protection with ID verification and automatic check-ins',
                          style: TextStyle(color: Colors.white70, fontSize: 12, height: 1.3),
                        ),
                        const SizedBox(height: 8),
                        _buildSafetyPoint('📋 Government ID verification required'),
                        _buildSafetyPoint('⏰ Set check-in time window'),
                        _buildSafetyPoint('🚨 Authorities alerted if no check-in'),
                        const SizedBox(height: 10),
                        ElevatedButton(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Safety Handle feature will be available when you schedule a meeting'),
                                backgroundColor: Colors.green,
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFFD700),
                            foregroundColor: Colors.black,
                            minimumSize: const Size(double.infinity, 40),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          child: const Text(
                            'Enable Safety Handle',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                 
                  const SizedBox(height: 12),
                 
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.yellow.withOpacity(0.5)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.warning_amber, color: Colors.yellow, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Important Notice',
                                style: TextStyle(
                                  color: Colors.yellow,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'By continuing, you acknowledge these safety guidelines. Your safety is our top priority.',
                                style: TextStyle(color: Colors.white70, fontSize: 11, height: 1.3),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                 
                  const SizedBox(height: 12),
                 
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _closeModal,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Colors.white70),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          child: const Text(
                            'Read Later',
                            style: TextStyle(fontWeight: FontWeight.w500, fontSize: 11),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton(
                          onPressed: _closeModal,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFE52D71),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          child: const Text(
                            'I Accept Safety Guidelines',
                            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 11),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSafetyCard({
    required IconData icon,
    required String title,
    required Color color,
    required List<Widget> points,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.2),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 16),
              const SizedBox(width: 6),
              Text(
                title,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...points,
        ],
      ),
    );
  }

  Widget _buildSafetyPoint(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.arrow_forward_ios, size: 8, color: Colors.white70),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: Colors.white70, fontSize: 11, height: 1.2),
            ),
          ),
        ],
      )
    );
  }

  Widget _buildModalOverlay(BuildContext context, String modalId) {
    late Widget modal;
    double topPadding = 50.0;
    
    switch (modalId) {
      case 'login':
        modal = _buildLoginModal(context);
        break;
      case 'safety':
        modal = _buildSafetyModal(context);
        break;
      case 'promotions':
        modal = _buildPromotionsModal(context);
        topPadding = 60.0;
        break;
      case 'signup':
        modal = _buildSignupModal(context);
        topPadding = 100.0;
        break;
      default:
        return const SizedBox.shrink();
    }
    
    return GestureDetector(
      onTap: _closeModal,
      child: Container(
        color: Colors.black.withOpacity(0.8),
        child: Center(
          child: Padding(
            padding: EdgeInsets.only(top: topPadding, bottom: 20.0, left: 20.0, right: 20.0),
            child: GestureDetector(
              onTap: () {},
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: modal,
                ).animate().fadeIn(duration: 300.ms).scaleXY(begin: 0.9, end: 1.0, duration: 400.ms, delay: 100.ms, curve: Curves.easeOutCubic),
              ),
            ),
          ),
        ),
      ),
    );
  }
}