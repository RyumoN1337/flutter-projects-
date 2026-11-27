import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../src/data/datasources/data_exception.dart';

/// Outer infrastructure: HTTP status and transport details never enter Domain.
class RestClient {
  final http.Client client;
  final Uri baseUrl;
  final Duration timeout;
  RestClient(
    this.client, {
    Uri? baseUrl,
    this.timeout = const Duration(seconds: 12),
  }) : baseUrl = baseUrl ?? Uri.parse('https://jsonplaceholder.typicode.com/');
  Future<Object?> get(String path) async {
    try {
      final response = await client.get(baseUrl.resolve(path)).timeout(timeout);
      if (response.statusCode == 401 || response.statusCode == 403) {
        throw const UnauthorizedException();
      }
      if (response.statusCode == 400 || response.statusCode == 422) {
        throw const InvalidRequestException();
      }
      if (response.statusCode >= 500) throw const ServerException();
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw const UnexpectedDataException();
      }
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on DataException {
      rethrow;
    } on SocketException {
      throw const NetworkException();
    } on http.ClientException {
      throw const NetworkException();
    } on TimeoutException {
      throw const NetworkException();
    } catch (_) {
      throw const UnexpectedDataException();
    }
  }
}
