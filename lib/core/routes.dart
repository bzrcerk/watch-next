// R28: every route name lives here; screens navigate with these constants.
// Registered in main.dart: login, shows (HomeScreen), showDetail, entryForm,
// episodes, about. watchlist and settings are tabs inside HomeScreen, not separate routes.
abstract final class Routes {
  static const login = '/login';
  static const shows = '/shows';
  static const showDetail = '/shows/detail';
  static const episodes = '/shows/episodes';
  static const watchlist = '/watchlist';
  static const entryForm = '/watchlist/form';
  static const settings = '/settings';
  static const about = '/about';
}
