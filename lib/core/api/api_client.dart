import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../storage/secure_store.dart';
import 'api_exception.dart';

const kRequestTimeout = Duration(seconds: 10);

class ApiClient {
  ApiClient(
    this._client, {
    required this._host,
    required this._store,
    this.onUnauthorized,
  });

  final http.Client _client;
  final String _host;
  final SecureStore _store;

  final VoidCallback? onUnauthorized;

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
    final request = http.Request(method, Uri.https(_host, path, query));

    final token = await _store.readToken();
    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }

    final stopwatch = Stopwatch()..start();
    final http.Response response;
    try {
      response = await _sendAndRead(request).timeout(kRequestTimeout);
    } on SocketException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException();
    }

    if (kDebugMode) {
      final ms = stopwatch.elapsedMilliseconds;
      log('$method $path ${response.statusCode} $ms ms', name: 'api');
    }

    _check(response, method, path, ok);
    return _decode(response, path);
  }

  Future<http.Response> _sendAndRead(http.Request request) async {
    final streamed = await _client.send(request);
    return http.Response.fromStream(streamed);
  }

  void _check(http.Response response, String method, String path, Set<int> ok) {
    final status = response.statusCode;
    if (ok.contains(status)) return;
    if (status == 401) {
      onUnauthorized?.call();
      throw const UnauthorizedException();
    }
    if (status == 404) throw const NotFoundException();
    if (status >= 400 && status < 500) throw ClientException(status);
    if (status >= 500) throw ServerException(status);
    throw BadResponseException('$method $path: expected $ok, got $status');
  }

  Object? _decode(http.Response response, String path) {
    if (response.body.isEmpty) return null;
    try {
      return jsonDecode(response.body);
    } on FormatException {
      throw BadResponseException('$path: body is not JSON');
    }
  }
}
