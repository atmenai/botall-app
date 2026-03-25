import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../models/bot_model.dart';
import '../../services/bot_service.dart';
import '../../widgets/loading_shimmer.dart';

class BotScreen extends ConsumerStatefulWidget {
  const BotScreen({super.key});

  @override
  ConsumerState<BotScreen> createState() => _BotScreenState();
}

class _BotScreenState extends ConsumerState<BotScreen> {
  String _selectedStrategy = 'SampleStrategy';
  bool _dryRun = true;
  bool _actionLoading = false;

  final List<String> _strategies = [
    'SampleStrategy',
    'BollingerBands',
    'RSI_MACD',
    'EMA_Cross',
    'SuperTrend',
    'GridTrading',
  ];

  @override
  Widget build(BuildContext context) {
    final botsAsync = ref.watch(botListProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Text(
          'بوت التداول',
          style: GoogleFonts.ibmPlexSansArabic(
            color: AppColors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: RefreshIndicator(
        color: AppColors.accent,
        backgroundColor: AppColors.surface,
        onRefresh: () async {
          ref.invalidate(botListProvider);
        },
        child: botsAsync.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(16),
            child: LoadingShimmer(itemCount: 3, height: 120),
          ),
          error: (error, _) => Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline,
                    color: AppColors.danger, size: 48),
                const SizedBox(height: 12),
                Text(error.toString(),
                    style: GoogleFonts.ibmPlexSansArabic(
                        color: AppColors.textSecondary)),
                TextButton.icon(
                  onPressed: () => ref.invalidate(botListProvider),
                  icon: const Icon(Icons.refresh, color: AppColors.accent),
                  label: Text('إعادة المحاولة',
                      style: GoogleFonts.ibmPlexSansArabic(
                          color: AppColors.accent)),
                ),
              ],
            ),
          ),
          data: (bots) => _buildContent(bots),
        ),
      ),
    );
  }

  Widget _buildContent(List<BotModel> bots) {
    final activeBot = bots.isNotEmpty ? bots.first : null;

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Status card
          _buildStatusCard(activeBot),
          const SizedBox(height: 20),

          // Strategy selector
          _buildSectionTitle('الاستراتيجية'),
          const SizedBox(height: 10),
          _buildStrategySelector(),
          const SizedBox(height: 20),

          // Dry run toggle
          _buildDryRunToggle(),
          const SizedBox(height: 24),

          // Action buttons
          _buildActionButtons(activeBot),
          const SizedBox(height: 24),

          // Uptime
          if (activeBot != null && activeBot.isRunning) ...[
            _buildSectionTitle('وقت التشغيل'),
            const SizedBox(height: 10),
            _buildUptimeCard(activeBot),
          ],
        ],
      ),
    );
  }

  Widget _buildStatusCard(BotModel? bot) {
    Color statusColor;
    String statusText;
    IconData statusIcon;

    if (bot == null || bot.isStopped) {
      statusColor = AppColors.textMuted;
      statusText = 'متوقف';
      statusIcon = Icons.stop_circle_outlined;
    } else if (bot.isRunning) {
      statusColor = AppColors.success;
      statusText = 'يعمل';
      statusIcon = Icons.play_circle_filled;
    } else {
      statusColor = AppColors.danger;
      statusText = 'خطأ';
      statusIcon = Icons.error;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.cardGradient,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        children: [
          // Pulsing status indicator
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: statusColor.withValues(alpha: 0.1),
              border: Border.all(
                  color: statusColor.withValues(alpha: 0.3), width: 2),
              boxShadow: bot != null && bot.isRunning
                  ? [
                      BoxShadow(
                        color: statusColor.withValues(alpha: 0.3),
                        blurRadius: 20,
                        spreadRadius: 5,
                      ),
                    ]
                  : null,
            ),
            child: Icon(statusIcon, color: statusColor, size: 40),
          ),
          const SizedBox(height: 16),
          Text(
            'حالة البوت',
            style: GoogleFonts.ibmPlexSansArabic(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            statusText,
            style: GoogleFonts.ibmPlexSansArabic(
              color: statusColor,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (bot != null && bot.strategy.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                bot.strategy,
                style: GoogleFonts.jetBrainsMono(
                  color: AppColors.accent,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.ibmPlexSansArabic(
        color: AppColors.textPrimary,
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildStrategySelector() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedStrategy,
          isExpanded: true,
          dropdownColor: AppColors.surface,
          icon: const Icon(Icons.keyboard_arrow_down,
              color: AppColors.textSecondary),
          items: _strategies.map((s) {
            return DropdownMenuItem(
              value: s,
              child: Text(
                s,
                style: GoogleFonts.jetBrainsMono(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                ),
              ),
            );
          }).toList(),
          onChanged: (v) {
            if (v != null) setState(() => _selectedStrategy = v);
          },
        ),
      ),
    );
  }

  Widget _buildDryRunToggle() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        children: [
          Icon(
            Icons.science_outlined,
            color: _dryRun ? AppColors.warning : AppColors.textMuted,
            size: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'الوضع التجريبي (Dry Run)',
                  style: GoogleFonts.ibmPlexSansArabic(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  'تداول وهمي بدون أموال حقيقية',
                  style: GoogleFonts.ibmPlexSansArabic(
                    color: AppColors.textMuted,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: _dryRun,
            onChanged: (v) => setState(() => _dryRun = v),
            activeThumbColor: AppColors.accent,
            activeTrackColor: AppColors.accent.withValues(alpha: 0.3),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BotModel? bot) {
    final isRunning = bot != null && bot.isRunning;

    return Row(
      children: [
        // Start / Stop button
        Expanded(
          child: SizedBox(
            height: 50,
            child: ElevatedButton.icon(
              onPressed: _actionLoading
                  ? null
                  : () async {
                      setState(() => _actionLoading = true);
                      try {
                        final service = ref.read(botServiceProvider);
                        if (isRunning) {
                          await service.stop(bot.id);
                        } else if (bot != null) {
                          await service.start(bot.id);
                        } else {
                          await service.create(
                            strategy: _selectedStrategy,
                            dryRun: _dryRun,
                          );
                        }
                        ref.invalidate(botListProvider);
                      } catch (e) {
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(e.toString()),
                              backgroundColor: AppColors.danger,
                            ),
                          );
                        }
                      } finally {
                        if (mounted) setState(() => _actionLoading = false);
                      }
                    },
              icon: _actionLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Icon(isRunning ? Icons.stop : Icons.play_arrow),
              label: Text(
                isRunning ? 'إيقاف' : 'تشغيل',
                style: GoogleFonts.ibmPlexSansArabic(
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    isRunning ? AppColors.danger : AppColors.success,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 0,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),

        // Force exit button
        SizedBox(
          height: 50,
          child: OutlinedButton.icon(
            onPressed: (bot != null && isRunning && !_actionLoading)
                ? () async {
                    setState(() => _actionLoading = true);
                    try {
                      await ref.read(botServiceProvider).forceExit(bot.id);
                      ref.invalidate(botListProvider);
                    } catch (e) {
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(e.toString()),
                            backgroundColor: AppColors.danger,
                          ),
                        );
                      }
                    } finally {
                      if (mounted) setState(() => _actionLoading = false);
                    }
                  }
                : null,
            icon: const Icon(Icons.exit_to_app, size: 20),
            label: Text(
              'خروج فوري',
              style: GoogleFonts.ibmPlexSansArabic(
                fontWeight: FontWeight.w500,
                fontSize: 13,
              ),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.warning,
              side: BorderSide(
                  color: AppColors.warning.withValues(alpha: 0.5)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUptimeCard(BotModel bot) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        children: [
          const Icon(Icons.timer_outlined, color: AppColors.accent, size: 22),
          const SizedBox(width: 12),
          Text(
            bot.uptimeText,
            style: GoogleFonts.jetBrainsMono(
              color: AppColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
