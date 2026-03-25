class SubscriptionModel {
  final int id;
  final String plan;
  final double priceSar;
  final String status;
  final DateTime startsAt;
  final DateTime expiresAt;
  final int remainingDays;
  final String planLabel;

  SubscriptionModel({
    required this.id,
    required this.plan,
    required this.priceSar,
    required this.status,
    required this.startsAt,
    required this.expiresAt,
    required this.remainingDays,
    required this.planLabel,
  });

  factory SubscriptionModel.fromJson(Map<String, dynamic> json) {
    return SubscriptionModel(
      id: json['id'] as int,
      plan: json['plan'] as String,
      priceSar: (json['price_sar'] as num).toDouble(),
      status: json['status'] as String,
      startsAt: DateTime.parse(json['starts_at'] as String),
      expiresAt: DateTime.parse(json['expires_at'] as String),
      remainingDays: json['remaining_days'] as int? ?? 0,
      planLabel: json['plan_label'] as String? ?? '',
    );
  }

  bool get isActive => status == 'active';

  String get statusLabel {
    switch (status) {
      case 'active':
        return 'فعال';
      case 'expired':
        return 'منتهي';
      case 'cancelled':
        return 'ملغي';
      case 'pending':
        return 'قيد الانتظار';
      default:
        return status;
    }
  }
}

class SubscriptionPlan {
  final String id;
  final String name;
  final double priceSar;
  final List<String> features;
  final bool isPopular;

  SubscriptionPlan({
    required this.id,
    required this.name,
    required this.priceSar,
    required this.features,
    this.isPopular = false,
  });

  factory SubscriptionPlan.fromJson(Map<String, dynamic> json) {
    return SubscriptionPlan(
      id: json['id'] as String,
      name: json['name'] as String,
      priceSar: (json['price_sar'] as num).toDouble(),
      features: (json['features'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      isPopular: json['is_popular'] as bool? ?? false,
    );
  }
}
