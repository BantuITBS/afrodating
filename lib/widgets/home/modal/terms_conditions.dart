// lib/widgets/home/modal/terms_conditions.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/colors.dart';

class TermsAndConditionsModal extends ConsumerWidget {
  const TermsAndConditionsModal({super.key});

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
              child: _termsContent(context),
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
            'Terms and Conditions',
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

  Widget _termsContent(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _section('1. Introduction and Acceptance of Terms', [
          'By accessing or using AfroDating (the "Service"), you agree to be bound by these Terms and Conditions ("Terms"), our Privacy Policy, Community Guidelines, and Safety Tips. If you do not agree, you must not use the Service.',
          'These Terms form a binding agreement between you and AfroDating Inc. ("we," "us," or "our"). We may update these Terms at any time; continued use constitutes acceptance. Material changes will be notified via the app or email.',
          'The Service is provided on an "as is" basis. You must be at least 18 years old to use it.',
        ]),
        _section('2. Eligibility', [
          'You must be at least 18 years old, legally capable of entering contracts, and not barred from using the Service under applicable law.',
          'You represent that you are not a convicted felon for violent or sex crimes, not required to register as a sex offender, and not located in an embargoed country.',
          'We do not conduct background checks but reserve the right to verify information and terminate access for violations.',
          'You agree to use the Service only for lawful purposes and in compliance with all applicable laws.',
        ]),
        _section('3. User Accounts', [
          'To use certain features, you must create an account with accurate information. You are responsible for maintaining confidentiality of your login credentials.',
          'You may have only one account; creating multiple or using others\' accounts is prohibited.',
          'Free accounts have limited access; premium subscriptions (e.g., Gold, Platinum) provide additional features like advanced matching and ad-free experience, with auto-renewal unless canceled.',
          'Payments are processed via third-party providers; all purchases are final and non-refundable except as required by law.',
          'We may suspend or terminate accounts for violations without notice.',
        ]),
        _section('4. User Content', [
          'You retain ownership of content you upload (e.g., photos, messages, profiles), but grant us a worldwide, perpetual, royalty-free license to use, store, display, and distribute it for operating the Service.',
          'Content must comply with Community Guidelines: no nudity, harassment, spam, or illegal material. Profiles should be authentic and relevant to dating.',
          'We may monitor, edit, or remove content at our discretion. Do not share personal contact or financial information.',
          'You are solely responsible for your interactions and content; we are not liable for user conduct.',
        ]),
        _section('5. Prohibited Conduct', [
          'You agree not to: harass, stalk, or threaten others; post prohibited content (e.g., obscene, discriminatory, or commercial solicitations like prostitution); impersonate others; use bots or automated tools; or engage in fraud/scams.',
          'No solicitation of money, passwords, or personal info. Respect others\' privacy and boundaries.',
          'Violations, especially safety-related (e.g., child exploitation—zero tolerance), may result in immediate termination and reporting to authorities.',
          'Follow Safety Tips: meet in public, inform a friend, and report suspicious activity.',
        ]),
        _section('6. Intellectual Property', [
          'All Service content (e.g., logos, software) is owned by us or licensors; you receive a limited license for personal use only.',
          'Do not copy, modify, or distribute our content without permission. Report infringements via support.',
          'Your content license allows us to promote the Service (e.g., featuring anonymized success stories).',
        ]),
        _section('7. Termination', [
          'You may delete your account anytime via settings; subscriptions continue until the end of the term.',
          'We may terminate access for violations, inactivity (after 6 months), or at our discretion, without refund.',
          'Upon termination, your right to use the Service ends; data is handled per Privacy Policy.',
        ]),
        _section('8. Disclaimers and Limitation of Liability', [
          'The Service is provided "as is" without warranties of any kind. We disclaim liability for user interactions, content accuracy, or meeting outcomes.',
          'To the fullest extent permitted by law, our liability is limited to the amount you paid us in the last 12 months (or \$100, whichever is greater). No liability for indirect damages.', // Fixed: escaped the $
          'You indemnify us against claims arising from your use or content.',
        ]),
        _section('9. Governing Law and Dispute Resolution', [
          'These Terms are governed by the laws of [Your Jurisdiction, e.g., California, USA].',
          'Disputes will be resolved by binding arbitration in [City], on an individual basis—no class actions. Small claims court is an option for eligible amounts.',
          'For EU users: 14-day cooling-off period for subscriptions; contact support for cancellations.',
        ]),
        _section('10. Miscellaneous', [
          'These Terms constitute the entire agreement. We may assign rights; you may not.',
          'If any provision is invalid, the rest remain enforceable.',
          'Contact us at support@afrodating.com for questions.',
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
            child: const Text('I Agree'),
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