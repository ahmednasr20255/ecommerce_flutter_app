import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiService {
  ApiService({required this.baseUrl, http.Client? client})
      : _client = client ?? http.Client();

  final String baseUrl;
  final http.Client _client;

  Map<String, String> _headers([Map<String, String>? extra]) {
    return {
      'Content-Type': 'application/json',
      if (extra != null) ...extra,
    };
  }

  Uri _uri(String path, [Map<String, dynamic>? query]) {
    return Uri.parse('$baseUrl$path').replace(
      queryParameters: query?.map((k, v) => MapEntry(k, v.toString())),
    );
  }

  Future<http.Response> get(
    String path, {
    Map<String, dynamic>? query,
    Map<String, String>? headers,
  }) {
    return _client.get(_uri(path, query), headers: _headers(headers));
  }

  Future<http.Response> post(
    String path, {
    Object? body,
    Map<String, String>? headers,
  }) {
    return _client.post(
      _uri(path),
      headers: _headers(headers),
      body: body is String ? body : jsonEncode(body),
    );
  }

  Future<http.Response> put(
    String path, {
    Object? body,
    Map<String, String>? headers,
  }) {
    return _client.put(
      _uri(path),
      headers: _headers(headers),
      body: body is String ? body : jsonEncode(body),
    );
  }

  Future<http.Response> delete(
    String path, {
    Map<String, String>? headers,
  }) {
    return _client.delete(_uri(path), headers: _headers(headers));
  }

  void close() => _client.close();
}

