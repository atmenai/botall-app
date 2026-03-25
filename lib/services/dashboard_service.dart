import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';

final dashboardServiceProvider = Provider<DashboardService>((ref) {
  return DashboardService(apiClient: ref.read(apiClientProvider));
});

final dashboardStatsProvider = FutureProvider<DashboardStats>((ref) async {
  final service = ref.read(dashboardServiceProvider);
  return service.getStats();
});

class DashboardStats {
  final double totalProfit;
  final double todayProfit;
  final int activeTrades;
  final double winRate;
  final List<Map<String, dynamic>> openTrades;
  final List<Map<String, dynamic>> recentTrades;

  DashboardStats({
    required this.totalProfit,
    required this.todayProfit,
    required this.activeTrades,
    required this.winRate,
    required this.openTrades,
    required this.recentTrades,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    return DashboardStats(
      totalProfit: (json['total_profit'] as num?)?.toDouble() ?? 0,
      todayProfit: (json['today_profit'] as num?)?.toDouble() ?? 0,
      activeTrades: json['active_trades'] as int? ?? 0,
      winRate: (json['win_rate'] as num?)?.toDouble() ?? 0,
      openTrades: (json['open_trades'] as List<dynamic>?)
              ?.map((e) => e as Map<String, dynamic>)
              .toList() ??
          [],
      recentTrades: (json['recent_trades'] as List<dynamic>?)
              ?.map((e) => e as Map<String, dynamic>)
              .toList() ??
          [],
    );
  }
}

class DashboardService {
  final ApiClient apiClient;

  DashboardService({required this.apiClient});

  Future<DashboardStats> getStats() async {
    final response = await apiClient.get(ApiConstants.dashboardStats);
    return DashboardStats.fromJson(response.data as Map<String, dynamic>);
  }
}
