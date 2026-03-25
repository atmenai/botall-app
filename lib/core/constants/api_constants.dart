class ApiConstants {
  ApiConstants._();

  // Base URL - change this per environment
  static const String baseUrl = 'https://api.trading-app.com/api/v1';

  // ---- Auth ----
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String logout = '/auth/logout';
  static const String me = '/auth/me';

  // ---- Dashboard ----
  static const String dashboardStats = '/dashboard/stats';

  // ---- Bots ----
  static const String bots = '/bots';
  static String botAction(String id, String action) => '/bots/$id/$action';
  static String botStatus(String id) => '/bots/$id/status';

  // ---- Trades ----
  static const String trades = '/trades';
  static const String tradeStats = '/trades/stats';

  // ---- Exchange Keys ----
  static const String exchangeKeys = '/exchange-keys';
  static String exchangeKeyAction(String id) => '/exchange-keys/$id';
  static String exchangeKeyTest(String id) => '/exchange-keys/$id/test';
  static const String exchangeBalances = '/exchange-keys/balances';

  // ---- Subscriptions ----
  static const String subscriptionPlans = '/subscriptions/plans';
  static const String subscriptionCurrent = '/subscriptions/current';
  static const String subscriptionCreate = '/subscriptions';

  // ---- Telegram ----
  static const String telegramConnect = '/telegram/connect';
  static const String telegramTest = '/telegram/test';
  static const String telegramSettings = '/telegram/settings';
}
