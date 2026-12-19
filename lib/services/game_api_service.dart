import 'package:dio/dio.dart';
import 'package:game_discovery_app/core/constants.dart';
import 'package:game_discovery_app/models/game_detail.dart';
import 'package:game_discovery_app/models/game_page.dart';

class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

String errorMessageOf(Object error) {
  if (error is ApiException) return error.message;
  return 'Something went wrong. Please try again.';
}

class GameApiService {
  GameApiService(this._dio);

  final Dio _dio;

  Future<GamePage> fetchGames({
    required int page,
    String search = '',
    String? genre,
  }) async {
    _ensureApiKey();
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/games',
        queryParameters: {
          'page': page,
          'page_size': ApiConfig.pageSize,
          if (search.isNotEmpty) 'search': search,
          if (genre != null) 'genres': genre,
        },
      );
      return GamePage.fromJson(response.data!);
    } on DioException catch (error) {
      throw _mapError(error);
    }
  }

  Future<GameDetail> fetchGameDetail(int id) async {
    _ensureApiKey();
    try {
      final response = await _dio.get<Map<String, dynamic>>('/games/$id');
      return GameDetail.fromJson(response.data!);
    } on DioException catch (error) {
      throw _mapError(error);
    }
  }

  void _ensureApiKey() {
    if (ApiConfig.apiKey.isEmpty) {
      throw const ApiException(
        'Missing RAWG API key. Add it to lib/core/secrets.dart',
      );
    }
  }

  ApiException _mapError(DioException error) {
    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout =>
        const ApiException('The request timed out. Please try again.'),
      DioExceptionType.connectionError => const ApiException(
          'No internet connection. Check your network and try again.',
        ),
      DioExceptionType.badResponse =>
        _mapBadResponse(error.response?.statusCode),
      DioExceptionType.cancel =>
        const ApiException('The request was cancelled.'),
      _ => const ApiException('Something went wrong. Please try again.'),
    };
  }

  ApiException _mapBadResponse(int? status) {
    if (status == 401 || status == 403) {
      return const ApiException('The API key is invalid. Check your RAWG key.');
    }
    if (status == 404) {
      return const ApiException('We could not find what you were looking for.');
    }
    if (status != null && status >= 500) {
      return const ApiException(
        'The server is having problems. Please try again later.',
      );
    }
    return const ApiException('Unexpected response from the server.');
  }
}
