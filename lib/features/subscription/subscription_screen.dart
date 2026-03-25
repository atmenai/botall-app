import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../services/subscription_service.dart';
import '../../widgets/loading_shimmer.dart';

class SubscriptionScreen extends ConsumerWidget {
  const SubscriptionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentSubAsync = ref.watch(currentSubscriptionProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Text(
          'الاشتراك',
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
          ref.invalidate(currentSubscriptionProvider);
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Current plan
              currentSubAsync.when(
                loading: () => const ShimmerCard(height: 120),
                error: (e, s) => const SizedBox.shrink(),
                data: (sub) {
                  if (sub == null) return _noActivePlan();
                  return _buildCurrentPlan(sub);
                },
              ),
              const SizedBox(height: 24),

              Text(
                'اختر باقتك',
                style: GoogleFonts.ibmPlexSansArabic(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),

              // Plan cards
              _buildPlanCard(
                context: context,
                ref: ref,
                planId: 'basic',
                name: 'الباقة الأساسية',
                price: 99,
                features: [
                  'بوت تداول واحد',
                  'منصة واحدة',
                  '10 صفقات يومياً',
                  'إشعارات تيليجرام',
                  'الدعم الفني عبر البريد',
                ],
                isPopular: false,
              ),
              const SizedBox(height: 14),

              _buildPlanCard(
                context: context,
                ref: ref,
                planId: 'pro',
                name: 'الباقة الاحترافية',
                price: 249,
                features: [
                  '3 بوتات تداول',
                  '3 منصات',
                  'صفقات غير محدودة',
                  'جميع الاستراتيجيات',
                  'إشعارات فورية',
                  'دعم فني على مدار الساعة',
                  'إحصائيات متقدمة',
                ],
                isPopular: true,
              ),
              const SizedBox(height: 14),

              _buildPlanCard(
                context: context,
                ref: ref,
                planId: 'vip',
                name: 'باقة VIP',
                price: 499,
                features: [
                  'بوتات غير محدودة',
                  'جميع المنصات',
                  'صفقات غير محدودة',
                  'جميع الاستراتيجيات المتقدمة',
                  'إشعارات فورية متعددة',
                  'دعم VIP مخصص',
                  'تقارير تفصيلية',
                  'أولوية في الميزات الجديدة',
                  'استراتيجيات حصرية',
                ],
                isPopular: false,
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _noActivePlan() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        children: [
          const Icon(Icons.workspace_premium,
              color: AppColors.textMuted, size: 40),
          const SizedBox(height: 12),
          Text(
            'لا يوجد اشتراك فعال',
            style: GoogleFonts.ibmPlexSansArabic(
              color: AppColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'اختر باقة مناسبة لبدء التداول الآلي',
            style: GoogleFonts.ibmPlexSansArabic(
              color: AppColors.textMuted,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentPlan(dynamic sub) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.accentGradient,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'الباقة الحالية',
                style: GoogleFonts.ibmPlexSansArabic(
                  color: Colors.white.withValues(alpha: 0.8),
                  fontSize: 12,
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  sub.statusLabel,
                  style: GoogleFonts.ibmPlexSansArabic(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            sub.planLabel,
            style: GoogleFonts.ibmPlexSansArabic(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'متبقي ${sub.remainingDays} يوم',
            style: GoogleFonts.jetBrainsMono(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlanCard({
    required BuildContext context,
    required WidgetRef ref,
    required String planId,
    required String name,
    required int price,
    required List<String> features,
    required bool isPopular,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isPopular ? AppColors.accent : AppColors.cardBorder,
          width: isPopular ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                name,
                style: GoogleFonts.ibmPlexSansArabic(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (isPopular)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                        color: AppColors.accent.withValues(alpha: 0.3)),
                  ),
                  child: Text(
                    'الأكثر شعبية',
                    style: GoogleFonts.ibmPlexSansArabic(
                      color: AppColors.accent,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$price',
                style: GoogleFonts.jetBrainsMono(
                  color: AppColors.accent,
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 4),
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  'ر.س / شهرياً',
                  style: GoogleFonts.ibmPlexSansArabic(
                    color: AppColors.textMuted,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: AppColors.cardBorder, height: 1),
          const SizedBox(height: 16),
          ...features.map(
            (f) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  const Icon(Icons.check_circle,
                      color: AppColors.success, size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      f,
                      style: GoogleFonts.ibmPlexSansArabic(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: () async {
                try {
                  final service = ref.read(subscriptionServiceProvider);
                  await service.create(planId: planId);
                  ref.invalidate(currentSubscriptionProvider);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'تم الاشتراك بنجاح!',
                          style: GoogleFonts.ibmPlexSansArabic(),
                        ),
                        backgroundColor: AppColors.success,
                      ),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(e.toString()),
                        backgroundColor: AppColors.danger,
                      ),
                    );
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    isPopular ? AppColors.accent : AppColors.surfaceLight,
                foregroundColor:
                    isPopular ? AppColors.background : AppColors.textPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: Text(
                'اشترك الآن',
                style: GoogleFonts.ibmPlexSansArabic(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
