import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;

import '../models/search_response.dart';
import 'api_config.dart';

/// Service that communicates with the Measure FastAPI backend.
///
/// All external API calls go through this class so that the rest of
/// the Flutter app never touches HTTP directly.
class ApiService {
  final http.Client _client;
  final String _baseUrl;

  ApiService({
    http.Client? client,
    String? baseUrl,
  })  : _client = client ?? http.Client(),
        _baseUrl = baseUrl ?? ApiConfig.baseUrl;

  /// Search for songs, artists, and albums.
  ///
  /// Throws [ApiException] on network or server errors.
  Future<SearchResponse> search(String query, {int limit = 20}) async {
    if (query.trim().isEmpty) {
      return SearchResponse(query: query);
    }

    final uri = Uri.parse('$_baseUrl${ApiConfig.searchPath}').replace(
      queryParameters: {
        'q': query.trim(),
        'limit': limit.toString(),
      },
    );

    try {
      final response = await _client
          .get(uri)
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        return SearchResponse.fromJson(json);
      } else {
        throw ApiException(
          'Search failed',
          statusCode: response.statusCode,
          body: response.body,
        );
      }
    } on TimeoutException {
      throw ApiException('Request timed out. Is the backend running?');
    } on http.ClientException catch (e) {
      throw ApiException('Network error: ${e.message}');
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Unexpected error: $e');
    }
  }

  /// Check if the backend is reachable.
  Future<bool> healthCheck() async {
    try {
      final uri = Uri.parse('$_baseUrl${ApiConfig.healthPath}');
      final response = await _client
          .get(uri)
          .timeout(const Duration(seconds: 5));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  /// Dispose the HTTP client when done.
  void dispose() {
    _client.close();
  }
}

/// Custom exception for API errors.
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final String? body;

  ApiException(this.message, {this.statusCode, this.body});

  @override
  String toString() => 'ApiException: $message'
      '${statusCode != null ? ' (HTTP $statusCode)' : ''}';
}
