import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/signup_provider.dart';
import '../core/constants/colors.dart';

class SignupPage extends ConsumerStatefulWidget {
  const SignupPage({super.key});

  @override
  ConsumerState<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends ConsumerState<SignupPage> {
  final PageController _pageController = PageController();
  final List<String> _teasingMessages = [
    "Psst... Your soulmate is just a few clicks away! 💕",
    "Ready to find your perfect match? They're waiting for you! ✨",
    "Don't be shy! The love of your life could be on the next page... 🌹",
    "Your African queen/king is waiting to be discovered! 👑",
    "What if your next swipe leads to forever? Let's find out! 💫",
    "Your love story starts here... and it's going to be epic! 📖",
    "They say love finds you when you least expect it... but why wait? 😉",
    "Your future plus-one is probably filling out their profile right now! 🎯"
  ];
  int _currentMessageIndex = 0;

  @override
  void initState() {
    super.initState();
    // Rotate messages every 5 seconds
    _startMessageRotation();
  }

  void _startMessageRotation() {
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted) {
        setState(() {
          _currentMessageIndex = (_currentMessageIndex + 1) % _teasingMessages.length;
        });
        _startMessageRotation();
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final signupState = ref.watch(signupProvider);
    final signupNotifier = ref.read(signupProvider.notifier);
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 600;

    final bodyContent = isSmallScreen ? _buildSmallScreenBody(signupState, signupNotifier) : _buildLargeScreenBody(signupState, signupNotifier);

    return Scaffold(
      body: bodyContent,
    );
  }

  Widget _buildSmallScreenBody(SignupState state, SignupNotifier notifier) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.backgroundDark],
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            // Header
            _buildHeader(state),
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (index) {
                  notifier.setCurrentStep(index);
                },
                children: [
                  _buildPersonalInfoStep(notifier),
                  _buildLocationStep(notifier),
                  _buildAccountStep(notifier),
                  _buildPreferencesStep(notifier),
                  _buildCompletionStep(notifier),
                ],
              ),
            ),
            // Teasing panel for small screens (bottom)
            Container(
              width: double.infinity,
              height: 250,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerRight,
                  end: Alignment.centerLeft,
                  colors: [
                    AppColors.primary.withOpacity(0.4),
                    AppColors.backgroundDark.withOpacity(0.4),
                  ],
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: _buildTeasingPanel(state, isSmallScreen: true),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLargeScreenBody(SignupState state, SignupNotifier notifier) {
    final screenWidth = MediaQuery.of(context).size.width;
    return Stack(
      children: [
        Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.primary, AppColors.backgroundDark],
            ),
          ),
        ),
        // Form content on left (60%)
        Positioned(
          left: 0,
          top: 0,
          bottom: 0,
          child: Container(
            width: screenWidth * 0.6,
            child: SafeArea(
              child: Column(
                children: [
                  // Header
                  _buildHeader(state),
                  Expanded(
                    child: PageView(
                      controller: _pageController,
                      physics: const NeverScrollableScrollPhysics(),
                      onPageChanged: (index) {
                        notifier.setCurrentStep(index);
                      },
                      children: [
                        _buildPersonalInfoStep(notifier),
                        _buildLocationStep(notifier),
                        _buildAccountStep(notifier),
                        _buildPreferencesStep(notifier),
                        _buildCompletionStep(notifier),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        // Playful Teasing Overlay - 40% width, 40% transparent, right-aligned
        Positioned(
          right: 0,
          top: 0,
          bottom: 0,
          child: Container(
            width: screenWidth * 0.4,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerRight,
                end: Alignment.centerLeft,
                colors: [
                  AppColors.primary.withOpacity(0.4),
                  AppColors.backgroundDark.withOpacity(0.4),
                ],
              ),
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                MediaQuery.of(context).viewPadding.top + 20,
                20,
                MediaQuery.of(context).viewPadding.bottom + 20,
              ),
              child: _buildTeasingPanel(state, isSmallScreen: false),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTeasingPanel(SignupState state, {required bool isSmallScreen}) {
    final screenWidth = MediaQuery.of(context).size.width;
    final textWidth = isSmallScreen ? screenWidth * 0.8 : double.infinity;
    final textAlign = isSmallScreen ? TextAlign.center : TextAlign.start;
    final crossAlignment = isSmallScreen ? CrossAxisAlignment.center : CrossAxisAlignment.start;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: crossAlignment,
      children: [
        // Animated Heart Icon
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: AppColors.textWhite.withOpacity(0.2),
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.textWhite.withOpacity(0.5),
              width: 2,
            ),
          ),
          child: Icon(
            Icons.favorite,
            color: AppColors.textWhite,
            size: 30,
          ).animate(onPlay: (c) => c.repeat(reverse: true))
            .scaleXY(begin: 1.0, end: 1.2, duration: 1500.ms)
            .fade(begin: 0.7, end: 1.0, duration: 1500.ms),
        ),
        const SizedBox(height: 20),
        // Playful Message
        SizedBox(
          width: textWidth,
          child: Text(
            _teasingMessages[_currentMessageIndex],
            textAlign: textAlign,
            style: TextStyle(
              color: AppColors.textWhite,
              fontSize: 18,
              fontWeight: FontWeight.w600,
              fontStyle: FontStyle.italic,
              height: 1.4,
              shadows: [
                Shadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(2, 2),
                ),
              ],
            ),
          ),
        ).animate().fadeIn(duration: 800.ms).slideX(begin: 0.5, end: 0),
        const SizedBox(height: 15),
        // Sub-message with emoji
        SizedBox(
          width: textWidth,
          child: Text(
            _getSubMessage(_currentMessageIndex),
            textAlign: textAlign,
            style: TextStyle(
              color: AppColors.textWhite.withOpacity(0.9),
              fontSize: 14,
              fontWeight: FontWeight.w500,
              height: 1.3,
            ),
          ),
        ).animate(delay: 300.ms).fadeIn(duration: 800.ms).slideX(begin: 0.3, end: 0),
        const SizedBox(height: 25),
        // Progress Indicator for fun
        Center(
          child: SizedBox(
            width: textWidth,
            child: Row(
              children: [
                Text(
                  "Love Meter: ",
                  style: TextStyle(
                    color: AppColors.textWhite.withOpacity(0.8),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Expanded(
                  child: LinearProgressIndicator(
                    value: (state.currentStep + 1) / 5,
                    backgroundColor: AppColors.textWhite.withOpacity(0.2),
                    color: AppColors.gold,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  "${((state.currentStep + 1) / 5 * 100).toInt()}%",
                  style: TextStyle(
                    color: AppColors.gold,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 15),
        // Playful CTA
        Center(
          child: SizedBox(
            width: textWidth,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.textWhite.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.textWhite.withOpacity(0.3),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.arrow_forward,
                    color: AppColors.gold,
                    size: 16,
                  ).animate(onPlay: (c) => c.repeat(reverse: true))
                    .slideX(begin: -2, end: 2, duration: 1000.ms),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      "Keep going! You're getting closer to love! 💘",
                      style: TextStyle(
                        color: AppColors.textWhite,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ).animate(delay: 600.ms).fadeIn(duration: 800.ms).scaleXY(begin: 0.9, end: 1.0),
      ],
    );
  }

  String _getSubMessage(int index) {
    switch (index) {
      case 0:
        return "Just a few more details and you'll be on your way! 🚀";
      case 1:
        return "They've been waiting for someone exactly like you! 🌟";
      case 2:
        return "This could be the start of something beautiful... 🌸";
      case 3:
        return "Royalty deserves royal treatment! Complete your profile! 👸🤴";
      case 4:
        return "Every great love story has a beginning. Let this be yours! 💖";
      case 5:
        return "Imagine telling your grandkids how you met... start writing that story now! 📚";
      case 6:
        return "Life's too short to wait for love. Go get it! ⚡";
      case 7:
        return "They're literally one step away from finding you! Don't keep them waiting! ⏳";
      default:
        return "Your perfect match is closer than you think! 💫";
    }
  }

  Widget _buildHeader(SignupState state) {
    final stepTitles = [
      'Personal Information',
      'Location Details',
      'Account Setup',
      'Preferences & Terms',
      'Welcome!'
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.textWhite),
            onPressed: () => Navigator.pop(context),
          ),
          Expanded(
            child: Column(
              children: [
                Text(
                  stepTitles[state.currentStep],
                  style: const TextStyle(
                    color: AppColors.textWhite,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: List.generate(5, (index) => _buildProgressIndicator(index, state.currentStep)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator(int index, int currentStep) {
    return Expanded(
      child: Container(
        height: 4,
        margin: const EdgeInsets.symmetric(horizontal: 2),
        decoration: BoxDecoration(
          color: index <= currentStep ? AppColors.primary : Colors.white70.withOpacity(0.3),
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }

  Widget _buildPersonalInfoStep(SignupNotifier notifier) {
    return Consumer(
      builder: (context, ref, child) {
        final state = ref.watch(signupProvider);
        return _buildStepTemplate(
          formKey: state.personalFormKey,
          child: Column(
            children: [
              // Profile Picture Upload
              GestureDetector(
                onTap: () => notifier.uploadProfilePicture(),
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: AppColors.neutralGrey.withOpacity(0.8),
                    borderRadius: BorderRadius.circular(50),
                    border: Border.all(color: AppColors.textWhite, width: 2),
                  ),
                  child: state.profilePicturePath != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(50),
                          child: Image.asset(state.profilePicturePath!, fit: BoxFit.cover),
                        )
                      : const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.camera_alt, color: Colors.white70, size: 30),
                            SizedBox(height: 4),
                            Text('Upload', style: TextStyle(color: Colors.white70)),
                          ],
                        ),
                ),
              ).animate().fadeIn(duration: 500.ms).slideX(begin: 0.5, end: 0),
              const SizedBox(height: 20),
              TextFormField(
                controller: state.firstNameController,
                decoration: const InputDecoration(
                  labelText: 'First Name *',
                  labelStyle: TextStyle(color: Colors.white70),
                  prefixIcon: Icon(Icons.person, color: Colors.white70),
                  border: OutlineInputBorder(),
                  enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white70)),
                  focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: AppColors.textWhite)),
                ),
                style: const TextStyle(color: AppColors.textWhite),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ).animate(delay: 200.ms).fadeIn(duration: 500.ms).slideX(begin: 0.5, end: 0),
              const SizedBox(height: 12),
              TextFormField(
                controller: state.surnameController,
                decoration: const InputDecoration(
                  labelText: 'Surname *',
                  labelStyle: TextStyle(color: Colors.white70),
                  prefixIcon: Icon(Icons.person_outline, color: Colors.white70),
                  border: OutlineInputBorder(),
                  enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white70)),
                  focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: AppColors.textWhite)),
                ),
                style: const TextStyle(color: AppColors.textWhite),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ).animate(delay: 400.ms).fadeIn(duration: 500.ms).slideX(begin: 0.5, end: 0),
              const SizedBox(height: 12),
              TextFormField(
                controller: state.dateOfBirthController,
                readOnly: true,
                onTap: () => notifier.selectDate(context),
                decoration: const InputDecoration(
                  labelText: 'Date of Birth *',
                  labelStyle: TextStyle(color: Colors.white70),
                  prefixIcon: Icon(Icons.calendar_today, color: Colors.white70),
                  hintText: 'Tap to select your date of birth',
                  hintStyle: TextStyle(color: Colors.white54),
                  border: OutlineInputBorder(),
                  enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white70)),
                  focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: AppColors.textWhite)),
                ),
                style: const TextStyle(color: AppColors.textWhite),
                validator: (v) => state.selectedDate == null ? 'Date of birth is required' : null,
              ).animate(delay: 600.ms).fadeIn(duration: 500.ms).slideX(begin: 0.5, end: 0),
            ],
          ),
          onNext: () {
            if (state.personalFormKey.currentState!.validate()) {
              _pageController.nextPage(duration: 300.ms, curve: Curves.easeInOut);
              notifier.nextStep();
            }
          },
          isLastStep: false,
        );
      },
    );
  }

  Widget _buildLocationStep(SignupNotifier notifier) {
    return Consumer(
      builder: (context, ref, child) {
        final state = ref.watch(signupProvider);
        return _buildStepTemplate(
          formKey: state.locationFormKey,
          child: Column(
            children: [
              TextFormField(
                controller: state.countryOriginController,
                decoration: const InputDecoration(
                  labelText: 'Country of Origin *',
                  labelStyle: TextStyle(color: Colors.white70),
                  prefixIcon: Icon(Icons.flag, color: Colors.white70),
                  border: OutlineInputBorder(),
                  enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white70)),
                  focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: AppColors.textWhite)),
                ),
                style: const TextStyle(color: AppColors.textWhite),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ).animate(delay: 200.ms).fadeIn(duration: 500.ms).slideX(begin: 0.5, end: 0),
              const SizedBox(height: 12),
              TextFormField(
                controller: state.cityOriginController,
                decoration: const InputDecoration(
                  labelText: 'City/Town of Origin *',
                  labelStyle: TextStyle(color: Colors.white70),
                  prefixIcon: Icon(Icons.location_city, color: Colors.white70),
                  border: OutlineInputBorder(),
                  enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white70)),
                  focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: AppColors.textWhite)),
                ),
                style: const TextStyle(color: AppColors.textWhite),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ).animate(delay: 400.ms).fadeIn(duration: 500.ms).slideX(begin: 0.5, end: 0),
              const SizedBox(height: 12),
              TextFormField(
                controller: state.countryBasedController,
                decoration: const InputDecoration(
                  labelText: 'Country You Are Based In *',
                  labelStyle: TextStyle(color: Colors.white70),
                  prefixIcon: Icon(Icons.public, color: Colors.white70),
                  border: OutlineInputBorder(),
                  enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white70)),
                  focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: AppColors.textWhite)),
                ),
                style: const TextStyle(color: AppColors.textWhite),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ).animate(delay: 600.ms).fadeIn(duration: 500.ms).slideX(begin: 0.5, end: 0),
              const SizedBox(height: 12),
              TextFormField(
                controller: state.cityBasedController,
                decoration: const InputDecoration(
                  labelText: 'City You Are Based In *',
                  labelStyle: TextStyle(color: Colors.white70),
                  prefixIcon: Icon(Icons.apartment, color: Colors.white70),
                  border: OutlineInputBorder(),
                  enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white70)),
                  focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: AppColors.textWhite)),
                ),
                style: const TextStyle(color: AppColors.textWhite),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ).animate(delay: 800.ms).fadeIn(duration: 500.ms).slideX(begin: 0.5, end: 0),
              const SizedBox(height: 16),
              // Location Sharing
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.textWhite.withOpacity(0.2)),
                ),
                child: Column(
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.gps_fixed, color: Colors.white70, size: 16),
                        SizedBox(width: 8),
                        Text(
                          'Advanced Matching (Optional)',
                          style: TextStyle(color: AppColors.textWhite, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Share your current location for better matching with people nearby',
                      style: TextStyle(color: Colors.white70, fontSize: 11),
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: () => notifier.getCurrentLocation(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.backgroundDark,
                        minimumSize: const Size(double.infinity, 45),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(FontAwesomeIcons.locationDot, size: 14),
                          SizedBox(width: 6),
                          Text('Share Location', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                        ],
                      ),
                    ),
                    if (state.userLatitude != null && state.userLongitude != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          'Location: ${state.userLatitude}, ${state.userLongitude}',
                          style: const TextStyle(color: AppColors.success, fontSize: 10),
                        ),
                      ),
                  ],
                ),
              ).animate(delay: 1000.ms).fadeIn(duration: 500.ms).slideX(begin: 0.5, end: 0),
            ],
          ),
          onNext: () {
            if (state.locationFormKey.currentState!.validate()) {
              _pageController.nextPage(duration: 300.ms, curve: Curves.easeInOut);
              notifier.nextStep();
            }
          },
          isLastStep: false,
        );
      },
    );
  }

  Widget _buildAccountStep(SignupNotifier notifier) {
    return Consumer(
      builder: (context, ref, child) {
        final state = ref.watch(signupProvider);
        return _buildStepTemplate(
          formKey: state.accountFormKey,
          child: Column(
            children: [
              TextFormField(
                controller: state.emailController,
                decoration: const InputDecoration(
                  labelText: 'Email *',
                  labelStyle: TextStyle(color: Colors.white70),
                  prefixIcon: Icon(Icons.email, color: Colors.white70),
                  border: OutlineInputBorder(),
                  enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white70)),
                  focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: AppColors.textWhite)),
                ),
                style: const TextStyle(color: AppColors.textWhite),
                validator: (v) => v!.isEmpty
                    ? 'Required'
                    : !RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(v)
                        ? 'Invalid email'
                        : null,
              ).animate(delay: 200.ms).fadeIn(duration: 500.ms).slideX(begin: 0.5, end: 0),
              const SizedBox(height: 12),
              TextFormField(
                controller: state.usernameController,
                decoration: InputDecoration(
                  labelText: 'Username *',
                  labelStyle: const TextStyle(color: Colors.white70),
                  prefixIcon: const Icon(Icons.person, color: Colors.white70),
                  suffixIcon: state.isCheckingUsername
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.textWhite),
                        )
                      : state.usernameController.text.isNotEmpty
                          ? Icon(
                              state.isUsernameAvailable ? Icons.check_circle : Icons.cancel,
                              color: state.isUsernameAvailable ? AppColors.success : AppColors.error,
                            )
                          : null,
                  border: const OutlineInputBorder(),
                  enabledBorder: const OutlineInputBorder(borderSide: BorderSide(color: Colors.white70)),
                  focusedBorder: const OutlineInputBorder(borderSide: BorderSide(color: AppColors.textWhite)),
                ),
                style: const TextStyle(color: AppColors.textWhite),
                onChanged: (value) => notifier.checkUsernameAvailability(value),
                validator: (v) {
                  if (v!.isEmpty) return 'Required';
                  if (v.length < 4) return 'Username must be at least 4 characters';
                  if (!state.isUsernameAvailable && v.isNotEmpty) return 'Username not available';
                  return null;
                },
              ).animate(delay: 400.ms).fadeIn(duration: 500.ms).slideX(begin: 0.5, end: 0),
              const SizedBox(height: 12),
