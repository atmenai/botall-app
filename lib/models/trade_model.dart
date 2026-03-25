class TradeModel {
  final int id;
  final String pair;
  final double openRate;
  final double? closeRate;
  final double? profitAbs;
  final double? profitPct;
  final String status; // open, closed, cancelled
  final DateTime openDate;
  final DateTime? closeDate;
  final String? strategy;

  TradeModel({
    required this.id,
    required this.pair,
    required this.openRate,
    this.closeRate,
    this.profitAbs,
    this.profitPct,
    required this.status,
    required this.openDate,
    this.closeDate,
    this.strategy,
  });

  factory TradeModel.fromJson(Map<String, dynamic> json) {
    return TradeModel(
      id: json['id'] as int,
      pair: json['pair'] as String,
      openRate: (json['open_rate'] as num).toDouble(),
      closeRate: json['close_rate'] != null
          ? (json['close_rate'] as num).toDouble()
          : null,
      profitAbs: json['profit_abs'] != null
          ? (json['profit_abs'] as num).toDouble()
          : null,
      profitPct: json['profit_pct'] != null
          ? (json['profit_pct'] as num).toDouble()
          : null,
      status: json['status'] as String,
      openDate: DateTime.parse(json['open_date'] as String),
      closeDate: json['close_date'] != null
          ? DateTime.parse(json['close_date'] as String)
          : null,
      strategy: json['strategy'] as String?,
    );
  }

  bool get isOpen => status == 'open';
  bool get isProfitable => (profitPct ?? 0) >= 0;

  String get durationText {
    final end = closeDate ?? DateTime.now();
    final diff = end.difference(openDate);
    if (diff.inDays > 0) return '${diff.inDays} يوم';
    if (diff.inHours > 0) return '${diff.inHours} ساعة';
    return '${diff.inMinutes} دقيقة';
  }
}
