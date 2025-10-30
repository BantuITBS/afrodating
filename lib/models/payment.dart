// lib/models/payment.dart
class Payment {
  final String id;
  final String userId;
  final double amount;
  final String currency;
  final PaymentPeriod period;
  final MembershipLevel targetMembershipLevel;
  final String gatewayName;
  final GatewayType gatewayType;
  final String? gatewayTransactionId;
  final PaymentStatus status;
  final DateTime createdAt;
  final DateTime? completedAt;
  final double gatewayFeePercentage;
  final double gatewayFeeFixed;
  final double? totalAmountPaid;
  final Map<String, dynamic> metadata;

  Payment({
    required this.id,
    required this.userId,
    required this.amount,
    this.currency = 'USD',
    required this.period,
    required this.targetMembershipLevel,
    required this.gatewayName,
    required this.gatewayType,
    this.gatewayTransactionId,
    this.status = PaymentStatus.pending,
    required this.createdAt,
    this.completedAt,
    this.gatewayFeePercentage = 0.0,
    this.gatewayFeeFixed = 0.0,
    this.totalAmountPaid,
    this.metadata = const {},
  });

  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      id: json['id'] as String,
      userId: json['userId'] as String,
      amount: (json['amount'] as num).toDouble(),
      currency: json['currency'] as String? ?? 'USD',
      period: _parsePaymentPeriod(json['period'] as String),
      targetMembershipLevel: _parseMembershipLevel(json['targetMembershipLevel'] as String),
      gatewayName: json['gatewayName'] as String,
      gatewayType: _parseGatewayType(json['gatewayType'] as String),
      gatewayTransactionId: json['gatewayTransactionId'] as String?,
      status: _parsePaymentStatus(json['status'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
      completedAt: json['completedAt'] != null ? DateTime.parse(json['completedAt'] as String) : null,
      gatewayFeePercentage: (json['gatewayFeePercentage'] as num?)?.toDouble() ?? 0.0,
      gatewayFeeFixed: (json['gatewayFeeFixed'] as num?)?.toDouble() ?? 0.0,
      totalAmountPaid: (json['totalAmountPaid'] as num?)?.toDouble(),
      metadata: json['metadata'] as Map<String, dynamic>? ?? {},
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'amount': amount,
      'currency': currency,
      'period': period.name,
      'targetMembershipLevel': targetMembershipLevel.name,
      'gatewayName': gatewayName,
      'gatewayType': gatewayType.name,
      'gatewayTransactionId': gatewayTransactionId,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
      'gatewayFeePercentage': gatewayFeePercentage,
      'gatewayFeeFixed': gatewayFeeFixed,
      'totalAmountPaid': totalAmountPaid,
      'metadata': metadata,
    };
  }

  double calculateTotalAmount() {
    final feeAmount = (amount * (gatewayFeePercentage / 100)) + gatewayFeeFixed;
    return amount + feeAmount;
  }

  static PaymentPeriod _parsePaymentPeriod(String period) {
    switch (period) {
      case 'monthly': return PaymentPeriod.monthly;
      case 'three_months': return PaymentPeriod.threeMonths;
      case 'annual': return PaymentPeriod.annual;
      default: return PaymentPeriod.monthly;
    }
  }

  static MembershipLevel _parseMembershipLevel(String level) {
    switch (level) {
      case 'free': return MembershipLevel.free;
      case 'gold': return MembershipLevel.gold;
      case 'platinum': return MembershipLevel.platinum;
      default: return MembershipLevel.free;
    }
  }

  static GatewayType _parseGatewayType(String type) {
    switch (type) {
      case 'card': return GatewayType.card;
      case 'mobile_money': return GatewayType.mobileMoney;
      case 'digital_wallet': return GatewayType.digitalWallet;
      case 'bank_transfer': return GatewayType.bankTransfer;
      case 'multiple': return GatewayType.multiple;
      default: return GatewayType.card;
    }
  }

  static PaymentStatus _parsePaymentStatus(String status) {
    switch (status) {
      case 'pending': return PaymentStatus.pending;
      case 'completed': return PaymentStatus.completed;
      case 'failed': return PaymentStatus.failed;
      case 'refunded': return PaymentStatus.refunded;
      case 'cancelled': return PaymentStatus.cancelled;
      default: return PaymentStatus.pending;
    }
  }
}

enum PaymentPeriod {
  monthly,
  threeMonths,
  annual;
}

enum PaymentStatus {
  pending,
  completed,
  failed,
  refunded,
  cancelled,
}

enum GatewayType {
  card,
  mobileMoney,
  digitalWallet,
  bankTransfer,
  multiple,
}

class UserMembership {
  final String id;
  final String userId;
  final MembershipLevel currentLevel;
  final String? paymentId;
  final DateTime startDate;
  final DateTime? endDate;
  final bool isActive;
  final int freeMessagesSent;
  final int freeMessagesLimit;
  final DateTime lastResetDate;
  final Map<String, bool> featureAccess;

  UserMembership({
    required this.id,
    required this.userId,
    required this.currentLevel,
    this.paymentId,
    required this.startDate,
    this.endDate,
    required this.isActive,
    required this.freeMessagesSent,
    required this.freeMessagesLimit,
    required this.lastResetDate,
    required this.featureAccess,
  });

  factory UserMembership.fromJson(Map<String, dynamic> json) {
    return UserMembership(
      id: json['id'] as String,
      userId: json['userId'] as String,
      currentLevel: _parseMembershipLevel(json['currentLevel'] as String),
      paymentId: json['paymentId'] as String?,
      startDate: DateTime.parse(json['startDate'] as String),
      endDate: json['endDate'] != null ? DateTime.parse(json['endDate'] as String) : null,
      isActive: json['isActive'] as bool? ?? false,
      freeMessagesSent: json['freeMessagesSent'] as int? ?? 0,
      freeMessagesLimit: json['freeMessagesLimit'] as int? ?? 2,
      lastResetDate: DateTime.parse(json['lastResetDate'] as String),
      featureAccess: Map<String, bool>.from(json['featureAccess'] as Map? ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'currentLevel': currentLevel.name,
      'paymentId': paymentId,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate?.toIso8601String(),
      'isActive': isActive,
      'freeMessagesSent': freeMessagesSent,
      'freeMessagesLimit': freeMessagesLimit,
      'lastResetDate': lastResetDate.toIso8601String(),
      'featureAccess': featureAccess,
    };
  }

  bool canSendMessage() {
    if (currentLevel != MembershipLevel.free) {
      return true;
    }
    
    // Reset daily limit if it's a new day
    if (DateTime.now().difference(lastResetDate).inDays >= 1) {
      return true;
    }
    
    return freeMessagesSent < freeMessagesLimit;
  }

  static MembershipLevel _parseMembershipLevel(String level) {
    switch (level) {
      case 'free': return MembershipLevel.free;
      case 'gold': return MembershipLevel.gold;
      case 'platinum': return MembershipLevel.platinum;
      default: return MembershipLevel.free;
    }
  }
}