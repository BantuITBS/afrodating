import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/colors.dart';
import '../../../providers/premium_status_provider.dart';
import '../../../providers/interaction_provider.dart';
import '../../../providers/payment_provider.dart';
import '../../../models/profile.dart';
import '../../../models/payment_models.dart';

class PaymentModal extends ConsumerWidget {
  final String feature;
  final MembershipLevel requiredLevel;
  
  const PaymentModal({
    super.key, 
    required this.feature,
    required this.requiredLevel
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final premiumStatus = ref.watch(premiumStatusProvider);
    final premiumProvider = ref.read(premiumStatusProvider.notifier);
    final interactionState = ref.watch(interactionProvider);
    final theme = Theme.of(context);

    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        width: MediaQuery.of(context).size.width * 0.5,
        height: MediaQuery.of(context).size.height,
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor,
          borderRadius: const BorderRadius.horizontal(left: Radius.circular(20)),
          boxShadow: [
            BoxShadow(
              color: theme.brightness == Brightness.dark 
                  ? Colors.black54 
                  : Colors.black26,
              blurRadius: 10,
              spreadRadius: 2,
              offset: const Offset(-2, 0),
            ),
          ],
        ),
        child: Column(
          children: [
            _header(context, ref, theme),
            _featureDescription(feature, premiumStatus, theme),
            Expanded(
              child: _buildScrollableContent(context, ref, premiumProvider, premiumStatus, interactionState.currentUserProfile, theme),
            ),
          ],
        ),
      ),
    );
  }

  // FIXED: Reduced vertical padding by 60%
  Widget _buildScrollableContent(BuildContext context, WidgetRef ref, PremiumStatusProvider premiumProvider, 
      PremiumStatusProvider currentStatus, Profile? currentUser, ThemeData theme) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        children: [
          _plans(context, ref, premiumProvider, currentStatus, currentUser, theme),
          const SizedBox(height: 8), // Reduced from 20 to 8 (60% reduction)
        ],
      ),
    );
  }

  // FIXED: Reduced vertical padding by 60%
  Widget _header(BuildContext context, WidgetRef ref, ThemeData theme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), // Reduced vertical padding
      decoration: BoxDecoration(
        gradient: AppColors.premiumGradient,
        borderRadius: const BorderRadius.horizontal(left: Radius.circular(20)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Expanded(
            child: Text(
              'Manage Membership',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, color: Colors.white), 
            onPressed: () {
              final interactionNotifier = ref.read(interactionProvider.notifier);
              interactionNotifier.closeModal();
            },
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  // FIXED: Reduced vertical padding by 60% and synced with theme
  Widget _featureDescription(String feature, PremiumStatusProvider status, ThemeData theme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), // Reduced vertical padding
      child: Column(
        children: [
          Text(
            'Current Feature: $feature',
            style: TextStyle(
              color: theme.colorScheme.onSurface.withOpacity(0.8),
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6), // Reduced from 8 to 6
          Text(
            status.getPaymentWallMessage(feature),
            style: const TextStyle(
              color: Colors.orange,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6), // Reduced from 8 to 6
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.green.withOpacity(0.3)),
            ),
            child: const Text(
              '🌟 All members get AI-enhanced matching upon full profile completion',
              style: TextStyle(
                color: Colors.green,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  // FIXED: Reduced vertical padding by 60% and synced with theme
  Widget _plans(BuildContext context, WidgetRef ref, PremiumStatusProvider premiumProvider, 
      PremiumStatusProvider currentStatus, Profile? currentUser, ThemeData theme) {
    final isGoldRequired = requiredLevel == MembershipLevel.gold;
    final isPlatinumRequired = requiredLevel == MembershipLevel.platinum;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), // Reduced vertical padding
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(bottom: 12), // Reduced from 16 to 12
            decoration: BoxDecoration(
              color: theme.colorScheme.surface.withOpacity(0.3),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.person, color: _getLevelColor(currentStatus.level), size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Current: ${_getLevelName(currentStatus.level)}',
                        style: TextStyle(
                          color: theme.colorScheme.onSurface,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      if (currentStatus.isFree) ...[
                        const SizedBox(height: 2),
                        Text(
                          '${currentStatus.remainingFreeMessages} free messages remaining',
                          style: TextStyle(
                            color: theme.colorScheme.onSurface.withOpacity(0.7),
                            fontSize: 12,
                          ),
                        ),
                      ],
                      const SizedBox(height: 2),
                      Text(
                        _getProfileCompletionStatus(currentUser),
                        style: TextStyle(
                          color: _getProfileCompletionColor(currentUser),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          _planCard(
            title: 'Free',
            price: 'Free Forever',
            features: _getLevelFeatures(MembershipLevel.free, currentStatus),
            color: Colors.grey,
            isCurrent: currentStatus.level == MembershipLevel.free,
            isHighlighted: false,
            onPressed: currentStatus.level == MembershipLevel.free ? null : () {
              _confirmDowngrade(context, premiumProvider, MembershipLevel.free);
            },
            theme: theme,
          ),
          const SizedBox(height: 10), // Reduced from 12 to 10
          
          _planCard(
            title: 'Gold',
            price: _getGoldPrice(currentStatus.level),
            features: _getLevelFeatures(MembershipLevel.gold, currentStatus),
            color: AppColors.primary,
            isCurrent: currentStatus.level == MembershipLevel.gold,
            isHighlighted: isGoldRequired,
            onPressed: currentStatus.level == MembershipLevel.gold ? null : () {
              _showPlanOptions(context, ref, MembershipLevel.gold);
            },
            theme: theme,
          ),
          const SizedBox(height: 10), // Reduced from 12 to 10
          
          _planCard(
            title: 'Platinum',
            price: _getPlatinumPrice(currentStatus.level),
            features: _getLevelFeatures(MembershipLevel.platinum, currentStatus),
            color: Colors.purple,
            isCurrent: currentStatus.level == MembershipLevel.platinum,
            isHighlighted: isPlatinumRequired,
            onPressed: currentStatus.level == MembershipLevel.platinum ? null : () {
              _showPlanOptions(context, ref, MembershipLevel.platinum);
            },
            theme: theme,
          ),
          
          const SizedBox(height: 12), // Reduced from 16 to 12
          
          if (requiredLevel != currentStatus.level) 
            _buildFeatureComparison(currentStatus, requiredLevel, theme),
        ],
      ),
    );
  }

  String _getProfileCompletionStatus(Profile? user) {
    if (user == null) return 'Complete your profile for AI matching';
    
    final completion = user.completion;
    final hasBasicInfo = user.age != null && user.gender != null && user.interestedIn != null;
    final hasExtendedInfo = completion?.religion != null || 
                           completion?.ethnicity != null || 
                           completion?.tribe != null;
    
    if (hasBasicInfo && hasExtendedInfo) {
      return '✅ Profile complete - AI matching active';
    } else if (hasBasicInfo) {
      return '🟡 Profile partially complete - enhance for better AI matching';
    } else {
      return '🔴 Complete basic profile to activate AI matching';
    }
  }

  Color _getProfileCompletionColor(Profile? user) {
    if (user == null) return Colors.orange;
    
    final completion = user.completion;
    final hasBasicInfo = user.age != null && user.gender != null && user.interestedIn != null;
    final hasExtendedInfo = completion?.religion != null || 
                           completion?.ethnicity != null || 
                           completion?.tribe != null;
    
    if (hasBasicInfo && hasExtendedInfo) return Colors.green;
    if (hasBasicInfo) return Colors.orange;
    return Colors.red;
  }

  // FIXED: Reduced vertical padding by 60% and synced with theme
  Widget _planCard({
    required String title,
    required String price,
    required List<String> features,
    required Color color,
    required bool isCurrent,
    required bool isHighlighted,
    required VoidCallback? onPressed,
    required ThemeData theme,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14), // Reduced from 16 to 14
      decoration: BoxDecoration(
        color: color.withOpacity(isHighlighted ? 0.3 : 0.2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isHighlighted ? color : color.withOpacity(0.5), 
          width: isHighlighted ? 2 : 1
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Text(
                      title, 
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold, 
                        color: color
                      ),
                    ),
                    if (isCurrent) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.green,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          'Current',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (!isCurrent) Text(
                price, 
                style: TextStyle(
                  fontSize: 14,
                  color: theme.colorScheme.onSurface,
                  fontWeight: FontWeight.bold,
                )
              ),
            ],
          ),
          const SizedBox(height: 10), // Reduced from 12 to 10
          Column(
            children: features.map((f) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 3), // Reduced from 4 to 3
              child: Text(
                '• $f', 
                style: TextStyle(
                  color: theme.colorScheme.onSurface.withOpacity(0.7), 
                  fontSize: 12
                ),
              )
            )).toList(),
          ),
          const SizedBox(height: 6), // Reduced from 8 to 6
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              children: [
                Icon(Icons.psychology, color: Colors.green, size: 12),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    'Includes AI-enhanced matching',
                    style: TextStyle(
                      color: Colors.green,
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10), // Reduced from 12 to 10
          if (!isCurrent) SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: color,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 10), // Reduced from 12 to 10
              ),
              child: Text(
                _getActionText(title, onPressed != null),
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // FIXED: Synced with theme
  Widget _buildFeatureComparison(PremiumStatusProvider currentStatus, MembershipLevel targetLevel, ThemeData theme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14), // Reduced from 16 to 14
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'What You\'ll Gain:',
            style: TextStyle(
              color: theme.colorScheme.onSurface,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6), // Reduced from 8 to 6
          _buildComparisonRow('Unlimited Messaging', currentStatus.canAccessUnlimitedChat(), true, theme),
          _buildComparisonRow('Video Calls', currentStatus.canAccessVideoCall(), true, theme),
          _buildComparisonRow('Extended Video Calls', currentStatus.canAccessExtendedVideoCall(), targetLevel == MembershipLevel.platinum, theme),
          _buildComparisonRow('AI Safety Footprint', currentStatus.canAccessAiFootprint(), targetLevel == MembershipLevel.platinum, theme),
          _buildComparisonRow('AI-Enhanced Matching', true, true, theme),
        ],
      ),
    );
  }

  // FIXED: Synced with theme
  Widget _buildComparisonRow(String feature, bool currentHas, bool targetHas, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(
            currentHas ? Icons.check_circle : Icons.remove_circle,
            color: currentHas ? Colors.green : Colors.grey,
            size: 16,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              feature,
              style: TextStyle(
                color: theme.colorScheme.onSurface.withOpacity(0.7), 
                fontSize: 12
              ),
            ),
          ),
          Icon(
            targetHas ? Icons.check_circle : Icons.remove_circle,
            color: targetHas ? Colors.green : Colors.grey,
            size: 16,
          ),
        ],
      ),
    );
  }

  String _getActionText(String title, bool isEnabled) {
    if (!isEnabled) return 'Current Plan';
    return 'Upgrade to $title';
  }

  String _getLevelName(MembershipLevel level) {
    switch (level) {
      case MembershipLevel.free:
        return 'Free';
      case MembershipLevel.gold:
        return 'Gold';
      case MembershipLevel.platinum:
        return 'Platinum';
    }
  }

  Color _getLevelColor(MembershipLevel level) {
    switch (level) {
      case MembershipLevel.free:
        return Colors.grey;
      case MembershipLevel.gold:
        return AppColors.primary;
      case MembershipLevel.platinum:
        return Colors.purple;
    }
  }

  List<String> _getLevelFeatures(MembershipLevel level, PremiumStatusProvider status) {
    switch (level) {
      case MembershipLevel.free:
        return [
          '${status.remainingFreeMessages} free messages',
          'Basic matching features',
          'Limited access to chats',
          'AI-enhanced matching'
        ];
      case MembershipLevel.gold:
        return [
          'Unlimited messaging',
          'Video calls (${status.videoCallDurationLimit?.inMinutes ?? 0} min)',
          'See who liked you',
          'Advanced search filters',
          'Enhanced AI matching'
        ];
      case MembershipLevel.platinum:
        return [
          'All Gold features',
          'Unlimited video calls',
          'AI safety footprint',
          'Profile highlighting',
          'Priority support',
          'Premium AI matching'
        ];
    }
  }

  String _getGoldPrice(MembershipLevel currentLevel) {
    if (currentLevel == MembershipLevel.free) return 'Upgrade';
    if (currentLevel == MembershipLevel.platinum) return 'Downgrade';
    return 'Current';
  }

  String _getPlatinumPrice(MembershipLevel currentLevel) {
    if (currentLevel == MembershipLevel.free) return 'Upgrade';
    if (currentLevel == MembershipLevel.gold) return 'Upgrade';
    return 'Current';
  }

  void _showPlanOptions(BuildContext context, WidgetRef ref, MembershipLevel targetLevel) {
    final theme = Theme.of(context);
    
    showModalBottomSheet(
      context: context,
      backgroundColor: theme.scaffoldBackgroundColor,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        width: double.infinity,
        height: MediaQuery.of(context).size.height * 0.4,
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Choose ${_getLevelName(targetLevel)} Plan',
              style: TextStyle(
                color: theme.colorScheme.onSurface,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView(
                children: [
                  _buildPlanOption('Monthly', 0, targetLevel, context, ref, theme),
                  _buildPlanOption('3 Months (5% off)', 5, targetLevel, context, ref, theme),
                  _buildPlanOption('Annual (10% off)', 10, targetLevel, context, ref, theme),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // FIXED: Synced with theme
  Widget _buildPlanOption(String period, int discount, MembershipLevel targetLevel, BuildContext context, WidgetRef ref, ThemeData theme) {
    final basePrice = targetLevel == MembershipLevel.gold ? 9.99 : 19.99;
    final periodMultiplier = period == 'Annual' ? 12 : (period == '3 Months' ? 3 : 1);
    final discountedPrice = basePrice * periodMultiplier * (1 - discount / 100);
    final totalPrice = discountedPrice.toStringAsFixed(2);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        title: Text(
          period,
          style: TextStyle(color: theme.colorScheme.onSurface),
        ),
        subtitle: Text(
          discount > 0 ? '$discount% discount - \$$totalPrice' : '\$$totalPrice',
          style: TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.7)),
        ),
        trailing: ElevatedButton(
          onPressed: () {
            Navigator.pop(context);
            _confirmUpgrade(context, ref, targetLevel, period, discountedPrice);
          },
          child: const Text('Select'),
        ),
      ),
    );
  }

  void _confirmUpgrade(BuildContext context, WidgetRef ref, MembershipLevel targetLevel, String period, double price) {
    final theme = Theme.of(context);
    
    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black54,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.zero,
        child: Align(
          alignment: Alignment.centerRight,
          child: Container(
            width: MediaQuery.of(context).size.width * 0.4,
            height: MediaQuery.of(context).size.height,
            decoration: BoxDecoration(
              color: theme.scaffoldBackgroundColor,
              borderRadius: const BorderRadius.horizontal(left: Radius.circular(20)),
            ),
            child: Material(
              color: Colors.transparent,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Upgrade to ${_getLevelName(targetLevel)}',
                          style: TextStyle(
                            color: theme.colorScheme.onSurface, 
                            fontSize: 18, 
                            fontWeight: FontWeight.bold
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'You\'re about to upgrade to ${_getLevelName(targetLevel)} membership for $period at \$${price.toStringAsFixed(2)}.',
                          style: TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.7)),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(
                              child: TextButton(
                                onPressed: () => Navigator.pop(context),
                                style: TextButton.styleFrom(
                                  backgroundColor: Colors.grey.withOpacity(0.3),
                                ),
                                child: Text('Cancel', style: TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.7))),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () {
                                  Navigator.pop(context);
                                  _openComprehensivePaymentModal(context, ref, targetLevel, period);
                                },
                                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                                child: const Text('Continue to Payment', style: TextStyle(color: Colors.white)),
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
        ),
      ),
    );
  }

  void _confirmDowngrade(BuildContext context, PremiumStatusProvider premiumProvider, MembershipLevel targetLevel) {
    final theme = Theme.of(context);
    
    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black54,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.zero,
        child: Align(
          alignment: Alignment.centerRight,
          child: Container(
            width: MediaQuery.of(context).size.width * 0.4,
            height: MediaQuery.of(context).size.height,
            decoration: BoxDecoration(
              color: theme.scaffoldBackgroundColor,
              borderRadius: const BorderRadius.horizontal(left: Radius.circular(20)),
            ),
            child: Material(
              color: Colors.transparent,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Confirm Downgrade to ${_getLevelName(targetLevel)}',
                          style: TextStyle(
                            color: theme.colorScheme.onSurface, 
                            fontSize: 18, 
                            fontWeight: FontWeight.bold
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'This will downgrade your membership. Some features may be limited.',
                          style: TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.7)),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(
                              child: TextButton(
                                onPressed: () => Navigator.pop(context),
                                style: TextButton.styleFrom(
                                  backgroundColor: Colors.grey.withOpacity(0.3),
                                ),
                                child: Text('Cancel', style: TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.7))),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () {
                                  Navigator.pop(context);
                                  _performDowngrade(context, premiumProvider, targetLevel);
                                },
                                style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                                child: const Text('Confirm Downgrade', style: TextStyle(color: Colors.white)),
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
        ),
      ),
    );
  }

  void _openComprehensivePaymentModal(BuildContext context, WidgetRef ref, MembershipLevel targetLevel, String period) {
    PaymentPeriod paymentPeriod;
    switch (period) {
      case '3 Months (5% off)':
        paymentPeriod = PaymentPeriod.threeMonths;
        break;
      case 'Annual (10% off)':
        paymentPeriod = PaymentPeriod.annual;
        break;
      case 'Monthly':
      default:
        paymentPeriod = PaymentPeriod.monthly;
    }

    final basePrice = targetLevel == MembershipLevel.gold ? 9.99 : 19.99;
    final periodMultiplier = paymentPeriod == PaymentPeriod.annual ? 12 : 
                           (paymentPeriod == PaymentPeriod.threeMonths ? 3 : 1);
    final discount = paymentPeriod == PaymentPeriod.annual ? 0.10 : 
                    (paymentPeriod == PaymentPeriod.threeMonths ? 0.05 : 0.0);
    final discountedPrice = basePrice * periodMultiplier * (1 - discount);

    print('💰 Payment Details:');
    print('   - Level: ${_getLevelName(targetLevel)}');
    print('   - Period: ${paymentPeriod.displayName}');
    print('   - Base Price: \$$basePrice');
    print('   - Multiplier: $periodMultiplier');
    print('   - Discount: ${(discount * 100).toInt()}%');
    print('   - Final Price: \$${discountedPrice.toStringAsFixed(2)}');

    final interactionNotifier = ref.read(interactionProvider.notifier);
    interactionNotifier.closeModal();
    
    // Use the new payment provider to initialize payment
    final paymentNotifier = ref.read(paymentProvider.notifier);
    final interactionState = ref.read(interactionProvider);
    final userCountry = interactionState.currentUserProfile?.countryBasedIn;
    final userCurrency = paymentNotifier.getUserCurrency(userCountry);
    
    paymentNotifier.initializePayment(
      targetLevel: targetLevel,
      period: paymentPeriod,
      amount: discountedPrice,
      currency: userCurrency,
      userCountry: userCountry,
    );

    // Open the comprehensive payment modal with ALL payment options
    _showFullPaymentModal(context, ref, targetLevel, paymentPeriod, discountedPrice, userCurrency);
  }

  // FIXED: Full comprehensive payment modal with all African payment methods
  void _showFullPaymentModal(BuildContext context, WidgetRef ref, 
      MembershipLevel targetLevel, PaymentPeriod paymentPeriod, double price, String currency) {
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final theme = Theme.of(context);
        return Container(
          height: MediaQuery.of(context).size.height * 0.95,
          decoration: BoxDecoration(
            color: theme.scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
          ),
          child: _buildFullPaymentModal(
            context, 
            ref, 
            targetLevel, 
            paymentPeriod, 
            price, 
            currency
          ),
        );
      },
    );
  }

  // FIXED: Full payment modal with all African and global payment options
  Widget _buildFullPaymentModal(BuildContext context, WidgetRef ref,
      MembershipLevel targetLevel, PaymentPeriod paymentPeriod, double price, String currency) {
    
    final paymentState = ref.watch(paymentProvider);
    final paymentNotifier = ref.read(paymentProvider.notifier);
    final levelName = _getLevelName(targetLevel);
    final levelColor = _getLevelColor(targetLevel);
    final theme = Theme.of(context);

    // Comprehensive African Payment Methods
    final List<Map<String, dynamic>> africanPaymentMethods = [
      {
        'name': 'M-Pesa',
        'icon': Icons.phone_android,
        'color': Colors.green,
        'description': 'Kenya, Tanzania, Uganda',
        'type': 'mobile_money'
      },
      {
        'name': 'MTN Mobile Money',
        'icon': Icons.phone_android,
        'color': Colors.yellow,
        'description': 'Ghana, Uganda, Rwanda, Zambia',
        'type': 'mobile_money'
      },
      {
        'name': 'Airtel Money',
        'icon': Icons.phone_android,
        'color': Colors.red,
        'description': 'Multiple African countries',
        'type': 'mobile_money'
      },
      {
        'name': 'Orange Money',
        'icon': Icons.phone_android,
        'color': Colors.orange,
        'description': 'West & Central Africa',
        'type': 'mobile_money'
      },
      {
        'name': 'Flutterwave',
        'icon': Icons.account_balance,
        'color': Colors.blue,
        'description': 'Pan-African payments',
        'type': 'aggregator'
      },
      {
        'name': 'Paystack',
        'icon': Icons.account_balance,
        'color': Colors.green,
        'description': 'Nigeria, Ghana, South Africa',
        'type': 'aggregator'
      },
      {
        'name': 'Mukuru',
        'icon': Icons.compare_arrows,
        'color': Colors.purple,
        'description': 'Cross-border payments',
        'type': 'cross_border'
      },
      {
        'name': 'EcoCash',
        'icon': Icons.phone_android,
        'color': Colors.green[800]!,
        'description': 'Zimbabwe',
        'type': 'mobile_money'
      },
      {
        'name': 'Tigo Pesa',
        'icon': Icons.phone_android,
        'color': Colors.pink,
        'description': 'Tanzania, Ghana',
        'type': 'mobile_money'
      },
    ];

    // Global Payment Methods
    final List<Map<String, dynamic>> globalPaymentMethods = [
      {
        'name': 'Credit/Debit Card',
        'icon': Icons.credit_card,
        'color': Colors.blue,
        'description': 'Visa, MasterCard, Amex',
        'type': 'card'
      },
      {
        'name': 'PayPal',
        'icon': Icons.account_balance_wallet,
        'color': Colors.blue[800]!,
        'description': 'Global digital wallet',
        'type': 'digital_wallet'
      },
      {
        'name': 'Bank Transfer',
        'icon': Icons.account_balance,
        'color': Colors.blue[800]!,
        'description': 'Instant bank transfer',
        'type': 'bank_transfer'
      },
    ];

    return Column(
      children: [
        // Header
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [levelColor, levelColor.withOpacity(0.7)],
            ),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Complete Your Payment',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$levelName Membership • ${paymentPeriod.displayName}',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Total: $currency ${price.toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: () {
                  paymentNotifier.reset();
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        ),
        
        // Order Summary
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface.withOpacity(0.3),
            border: Border(bottom: BorderSide(color: theme.dividerColor)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$levelName Membership',
                    style: TextStyle(
                      color: theme.colorScheme.onSurface,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${paymentPeriod.displayName} • $feature',
                    style: TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.7), fontSize: 12),
                  ),
                ],
              ),
              Text(
                '$currency ${price.toStringAsFixed(2)}',
                style: TextStyle(
                  color: theme.colorScheme.onSurface,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
        
        // FIXED: Scrollable content area
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Global Payment Methods Section
                  Text(
                    'International Payment Methods',
                    style: TextStyle(
                      color: theme.colorScheme.onSurface,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  
                  ...globalPaymentMethods.map((method) => 
                    _buildPaymentMethodCard(context, ref, method, targetLevel, theme)
                  ).toList(),
                  
                  const SizedBox(height: 24),
                  
                  // African Payment Methods Section
                  Text(
                    'African Payment Methods',
                    style: TextStyle(
                      color: theme.colorScheme.onSurface,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  
                  ...africanPaymentMethods.map((method) => 
                    _buildPaymentMethodCard(context, ref, method, targetLevel, theme)
                  ).toList(),
                  
                  const SizedBox(height: 20),
                  
                  // Security Notice
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.green.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.security, color: Colors.green, size: 24),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'All payments are secure and encrypted. Your financial information is protected.',
                            style: TextStyle(
                              color: Colors.green[100],
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        
        // Payment Button
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface.withOpacity(0.3),
            border: Border(top: BorderSide(color: theme.dividerColor)),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total Amount:',
                    style: TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.7), fontSize: 16),
                  ),
                  Text(
                    '$currency ${price.toStringAsFixed(2)}',
                    style: TextStyle(
                      color: theme.colorScheme.onSurface,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    _processPaymentWithDetails(context, ref, targetLevel);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: levelColor,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Continue to Payment Details',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // FIXED: Individual payment method cards with targetLevel parameter and theme
  Widget _buildPaymentMethodCard(BuildContext context, WidgetRef ref, Map<String, dynamic> method, MembershipLevel targetLevel, ThemeData theme) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.dividerColor),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: method['color'].withOpacity(0.2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(method['icon'], color: method['color']),
        ),
        title: Text(
          method['name'],
          style: TextStyle(color: theme.colorScheme.onSurface, fontWeight: FontWeight.w500),
        ),
        subtitle: Text(
          method['description'],
          style: TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.7), fontSize: 12),
        ),
        trailing: Icon(Icons.arrow_forward_ios, color: theme.colorScheme.onSurface.withOpacity(0.7), size: 16),
        onTap: () {
          _showPaymentDetailsForm(context, ref, method, targetLevel);
        },
      ),
    );
  }

  // FIXED: Payment details form for each payment method with targetLevel parameter
  void _showPaymentDetailsForm(BuildContext context, WidgetRef ref, Map<String, dynamic> method, MembershipLevel targetLevel) {
    final theme = Theme.of(context);
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.8,
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Pay with ${method['name']}',
                    style: TextStyle(
                      color: theme.colorScheme.onSurface,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close, color: theme.colorScheme.onSurface),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              
              // Dynamic form based on payment method type
              _buildPaymentForm(method, theme),
              
              const SizedBox(height: 20),
              
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    _processPayment(context, ref, targetLevel);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: method['color'],
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Complete Payment',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // FIXED: Dynamic payment forms for different payment methods with theme
  Widget _buildPaymentForm(Map<String, dynamic> method, ThemeData theme) {
    final inputDecoration = InputDecoration(
      labelStyle: TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.7)),
      hintStyle: TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.5)),
      border: const OutlineInputBorder(),
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: theme.dividerColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: theme.colorScheme.primary),
      ),
    );

    switch (method['type']) {
      case 'mobile_money':
        return Column(
          children: [
            TextFormField(
              decoration: inputDecoration.copyWith(
                labelText: 'Phone Number',
                hintText: 'Enter your mobile number',
              ),
              style: TextStyle(color: theme.colorScheme.onSurface),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 16),
            Text(
              'You will receive a USSD prompt to complete your payment',
              style: TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.7), fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        );
        
      case 'card':
        return Column(
          children: [
            TextFormField(
              decoration: inputDecoration.copyWith(
                labelText: 'Card Number',
                hintText: '1234 5678 9012 3456',
              ),
              style: TextStyle(color: theme.colorScheme.onSurface),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    decoration: inputDecoration.copyWith(
                      labelText: 'Expiry Date',
                      hintText: 'MM/YY',
                    ),
                    style: TextStyle(color: theme.colorScheme.onSurface),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    decoration: inputDecoration.copyWith(
                      labelText: 'CVV',
                      hintText: '123',
                    ),
                    style: TextStyle(color: theme.colorScheme.onSurface),
                    obscureText: true,
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
          ],
        );
        
      case 'bank_transfer':
        return Column(
          children: [
            DropdownButtonFormField<String>(
              decoration: inputDecoration.copyWith(
                labelText: 'Select Bank',
              ),
              items: _getBanksForCountry()
                  .map((bank) => DropdownMenuItem(
                        value: bank['code'],
                        child: Text(bank['name']!, style: TextStyle(color: theme.colorScheme.onSurface)),
                      ))
                  .toList(),
              onChanged: (value) {},
            ),
            const SizedBox(height: 16),
            TextFormField(
              decoration: inputDecoration.copyWith(
                labelText: 'Account Number',
                hintText: 'Enter your account number',
              ),
              style: TextStyle(color: theme.colorScheme.onSurface),
              keyboardType: TextInputType.number,
            ),
          ],
        );
        
      case 'digital_wallet':
        return Column(
          children: [
            TextFormField(
              decoration: inputDecoration.copyWith(
                labelText: 'Email Address',
                hintText: 'Enter your email',
              ),
              style: TextStyle(color: theme.colorScheme.onSurface),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 16),
            Text(
              'You will be redirected to complete your payment securely',
              style: TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.7), fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        );
        
      case 'aggregator':
        return Column(
          children: [
            DropdownButtonFormField<String>(
              decoration: inputDecoration.copyWith(
                labelText: 'Payment Method',
              ),
              items: ['Card', 'Mobile Money', 'Bank Transfer', 'USSD']
                  .map((method) => DropdownMenuItem(
                        value: method,
                        child: Text(method, style: TextStyle(color: theme.colorScheme.onSurface)),
                      ))
                  .toList(),
              onChanged: (value) {},
            ),
            const SizedBox(height: 16),
            Text(
              'You will be redirected to complete your payment securely',
              style: TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.7), fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        );
        
      case 'cross_border':
        return Column(
          children: [
            DropdownButtonFormField<String>(
              decoration: inputDecoration.copyWith(
                labelText: 'Country',
              ),
              items: ['South Africa', 'Zimbabwe', 'Nigeria', 'Ghana', 'Kenya', 'Malawi', 'Zambia']
                  .map((country) => DropdownMenuItem(
                        value: country,
                        child: Text(country, style: TextStyle(color: theme.colorScheme.onSurface)),
                      ))
                  .toList(),
              onChanged: (value) {},
            ),
            const SizedBox(height: 16),
            TextFormField(
              decoration: inputDecoration.copyWith(
                labelText: 'Phone Number',
                hintText: 'Enter your phone number',
              ),
              style: TextStyle(color: theme.colorScheme.onSurface),
              keyboardType: TextInputType.phone,
            ),
          ],
        );
        
      default:
        return Column(
          children: [
            Text(
              'You will be redirected to complete your payment securely.',
              style: TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.7)),
              textAlign: TextAlign.center,
            ),
          ],
        );
    }
  }

  List<Map<String, String>> _getBanksForCountry() {
    return [
      {'code': '044', 'name': 'Access Bank'},
      {'code': '063', 'name': 'Diamond Bank'},
      {'code': '050', 'name': 'Ecobank'},
      {'code': '070', 'name': 'Fidelity Bank'},
      {'code': '011', 'name': 'First Bank'},
      {'code': '214', 'name': 'First City Monument Bank'},
      {'code': '058', 'name': 'Guaranty Trust Bank'},
      {'code': '030', 'name': 'Heritage Bank'},
      {'code': '301', 'name': 'Jaiz Bank'},
      {'code': '082', 'name': 'Keystone Bank'},
      {'code': '076', 'name': 'Polaris Bank'},
      {'code': '221', 'name': 'Stanbic IBTC Bank'},
      {'code': '068', 'name': 'Standard Chartered Bank'},
      {'code': '232', 'name': 'Sterling Bank'},
      {'code': '100', 'name': 'Suntrust Bank'},
      {'code': '032', 'name': 'Union Bank'},
      {'code': '033', 'name': 'United Bank for Africa'},
      {'code': '215', 'name': 'Unity Bank'},
      {'code': '035', 'name': 'Wema Bank'},
      {'code': '057', 'name': 'Zenith Bank'},
    ];
  }

  // FIXED: Added targetLevel parameter to _processPayment
  void _processPayment(BuildContext context, WidgetRef ref, MembershipLevel targetLevel) async {
    final theme = Theme.of(context);
    final paymentNotifier = ref.read(paymentProvider.notifier);
    
    // Show processing dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: theme.scaffoldBackgroundColor,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(
              'Processing Payment...',
              style: TextStyle(color: theme.colorScheme.onSurface),
            ),
          ],
        ),
      ),
    );

    // Simulate payment processing
    await Future.delayed(const Duration(seconds: 2));

    // Process payment
    await paymentNotifier.processPayment();
    
    Navigator.pop(context); // Close processing dialog
    
    final paymentState = ref.read(paymentProvider);
    
    if (paymentState.status == PaymentStatus.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Payment successful! Welcome to ${_getLevelName(requiredLevel)} Membership!'),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 3),
        ),
      );
      
      // Close all modals
      Navigator.of(context).pop(); // Close payment details modal
      Navigator.of(context).pop(); // Close payment method modal
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Payment failed: ${paymentState.errorMessage}'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  void _processPaymentWithDetails(BuildContext context, WidgetRef ref, MembershipLevel targetLevel) async {
    final paymentNotifier = ref.read(paymentProvider.notifier);
    final premiumNotifier = ref.read(premiumStatusProvider.notifier);
    final theme = Theme.of(context);
    
    // Show processing dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: theme.scaffoldBackgroundColor,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(
              'Processing Payment...',
              style: TextStyle(color: theme.colorScheme.onSurface),
            ),
          ],
        ),
      ),
    );

    // Simulate payment processing
    await Future.delayed(const Duration(seconds: 2));

    // Process payment
    await paymentNotifier.processPayment();
    
    Navigator.pop(context); // Close processing dialog
    
    final paymentState = ref.read(paymentProvider);
    
    if (paymentState.status == PaymentStatus.success) {
      // Upgrade user membership
      premiumNotifier.setLevel(targetLevel);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Payment successful! Welcome to ${_getLevelName(targetLevel)} Membership!'),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 3),
        ),
      );
      
      // Close all modals
      Navigator.of(context).pop(); // Close payment modal
      ref.read(interactionProvider.notifier).closeModal(); // Close main modal
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Payment failed: ${paymentState.errorMessage}'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  void _performDowngrade(BuildContext context, PremiumStatusProvider premiumProvider, MembershipLevel targetLevel) {
    if (targetLevel == MembershipLevel.free) {
      premiumProvider.downgradeToFree();
    } else if (targetLevel == MembershipLevel.gold) {
      premiumProvider.setLevel(MembershipLevel.gold);
    }

    _showDowngradeSuccess(context, _getLevelName(targetLevel));
  }

  void _showDowngradeSuccess(BuildContext context, String level) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Successfully downgraded to $level!'),
        backgroundColor: Colors.blue,
        duration: const Duration(seconds: 2),
      ),
    );
    
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (context.mounted) {
        Navigator.pop(context);
      }
    });
  }
}