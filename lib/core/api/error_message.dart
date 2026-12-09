import 'api_exception.dart';

// The text every screen shows for an ApiException (SPEC §5).
// Used by: ShowsScreen, WatchlistScreen, EntryFormScreen, AddToWatchlistButton.
// Exhaustive, no default (R6): a new subclass breaks the build here until it
// gets a message (pool task 2).
String errorMessage(ApiException error) => switch (error) {
  NoConnectionException() => 'No connection',
  UnauthorizedException() => 'Please sign in again',
  NotFoundException() => 'This is gone (deleted on the server). Go back.',
  ClientException(:final status) => 'Request failed ($status)',
  ServerException(:final status) => 'Server error ($status)',
  BadResponseException() => 'Something went wrong',
};