TextFormField(
  controller: state.passwordController,
  obscureText: true,
  decoration: const InputDecoration(
    labelText: 'Password *',
    labelStyle: TextStyle(color: Colors.white70),
    prefixIcon: Icon(Icons.lock, color: Colors.white70),
    border: OutlineInputBorder(),
    enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white70)),
    focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: AppColors.textWhite)),
  ),
  style: const TextStyle(color: AppColors.textWhite),
  validator: (v) => notifier.validatePassword(v),
  onChanged: (value) => notifier.updatePasswordStrength(value),
).animate(delay: 600.ms).fadeIn(duration: 500.ms).slideX(begin: 0.5, end: 0),
if (state.passwordController.text.isNotEmpty)
  ...[
    const SizedBox(height: 8),
    LinearProgressIndicator(
      value: state.passwordStrength,
      backgroundColor: AppColors.neutralGrey.withOpacity(0.8),
      color: state.passwordStrength >= 1.0 ? AppColors.success : state.passwordStrength >= 0.6 ? Colors.orange : AppColors.error,
    ),
    const SizedBox(height: 4),
    Text(
      notifier.validatePassword(state.passwordController.text) ?? 'Strong password!',
      style: TextStyle(
        color: state.passwordStrength >= 1.0 ? AppColors.success : Colors.orange,
        fontSize: 10,
      ),
    ),
  ],
],
),
onNext: () {
  if (state.accountFormKey.currentState!.validate()) {
    _pageController.nextPage(duration: 300.ms, curve: Curves.easeInOut);
    notifier.nextStep();
  }
},
isLastStep: false,
);
},
);
}

