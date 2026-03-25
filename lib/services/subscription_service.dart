import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../models/subscription_model.dart';

final subscriptionServiceProvider = Provider<SubscriptionService>((ref) {
  return SubscriptionService(apiClient: ref.read(apiClientProvider));
});

final subscriptionPlansProvider =
    FutureProvider<List<SubscriptionPlan>>((ref) async {
  final service = ref.read(subscriptionServiceProvider);
  return service.getPlans();
});

final currentSubscriptionProvider =
    FutureProvider<SubscriptionModel?>((ref) async {
  final service = ref.read(subscriptionServiceProvider);
  return service.getCurrent();
});

class SubscriptionService {
  final ApiClient apiClient;

  SubscriptionService({required this.apiClient});

  Future<List<SubscriptionPlan>> getPlans() async {
    final response = await apiClient.get(ApiConstants.subscriptionPlans);
    final data = response.data['data'] as List<dynamic>? ?? [];
    return data
        .map((e) => SubscriptionPlan.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<SubscriptionModel?> getCurrent() async {
    try {
      final response = await apiClient.get(ApiConstants.subscriptionCurrent);
      if (response.data['data'] == null) return null;
      return SubscriptionModel.fromJson(
          response.data['data'] as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<SubscriptionModel> create({required String planId}) async {
    final response = await apiClient.post(
      ApiConstants.subscriptionCreate,
      data: {'plan_id': planId},
    );
    return SubscriptionModel.fromJson(
        response.data['data'] as Map<String, dynamic>);
  }
}
