import 'dart:developer';

import 'api_exception.dart';

class JsonFieldError extends TypeError {
  JsonFieldError(this.field, this.cause);

  final String field;
  final Object cause;

  @override
  String toString() => '$field: $cause';
}

T readField<T>(
  Map<String, dynamic> json,
  String key,
  T Function(Object? value) convert,
) {
  try {
    return convert(json[key]);
  } on JsonFieldError catch (e) {
    throw JsonFieldError('$key.${e.field}', e.cause);
  } on Object catch (e) {
    throw JsonFieldError(key, e);
  }
}

BadResponseException badBody(String resource, Object error) {
  final detail = switch (error) {
    JsonFieldError(:final field, :final cause) => '$resource.$field: $cause',
    _ => '$resource: $error',
  };
  log(detail, name: 'api');
  return BadResponseException(detail);
}
