class ExchangeKeyModel {
  final int id;
  final String exchange;
  final String label;
  final bool isActive;
  final DateTime? lastTestedAt;

  ExchangeKeyModel({
    required this.id,
    required this.exchange,
    required this.label,
    required this.isActive,
    this.lastTestedAt,
  });

  factory ExchangeKeyModel.fromJson(Map<String, dynamic> json) {
    return ExchangeKeyModel(
      id: json['id'] as int,
      exchange: json['exchange'] as String,
      label: json['label'] as String? ?? '',
      isActive: json['is_active'] as bool? ?? false,
      lastTestedAt: json['last_tested_at'] != null
          ? DateTime.parse(json['last_tested_at'] as String)
          : null,
    );
  }

  String get exchangeDisplay {
    switch (exchange.toLowerCase()) {
      case 'binance':
        return 'Binance';
      case 'bybit':
        return 'Bybit';
      case 'okx':
        return 'OKX';
      case 'kucoin':
        return 'KuCoin';
      case 'bitget':
        return 'Bitget';
      case 'mexc':
        return 'MEXC';
      case 'gateio':
        return 'Gate.io';
      case 'htx':
        return 'HTX';
      default:
        return exchange;
    }
  }
}
