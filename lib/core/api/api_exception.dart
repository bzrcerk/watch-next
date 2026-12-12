sealed class ApiException implements Exception {
  const ApiException();
}

final class NoConnectionException extends ApiException {
  const NoConnectionException();
}

final class UnauthorizedException extends ApiException {
  const UnauthorizedException();
}

final class NotFoundException extends ApiException {
  const NotFoundException();
}

final class ClientException extends ApiException {
  const ClientException(this.status);
  final int status;
}

final class ServerException extends ApiException {
  const ServerException(this.status);
  final int status;
}

final class BadResponseException extends ApiException {
  const BadResponseException(this.detail);
  final String detail;

  @override
  String toString() => 'BadResponseException: $detail';
}
