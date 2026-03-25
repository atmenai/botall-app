class UserModel {
  final int id;
  final String name;
  final String email;
  final String? phone;
  final String subscriptionStatus;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    required this.subscriptionStatus,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int,
      name: json['name'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String?,
      subscriptionStatus: json['subscription_status'] as String? ?? 'inactive',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'subscription_status': subscriptionStatus,
    };
  }
}
