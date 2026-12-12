abstract final class Env {
  static const showsHost = String.fromEnvironment(
    'SHOWS_HOST',
    defaultValue: 'api.tvmaze.com',
  );
  static const watchlistHost = String.fromEnvironment(
    'WATCHLIST_HOST',
    defaultValue: '6b152fb8aa93651fbc363556.mockapi.io',
  );
  static const name = String.fromEnvironment('ENV', defaultValue: 'local');
  static const useFakes = bool.fromEnvironment('USE_FAKES');
}
