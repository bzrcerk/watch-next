import 'dart:developer';

import 'package:flutter/foundation.dart';

import 'api_exception.dart';

// F10, R15: a JSON field of the wrong type or format, with its name.
// A TypeError on purpose: fromJson with a wrong type still fails as a
// TypeError (tests 2 and 10); `field` adds where, as a path for nested
// objects: "network.country.code".
class JsonFieldError extends TypeError {
  JsonFieldError(this.field, this.cause);

  final String field;
  final Object cause; // the original TypeError / FormatException / …

  @override
  String toString() => '$field: $cause';
}

// Reads json[key] through convert. Any failure (a cast, DateTime.parse, an
// unknown enum name) becomes JsonFieldError(key); a failure inside a nested
// object gets this key in front of its path.
// Used by every fromJson: readField(json, 'season', (v) => (v as num).toInt()).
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

// The repositories' answer to a body of the wrong shape: log() names the
// field for the developer (F10), the screen gets the generic message.
// resource: 'watchlist' or 'shows' → "watchlist.season: …".
BadResponseException badBody(String resource, Object error) {
  final detail = switch (error) {
    JsonFieldError(:final field, :final cause) => '$resource.$field: $cause',
    _ => '$resource: $error', // the body itself, e.g. not a list
  };
  if (kDebugMode) log(detail, name: 'api'); // never in a release build
  return BadResponseException(detail);
}
