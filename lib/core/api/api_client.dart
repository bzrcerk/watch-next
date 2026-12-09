import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../storage/secure_store.dart';
import 'api_exception.dart';

// The only place the timeout is set (pool task 3).
const kRequestTimeout = Duration(seconds: 10);

// R5: every HTTP request of the app goes through here.
// Built in: main.dart (one client per host).
// Used by: HttpShowsRepository, HttpWatchlistRepository.
// Each request: build the Uri → add the token → send → log → check the
// status → decode the JSON.
class ApiClient {
  // Called as ApiClient(client, host: ..., store: ...).
  // `this._host` in {} is a private named parameter (a recent Dart feature):
  // the caller writes `host:`, the field stays private. Private, so no
  // repository can reach the store and read the token (R9).
  ApiClient(
    this._client, {
    required this._host,
    required this._store,
    this.onUnauthorized,
  });

  final http.Client _client;
  final String _host; // e.g. api.tvmaze.com, from Env
  final SecureStore _store; // where the token is read from

  // F3: called on a 401 before UnauthorizedException is thrown. main.dart
  // passes AuthModel.logout: the token is deleted and the app opens /login.
  // A function, not AuthModel itself, so core/api never imports a feature.
  final Future<void> Function()? onUnauthorized;

  // `ok` is the set of statuses that count as success for this method (R8).
  Future<Object?> get(String path, {Map<String, String>? query}) {
    return _send('GET', path, query: query, ok: const {200});
  }

  Future<Object?> post(String path, Map<String, Object?> body) {
    return _send('POST', path, body: body, ok: const {201});
  }

  Future<Object?> put(String path, Map<String, Object?> body) {
    return _send('PUT', path, body: body, ok: const {200});
  }

  Future<Object?> delete(String path) {
    return _send('DELETE', path, ok: const {200, 204});
  }

  Future<Object?> _send(
    String method,
    String path, {
    required Set<int> ok,
    Map<String, String>? query,
    Map<String, Object?>? body,
  }) async {
    // 1. The request. Uri.https, never string concatenation.
    final request = http.Request(method, Uri.https(_host, path, query));

    // 2. R9: the token is added here and nowhere else.
    final token = await _store.readToken();
    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }

    // 3. Send. No network or no answer in time → NoConnectionException.
    final stopwatch = Stopwatch()..start();
    final http.Response response;
    try {
      response = await _sendAndRead(request).timeout(kRequestTimeout);
    } on SocketException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException();
    }

    // 4. R11: debug only, never the token or the headers.
    if (kDebugMode) {
      final ms = stopwatch.elapsedMilliseconds;
      log('$method $path ${response.statusCode} $ms ms', name: 'api');
    }

    // 5. The status is checked before the body is decoded.
    if (response.statusCode == 401) await onUnauthorized?.call();
    _check(response, method, path, ok);
    return _decode(response, path);
  }

  // Sends the request and waits for the whole body.
  Future<http.Response> _sendAndRead(http.Request request) async {
    final streamed = await _client.send(request);
    return http.Response.fromStream(streamed);
  }

  // Status → ApiException (SPEC §5). Returns quietly when the status is ok.
  void _check(http.Response response, String method, String path, Set<int> ok) {
    final status = response.statusCode;
    if (ok.contains(status)) return;
    if (status == 401) throw const UnauthorizedException();
    if (status == 404) throw const NotFoundException();
    if (status >= 400 && status < 500) throw ClientException(status);
    if (status >= 500) throw ServerException(status);
    // A 2xx/3xx we did not expect, e.g. 200 where create must give 201 (R8).
    throw BadResponseException('$method $path: expected $ok, got $status');
  }

  // JSON text → Dart object (List / Map). An empty body (204) → null.
  Object? _decode(http.Response response, String path) {
    if (response.body.isEmpty) return null;
    try {
      return jsonDecode(response.body);
    } on FormatException {
      throw BadResponseException('$path: body is not JSON');
    }
  }
}
