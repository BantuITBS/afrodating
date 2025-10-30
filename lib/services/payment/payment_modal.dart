import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/colors.dart';
import '../../providers/interaction_provider.dart';
import '../../providers/payment_provider.dart';
import '../../models/payment_models.dart';
import '../../models/profile.dart'; // ADDED: Import Profile model

// FIXED: Import with prefix to resolve conflict
import '../../providers/premium_status_provider.dart' as premium_provider;

class PaymentModal extends ConsumerStatefulWidget {
  final String feature;
  final premium_provider.MembershipLevel requiredLevel; // FIXED: Use prefixed enum
  final PaymentPeriod selectedPeriod;
  
  const PaymentModal({
    super.key,
    required this.feature,
    required this.requiredLevel,
    required this.selectedPeriod,
  });

  @override
  ConsumerState<PaymentModal> createState() => _PaymentModalState();
}

class _PaymentModalState extends ConsumerState<PaymentModal> {
  // Simplified Global Payment Methods - Combined card options
  final List<PaymentGateway> _globalGateways = [
    PaymentGateway(
      name: 'Credit/Debit Card',
      type: GatewayType.card,
      supportedCurrencies: ['USD', 'EUR', 'GBP', 'CAD', 'AUD', 'JPY', 'CNY', 'NGN', 'ZAR', 'KES', 'GHS'],
      feePercentage: 2.9,
      feeFixed: 0.30,
      icon: Icons.credit_card,
      color: Colors.blue,
      requiresAdditionalInfo: true,
      configuration: {
        'requiredFields': ['card_number', 'expiry_date', 'cvv', 'card_holder'],
        'supportedNetworks': ['VISA', 'MasterCard', 'American Express'],
      },
    ),
    PaymentGateway(
      name: 'PayPal',
      type: GatewayType.digitalWallet,
      supportedCurrencies: ['USD', 'EUR', 'GBP', 'CAD', 'AUD', 'JPY'],
      feePercentage: 3.4,
      feeFixed: 0.30,
      icon: Icons.account_balance_wallet,
      color: Colors.blue[800]!,
    ),
  ];

