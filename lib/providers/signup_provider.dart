// lib/providers/signup_provider.dart (updated)
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants/colors.dart';
import '../models/user.dart';
import '../widgets/home/modal/terms_conditions.dart';
import '../widgets/home/modal/privacy_policy.dart';

final signupProvider = StateNotifierProvider<SignupNotifier, SignupState>((ref) {
  return SignupNotifier();
});

class SignupState {
  final int currentStep;
  final GlobalKey<FormState> personalFormKey;
  final GlobalKey<FormState> locationFormKey;
  final GlobalKey<FormState> accountFormKey;
  final GlobalKey<FormState> preferencesFormKey;
  final TextEditingController firstNameController;
  final TextEditingController surnameController;
  final TextEditingController dateOfBirthController;
  final TextEditingController emailController;
  final TextEditingController usernameController;
  final TextEditingController passwordController;
  final TextEditingController countryOriginController;
  final TextEditingController cityOriginController;
  final TextEditingController countryBasedController;
  final TextEditingController cityBasedController;
  final TextEditingController bioController;
  final DateTime? selectedDate;
  final String? gender;
  final String? interestedIn;
  final String? profilePicturePath;
  final double? userLatitude;
  final double? userLongitude;
  final bool acceptedTerms;
  final bool acceptedPrivacy;
  final bool isUsernameAvailable;
  final bool isCheckingUsername;
  final double passwordStrength;

  const SignupState({
    this.currentStep = 0,
    required this.personalFormKey,
    required this.locationFormKey,
    required this.accountFormKey,
    required this.preferencesFormKey,
    required this.firstNameController,
    required this.surnameController,
    required this.dateOfBirthController,
    required this.emailController,
    required this.usernameController,
    required this.passwordController,
    required this.countryOriginController,
    required this.cityOriginController,
    required this.countryBasedController,
    required this.cityBasedController,
    required this.bioController,
    this.selectedDate,
    this.gender,
    this.interestedIn,
    this.profilePicturePath,
    this.userLatitude,
    this.userLongitude,
    this.acceptedTerms = false,
    this.acceptedPrivacy = false,
    this.isUsernameAvailable = false,
    this.isCheckingUsername = false,
    this.passwordStrength = 0.0,
  });

  SignupState copyWith({
    int? currentStep,
    DateTime? selectedDate,
    String? gender,
    String? interestedIn,
    String? profilePicturePath,
    double? userLatitude,
    double? userLongitude,
    bool? acceptedTerms,
    bool? acceptedPrivacy,
    bool? isUsernameAvailable,
    bool? isCheckingUsername,
    double? passwordStrength,
  }) {
    return SignupState(
      currentStep: currentStep ?? this.currentStep,
      personalFormKey: personalFormKey,
      locationFormKey: locationFormKey,
      accountFormKey: accountFormKey,
      preferencesFormKey: preferencesFormKey,
      firstNameController: firstNameController,
      surnameController: surnameController,
      dateOfBirthController: dateOfBirthController,
      emailController: emailController,
      usernameController: usernameController,
      passwordController: passwordController,
      countryOriginController: countryOriginController,
      cityOriginController: cityOriginController,
      countryBasedController: countryBasedController,
      cityBasedController: cityBasedController,
      bioController: bioController,
      selectedDate: selectedDate ?? this.selectedDate,
      gender: gender ?? this.gender,
      interestedIn: interestedIn ?? this.interestedIn,
      profilePicturePath: profilePicturePath ?? this.profilePicturePath,
      userLatitude: userLatitude ?? this.userLatitude,
      userLongitude: userLongitude ?? this.userLongitude,
      acceptedTerms: acceptedTerms ?? this.acceptedTerms,
      acceptedPrivacy: acceptedPrivacy ?? this.acceptedPrivacy,
      isUsernameAvailable: isUsernameAvailable ?? this.isUsernameAvailable,
      isCheckingUsername: isCheckingUsername ?? this.isCheckingUsername,
      passwordStrength: passwordStrength ?? this.passwordStrength,
    );
  }
}

