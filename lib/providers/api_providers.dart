import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_discovery_app/core/constants.dart';
import 'package:game_discovery_app/services/game_api_service.dart';

final dioProvider = Provider<Dio>(
  (ref) => Dio(
    BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
      queryParameters: {'key': ApiConfig.apiKey},
    ),
  ),
);

final gameApiServiceProvider = Provider<GameApiService>(
  (ref) => GameApiService(ref.watch(dioProvider)),
);
