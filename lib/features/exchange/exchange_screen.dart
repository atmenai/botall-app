import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../models/exchange_key_model.dart';
import '../../services/exchange_service.dart';
import '../../widgets/loading_shimmer.dart';

class ExchangeScreen extends ConsumerStatefulWidget {
  const ExchangeScreen({super.key});

  @override
  ConsumerState<ExchangeScreen> createState() => _ExchangeScreenState();
}

class _ExchangeScreenState extends ConsumerState<ExchangeScreen> {
  final List<_ExchangeInfo> _exchanges = [
    _ExchangeInfo('binance', 'Binance', Icons.currency_bitcoin),
    _ExchangeInfo('bybit', 'Bybit', Icons.bar_chart),
    _ExchangeInfo('okx', 'OKX', Icons.show_chart),
    _ExchangeInfo('kucoin', 'KuCoin', Icons.auto_graph),
    _ExchangeInfo('bitget', 'Bitget', Icons.insights),
    _ExchangeInfo('mexc', 'MEXC', Icons.stacked_line_chart),
    _ExchangeInfo('gateio', 'Gate.io', Icons.waterfall_chart),
    _ExchangeInfo('htx', 'HTX', Icons.candlestick_chart),
  ];

  @override
  Widget build(BuildContext context) {
    final keysAsync = ref.watch(exchangeKeysProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Text(
          'المنصات',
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
          ref.invalidate(exchangeKeysProvider);
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Security trust banner
              _buildTrustBanner(),
              const SizedBox(height: 20),

              // Exchange grid
              Text(
                'اختر المنصة',
                style: GoogleFonts.ibmPlexSansArabic(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              _buildExchangeGrid(),
              const SizedBox(height: 24),

              // Connected keys
              Text(
                'المفاتيح المتصلة',
                style: GoogleFonts.ibmPlexSansArabic(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              keysAsync.when(
                loading: () => const LoadingShimmer(itemCount: 2, height: 70),
                error: (e, _) => Text(
                  e.toString(),
                  style: GoogleFonts.ibmPlexSansArabic(
                      color: AppColors.danger),
                ),
                data: (keys) => keys.isEmpty
                    ? _emptyKeys()
                    : Column(
                        children: keys.map((k) => _buildKeyItem(k)).toList(),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTrustBanner() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.accent.withValues(alpha: 0.08),
            AppColors.success.withValues(alpha: 0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child:
                    const Icon(Icons.shield, color: AppColors.accent, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'منصة سعودية آمنة وموثوقة',
                  style: GoogleFonts.ibmPlexSansArabic(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _trustItem(Icons.lock_outline, 'مفاتيح API مشفرة بالكامل'),
          const SizedBox(height: 6),
          _trustItem(
              Icons.block, 'لا نملك صلاحية سحب أو تحويل أموالك'),
          const SizedBox(height: 6),
          _trustItem(Icons.verified_user_outlined,
              'صلاحيات تداول فقط (Trade Only)'),
        ],
      ),
    );
  }

  Widget _trustItem(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: AppColors.success, size: 16),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.ibmPlexSansArabic(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildExchangeGrid() {
    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 0.9,
      children: _exchanges.map((ex) {
        return InkWell(
          onTap: () => _showAddKeyDialog(ex.id, ex.name),
          borderRadius: BorderRadius.circular(14),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(ex.icon, color: AppColors.accent, size: 22),
                ),
                const SizedBox(height: 8),
                Text(
                  ex.name,
                  style: GoogleFonts.jetBrainsMono(
                    color: AppColors.textPrimary,
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _emptyKeys() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        children: [
          const Icon(Icons.vpn_key_off, color: AppColors.textMuted, size: 36),
          const SizedBox(height: 12),
          Text(
            'لم تقم بربط أي منصة بعد',
            style: GoogleFonts.ibmPlexSansArabic(
              color: AppColors.textMuted,
              fontSize: 14,
            ),
          ),
          Text(
            'اختر منصة من الأعلى لبدء الربط',
            style: GoogleFonts.ibmPlexSansArabic(
              color: AppColors.textMuted,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKeyItem(ExchangeKeyModel key) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: key.isActive
                  ? AppColors.success.withValues(alpha: 0.1)
                  : AppColors.danger.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              key.isActive ? Icons.check_circle : Icons.error,
              color: key.isActive ? AppColors.success : AppColors.danger,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  key.exchangeDisplay,
                  style: GoogleFonts.jetBrainsMono(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (key.label.isNotEmpty)
                  Text(
                    key.label,
                    style: GoogleFonts.ibmPlexSansArabic(
                      color: AppColors.textMuted,
                      fontSize: 11,
                    ),
                  ),
              ],
            ),
          ),

          // Test button
          IconButton(
            icon: const Icon(Icons.wifi_tethering,
                color: AppColors.accent, size: 20),
            onPressed: () async {
              try {
                final service = ref.read(exchangeServiceProvider);
                await service.test(key.id);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'الاتصال ناجح!',
                        style: GoogleFonts.ibmPlexSansArabic(),
                      ),
                      backgroundColor: AppColors.success,
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(e.toString()),
                      backgroundColor: AppColors.danger,
                    ),
                  );
                }
              }
            },
            tooltip: 'اختبار الاتصال',
          ),

          // Delete button
          IconButton(
            icon: const Icon(Icons.delete_outline,
                color: AppColors.danger, size: 20),
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  backgroundColor: AppColors.surface,
                  title: Text(
                    'حذف المفتاح',
                    style: GoogleFonts.ibmPlexSansArabic(
                        color: AppColors.textPrimary),
                  ),
                  content: Text(
                    'هل أنت متأكد من حذف مفتاح ${key.exchangeDisplay}؟',
                    style: GoogleFonts.ibmPlexSansArabic(
                        color: AppColors.textSecondary),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: Text('إلغاء',
                          style: GoogleFonts.ibmPlexSansArabic(
                              color: AppColors.textMuted)),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: Text('حذف',
                          style: GoogleFonts.ibmPlexSansArabic(
                              color: AppColors.danger)),
                    ),
                  ],
                ),
              );
              if (confirm == true) {
                try {
                  await ref.read(exchangeServiceProvider).delete(key.id);
                  ref.invalidate(exchangeKeysProvider);
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(e.toString()),
                        backgroundColor: AppColors.danger,
                      ),
                    );
                  }
                }
              }
            },
            tooltip: 'حذف',
          ),
        ],
      ),
    );
  }

