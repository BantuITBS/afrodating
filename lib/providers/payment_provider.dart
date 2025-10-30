import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/payment_models.dart';
import '../providers/premium_status_provider.dart';

class PaymentNotifier extends StateNotifier<PaymentState> {
  PaymentNotifier() : super(PaymentState.initial());

  void initializePayment({
    required MembershipLevel targetLevel,
    required PaymentPeriod period,
    required double amount,
    required String currency,
    String? userCountry,
  }) {
    state = state.copyWith(
      targetLevel: targetLevel.toString().split('.').last,
      period: period,
      amount: amount,
      currency: currency,
      userCountry: userCountry,
      status: PaymentStatus.initial,
    );
  }

  void selectGateway(PaymentGateway? gateway) {
    state = state.copyWith(selectedGateway: gateway);
  }

  void reset() {
    state = PaymentState.initial();
  }

  Future<void> processPayment() async {
    if (state.selectedGateway == null) {
      state = state.copyWith(
        status: PaymentStatus.failed,
        errorMessage: 'No payment method selected',
      );
      return;
    }

    state = state.copyWith(status: PaymentStatus.processing);

    try {
      await Future.delayed(const Duration(seconds: 3));
      
      state = state.copyWith(
        status: PaymentStatus.success,
        transactionId: 'TXN${DateTime.now().millisecondsSinceEpoch}',
      );
    } catch (e) {
      state = state.copyWith(
        status: PaymentStatus.failed,
        errorMessage: e.toString(),
      );
    }
  }

  Future<void> processPaymentWithDetails(Map<String, dynamic> details) async {
    if (state.selectedGateway == null) {
      state = state.copyWith(
        status: PaymentStatus.failed,
        errorMessage: 'No payment method selected',
      );
      return;
    }

    state = state.copyWith(status: PaymentStatus.processing);

    try {
      await Future.delayed(const Duration(seconds: 3));
      
      final success = await _processWithGateway(state.selectedGateway!, details);
      
      if (success) {
        state = state.copyWith(
          status: PaymentStatus.success,
          transactionId: _generateTransactionId(),
        );
      } else {
        state = state.copyWith(
          status: PaymentStatus.failed,
          errorMessage: 'Payment processing failed',
        );
      }
    } catch (e) {
      state = state.copyWith(
        status: PaymentStatus.failed,
        errorMessage: e.toString(),
      );
    }
  }

  Future<bool> _processWithGateway(PaymentGateway gateway, Map<String, dynamic> details) async {
    switch (gateway.name) {
      case 'M-Pesa':
        return await _processMpesaPayment(details);
      case 'MTN Mobile Money':
        return await _processMtnPayment(details);
      case 'Flutterwave':
        return await _processFlutterwavePayment(details);
      case 'Paystack':
        return await _processPaystackPayment(details);
      case 'Mukuru':
        return await _processMukuruPayment(details);
      default:
        return await _processGenericPayment(gateway, details);
    }
  }

  Future<bool> _processMpesaPayment(Map<String, dynamic> details) async {
    final phoneNumber = details['phone_number'];
    await Future.delayed(const Duration(seconds: 2));
    return true;
  }

  Future<bool> _processMtnPayment(Map<String, dynamic> details) async {
    final phoneNumber = details['phone_number'];
    await Future.delayed(const Duration(seconds: 2));
    return true;
  }

  Future<bool> _processFlutterwavePayment(Map<String, dynamic> details) async {
    await Future.delayed(const Duration(seconds: 2));
    return true;
  }

  Future<bool> _processPaystackPayment(Map<String, dynamic> details) async {
    await Future.delayed(const Duration(seconds: 2));
    return true;
  }

  Future<bool> _processMukuruPayment(Map<String, dynamic> details) async {
    await Future.delayed(const Duration(seconds: 2));
    return true;
  }

  Future<bool> _processGenericPayment(PaymentGateway gateway, Map<String, dynamic> details) async {
    await Future.delayed(const Duration(seconds: 2));
    return true;
  }

  String _generateTransactionId() {
    return 'TXN${DateTime.now().millisecondsSinceEpoch}';
  }

  String getUserCurrency(String? country) {
    final currencyMap = {
      'Nigeria': 'NGN',
      'Kenya': 'KES',
      'Ghana': 'GHS',
      'South Africa': 'ZAR',
      'Tanzania': 'TZS',
      'Uganda': 'UGX',
      'Rwanda': 'RWF',
      'Zambia': 'ZMW',
      'Zimbabwe': 'ZWL',
      'Ivory Coast': 'XOF',
      'Senegal': 'XOF',
      'Cameroon': 'XAF',
      'Morocco': 'MAD',
      'Egypt': 'EGP',
      'Tunisia': 'TND',
      'Algeria': 'DZD',
    };
    
    return currencyMap[country] ?? 'USD';
  }

  double calculatePrice(MembershipLevel level, PaymentPeriod period) {
    final basePrices = {
      MembershipLevel.gold: 9.99,
      MembershipLevel.platinum: 19.99,
    };
    
    final basePrice = basePrices[level] ?? 0.0;
    final multiplier = _getPeriodMultiplier(period);
    
    return basePrice * multiplier;
  }

  double _getPeriodMultiplier(PaymentPeriod period) {
    switch (period) {
      case PaymentPeriod.monthly:
        return 1.0;
      case PaymentPeriod.threeMonths:
        return 2.7;
      case PaymentPeriod.annual:
        return 9.0;
    }
  }
}

final paymentProvider = StateNotifierProvider<PaymentNotifier, PaymentState>(
  (ref) => PaymentNotifier(),
);