Widget _buildPreferencesStep(SignupNotifier notifier) {
  return Consumer(
    builder: (context, ref, child) {
      final state = ref.watch(signupProvider);
      return _buildStepTemplate(
        formKey: state.preferencesFormKey,
        child: Column(
          children: [
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(
                labelText: 'Gender *',
                labelStyle: TextStyle(color: Colors.white70),
                prefixIcon: Icon(Icons.people, color: Colors.white70),
                border: OutlineInputBorder(),
                enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white70)),
                focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: AppColors.textWhite)),
              ),
              dropdownColor: AppColors.backgroundDark,
              style: const TextStyle(color: AppColors.textWhite),
              items: ['Male', 'Female', 'Non-binary', 'Prefer not to say']
                  .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                  .toList(),
              value: state.gender,
              onChanged: (value) => notifier.updateGender(value),
              validator: (v) => v == null ? 'Required' : null,
            ).animate(delay: 200.ms).fadeIn(duration: 500.ms).slideX(begin: 0.5, end: 0),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(
                labelText: 'Interested In *',
                labelStyle: TextStyle(color: Colors.white70),
                prefixIcon: Icon(Icons.favorite, color: Colors.white70),
                border: OutlineInputBorder(),
                enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white70)),
                focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: AppColors.textWhite)),
              ),
              dropdownColor: AppColors.backgroundDark,
              style: const TextStyle(color: AppColors.textWhite),
              items: ['Men', 'Women', 'Both']
                  .map((i) => DropdownMenuItem(value: i, child: Text(i)))
                  .toList(),
              value: state.interestedIn,
              onChanged: (value) => notifier.updateInterestedIn(value),
              validator: (v) => v == null ? 'Required' : null,
            ).animate(delay: 400.ms).fadeIn(duration: 500.ms).slideX(begin: 0.5, end: 0),
            const SizedBox(height: 12),
            TextFormField(
              controller: state.bioController,
              decoration: const InputDecoration(
                labelText: 'Bio (Tell us about yourself)',
                labelStyle: TextStyle(color: Colors.white70),
                prefixIcon: Icon(Icons.description, color: Colors.white70),
                border: OutlineInputBorder(),
                enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white70)),
                focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: AppColors.textWhite)),
              ),
              style: const TextStyle(color: AppColors.textWhite),
              maxLines: 3,
            ).animate(delay: 600.ms).fadeIn(duration: 500.ms).slideX(begin: 0.5, end: 0),
            const SizedBox(height: 16),
            // Terms and Privacy
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.3),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.textWhite.withOpacity(0.2)),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Checkbox(
                        value: state.acceptedTerms,
                        onChanged: (value) => notifier.updateAcceptedTerms(value),
                        activeColor: AppColors.primary,
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => notifier.showTerms(context),
                          child: const Text(
                            'I accept the Terms and Conditions *',
                            style: TextStyle(color: AppColors.textWhite, fontSize: 12),
                          ),
                        ),
                      ),
                    ],
                  ).animate(delay: 800.ms).fadeIn(duration: 500.ms).slideX(begin: 0.5, end: 0),
                  Row(
                    children: [
                      Checkbox(
                        value: state.acceptedPrivacy,
                        onChanged: (value) => notifier.updateAcceptedPrivacy(value),
                        activeColor: AppColors.primary,
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => notifier.showPrivacy(context),
                          child: const Text(
                            'I accept the Privacy Policy *',
                            style: TextStyle(color: AppColors.textWhite, fontSize: 12),
                          ),
                        ),
                      ),
                    ],
                  ).animate(delay: 1000.ms).fadeIn(duration: 500.ms).slideX(begin: 0.5, end: 0),
                ],
              ),
            ),
          ],
        ),
        onNext: () {
          if (state.preferencesFormKey.currentState!.validate()) {
            _pageController.nextPage(duration: 300.ms, curve: Curves.easeInOut);
            notifier.nextStep();
          }
        },
        isLastStep: false,
      );
    },
  );
}