  // Comprehensive African Payment Methods
  final List<PaymentGateway> _africanGateways = [
    // Mobile Money Services
    PaymentGateway(
      name: 'M-Pesa',
      type: GatewayType.mobileMoney,
      supportedCurrencies: ['KES', 'TZS', 'UGX'],
      feePercentage: 1.0,
      feeFixed: 0.00,
      icon: Icons.phone_android,
      color: Colors.green[700]!,
      supportedCountries: ['Kenya', 'Tanzania', 'Uganda', 'DRC', 'Mozambique', 'Lesotho', 'Ghana', 'Egypt'],
      requiresAdditionalInfo: true,
      configuration: {
        'ussdCode': '*144*',
        'requiredFields': ['phone_number'],
        'maxAmount': 150000,
        'minAmount': 10,
      },
    ),
    PaymentGateway(
      name: 'MTN Mobile Money',
      type: GatewayType.mobileMoney,
      supportedCurrencies: ['GHS', 'UGX', 'RWF', 'ZMW', 'XOF', 'XAF', 'NGN'],
      feePercentage: 1.1,
      feeFixed: 0.00,
      icon: Icons.phone_android,
      color: Colors.yellow[700]!,
      supportedCountries: ['Ghana', 'Uganda', 'Rwanda', 'Zambia', 'Ivory Coast', 'Cameroon', 'Nigeria', 'Benin'],
      requiresAdditionalInfo: true,
      configuration: {
        'ussdCode': '*170#',
        'requiredFields': ['phone_number'],
        'maxAmount': 50000,
        'minAmount': 1,
      },
    ),
    PaymentGateway(
      name: 'Airtel Money',
      type: GatewayType.mobileMoney,
      supportedCurrencies: ['USD', 'KES', 'TZS', 'UGX', 'RWF', 'XOF', 'XAF', 'MWK', 'ZMW'],
      feePercentage: 1.2,
      feeFixed: 0.00,
      icon: Icons.phone_android,
      color: Colors.red[600]!,
      supportedCountries: ['Kenya', 'Tanzania', 'Uganda', 'Rwanda', 'DRC', 'Zambia', 'Malawi', 'Niger', 'Chad'],
      requiresAdditionalInfo: true,
      configuration: {
        'ussdCode': '*185*',
        'requiredFields': ['phone_number'],
        'maxAmount': 100000,
        'minAmount': 1,
      },
    ),
    PaymentGateway(
      name: 'Orange Money',
      type: GatewayType.mobileMoney,
      supportedCurrencies: ['XOF', 'XAF', 'EUR', 'MAD'],
      feePercentage: 1.3,
      feeFixed: 0.00,
      icon: Icons.phone_android,
      color: Colors.orange,
      supportedCountries: ['Ivory Coast', 'Senegal', 'Cameroon', 'Mali', 'Guinea', 'Niger', 'Madagascar', 'Tunisia', 'Morocco'],
      requiresAdditionalInfo: true,
      configuration: {
        'ussdCode': '#144#',
        'requiredFields': ['phone_number'],
        'maxAmount': 200000,
        'minAmount': 100,
      },
    ),
    PaymentGateway(
      name: 'Mukuru',
      type: GatewayType.crossBorder,
      supportedCurrencies: ['USD', 'EUR', 'GBP', 'ZAR', 'NGN', 'GHS', 'KES'],
      feePercentage: 2.0,
      feeFixed: 1.00,
      icon: Icons.compare_arrows,
      color: Colors.purple,
      supportedCountries: ['South Africa', 'Zimbabwe', 'Nigeria', 'Ghana', 'Kenya', 'Malawi', 'Zambia'],
      requiresAdditionalInfo: true,
      configuration: {
        'requiredFields': ['phone_number', 'country'],
        'maxAmount': 10000,
        'minAmount': 10,
      },
    ),

    // Payment Aggregators
    PaymentGateway(
      name: 'Flutterwave',
      type: GatewayType.aggregator,
      supportedCurrencies: ['NGN', 'USD', 'KES', 'GHS', 'ZAR', 'EUR', 'GBP', 'XOF', 'XAF', 'RWF', 'UGX', 'TZS'],
      feePercentage: 1.4,
      feeFixed: 0.00,
      icon: Icons.account_balance,
      color: Colors.blue,
      supportedCountries: ['Nigeria', 'Ghana', 'Kenya', 'South Africa', 'Uganda', 'Tanzania', 'Zambia', 'Rwanda'],
      supportedMethods: [GatewayType.card, GatewayType.mobileMoney, GatewayType.bankTransfer, GatewayType.ussd],
      requiresAdditionalInfo: true,
    ),
    PaymentGateway(
      name: 'Paystack',
      type: GatewayType.aggregator,
      supportedCurrencies: ['NGN', 'USD', 'GHS', 'ZAR'],
      feePercentage: 1.5,
      feeFixed: 0.00,
      icon: Icons.account_balance,
      color: Colors.green,
      supportedCountries: ['Nigeria', 'Ghana', 'South Africa'],
      supportedMethods: [GatewayType.card, GatewayType.bankTransfer, GatewayType.ussd, GatewayType.mobileMoney],
      requiresAdditionalInfo: true,
    ),

    // Bank Transfer
    PaymentGateway(
      name: 'Instant Bank Transfer',
      type: GatewayType.bankTransfer,
      supportedCurrencies: ['NGN', 'ZAR', 'KES', 'GHS', 'UGX', 'TZS'],
      feePercentage: 0.5,
      feeFixed: 0.00,
      icon: Icons.account_balance,
      color: Colors.blue[800]!,
      supportedCountries: ['Nigeria', 'South Africa', 'Kenya', 'Ghana', 'Uganda', 'Tanzania'],
      requiresAdditionalInfo: true,
      configuration: {
        'systems': ['NIBSS (Nigeria)', 'PayShap (South Africa)', 'PesaLink (Kenya)'],
        'requiredFields': ['bank_code', 'account_number'],
      },
    ),

    // Additional Mobile Money Services
    PaymentGateway(
      name: 'Tigo Pesa',
      type: GatewayType.mobileMoney,
      supportedCurrencies: ['TZS', 'GHS'],
      feePercentage: 1.2,
      feeFixed: 0.00,
      icon: Icons.phone_android,
      color: Colors.pink,
      supportedCountries: ['Tanzania', 'Ghana'],
      requiresAdditionalInfo: true,
    ),
    PaymentGateway(
      name: 'EcoCash',
      type: GatewayType.mobileMoney,
      supportedCurrencies: ['ZWL'],
      feePercentage: 1.5,
      feeFixed: 0.00,
      icon: Icons.phone_android,
      color: Colors.green[800]!,
      supportedCountries: ['Zimbabwe'],
      requiresAdditionalInfo: true,
    ),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializePayment();
    });
  }

  void _initializePayment() {
    final paymentNotifier = ref.read(paymentProvider.notifier);
    final userCountry = _userCountry;
    final userCurrency = paymentNotifier.getUserCurrency(userCountry);
    final price = paymentNotifier.calculatePrice(widget.requiredLevel, widget.selectedPeriod);
    
    paymentNotifier.initializePayment(
      targetLevel: widget.requiredLevel,
      period: widget.selectedPeriod,
      amount: price,
      currency: userCurrency,
    );
  }

  String? get _userCountry {
    final interactionState = ref.read(interactionProvider);
    return interactionState.currentUserProfile?.countryBasedIn;
  }

  // ADDED: Get current user from interaction provider
  Profile? get _currentUser {
    final interactionState = ref.read(interactionProvider);
    return interactionState.currentUserProfile;
  }

  // ADDED: Calculate membership period dates
  Map<String, DateTime> _calculateMembershipPeriod() {
    final now = DateTime.now();
    DateTime endDate;
    
    // FIXED: Align with payment provider's period names
    switch (widget.selectedPeriod) {
      case PaymentPeriod.monthly:
        endDate = DateTime(now.year, now.month + 1, now.day);
        break;
      case PaymentPeriod.threeMonths:
        endDate = DateTime(now.year, now.month + 3, now.day);
        break;
      case PaymentPeriod.annual:
        endDate = DateTime(now.year + 1, now.month, now.day);
        break;
    }
    
    return {'start': now, 'end': endDate};
  }

  // ADDED: Create transaction payload for backend
  Map<String, dynamic> _createTransactionPayload(PaymentGateway gateway) {
    final period = _calculateMembershipPeriod();
    final currentUser = _currentUser;
    
    return {
      'transaction': {
        'id': 'TXN_${DateTime.now().millisecondsSinceEpoch}',
        'amount': ref.read(paymentProvider).amount,
        'currency': ref.read(paymentProvider).currency,
        'status': 'pending',
        'gateway': gateway.name,
        'gatewayType': gateway.type.name,
        'timestamp': DateTime.now().toIso8601String(),
        'feePercentage': gateway.feePercentage,
        'feeFixed': gateway.feeFixed,
        'netAmount': ref.read(paymentProvider).amount - (ref.read(paymentProvider).amount * gateway.feePercentage / 100) - gateway.feeFixed,
      },
      'membership': {
        'userId': currentUser?.id, // LINKED: Current user ID as foreign key
        'username': currentUser?.username,
        'previousLevel': _getCurrentMembershipLevel().name,
        'newLevel': widget.requiredLevel.name,
        'period': widget.selectedPeriod.name,
        'startDate': period['start']?.toIso8601String(),
        'endDate': period['end']?.toIso8601String(),
        'feature': widget.feature,
      },
      'user': {
        'id': currentUser?.id,
        'username': currentUser?.username,
        'email': currentUser?.email ?? '', // Using Profile's email field
        'country': currentUser?.countryBasedIn,
      },
      'metadata': {
        'device': 'mobile',
        'platform': 'flutter',
        'appVersion': '1.0.0',
        'timestamp': DateTime.now().toIso8601String(),
      }
    };
  }

  // ADDED: Get current membership level from user profile
  premium_provider.MembershipLevel _getCurrentMembershipLevel() { // FIXED: Use prefixed enum
    final currentUser = _currentUser;
    if (currentUser?.membershipLevel != null) {
      switch (currentUser!.membershipLevel.toLowerCase()) {
        case 'platinum':
          return premium_provider.MembershipLevel.platinum; // FIXED: Use prefixed enum
        case 'gold':
          return premium_provider.MembershipLevel.gold; // FIXED: Use prefixed enum
        case 'free':
        default:
          return premium_provider.MembershipLevel.free; // FIXED: Use prefixed enum
      }
    }
    return premium_provider.MembershipLevel.free; // FIXED: Use prefixed enum
  }

  List<PaymentGateway> get _filteredAfricanGateways {
    if (_userCountry == null) return _africanGateways;
    
    final country = _userCountry!.toLowerCase();
    return _africanGateways.where((gateway) {
      if (gateway.supportedCountries == null) return true;
      return gateway.supportedCountries!.any((supportedCountry) => 
          supportedCountry.toLowerCase().contains(country));
    }).toList();
  }

  void _processPayment() async {
    final paymentNotifier = ref.read(paymentProvider.notifier);
    final paymentState = ref.read(paymentProvider);
    
    if (paymentState.selectedGateway == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please select a payment method'),
          backgroundColor: Colors.orange,
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

    // ADDED: Create transaction payload before processing
    final transactionPayload = _createTransactionPayload(paymentState.selectedGateway!);
    print('Transaction Payload: $transactionPayload'); // For debugging

    // Show payment details modal if required
    if (paymentState.selectedGateway!.requiresAdditionalInfo) {
      await _showPaymentDetailsModal(paymentState.selectedGateway!, transactionPayload);
      return;
    }

    await paymentNotifier.processPayment();
    
    final updatedState = ref.read(paymentProvider);
    
    if (updatedState.status == PaymentStatus.success) {
      // In a real app, you would send the transactionPayload to your backend here
      print('Payment successful! Sending transaction to backend: $transactionPayload');
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Payment successful! Welcome to ${_getLevelName(widget.requiredLevel)} Membership!'),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 3),
        ),
      );
      
      if (mounted) {
        Navigator.of(context).pop();
      }
    } else if (updatedState.status == PaymentStatus.failed) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Payment failed: ${updatedState.errorMessage}'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  // Enhanced Payment Details Modal
  Future<void> _showPaymentDetailsModal(PaymentGateway gateway, Map<String, dynamic> transactionPayload) async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => PaymentDetailsModal(
        gateway: gateway,
        amount: ref.read(paymentProvider).amount,
        currency: ref.read(paymentProvider).currency,
        userCountry: _userCountry,
        transactionPayload: transactionPayload, // ADDED: Pass transaction payload
        membershipPeriod: _calculateMembershipPeriod(), // ADDED: Pass membership period
        selectedPeriod: widget.selectedPeriod, // ADDED: Pass selected period
      ),
    );

    if (result != null && result['success'] == true) {
      // Process payment with collected details
      final paymentNotifier = ref.read(paymentProvider.notifier);
      await paymentNotifier.processPaymentWithDetails(result['details']);
      
      final updatedState = ref.read(paymentProvider);
      if (updatedState.status == PaymentStatus.success) {
        // In a real app, you would send the transactionPayload to your backend here
        print('Payment successful! Sending transaction to backend: $transactionPayload');
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Payment successful! Welcome to ${_getLevelName(widget.requiredLevel)} Membership!'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
          ),
        );
        if (mounted) Navigator.of(context).pop();
      } else if (updatedState.status == PaymentStatus.failed) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Payment failed: ${updatedState.errorMessage}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  void _showGatewayInfo(PaymentGateway gateway) {
    showDialog(
      context: context,
      builder: (context) => GatewayInfoModal(gateway: gateway),
    );
  }

  String _getLevelName(premium_provider.MembershipLevel level) { // FIXED: Use prefixed enum
    switch (level) {
      case premium_provider.MembershipLevel.free: // FIXED: Use prefixed enum
        return 'Free';
      case premium_provider.MembershipLevel.gold: // FIXED: Use prefixed enum
        return 'Gold';
      case premium_provider.MembershipLevel.platinum: // FIXED: Use prefixed enum
        return 'Platinum';
    }
  }

  Color _getLevelColor(premium_provider.MembershipLevel level) { // FIXED: Use prefixed enum
    switch (level) {
      case premium_provider.MembershipLevel.free: // FIXED: Use prefixed enum
        return Colors.grey;
      case premium_provider.MembershipLevel.gold: // FIXED: Use prefixed enum
        return AppColors.primary;
      case premium_provider.MembershipLevel.platinum: // FIXED: Use prefixed enum
        return Colors.purple;
    }
  }

  @override
  Widget build(BuildContext context) {
    final paymentState = ref.watch(paymentProvider);
    final levelName = _getLevelName(widget.requiredLevel);
    final levelColor = _getLevelColor(widget.requiredLevel);
    final price = paymentState.amount;
    final userCurrency = paymentState.currency;
    final filteredAfricanGateways = _filteredAfricanGateways;
    final membershipPeriod = _calculateMembershipPeriod(); // ADDED: Get membership period

    final isProcessing = paymentState.status == PaymentStatus.processing;
    final selectedGateway = paymentState.selectedGateway;

    return Container(
      width: MediaQuery.of(context).size.width * 0.4, // Fixed width for right modal
      decoration: BoxDecoration(
        color: AppColors.backgroundDark,
        borderRadius: const BorderRadius.horizontal(left: Radius.circular(25)),
      ),
      child: Column(
        children: [
          // Header - Fixed height
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [levelColor, levelColor.withOpacity(0.7)],
              ),
              borderRadius: const BorderRadius.horizontal(left: Radius.circular(25)),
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
                        '$levelName Membership • ${widget.selectedPeriod.displayName}',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Total: $userCurrency ${price.toStringAsFixed(2)}',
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
                    ref.read(paymentProvider.notifier).reset();
                    Navigator.of(context).pop();
                  },
                ),
              ],
            ),
          ),
          
          // Order Summary - Fixed height with membership period
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.3),
              border: Border(bottom: BorderSide(color: Colors.white.withOpacity(0.1))),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$levelName Membership',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '${widget.selectedPeriod.displayName} • ${widget.feature}',
                          style: const TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                      ],
                    ),
                    Text(
                      '$userCurrency ${price.toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
                // ADDED: Membership period display
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.calendar_today, color: levelColor, size: 14),
                      const SizedBox(width: 6),
                      Text(
                        '${_formatDate(membershipPeriod['start']!)} - ${_formatDate(membershipPeriod['end']!)}',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          // Scrollable Content - Takes remaining space
          Expanded(
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Selected Payment Method
                  if (selectedGateway != null) ...[
                    _buildSelectedGatewayCard(selectedGateway),
                    const SizedBox(height: 16),
                  ],
                  
                  // Global Payment Gateways
                  _buildGatewaySection(
                    'International Payment Methods',
                    _globalGateways,
                    Icons.language,
                    selectedGateway: selectedGateway,
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // African Payment Gateways
                  _buildGatewaySection(
                    'African Payment Methods${_userCountry != null ? ' (${_userCountry!})' : ''}',
                    filteredAfricanGateways,
                    Icons.public,
                    selectedGateway: selectedGateway,
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Security Notice
                  _buildSecurityNotice(),

                  // Add extra padding at the bottom to ensure scrollability
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
          
          // Payment Button - Fixed height at bottom with reduced padding
          _buildPaymentButton(levelColor, price, userCurrency, selectedGateway, isProcessing, membershipPeriod),
        ],
      ),
    );
  }

  // ADDED: Date formatting helper
  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  Widget _buildSelectedGatewayCard(PaymentGateway selectedGateway) {
    return Card(
      color: Colors.green.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(selectedGateway.icon, color: selectedGateway.color),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Selected: ${selectedGateway.name}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (selectedGateway.supportedCountries != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Supports: ${selectedGateway.supportedCountries!.join(', ')}',
                      style: const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.info_outline, color: Colors.white70, size: 20),
              onPressed: () => _showGatewayInfo(selectedGateway),
            ),
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.white70, size: 20),
              onPressed: () => ref.read(paymentProvider.notifier).selectGateway(null),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGatewaySection(
    String title, 
    List<PaymentGateway> gateways, 
    IconData icon, {
    required PaymentGateway? selectedGateway,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: Colors.white70, size: 20),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 3.0,
          ),
          itemCount: gateways.length,
          itemBuilder: (context, index) {
            final gateway = gateways[index];
            final isSelected = selectedGateway == gateway;
            
            return GestureDetector(
              onTap: () => ref.read(paymentProvider.notifier).selectGateway(gateway),
              onLongPress: () => _showGatewayInfo(gateway),
              child: Container(
                decoration: BoxDecoration(
                  color: isSelected
                      ? gateway.color.withOpacity(0.3)
                      : Colors.white.withOpacity(0.05),
                  border: Border.all(
                    color: isSelected
                        ? gateway.color
                        : Colors.white.withOpacity(0.1),
                    width: isSelected ? 2 : 1,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Icon(gateway.icon, color: gateway.color, size: 20),
                    ),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            gateway.name,
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              fontSize: 14,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _getGatewayTypeName(gateway.type),
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 10,
                            ),
                          ),
                          if (gateway.supportedCountries != null && gateway.supportedCountries!.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              '${gateway.supportedCountries!.length} countries',
                              style: TextStyle(
                                color: Colors.white54,
                                fontSize: 8,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (isSelected) ...[
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Icon(Icons.check_circle, color: gateway.color, size: 16),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildSecurityNotice() {
    return Container(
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
    );
  }

  // UPDATED: Reduced vertical padding and added membership period info
  Widget _buildPaymentButton(Color levelColor, double price, String userCurrency, 
                           PaymentGateway? selectedGateway, bool isProcessing, 
                           Map<String, DateTime> membershipPeriod) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16), // REDUCED: Less vertical padding
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        border: Border(top: BorderSide(color: Colors.white.withOpacity(0.1))),
      ),
      child: Column(
        children: [
          // Membership period info
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.calendar_today, color: levelColor, size: 14),
                    const SizedBox(width: 6),
                    const Text(
                      'Membership Period:',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
                Text(
                  '${_formatDate(membershipPeriod['start']!)} - ${_formatDate(membershipPeriod['end']!)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12), // REDUCED: Only 12px spacing
          
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Amount:',
                style: TextStyle(color: Colors.white70, fontSize: 16),
              ),
              Text(
                '$userCurrency ${price.toStringAsFixed(2)}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12), // REDUCED: Only 12px spacing
          
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: selectedGateway != null && !isProcessing 
                  ? _processPayment 
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: selectedGateway != null ? levelColor : Colors.grey,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: isProcessing
                  ? const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(width: 12),
                        Text(
                          'Processing Payment...',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    )
                  : Text(
                      selectedGateway == null
                          ? 'Select Payment Method'
                          : 'Complete Payment',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 5), // REDUCED: Only 5px spacing as requested
          Text(
            'Secure payment powered by ${selectedGateway?.name ?? 'multiple providers'}',
            style: const TextStyle(color: Colors.white54, fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  String _getGatewayTypeName(GatewayType type) {
    switch (type) {
      case GatewayType.card:
        return 'Credit/Debit Card';
      case GatewayType.mobileMoney:
        return 'Mobile Money';
      case GatewayType.digitalWallet:
        return 'Digital Wallet';
      case GatewayType.bankTransfer:
        return 'Bank Transfer';
      case GatewayType.ussd:
        return 'USSD';
      case GatewayType.qrCode:
        return 'QR Code';
      case GatewayType.crossBorder:
        return 'Cross-Border';
      case GatewayType.aggregator:
        return 'Payment Aggregator';
    }
  }
}

// UPDATED: Payment Details Modal with reduced padding and membership period
class PaymentDetailsModal extends StatefulWidget {
  final PaymentGateway gateway;
  final double amount;
  final String currency;
  final String? userCountry;
  final Map<String, dynamic> transactionPayload; // ADDED
  final Map<String, DateTime> membershipPeriod; // ADDED
  final PaymentPeriod selectedPeriod; // ADDED

  const PaymentDetailsModal({
    super.key,
    required this.gateway,
    required this.amount,
    required this.currency,
    this.userCountry,
    required this.transactionPayload, // ADDED
    required this.membershipPeriod, // ADDED
    required this.selectedPeriod, // ADDED
  });

  @override
  State<PaymentDetailsModal> createState() => _PaymentDetailsModalState();
}

class _PaymentDetailsModalState extends State<PaymentDetailsModal> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, String> _formData = {};
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.backgroundDark,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.7, // REDUCED: Max height
        ),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(20), // REDUCED: Padding from 24 to 20
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with reduced spacing
                Row(
                  children: [
                    Icon(widget.gateway.icon, color: widget.gateway.color, size: 28),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Pay with ${widget.gateway.name}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '${widget.currency} ${widget.amount.toStringAsFixed(2)}',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 16,
                            ),
                          ),
                          // ADDED: Membership period in header
                          const SizedBox(height: 4),
                          Text(
                            '${_formatDate(widget.membershipPeriod['start']!)} - ${_formatDate(widget.membershipPeriod['end']!)}',
                            style: const TextStyle(
                              color: Colors.white54,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white70),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                
                const SizedBox(height: 16), // REDUCED: From 20 to 16
                
                // Dynamic Form based on gateway type
                Form(
                  key: _formKey,
                  child: _buildPaymentForm(),
                ),
                
                const SizedBox(height: 20), // REDUCED: From 24 to 20
                
                // Action Buttons with reduced padding
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: _isLoading ? null : () => Navigator.pop(context),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14), // REDUCED
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Cancel',
                          style: TextStyle(color: Colors.white70, fontSize: 16),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _submitForm,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: widget.gateway.color,
                          padding: const EdgeInsets.symmetric(vertical: 14), // REDUCED
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                'Pay ${widget.currency} ${widget.amount.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ADDED: Date formatting helper
  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  Widget _buildPaymentForm() {
    switch (widget.gateway.type) {
      case GatewayType.card:
        return _buildCardForm();
      case GatewayType.mobileMoney:
        return _buildMobileMoneyForm();
      case GatewayType.bankTransfer:
        return _buildBankTransferForm();
      case GatewayType.aggregator:
        return _buildAggregatorForm();
      case GatewayType.crossBorder:
        return _buildCrossBorderForm();
      default:
        return _buildDefaultForm();
    }
  }

  Widget _buildCardForm() {
    return Column(
      children: [
        TextFormField(
          decoration: const InputDecoration(
            labelText: 'Card Number',
            labelStyle: TextStyle(color: Colors.white70),
            hintText: '1234 5678 9012 3456',
            hintStyle: TextStyle(color: Colors.white54),
            border: OutlineInputBorder(),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.white54),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.white),
            ),
          ),
          style: const TextStyle(color: Colors.white),
          keyboardType: TextInputType.number,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter card number';
            }
            if (!RegExp(r'^[0-9\s]{13,19}$').hasMatch(value)) {
              return 'Please enter a valid card number';
            }
            return null;
          },
          onSaved: (value) => _formData['card_number'] = value!,
        ),
        
        const SizedBox(height: 12),
        
        Row(
          children: [
            Expanded(
              child: TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Expiry Date',
                  labelStyle: TextStyle(color: Colors.white70),
                  hintText: 'MM/YY',
                  hintStyle: TextStyle(color: Colors.white54),
                  border: OutlineInputBorder(),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.white54),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.white),
                  ),
                ),
                style: const TextStyle(color: Colors.white),
                keyboardType: TextInputType.datetime,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter expiry date';
                  }
                  if (!RegExp(r'^(0[1-9]|1[0-2])\/?([0-9]{2})$').hasMatch(value)) {
                    return 'Please enter valid expiry date';
                  }
                  return null;
                },
                onSaved: (value) => _formData['expiry_date'] = value!,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                decoration: const InputDecoration(
                  labelText: 'CVV',
                  labelStyle: TextStyle(color: Colors.white70),
                  hintText: '123',
                  hintStyle: TextStyle(color: Colors.white54),
                  border: OutlineInputBorder(),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.white54),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.white),
                  ),
                ),
                style: const TextStyle(color: Colors.white),
                keyboardType: TextInputType.number,
                obscureText: true,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter CVV';
                  }
                  if (!RegExp(r'^[0-9]{3,4}$').hasMatch(value)) {
                    return 'Please enter valid CVV';
                  }
                  return null;
                },
                onSaved: (value) => _formData['cvv'] = value!,
              ),
            ),
          ],
        ),
        
        const SizedBox(height: 12),
        
        TextFormField(
          decoration: const InputDecoration(
            labelText: 'Card Holder Name',
            labelStyle: TextStyle(color: Colors.white70),
            hintText: 'John Doe',
            hintStyle: TextStyle(color: Colors.white54),
            border: OutlineInputBorder(),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.white54),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.white),
            ),
          ),
          style: const TextStyle(color: Colors.white),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter card holder name';
            }
            return null;
          },
          onSaved: (value) => _formData['card_holder'] = value!,
        ),
      ],
    );
  }

  Widget _buildMobileMoneyForm() {
    final config = widget.gateway.configuration;
    final ussdCode = config?['ussdCode'] ?? '*144#';
    
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.blue.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.blue.withOpacity(0.3)),
          ),
          child: Row(
            children: [
              Icon(Icons.info, color: Colors.blue[300], size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Dial $ussdCode on your phone to complete payment',
                  style: TextStyle(color: Colors.blue[100], fontSize: 12),
                ),
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 16),
        
        TextFormField(
          decoration: const InputDecoration(
            labelText: 'Mobile Number',
            labelStyle: TextStyle(color: Colors.white70),
            hintText: 'Enter your mobile number',
            hintStyle: TextStyle(color: Colors.white54),
            border: OutlineInputBorder(),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.white54),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.white),
            ),
          ),
          style: const TextStyle(color: Colors.white),
          keyboardType: TextInputType.phone,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter your mobile number';
            }
            if (!RegExp(r'^[0-9+]+$').hasMatch(value)) {
              return 'Please enter a valid mobile number';
            }
            return null;
          },
          onSaved: (value) => _formData['phone_number'] = value!,
        ),
      ],
    );
  }

  Widget _buildBankTransferForm() {
    return Column(
      children: [
        DropdownButtonFormField<String>(
          decoration: const InputDecoration(
            labelText: 'Select Bank',
            labelStyle: TextStyle(color: Colors.white70),
            border: OutlineInputBorder(),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.white54),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.white),
            ),
          ),
          items: _getBanksForCountry()
              .map((bank) => DropdownMenuItem(
                    value: bank['code'],
                    child: Text(bank['name']!, style: const TextStyle(color: Colors.black)),
                  ))
              .toList(),
          onChanged: (value) => _formData['bank_code'] = value!,
          validator: (value) {
            if (value == null) {
              return 'Please select your bank';
            }
            return null;
          },
        ),
        
        const SizedBox(height: 12),
        
        TextFormField(
          decoration: const InputDecoration(
            labelText: 'Account Number',
            labelStyle: TextStyle(color: Colors.white70),
            hintText: 'Enter your account number',
            hintStyle: TextStyle(color: Colors.white54),
            border: OutlineInputBorder(),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.white54),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.white),
            ),
          ),
          style: const TextStyle(color: Colors.white),
          keyboardType: TextInputType.number,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter your account number';
            }
            if (!RegExp(r'^[0-9]+$').hasMatch(value)) {
              return 'Please enter a valid account number';
            }
            return null;
          },
          onSaved: (value) => _formData['account_number'] = value!,
        ),
      ],
    );
  }

  Widget _buildAggregatorForm() {
    return Column(
      children: [
        DropdownButtonFormField<GatewayType>(
          decoration: const InputDecoration(
            labelText: 'Payment Method',
            labelStyle: TextStyle(color: Colors.white70),
            border: OutlineInputBorder(),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.white54),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.white),
            ),
          ),
          items: widget.gateway.supportedMethods!
              .map((method) => DropdownMenuItem(
                    value: method,
                    child: Text(
                      _getGatewayTypeName(method),
                      style: const TextStyle(color: Colors.black),
                    ),
                  ))
              .toList(),
          onChanged: (value) => _formData['payment_method'] = value!.name,
          validator: (value) {
            if (value == null) {
              return 'Please select a payment method';
            }
            return null;
          },
        ),
        
        const SizedBox(height: 12),
        
        if (_formData['payment_method'] == GatewayType.card.name)
          _buildCardForm(),
        
        if (_formData['payment_method'] == GatewayType.mobileMoney.name)
          _buildMobileMoneyForm(),
        
        if (_formData['payment_method'] == GatewayType.bankTransfer.name)
          _buildBankTransferForm(),
      ],
    );
  }

  Widget _buildCrossBorderForm() {
    return Column(
      children: [
        DropdownButtonFormField<String>(
          decoration: const InputDecoration(
            labelText: 'Country',
            labelStyle: TextStyle(color: Colors.white70),
            border: OutlineInputBorder(),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.white54),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.white),
            ),
          ),
          value: widget.userCountry,
          items: widget.gateway.supportedCountries!
              .map((country) => DropdownMenuItem(
                    value: country,
                    child: Text(country, style: const TextStyle(color: Colors.black)),
                  ))
              .toList(),
          onChanged: (value) => _formData['country'] = value!,
          validator: (value) {
            if (value == null) {
              return 'Please select your country';
            }
            return null;
          },
        ),
        
        const SizedBox(height: 12),
        
        TextFormField(
          decoration: const InputDecoration(
            labelText: 'Phone Number',
            labelStyle: TextStyle(color: Colors.white70),
            hintText: 'Enter your phone number',
            hintStyle: TextStyle(color: Colors.white54),
            border: OutlineInputBorder(),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.white54),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.white),
            ),
          ),
          style: const TextStyle(color: Colors.white),
          keyboardType: TextInputType.phone,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter your phone number';
            }
            return null;
          },
          onSaved: (value) => _formData['phone_number'] = value!,
        ),
      ],
    );
  }

  Widget _buildDefaultForm() {
    return const Column(
      children: [
        Text(
          'You will be redirected to complete your payment securely.',
          style: TextStyle(color: Colors.white70),
          textAlign: TextAlign.center,
        ),
      ],
    );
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

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      setState(() => _isLoading = true);

      await Future.delayed(const Duration(seconds: 2));

      setState(() => _isLoading = false);
      
      Navigator.pop(context, {
        'success': true,
        'details': _formData,
      });
    }
  }

  String _getGatewayTypeName(GatewayType type) {
    switch (type) {
      case GatewayType.card:
        return 'Credit/Debit Card';
      case GatewayType.mobileMoney:
        return 'Mobile Money';
      case GatewayType.digitalWallet:
        return 'Digital Wallet';
      case GatewayType.bankTransfer:
        return 'Bank Transfer';
      case GatewayType.ussd:
        return 'USSD';
      case GatewayType.qrCode:
        return 'QR Code';
      case GatewayType.crossBorder:
        return 'Cross-Border';
      case GatewayType.aggregator:
        return 'Payment Aggregator';
    }
  }
}