class SignupNotifier extends StateNotifier<SignupState> {
  SignupNotifier() : super(_initialState());

  static SignupState _initialState() {
    final personalFormKey = GlobalKey<FormState>();
    final locationFormKey = GlobalKey<FormState>();
    final accountFormKey = GlobalKey<FormState>();
    final preferencesFormKey = GlobalKey<FormState>();
    return SignupState(
      personalFormKey: personalFormKey,
      locationFormKey: locationFormKey,
      accountFormKey: accountFormKey,
      preferencesFormKey: preferencesFormKey,
      firstNameController: TextEditingController(),
      surnameController: TextEditingController(),
      dateOfBirthController: TextEditingController(),
      emailController: TextEditingController(),
      usernameController: TextEditingController(),
      passwordController: TextEditingController(),
      countryOriginController: TextEditingController(),
      cityOriginController: TextEditingController(),
      countryBasedController: TextEditingController(),
      cityBasedController: TextEditingController(),
      bioController: TextEditingController(),
    );
  }

  void setCurrentStep(int step) {
    state = state.copyWith(currentStep: step);
  }

  void nextStep() {
    if (state.currentStep < 4) {
      state = state.copyWith(currentStep: state.currentStep + 1);
    }
  }

  void previousStep() {
    if (state.currentStep > 0) {
      state = state.copyWith(currentStep: state.currentStep - 1);
    }
  }

  Future<void> checkUsernameAvailability(String username) async {
    if (username.isEmpty) {
      state = state.copyWith(isCheckingUsername: false, isUsernameAvailable: false);
      return;
    }

    state = state.copyWith(isCheckingUsername: true);
    await Future.delayed(const Duration(milliseconds: 500));
    final isAvailable = !['admin', 'user', 'test', 'demo'].contains(username.toLowerCase());

    state = state.copyWith(
      isCheckingUsername: false,
      isUsernameAvailable: isAvailable,
    );
  }

  Future<void> selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(const Duration(days: 365 * 18)),
      firstDate: DateTime(1900),
      lastDate: DateTime.now().subtract(const Duration(days: 365 * 16)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: AppColors.textWhite,
              onSurface: AppColors.textWhite,
            ),
            dialogBackgroundColor: AppColors.backgroundDark,
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primary,
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      final age = _calculateAge(picked);
      if (age < 16) {
        if (context.mounted) {
          _showErrorSnackbar(context, 'You must be at least 16 years old to register');
        }
        return;
      }

