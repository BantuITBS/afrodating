// lib/widgets/home/modal/privacy_policy.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/colors.dart';

class PrivacyPolicyModal extends ConsumerWidget {
  const PrivacyPolicyModal({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      width: MediaQuery.of(context).size.width * 0.9,
      height: MediaQuery.of(context).size.height * 0.8,
      decoration: BoxDecoration(
        color: AppColors.backgroundDark,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          _header(context),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: _policyContent(context),
            ),
          ),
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
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Privacy Policy',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, color: Colors.white, size: 24),
            onPressed: () => Navigator.pop(context),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  Widget _policyContent(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _section('1. Introduction', [
          'Welcome to AfroDating (the "Service"). This Privacy Policy explains how AfroDating Inc. ("we," "us," or "our") collects, uses, shares, and protects your personal information when you use our app and services. It applies to all users and is effective October 27, 2025.',
          'By using the Service, you consent to the practices described here. We may update this policy; continued use after changes means acceptance. Material updates will be notified via the app or email.',
          'This policy supplements our Terms and Conditions. For specific regional rights (e.g., California, EU), see applicable supplements.',
        ]),
        _section('2. Information We Collect', [
          'We collect information to provide, improve, and secure the Service. Categories include:',
          '• Account and Profile Data: Name, email, phone, age, gender, location, photos, bio, interests, and preferences.',
          '• Content: Messages, uploads (e.g., photos, videos), and interactions (e.g., likes, matches).',
          '• Usage and Technical Data: Device info, IP address, browser type, app interactions, geolocation (with consent).',
          '• Purchase and Payment Data: Transaction details (processed via third parties; we don\'t store full card info).',
          '• Third-Party Data: From social logins (e.g., Facebook) or linked services.',
          '• Other: Survey responses, support queries, and safety data (e.g., ID verification for premium features).',
        ]),
        _section('3. How We Use Your Information', [
          'We use your data to: create and manage accounts, match users, process payments, send notifications, personalize recommendations, detect fraud, ensure safety, conduct research, and comply with laws.',
          'Legal bases: Contract performance (e.g., matching), legitimate interests (e.g., service improvement, safety), consent (e.g., marketing), and legal obligations.',
          'We may profile for better matches but not for automated decisions affecting you without consent.',
        ]),
        _section('4. Sharing Your Information', [
          'We share data only as needed: within our company affiliates for service operations, with service providers (e.g., payment processors, analytics) under strict agreements, for legal reasons (e.g., subpoenas), or in business transfers (e.g., mergers).',
          'We do not sell your personal data. Matches see limited profile info; you control visibility via settings.',
          'Third-party links (e.g., social media) have their own policies—review them before sharing.',
        ]),
        _section('5. Cookies and Tracking Technologies', [
          'We use cookies, pixels, and similar tools for functionality (e.g., login persistence), analytics (e.g., usage patterns), advertising (e.g., targeted ads), and security.',
          'You can manage preferences via device settings or our cookie banner. Third-party cookies follow their policies.',
        ]),
        _section('6. Security', [
          'We implement reasonable safeguards (e.g., encryption, access controls) to protect your data, but no system is fully secure. Report issues to support.',
          'We prioritize safety: features like photo verification and fraud detection help prevent misuse.',
        ]),
        _section('7. Your Choices and Rights', [
          'Access, correct, or delete your data via account settings or by contacting us. Opt out of marketing emails anytime.',
          'Regional rights: EU/UK users can request portability, objection, or restriction; California users have CCPA rights (e.g., opt-out of sales). We respond within legal timelines.',
          'Data retention: As long as needed for purposes (e.g., account active) or legal requirements; deleted upon request (subject to backups).',
        ]),
        _section('8. Children\'s Privacy', [
          'The Service is for users 18+. We do not knowingly collect data from children under 18. If we learn of such, we delete it promptly. Parents/guardians: Contact us for access/deletion.',
        ]),
        _section('9. International Data Transfers', [
          'Data is processed globally, including in the US. For transfers from EEA/UK/Switzerland, we use Standard Contractual Clauses or adequacy decisions to ensure protection.',
        ]),
        _section('10. Changes to This Policy', [
          'We may revise this policy; check the app for updates. Significant changes get advance notice.',
        ]),
        _section('11. Contact Us', [
          'Questions? Email privacy@afrodating.com or use in-app support. For EU/UK: Our EEA representative is [Contact Details]. Data Protection Officer: dpo@afrodating.com.',
          'Effective Date: October 27, 2025.',
        ]),
        const SizedBox(height: 20),
        Center(
          child: ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('I Understand'),
          ),
        ),
      ],
    );
  }

  Widget _section(String title, List<String> points) {
    return Column(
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
        const SizedBox(height: 8),
        ...points.map((point) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            '• $point',
            style: const TextStyle(
              fontSize: 14,
              color: Colors.white70,
              height: 1.4,
            ),
          ),
        )),
        const SizedBox(height: 16),
        Container(
          height: 1,
          color: Colors.white.withOpacity(0.1),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}