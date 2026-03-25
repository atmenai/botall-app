class BotModel {
  final int id;
  final String status; // running, stopped, error
  final String strategy;
  final bool dryRun;
  final int? port;
  final DateTime? startedAt;

  BotModel({
    required this.id,
    required this.status,
    required this.strategy,
    required this.dryRun,
    this.port,
    this.startedAt,
  });

  factory BotModel.fromJson(Map<String, dynamic> json) {
    return BotModel(
      id: json['id'] as int,
      status: json['status'] as String,
      strategy: json['strategy'] as String,
      dryRun: json['dry_run'] as bool? ?? true,
      port: json['port'] as int?,
      startedAt: json['started_at'] != null
          ? DateTime.parse(json['started_at'] as String)
          : null,
    );
  }

  bool get isRunning => status == 'running';
  bool get isStopped => status == 'stopped';
  bool get hasError => status == 'error';

  String get uptimeText {
    if (startedAt == null) return '--';
    final diff = DateTime.now().difference(startedAt!);
    if (diff.inDays > 0) {
      return '${diff.inDays} يوم ${diff.inHours % 24} ساعة';
    }
    if (diff.inHours > 0) {
      return '${diff.inHours} ساعة ${diff.inMinutes % 60} دقيقة';
    }
    return '${diff.inMinutes} دقيقة';
  }

  String get statusLabel {
    switch (status) {
      case 'running':
        return 'يعمل';
      case 'stopped':
        return 'متوقف';
      case 'error':
        return 'خطأ';
      default:
        return status;
    }
  }
}
