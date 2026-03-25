import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../models/exchange_key_model.dart';

final exchangeServiceProvider = Provider<ExchangeService>((ref) {
  return ExchangeService(apiClient: ref.read(apiClientProvider));
});

final exchangeKeysProvider = FutureProvider<List<ExchangeKeyModel>>((ref) async {
  final service = ref.read(exchangeServiceProvider);
  return service.list();
});

class ExchangeService {
  final ApiClient apiClient;

  ExchangeService({required this.apiClient});

  Future<List<ExchangeKeyModel>> list() async {
    final response = await apiClient.get(ApiConstants.exchangeKeys);
    final data = response.data['data'] as List<dynamic>? ?? [];
    return data
        .map((e) => ExchangeKeyModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<ExchangeKeyModel> store({
    required String exchange,
    required String label,
    required String apiKey,
    required String apiSecret,
  }) async {
    final response = await apiClient.post(
      ApiConstants.exchangeKeys,
      data: {
        'exchange': exchange,
        'label': label,
        'api_key': apiKey,
        'api_secret': apiSecret,
      },
    );
    return ExchangeKeyModel.fromJson(
        response.data['data'] as Map<String, dynamic>);
  }

  Future<void> delete(int id) async {
    await apiClient.delete(ApiConstants.exchangeKeyAction(id.toString()));
  }

  Future<Map<String, dynamic>> test(int id) async {
    final response =
        await apiClient.post(ApiConstants.exchangeKeyTest(id.toString()));
    return response.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> getBalances() async {
    final response = await apiClient.get(ApiConstants.exchangeBalances);
    return response.data as Map<String, dynamic>;
  }
}