Widget _buildCompletionStep(SignupNotifier notifier) {
  return Consumer(
    builder: (context, ref, child) {
      final state = ref.watch(signupProvider);
      
      return _buildStepTemplate(
        formKey: GlobalKey<FormState>(), // Dummy key for completion step
        child: _SignupCompletionCongratulation(
          gender: state.gender,
          onComplete: () {
            notifier.completeSignup(context);
            Navigator.pop(context); // Close the signup page
            Navigator.pushNamed(context, '/members'); // Navigate to members section
          },
          membershipLevel: 'Free Tier',
          userName: state.firstNameController.text.isNotEmpty ? state.firstNameController.text : null,
        ),
        onNext: () {
          // Handle completion
          notifier.completeSignup(context);
          Navigator.pop(context);
          Navigator.pushNamed(context, '/members');
        },
        isLastStep: true,
      );
    },
  );
}

Widget _buildStepTemplate({
  required GlobalKey<FormState> formKey,
  required Widget child,
  required VoidCallback onNext,
  required bool isLastStep,
}) {
  // Safe page check to prevent null errors
  final currentPage = _pageController.hasClients ? (_pageController.page ?? 0).round() : 0;
 
  return Container(
    padding: const EdgeInsets.all(24),
    child: Form(
      key: formKey,
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(child: child),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              if (currentPage > 0)
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _pageController.previousPage(
                      duration: 300.ms,
                      curve: Curves.easeInOut,
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textWhite,
                      side: const BorderSide(color: Colors.white70),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text('Back'),
                  ),
                ),
              if (currentPage > 0) const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: onNext,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(isLastStep ? 'Complete Signup' : 'Continue'),
                      const SizedBox(width: 8),
                      const Icon(Icons.arrow_forward, size: 16),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
}
// Extracted Congratulation Widget
class _SignupCompletionCongratulation extends StatelessWidget {
  final String? gender;
  final VoidCallback onComplete;
  final String membershipLevel;
  final String? userName;

  const _SignupCompletionCongratulation({
    required this.gender,
    required this.onComplete,
    this.membershipLevel = 'Free Tier',
    this.userName,
  });

  String get _genderTitle {
    if (gender?.toLowerCase() == 'female') return 'Queen';
    if (gender?.toLowerCase() == 'male') return 'King';
    return 'Royal Member';
  }

  String get _personalizedGreeting {
    if (userName != null && userName!.isNotEmpty) {
      return 'Welcome, $userName! 🎉';
    }
    return '$_genderTitle!! 🎉';
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Animated Celebration Container
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: AppColors.gold.withOpacity(0.1),
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.gold, width: 2),
            ),
            child: Icon(Icons.celebration, size: 50, color: AppColors.gold),
          )
              .animate(onPlay: (controller) => controller.repeat())
              .scale(begin: const Offset(1, 1), end: const Offset(1.1, 1.1), duration: 2000.ms),
          
          const SizedBox(height: 20),
          
          // Personalized Greeting
          Text(
            _personalizedGreeting,
            style: const TextStyle(
              color: AppColors.textWhite,
              fontSize: 28,
              fontWeight: FontWeight.bold,
              shadows: [
                Shadow(
                  blurRadius: 10,
                  color: Colors.black54,
                  offset: Offset(2, 2),
                ),
              ],
            ),
            textAlign: TextAlign.center,
          ).animate(delay: 300.ms).fadeIn(duration: 600.ms).slideY(begin: 0.5, end: 0.0),
          
          const SizedBox(height: 8),
          
          // Tagline
          Text(
            'Engage, indulge, and enjoy an AfroDating experience like no other!',
            style: TextStyle(
              color: AppColors.gold,
              fontSize: 16,
              fontWeight: FontWeight.w600,
              fontStyle: FontStyle.italic,
              height: 1.3,
            ),
            textAlign: TextAlign.center,
          ).animate(delay: 500.ms).fadeIn(duration: 600.ms).slideY(begin: 0.3, end: 0.0),
          
          const SizedBox(height: 16),
          
          // Membership Status
          Text(
            'Congratulations on becoming a $membershipLevel Member!',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ).animate(delay: 700.ms).fadeIn(duration: 600.ms).slideY(begin: 0.3, end: 0.0),
          
          const SizedBox(height: 20),
          
          // Call to Action Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.black.withOpacity(0.4),
                  Colors.black.withOpacity(0.2),
                ],
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.gold.withOpacity(0.3)),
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
                // Star Icon
                Icon(Icons.auto_awesome, color: AppColors.gold, size: 40)
                    .animate(delay: 900.ms)
                    .fadeIn(duration: 600.ms)
                    .scale(begin: const Offset(0.5, 0.5), end: const Offset(1.0, 1.0)),
                
                const SizedBox(height: 12),
                
                // Title
                const Text(
                  'Complete Your Profile',
                  style: TextStyle(
                    color: AppColors.textWhite,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ).animate(delay: 1100.ms).fadeIn(duration: 600.ms).slideY(begin: 0.2, end: 0.0),
                
                const SizedBox(height: 8),
                
                // Description
                const Text(
                  'Visit the Members Section to add more photos and details to unlock the full AfroDating experience!',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ).animate(delay: 1300.ms).fadeIn(duration: 600.ms).slideY(begin: 0.2, end: 0.0),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

