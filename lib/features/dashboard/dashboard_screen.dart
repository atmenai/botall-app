import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../services/dashboard_service.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/loading_shimmer.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(dashboardStatsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: false,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'منصة التداول',
              style: GoogleFonts.ibmPlexSansArabic(
                color: AppColors.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              'لوحة التحكم',
              style: GoogleFonts.ibmPlexSansArabic(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined,
                color: AppColors.textSecondary),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.person_outlined,
                color: AppColors.textSecondary),
            onPressed: () => context.push('/profile'),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.accent,
        backgroundColor: AppColors.surface,
        onRefresh: () async {
          ref.invalidate(dashboardStatsProvider);
        },
        child: statsAsync.when(
          loading: () => _buildShimmerLoading(),
          error: (error, _) => _buildErrorState(error.toString(), ref),
          data: (stats) => _buildContent(stats, context),
        ),
      ),
    );
  }

  Widget _buildShimmerLoading() {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: const [
          ShimmerGridCards(count: 4),
          SizedBox(height: 20),
          LoadingShimmer(itemCount: 3),
        ],
      ),
    );
  }

  Widget _buildErrorState(String error, WidgetRef ref) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, color: AppColors.danger, size: 48),
          const SizedBox(height: 16),
          Text(
            error,
            style: GoogleFonts.ibmPlexSansArabic(
              color: AppColors.textSecondary,
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          TextButton.icon(
            onPressed: () => ref.invalidate(dashboardStatsProvider),
            icon: const Icon(Icons.refresh, color: AppColors.accent),
            label: Text(
              'إعادة المحاولة',
              style: GoogleFonts.ibmPlexSansArabic(color: AppColors.accent),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(DashboardStats stats, BuildContext context) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Stat cards grid
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.3,
            children: [
              StatCard(
                title: 'إجمالي الأرباح',
                value: '${stats.totalProfit.toStringAsFixed(2)}%',
                valueColor: stats.totalProfit >= 0
                    ? AppColors.success
                    : AppColors.danger,
                icon: Icons.trending_up,
                subtitle: 'منذ البداية',
              ),
              StatCard(
                title: 'أرباح اليوم',
                value: '${stats.todayProfit >= 0 ? "+" : ""}${stats.todayProfit.toStringAsFixed(2)}%',
                valueColor: stats.todayProfit >= 0
                    ? AppColors.success
                    : AppColors.danger,
                icon: Icons.today,
                subtitle: 'اليوم',
              ),
              StatCard(
                title: 'الصفقات النشطة',
                value: '${stats.activeTrades}',
                valueColor: AppColors.accent,
                icon: Icons.swap_vert,
                subtitle: 'مفتوحة الآن',
              ),
              StatCard(
                title: 'نسبة النجاح',
                value: '${stats.winRate.toStringAsFixed(1)}%',
                valueColor: AppColors.warning,
                icon: Icons.emoji_events,
                subtitle: 'معدل الفوز',
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Open trades section
          _sectionHeader('الصفقات المفتوحة', Icons.candlestick_chart),
          const SizedBox(height: 12),
          if (stats.openTrades.isEmpty)
            _emptyState('لا توجد صفقات مفتوحة حالياً')
          else
            ...stats.openTrades.map((t) => _buildOpenTradeItem(t)),

          const SizedBox(height: 24),

          // Recent trades section
          _sectionHeader('آخر الصفقات المغلقة', Icons.history),
          const SizedBox(height: 12),
          if (stats.recentTrades.isEmpty)
            _emptyState('لا توجد صفقات مغلقة بعد')
          else
            ...stats.recentTrades.map((t) => _buildRecentTradeItem(t)),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppColors.accent, size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: GoogleFonts.ibmPlexSansArabic(
            color: AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _emptyState(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Text(
        message,
        style: GoogleFonts.ibmPlexSansArabic(
          color: AppColors.textMuted,
          fontSize: 13,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildOpenTradeItem(Map<String, dynamic> trade) {
    final pair = trade['pair'] as String? ?? '--';
    final profitPct = (trade['profit_pct'] as num?)?.toDouble() ?? 0;
    final isProfit = profitPct >= 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: AppColors.success,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.success.withValues(alpha: 0.5),
                  blurRadius: 6,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              pair,
              style: GoogleFonts.jetBrainsMono(
                color: AppColors.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text(
            '${isProfit ? "+" : ""}${profitPct.toStringAsFixed(2)}%',
            style: GoogleFonts.jetBrainsMono(
              color: isProfit ? AppColors.success : AppColors.danger,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentTradeItem(Map<String, dynamic> trade) {
    final pair = trade['pair'] as String? ?? '--';
    final profitPct = (trade['profit_pct'] as num?)?.toDouble() ?? 0;
    final isProfit = profitPct >= 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        children: [
          Icon(
            isProfit ? Icons.arrow_upward : Icons.arrow_downward,
            color: isProfit ? AppColors.success : AppColors.danger,
            size: 18,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              pair,
              style: GoogleFonts.jetBrainsMono(
                color: AppColors.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text(
            '${isProfit ? "+" : ""}${profitPct.toStringAsFixed(2)}%',
            style: GoogleFonts.jetBrainsMono(
              color: isProfit ? AppColors.success : AppColors.danger,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