  void _showAddKeyDialog(String exchangeId, String exchangeName) {
    final apiKeyController = TextEditingController();
    final secretController = TextEditingController();
    final labelController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.textMuted,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'ربط $exchangeName',
                style: GoogleFonts.ibmPlexSansArabic(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 20),

              _dialogField(labelController, 'تسمية (اختياري)', Icons.label_outlined),
              const SizedBox(height: 12),
              _dialogField(apiKeyController, 'API Key', Icons.key),
              const SizedBox(height: 12),
              _dialogField(secretController, 'API Secret', Icons.lock_outline,
                  obscure: true),
              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () async {
                    if (apiKeyController.text.isEmpty ||
                        secretController.text.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('يرجى إدخال API Key و Secret',
                              style: GoogleFonts.ibmPlexSansArabic()),
                          backgroundColor: AppColors.danger,
                        ),
                      );
                      return;
                    }
                    try {
                      await ref.read(exchangeServiceProvider).store(
                            exchange: exchangeId,
                            label: labelController.text.isEmpty
                                ? exchangeName
                                : labelController.text,
                            apiKey: apiKeyController.text.trim(),
                            apiSecret: secretController.text.trim(),
                          );
                      ref.invalidate(exchangeKeysProvider);
                      if (context.mounted) Navigator.pop(ctx);
                    } catch (e) {
                      if (mounted) {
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
                    backgroundColor: AppColors.accent,
                    foregroundColor: AppColors.background,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    'ربط المنصة',
                    style: GoogleFonts.ibmPlexSansArabic(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _dialogField(
    TextEditingController controller,
    String label,
    IconData icon, {
    bool obscure = false,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      style: GoogleFonts.jetBrainsMono(
        color: AppColors.textPrimary,
        fontSize: 13,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle:
            GoogleFonts.ibmPlexSansArabic(color: AppColors.textMuted, fontSize: 13),
        prefixIcon: Icon(icon, color: AppColors.textMuted, size: 20),
        filled: true,
        fillColor: AppColors.background,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.cardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.accent),
        ),
      ),
    );
  }
}

class _ExchangeInfo {
  final String id;
  final String name;
  final IconData icon;

  _ExchangeInfo(this.id, this.name, this.icon);
}
