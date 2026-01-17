import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/question_model.dart';
import '../cons.dart';

class ApiService {
  // Singleton pattern untuk reuse HTTP client
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  // HTTP client yang di-reuse untuk connection pooling
  final http.Client _client = http.Client();

  // Cache untuk menyimpan hasil API request
  final Map<String, _CachedData<List<QuestionModel>>> _cache = {};

  // Cache duration (5 menit)
  static const Duration _cacheDuration = Duration(minutes: 5);

  // Request timeout
  static const Duration _requestTimeout = Duration(seconds: 15);

  // Map untuk tracking ongoing requests (deduplication)
  final Map<String, Future<List<QuestionModel>>> _ongoingRequests = {};

  Future<List<QuestionModel>> fetchQuestions(
    String category, {
    int limit = 10,
    bool forceRefresh = false,
  }) async {
    final cacheKey = '${category}_$limit';

    // Cek cache jika tidak force refresh
    if (!forceRefresh && _cache.containsKey(cacheKey)) {
      final cached = _cache[cacheKey]!;
      if (!cached.isExpired) {
        return cached.data;
      } else {
        // Hapus cache yang expired
        _cache.remove(cacheKey);
      }
    }

    // Request deduplication: Jika sudah ada request yang sama sedang berjalan
    if (_ongoingRequests.containsKey(cacheKey)) {
      return _ongoingRequests[cacheKey]!;
    }

    // Buat request baru
    final requestFuture = _performRequest(category, limit, cacheKey);
    _ongoingRequests[cacheKey] = requestFuture;

    try {
      final result = await requestFuture;
      return result;
    } finally {
      // Hapus dari ongoing requests setelah selesai
      _ongoingRequests.remove(cacheKey);
    }
  }

  Future<List<QuestionModel>> _performRequest(
    String category,
    int limit,
    String cacheKey,
  ) async {
    try {
      final uri = Uri.parse(
        '$baseUrl?apiKey=$apiKey&category=$category&limit=$limit',
      );

      // Gunakan client dengan timeout dan retry logic
      final response = await _client
          .get(
            uri,
            headers: {
              'Accept': 'application/json',
              'Accept-Encoding': 'gzip', // Request compressed response
            },
          )
          .timeout(
            _requestTimeout,
            onTimeout: () {
              throw Exception(
                'Request timeout after ${_requestTimeout.inSeconds} seconds',
              );
            },
          );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        final questions = data
            .map((json) => QuestionModel.fromJson(json))
            .toList();

        // Simpan ke cache
        _cache[cacheKey] = _CachedData(
          data: questions,
          timestamp: DateTime.now(),
        );

        return questions;
      } else if (response.statusCode == 429) {
        // Rate limit exceeded
        throw Exception('Too many requests. Please wait a moment.');
      } else if (response.statusCode >= 500) {
        // Server error, bisa di-retry
        throw Exception(
          'Server error: ${response.statusCode}. Please try again.',
        );
      } else {
        throw Exception('Failed to load questions: ${response.statusCode}');
      }
    } on http.ClientException catch (e) {
      throw Exception('Network error: ${e.message}');
    } catch (e) {
      // Re-throw dengan pesan yang lebih jelas
      if (e is Exception) rethrow;
      throw Exception('Error fetching questions: $e');
    }
  }

  // Method untuk clear cache
  void clearCache() {
    _cache.clear();
  }

  // Method untuk clear cache kategori tertentu
  void clearCategoryCache(String category) {
    _cache.removeWhere((key, value) => key.startsWith(category));
  }

  // Method untuk mendapatkan info cache
  Map<String, dynamic> getCacheInfo() {
    final now = DateTime.now();
    return {
      'totalCached': _cache.length,
      'cacheDetails': _cache.entries.map((e) {
        return {
          'key': e.key,
          'itemCount': e.value.data.length,
          'age': now.difference(e.value.timestamp).inSeconds,
          'expired': e.value.isExpired,
        };
      }).toList(),
    };
  }

  // Method untuk cleanup (dipanggil saat app dispose)
  void dispose() {
    _client.close();
    _cache.clear();
    _ongoingRequests.clear();
  }
}

// Helper class untuk cached data
class _CachedData<T> {
  final T data;
  final DateTime timestamp;

  _CachedData({required this.data, required this.timestamp});

  bool get isExpired {
    return DateTime.now().difference(timestamp) > ApiService._cacheDuration;
  }
}