// Gateway Information Modal
class GatewayInfoModal extends StatelessWidget {
  final PaymentGateway gateway;

  const GatewayInfoModal({super.key, required this.gateway});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.backgroundDark,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(gateway.icon, color: gateway.color, size: 32),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    gateway.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white70),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            
            const SizedBox(height: 20),
            
            _buildInfoRow('Type', _getGatewayTypeName(gateway.type)),
            _buildInfoRow('Fees', '${gateway.feePercentage}% + \$${gateway.feeFixed}'),
            
            if (gateway.supportedCurrencies.isNotEmpty) ...[
              _buildInfoRow('Currencies', gateway.supportedCurrencies.join(', ')),
            ],
            
            if (gateway.supportedCountries != null && gateway.supportedCountries!.isNotEmpty) ...[
              _buildInfoRow('Supported Countries', gateway.supportedCountries!.join(', ')),
            ],
            
            const SizedBox(height: 20),
            
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: gateway.color,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Use This Method',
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
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(
                color: Colors.white70,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  String _getGatewayTypeName(GatewayType type) {
    switch (type) {
      case GatewayType.card:
        return 'Credit/Debit Card';
      case GatewayType.mobileMoney:
        return 'Mobile Money';
      case GatewayType.digitalWallet:
        return 'Digital Wallet';
      case GatewayType.bankTransfer:
        return 'Bank Transfer';
      case GatewayType.ussd:
        return 'USSD Payment';
      case GatewayType.qrCode:
        return 'QR Code Payment';
      case GatewayType.crossBorder:
        return 'Cross-Border Payment';
      case GatewayType.aggregator:
        return 'Payment Aggregator';
    }
  }
}