      state.dateOfBirthController.text = "${picked.day}/${picked.month}/${picked.year} (Age: $age)";
      state = state.copyWith(selectedDate: picked);
    }
  }

  int _calculateAge(DateTime birthDate) {
    final now = DateTime.now();
    int age = now.year - birthDate.year;
    if (now.month < birthDate.month ||
        (now.month == birthDate.month && now.day < birthDate.day)) {
      age--;
    }
    return age;
  }

  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 8) {
      return 'Password must be at least 8 characters';
    }
    if (!value.contains(RegExp(r'[A-Z]'))) {
      return 'Include at least one uppercase letter';
    }
    if (!value.contains(RegExp(r'[a-z]'))) {
      return 'Include at least one lowercase letter';
    }
    if (!value.contains(RegExp(r'[0-9]'))) {
      return 'Include at least one number';
    }
    if (!value.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) {
      return 'Include at least one special character';
    }
    return null;
  }

  void updatePasswordStrength(String value) {
    double strength = 0.0;
    if (value.length >= 8) strength += 0.2;
    if (value.contains(RegExp(r'[A-Z]'))) strength += 0.2;
    if (value.contains(RegExp(r'[a-z]'))) strength += 0.2;
    if (value.contains(RegExp(r'[0-9]'))) strength += 0.2;
    if (value.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) strength += 0.2;
    state = state.copyWith(passwordStrength: strength);
  }

  void updateGender(String? value) {
    state = state.copyWith(gender: value);
  }

  void updateInterestedIn(String? value) {
    state = state.copyWith(interestedIn: value);
  }

  void updateAcceptedTerms(bool? value) {
    state = state.copyWith(acceptedTerms: value ?? false);
  }

  void updateAcceptedPrivacy(bool? value) {
    state = state.copyWith(acceptedPrivacy: value ?? false);
  }

  void uploadProfilePicture() {
    // Simulate image picker - in production, integrate with image_picker
    state = state.copyWith(profilePicturePath: 'assets/images/user_profile.jpg');
  }

  void getCurrentLocation() {
    // Simulate location service - in production, integrate with geolocator
    state = state.copyWith(
      userLatitude: -1.2921, // Nairobi coordinates
      userLongitude: 36.8219,
    );
  }

  void showTerms(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(20),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.backgroundDark,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.primary.withOpacity(0.5)),
          ),
          child: const TermsAndConditionsModal(),
        ),
      ),
    );
  }

  void showPrivacy(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(20),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.backgroundDark,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.primary.withOpacity(0.5)),
          ),
          child: const PrivacyPolicyModal(),
        ),
      ),
    );
  }

  void completeSignup(BuildContext context) {
    if (!state.acceptedTerms || !state.acceptedPrivacy) {
      _showErrorSnackbar(context, 'Please accept Terms & Conditions and Privacy Policy');
      return;
    }

    // Validate all forms
    if (!state.personalFormKey.currentState!.validate() ||
        !state.locationFormKey.currentState!.validate() ||
        !state.accountFormKey.currentState!.validate() ||
        !state.preferencesFormKey.currentState!.validate()) {
      _showErrorSnackbar(context, 'Please fill in all required fields correctly');
      return;
    }

    final user = _createUserFromState();
    print('Created User: ${user.toMap()}');

    if (context.mounted) {
      _showSuccessSnackbar(context, 'Account created successfully! Welcome to AfroDating! 🎉');
      
      // Navigate to members section after a brief delay
      Future.delayed(const Duration(seconds: 2), () {
        if (context.mounted) {
          Navigator.pushNamedAndRemoveUntil(
            context, 
            '/members', 
            (route) => false
          );
        }
      });
    }
  }

  User _createUserFromState() {
    return User(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      username: state.usernameController.text.trim(),
      email: state.emailController.text.trim(),
      firstName: state.firstNameController.text.trim(),
      lastName: state.surnameController.text.trim(),
      password: state.passwordController.text,
      termsAccepted: state.acceptedTerms,
      privacyAccepted: state.acceptedPrivacy,
      registrationDate: DateTime.now(),
      membershipLevel: MembershipLevel.free,
    );
  }

  void _showSuccessSnackbar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(color: AppColors.textWhite),
        ),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  void _showErrorSnackbar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(color: AppColors.textWhite),
        ),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  void resetState() {
    // Clear all controllers and reset state
    state.firstNameController.clear();
    state.surnameController.clear();
    state.dateOfBirthController.clear();
    state.emailController.clear();
    state.usernameController.clear();
    state.passwordController.clear();
    state.countryOriginController.clear();
    state.cityOriginController.clear();
    state.countryBasedController.clear();
    state.cityBasedController.clear();
    state.bioController.clear();

    state = _initialState();
  }

  @override
  void dispose() {
    state.firstNameController.dispose();
    state.surnameController.dispose();
    state.dateOfBirthController.dispose();
    state.emailController.dispose();
    state.usernameController.dispose();
    state.passwordController.dispose();
    state.countryOriginController.dispose();
    state.cityOriginController.dispose();
    state.countryBasedController.dispose();
    state.cityBasedController.dispose();
    state.bioController.dispose();
    super.dispose();
  }
}