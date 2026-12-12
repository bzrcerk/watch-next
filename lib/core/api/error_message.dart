import 'api_exception.dart';

String errorMessage(ApiException error) => switch (error) {
  NoConnectionException() => 'No connection',
  UnauthorizedException() => 'Please sign in again',
  NotFoundException() => 'This is gone. Go back and refresh',
  ClientException(:final status) => 'Request failed ($status)',
  ServerException(:final status) => 'Server error ($status)',
  BadResponseException() => 'Something went wrong',
};
