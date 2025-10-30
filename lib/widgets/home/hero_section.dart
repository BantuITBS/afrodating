// lib/widgets/home/hero_section.dart
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/constants/colors.dart'; // Add this import

class HeroSection extends StatelessWidget {
  const HeroSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 60), // Moved further 20px down (from 40 to 60)
      width: MediaQuery.of(context).size.width * 0.99, // Cover 99% of page width
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 25,
            spreadRadius: 2,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
        child: Stack(
          children: [
            _buildEnhancedBackground(),
            _buildEnhancedHeroContent(),
          ],
        ),
      ),
    );
  }

  Widget _buildEnhancedBackground() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      child: Stack(
        children: [
          // Background grid
          _buildBackgroundGrid(),
          
          // Dark overlay using your AppColors - 20% more transparent
          Container(
            decoration: BoxDecoration(
              color: AppColors.backgroundDark.withOpacity(0.64), // Reduced from 0.8 to 0.64 (20% more transparent)
            ),
          ),
          
          // Multi-layer gradient using your AppColors - 20% more transparent
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.backgroundBlack.withOpacity(0.72), // Reduced from 0.9 to 0.72
                  Colors.transparent,
                  AppColors.backgroundDark.withOpacity(0.64), // Reduced from 0.8 to 0.64
                  AppColors.backgroundBlack.withOpacity(0.76), // Reduced from 0.95 to 0.76
                ],
                stops: const [0.0, 0.2, 0.7, 1.0],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackgroundGrid() {
    return Column(
      children: [
        Expanded(
          child: Row(
            children: [
              _buildEnhancedBackgroundImage('assets/images/ad1.jpeg'),
              _buildEnhancedBackgroundImage('assets/images/ad5.jpeg'),
              _buildEnhancedBackgroundImage('assets/images/ad25.jpg'),
              _buildEnhancedBackgroundImage('assets/images/ad26.jpg'),
            ],
          ),
        ),
        Expanded(
          child: Row(
            children: [
              _buildEnhancedBackgroundImage('assets/images/ad27.jpg'),
              _buildEnhancedBackgroundImage('assets/images/ad28.jpg'),
              _buildEnhancedBackgroundImage('assets/images/ad29.jpg'),
              _buildEnhancedBackgroundImage('assets/images/ad30.jpg'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEnhancedBackgroundImage(String assetPath) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.all(0.5),
        child: Image.asset(
          assetPath,
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  Widget _buildEnhancedHeroContent() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 18),
      child: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Enhanced title with shimmer effect using AppColors
              ShaderMask(
                shaderCallback: (bounds) => LinearGradient(
                  colors: [
                    AppColors.gold,
                    AppColors.primary,
                    AppColors.secondary,
                    AppColors.accentRed,
                  ],
                  stops: const [0.0, 0.3, 0.6, 1.0],
                  tileMode: TileMode.mirror,
                ).createShader(bounds),
                child: const Text(
                  'Find Your African Flame',
                  style: TextStyle(
                    fontFamily: 'GreatVibes',
                    fontSize: 54,
                    fontWeight: FontWeight.w700,
                    height: 1.05,
                    color: Colors.white,
                    letterSpacing: 0.5,
                  ),
                  textAlign: TextAlign.center,
                ),
              )
                  .animate(onPlay: (controller) => controller.repeat())
                  .shimmer(
                    duration: 3000.ms,
                    delay: 1000.ms,
                    curve: Curves.easeInOut,
                  )
                  .scaleXY(begin: 1, end: 1.02, duration: 3000.ms, curve: Curves.easeInOut)
                  .then(delay: 500.ms),

              const SizedBox(height: 16),

              // Refined subtitle with floating animation
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(FontAwesomeIcons.heart, color: AppColors.gold, size: 16),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      'Ignite passions with authentic African singles who share your fire, culture, and deepest desires',
                      style: TextStyle(
                        fontFamily: 'PlayfairDisplay',
                        fontSize: 20,
                        color: AppColors.textWhite.withOpacity(0.95),
                        height: 1.4,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.3,
                        shadows: [
                          Shadow(
                            blurRadius: 8,
                            color: Colors.black.withOpacity(0.4),
                            offset: const Offset(2, 2),
                          ),
                        ],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Icon(FontAwesomeIcons.heart, color: AppColors.gold, size: 16),
                ],
              )
                  .animate()
                  .fadeIn(delay: 300.ms, duration: 800.ms)
                  .slideY(begin: 0.1, end: 0, duration: 800.ms),

              const SizedBox(height: 28),

              // Enhanced decorative symbols with pulse animation
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildEnhancedAdinkraSymbol('❤️', 0),
                  const SizedBox(width: 24),
                  _buildEnhancedAdinkraSymbol('🌍', 200),
                  const SizedBox(width: 24),
                  _buildEnhancedAdinkraSymbol('🔥', 400),
                ],
              ),

              const SizedBox(height: 24),

              // Premium CTA Button with enhanced effects using AppColors
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(32),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.6),
                      blurRadius: 25,
                      spreadRadius: 2,
                      offset: const Offset(0, 8),
                    ),
                    BoxShadow(
                      color: AppColors.gold.withOpacity(0.4),
                      blurRadius: 20,
                      spreadRadius: 1,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.textWhite,
                    padding: const EdgeInsets.symmetric(horizontal: 42, vertical: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(32),
                      side: const BorderSide(
                        color: Colors.white,
                        width: 1.5,
                      ),
                    ),
                    elevation: 0,
                    shadowColor: Colors.transparent,
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Spark Your Connection',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'PlayfairDisplay',
                          letterSpacing: 0.8,
                        ),
                      ),
                      SizedBox(width: 12),
                      Icon(Icons.local_fire_department, size: 22),
                    ],
                  ),
                ),
              )
                  .animate()
                  .scale(
                    delay: 600.ms,
                    duration: 500.ms,
                    curve: Curves.elasticOut,
                  )
                  .shimmer(duration: 2000.ms, delay: 1200.ms),

              const SizedBox(height: 20),

              // Enhanced social icons with hover-like animation
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildEnhancedSocialIcon(FontAwesomeIcons.facebookF, 'Facebook', 0),
                  const SizedBox(width: 20),
                  _buildEnhancedSocialIcon(FontAwesomeIcons.instagram, 'Instagram', 100),
                  const SizedBox(width: 20),
                  _buildEnhancedSocialIcon(FontAwesomeIcons.x, 'X', 200),
                  const SizedBox(width: 20),
                  _buildEnhancedSocialIcon(FontAwesomeIcons.tiktok, 'TikTok', 300),
                ],
              ),
            ],
          ),
        ),
      ),
    ).animate()
        .fadeIn(duration: 900.ms, curve: Curves.easeOutCubic)
        .slideY(begin: 0.15, end: 0, curve: Curves.easeOutCubic);
  }

  Widget _buildEnhancedAdinkraSymbol(String emoji, int delayMs) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [
            AppColors.textWhite.withOpacity(0.15),
            AppColors.textWhite.withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: AppColors.textWhite.withOpacity(0.4),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(2, 2),
          ),
        ],
      ),
      child: Text(
        emoji,
        style: const TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.bold,
        ),
      ),
    )
        .animate(delay: delayMs.ms)
        .scale(
          duration: 600.ms,
          curve: Curves.elasticOut,
        )
        .custom(
          duration: 2000.ms,
          curve: Curves.easeInOut,
          builder: (context, value, child) {
            final shakeOffset = sin(value * 2 * pi * 2) * 2;
            return Transform.translate(
              offset: Offset(shakeOffset, 0),
              child: child,
            );
          },
        );
  }

  Widget _buildEnhancedSocialIcon(IconData icon, String platform, int delayMs) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            colors: [
              AppColors.textWhite.withOpacity(0.15),
              AppColors.textWhite.withOpacity(0.05),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(
            color: AppColors.textWhite.withOpacity(0.3),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 6,
              offset: const Offset(2, 2),
            ),
          ],
        ),
        child: IconButton(
          icon: FaIcon(icon, size: 18),
          color: AppColors.textWhite,
          onPressed: () => print('Navigate to $platform'),
          tooltip: platform,
        ),
      ),
    )
        .animate(delay: delayMs.ms)
        .fadeIn(duration: 600.ms)
        .slideY(begin: 0.5, end: 0, duration: 600.ms)
        .then()
        .custom(
          duration: 1000.ms,
          curve: Curves.easeInOut,
          builder: (context, value, child) {
            final shakeOffset = sin(value * 2 * pi * 3) * 1.5;
            return Transform.translate(
              offset: Offset(shakeOffset, 0),
              child: child,
            );
          },
        );
  }
}