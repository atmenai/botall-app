import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../models/bot_model.dart';

final botServiceProvider = Provider<BotService>((ref) {
  return BotService(apiClient: ref.read(apiClientProvider));
});

final botListProvider = FutureProvider<List<BotModel>>((ref) async {
  final service = ref.read(botServiceProvider);
  return service.list();
});

class BotService {
  final ApiClient apiClient;

  BotService({required this.apiClient});

  Future<List<BotModel>> list() async {
    final response = await apiClient.get(ApiConstants.bots);
    final data = response.data['data'] as List<dynamic>? ?? [];
    return data
        .map((e) => BotModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<BotModel> create({
    required String strategy,
    required bool dryRun,
  }) async {
    final response = await apiClient.post(
      ApiConstants.bots,
      data: {'strategy': strategy, 'dry_run': dryRun},
    );
    return BotModel.fromJson(response.data['data'] as Map<String, dynamic>);
  }

  Future<BotModel> start(int id) async {
    final response =
        await apiClient.post(ApiConstants.botAction(id.toString(), 'start'));
    return BotModel.fromJson(response.data['data'] as Map<String, dynamic>);
  }

  Future<BotModel> stop(int id) async {
    final response =
        await apiClient.post(ApiConstants.botAction(id.toString(), 'stop'));
    return BotModel.fromJson(response.data['data'] as Map<String, dynamic>);
  }

  Future<void> forceExit(int id) async {
    await apiClient
        .post(ApiConstants.botAction(id.toString(), 'force-exit'));
  }

  Future<Map<String, dynamic>> getStatus(int id) async {
    final response =
        await apiClient.get(ApiConstants.botStatus(id.toString()));
    return response.data as Map<String, dynamic>;
  }
}
