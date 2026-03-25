import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../models/trade_model.dart';
import '../../services/trade_service.dart';
import '../../widgets/trade_card.dart';
import '../../widgets/loading_shimmer.dart';

// Filter state
final tradeFilterProvider = StateProvider<String?>((ref) => null);

class TradesScreen extends ConsumerStatefulWidget {
  const TradesScreen({super.key});

  @override
  ConsumerState<TradesScreen> createState() => _TradesScreenState();
}

class _TradesScreenState extends ConsumerState<TradesScreen> {
  final ScrollController _scrollController = ScrollController();
  final List<TradeModel> _allTrades = [];
  int _currentPage = 1;
  bool _isLoadingMore = false;
  bool _hasMore = true;

  final List<_FilterItem> _filters = [
    _FilterItem(null, 'الكل'),
    _FilterItem('open', 'مفتوحة'),
    _FilterItem('closed', 'مغلقة'),
    _FilterItem('profitable', 'رابحة'),
    _FilterItem('losing', 'خاسرة'),
  ];

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200 &&
        !_isLoadingMore &&
        _hasMore) {
      _loadMore();
    }
  }

  Future<void> _loadMore() async {
    if (_isLoadingMore) return;
    setState(() => _isLoadingMore = true);
    try {
      final filter = ref.read(tradeFilterProvider);
      final service = ref.read(tradeServiceProvider);
      final newTrades = await service.list(
        filter: filter,
        page: _currentPage + 1,
      );
      if (newTrades.isEmpty) {
        _hasMore = false;
      } else {
        _currentPage++;
        _allTrades.addAll(newTrades);
      }
    } catch (_) {
      // ignore
    }
    if (mounted) setState(() => _isLoadingMore = false);
  }

  @override
  Widget build(BuildContext context) {
    final currentFilter = ref.watch(tradeFilterProvider);
    final tradesAsync = ref.watch(tradeListProvider(currentFilter));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Text(
          'الصفقات',
          style: GoogleFonts.ibmPlexSansArabic(
            color: AppColors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Column(
        children: [
          // Filter chips
          SizedBox(
            height: 48,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _filters.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final f = _filters[index];
                final isSelected = currentFilter == f.value;
                return FilterChip(
                  label: Text(
                    f.label,
                    style: GoogleFonts.ibmPlexSansArabic(
                      color: isSelected
                          ? AppColors.background
                          : AppColors.textSecondary,
                      fontSize: 12,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                  selected: isSelected,
                  onSelected: (_) {
                    ref.read(tradeFilterProvider.notifier).state = f.value;
                    _currentPage = 1;
                    _allTrades.clear();
                    _hasMore = true;
                  },
                  selectedColor: AppColors.accent,
                  backgroundColor: AppColors.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: BorderSide(
                      color: isSelected
                          ? AppColors.accent
                          : AppColors.cardBorder,
                    ),
                  ),
                  showCheckmark: false,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                );
              },
            ),
          ),
          const SizedBox(height: 8),

          // Trade list
          Expanded(
            child: RefreshIndicator(
              color: AppColors.accent,
              backgroundColor: AppColors.surface,
              onRefresh: () async {
                _currentPage = 1;
                _allTrades.clear();
                _hasMore = true;
                ref.invalidate(tradeListProvider(currentFilter));
              },
              child: tradesAsync.when(
                loading: () => const Padding(
                  padding: EdgeInsets.all(16),
                  child: LoadingShimmer(itemCount: 5, height: 80),
                ),
                error: (error, _) => Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline,
                          color: AppColors.danger, size: 48),
                      const SizedBox(height: 12),
                      Text(
                        error.toString(),
                        style: GoogleFonts.ibmPlexSansArabic(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () => ref.invalidate(
                            tradeListProvider(currentFilter)),
                        icon: const Icon(Icons.refresh,
                            color: AppColors.accent),
                        label: Text('إعادة المحاولة',
                            style: GoogleFonts.ibmPlexSansArabic(
                                color: AppColors.accent)),
                      ),
                    ],
                  ),
                ),
                data: (trades) {
                  if (_allTrades.isEmpty) {
                    _allTrades.addAll(trades);
                  }
                  if (_allTrades.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.inbox,
                              color: AppColors.textMuted, size: 48),
                          const SizedBox(height: 12),
                          Text(
                            'لا توجد صفقات',
                            style: GoogleFonts.ibmPlexSansArabic(
                              color: AppColors.textMuted,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    );
                  }
                  return ListView.separated(
                    controller: _scrollController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    itemCount: _allTrades.length + (_isLoadingMore ? 1 : 0),
                    separatorBuilder: (context, index) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      if (index == _allTrades.length) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Center(
                            child: SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.accent,
                              ),
                            ),
                          ),
                        );
                      }
                      return TradeCard(trade: _allTrades[index]);
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterItem {
  final String? value;
  final String label;

  _FilterItem(this.value, this.label);
}
