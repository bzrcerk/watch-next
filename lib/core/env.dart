// R41: the only file that reads --dart-define / --dart-define-from-file.
// Run with `--dart-define-from-file=env/local.json` (or env/prod.json);
// add `--dart-define=USE_FAKES=true` for the offline defence mode (R19).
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
