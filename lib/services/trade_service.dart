import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../models/trade_model.dart';

final tradeServiceProvider = Provider<TradeService>((ref) {
  return TradeService(apiClient: ref.read(apiClientProvider));
});

final tradeListProvider =
    FutureProvider.family<List<TradeModel>, String?>((ref, filter) async {
  final service = ref.read(tradeServiceProvider);
  return service.list(filter: filter);
});

final tradeStatsProvider = FutureProvider<TradeStats>((ref) async {
  final service = ref.read(tradeServiceProvider);
  return service.getStats();
});

class TradeStats {
  final int totalTrades;
  final int openTrades;
  final int closedTrades;
  final int profitableTrades;
  final double totalProfit;
  final double winRate;

  TradeStats({
    required this.totalTrades,
    required this.openTrades,
    required this.closedTrades,
    required this.profitableTrades,
    required this.totalProfit,
    required this.winRate,
  });

  factory TradeStats.fromJson(Map<String, dynamic> json) {
    return TradeStats(
      totalTrades: json['total_trades'] as int? ?? 0,
      openTrades: json['open_trades'] as int? ?? 0,
      closedTrades: json['closed_trades'] as int? ?? 0,
      profitableTrades: json['profitable_trades'] as int? ?? 0,
      totalProfit: (json['total_profit'] as num?)?.toDouble() ?? 0,
      winRate: (json['win_rate'] as num?)?.toDouble() ?? 0,
    );
  }
}

class TradeService {
  final ApiClient apiClient;

  TradeService({required this.apiClient});

  Future<List<TradeModel>> list({
    String? filter,
    int page = 1,
    int perPage = 20,
  }) async {
    final queryParams = <String, dynamic>{
      'page': page,
      'per_page': perPage,
    };
    if (filter != null && filter.isNotEmpty) {
      queryParams['filter'] = filter;
    }
    final response = await apiClient.get(
      ApiConstants.trades,
      queryParameters: queryParams,
    );
    final data = response.data['data'] as List<dynamic>? ?? [];
    return data
        .map((e) => TradeModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<TradeStats> getStats() async {
    final response = await apiClient.get(ApiConstants.tradeStats);
    return TradeStats.fromJson(response.data as Map<String, dynamic>);
  }
}
