class PurchaseSubscriptionReq {
  final String userId;
  final String subscriptionPlanId;
  final String orderId;
  final String productId;
  final int purchaseTime;
  final String purchaseState;
  final String source;
  final String purchaseToken;
  final bool autoRenewing;
  final bool acknowledged;
  final String platform;
  final double amount;
  final String currency;
  final int? cancellationTime;

  PurchaseSubscriptionReq({
    required this.userId,
    required this.subscriptionPlanId,
    required this.orderId,
    required this.productId,
    required this.purchaseTime,
    required this.purchaseState,
    required this.source,
    required this.purchaseToken,
    required this.autoRenewing,
    required this.acknowledged,
    required this.platform,
    required this.amount,
    required this.currency,
    this.cancellationTime,
  });

  factory PurchaseSubscriptionReq.fromJson(Map<String, dynamic> json) {
    return PurchaseSubscriptionReq(
      userId: json['UserId'] ?? '',
      subscriptionPlanId: json['SubscriptionPlanId'] ?? '',
      orderId: json['OrderId'] ?? '',
      productId: json['ProductId'] ?? '',
      purchaseTime: json['PurchaseTime'] ?? 0,
      purchaseState: json['PurchaseState'] ?? '',
      source: json['source'] ?? '',
      purchaseToken: json['PurchaseToken'] ?? '',
      autoRenewing: json['AutoRenewing'] ?? false,
      acknowledged: json['Acknowledged'] ?? false,
      platform: json['Platform'] ?? '',
      amount: (json['Amount'] is num) ? (json['Amount'] as num).toDouble() : 0.0,
      currency: json['Currency'] ?? '',
      cancellationTime: json['CancellationTime'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'UserId': userId,
      'SubscriptionPlanId': subscriptionPlanId,
      'OrderId': orderId,
      'ProductId': productId,
      'PurchaseTime': purchaseTime,
      'PurchaseState': purchaseState,
      'source': source,
      'PurchaseToken': purchaseToken,
      'AutoRenewing': autoRenewing,
      'Acknowledged': acknowledged,
      'Platform': platform,
      'Amount': amount,
      'Currency': currency,
      'CancellationTime': cancellationTime,
    };
  }
}
