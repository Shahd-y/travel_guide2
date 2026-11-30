import 'package:flutter/foundation.dart';

import 'api_client.dart';

abstract class BaseApiService {
  BaseApiService({ApiClient? apiClient}) : apiClient = apiClient ?? ApiClient();

  final ApiClient apiClient;

  Future<T> getObject<T>(
    String path,
    T Function(Map<String, dynamic> json) fromJson, {
    String? bearerToken,
    Map<String, dynamic>? queryParameters,
  }) async {
    final response = await apiClient.get(
      path,
      bearerToken: bearerToken,
      queryParameters: queryParameters,
    );

    return parseObject(response, fromJson);
  }

  Future<List<T>> getList<T>(
    String path,
    T Function(Map<String, dynamic> json) fromJson, {
    String? bearerToken,
    Map<String, dynamic>? queryParameters,
  }) async {
    final response = await apiClient.get(
      path,
      bearerToken: bearerToken,
      queryParameters: queryParameters,
    );

    return parseList(response, fromJson);
  }

  Future<T> postObject<T>(
    String path,
    Object body,
    T Function(Map<String, dynamic> json) fromJson, {
    String? bearerToken,
  }) async {
    final response = await apiClient.post(
      path,
      body: body,
      bearerToken: bearerToken,
    );

    return parseObject(response, fromJson);
  }

  Future<T> putObject<T>(
    String path,
    Object body,
    T Function(Map<String, dynamic> json) fromJson, {
    String? bearerToken,
  }) async {
    final response = await apiClient.put(
      path,
      body: body,
      bearerToken: bearerToken,
    );

    return parseObject(response, fromJson);
  }

  Future<void> deleteResource(
    String path, {
    String? bearerToken,
    Object? body,
  }) async {
    await apiClient.delete(path, bearerToken: bearerToken, body: body);
  }

  T parseObject<T>(
    dynamic response,
    T Function(Map<String, dynamic> json) fromJson,
  ) {
    return ApiClient.parseObject(response, fromJson);
  }

  List<T> parseList<T>(
    dynamic response,
    T Function(Map<String, dynamic> json) fromJson,
  ) {
    return ApiClient.parseList(response, fromJson);
  }

  void logServiceError(String operation, Object error) {
    debugPrint('$runtimeType.$operation error: $error');
  }
}
