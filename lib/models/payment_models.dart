import 'package:flutter/material.dart';

// Enhanced Payment Gateway Types
enum GatewayType {
  card,
  mobileMoney,
  digitalWallet,
  bankTransfer,
  ussd,
  qrCode,
  crossBorder,
  aggregator
}

// Enhanced Payment Gateway Model
class PaymentGateway {
  final String name;
  final GatewayType type;
  final List<String> supportedCurrencies;
  final double feePercentage;
  final double feeFixed;
  final IconData icon;
  final Color color;
  final List<String>? supportedCountries;
  final Map<String, dynamic>? configuration;
  final bool requiresAdditionalInfo;
  final List<GatewayType>? supportedMethods;

  const PaymentGateway({
    required this.name,
    required this.type,
    required this.supportedCurrencies,
    required this.feePercentage,
    required this.feeFixed,
    required this.icon,
    required this.color,
    this.supportedCountries,
    this.configuration,
    this.requiresAdditionalInfo = false,
    this.supportedMethods,
  });

  List<String> get supports => supportedCountries ?? [];
}

// Payment Status
enum PaymentStatus {
  initial,
  processing,
  success,
  failed,
}

// Payment State
class PaymentState {
  final String? targetLevel;
  final PaymentPeriod? period;
  final double amount;
  final String currency;
  final PaymentGateway? selectedGateway;
  final PaymentStatus status;
  final String? errorMessage;
  final String? transactionId;
  final String? userCountry;

  const PaymentState({
    this.targetLevel,
    this.period,
    required this.amount,
    required this.currency,
    this.selectedGateway,
    required this.status,
    this.errorMessage,
    this.transactionId,
    this.userCountry,
  });

  factory PaymentState.initial() => const PaymentState(
        amount: 0.0,
        currency: 'USD',
        status: PaymentStatus.initial,
      );

  PaymentState copyWith({
    String? targetLevel,
    PaymentPeriod? period,
    double? amount,
    String? currency,
    PaymentGateway? selectedGateway,
    PaymentStatus? status,
    String? errorMessage,
    String? transactionId,
    String? userCountry,
  }) {
    return PaymentState(
      targetLevel: targetLevel ?? this.targetLevel,
      period: period ?? this.period,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      selectedGateway: selectedGateway ?? this.selectedGateway,
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
      transactionId: transactionId ?? this.transactionId,
      userCountry: userCountry ?? this.userCountry,
    );
  }
}

// Enhanced PaymentPeriod enum
enum PaymentPeriod {
  monthly,
  threeMonths,
  annual;

  String get displayName {
    switch (this) {
      case PaymentPeriod.monthly:
        return 'Monthly';
      case PaymentPeriod.threeMonths:
        return '3 Months';
      case PaymentPeriod.annual:
        return 'Annual';
    }
  }

  int get months {
    switch (this) {
      case PaymentPeriod.monthly:
        return 1;
      case PaymentPeriod.threeMonths:
        return 3;
      case PaymentPeriod.annual:
        return 12;
    }
  }
}