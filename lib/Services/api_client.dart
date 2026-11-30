import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/constants/api_constants.dart';

class ApiClient {
  ApiClient({
    String? baseUrl,
    http.Client? httpClient,
    this.timeout = const Duration(seconds: 30),
  }) : baseUrl = baseUrl ?? ApiConstants.baseUrl,
       _httpClient = httpClient ?? http.Client();

  final String baseUrl;
  final Duration timeout;
  final http.Client _httpClient;

  /// Configured by the app shell so transport code can expire a user session
  /// without depending on navigation or provider classes.
  static Future<void> Function()? onUnauthorized;
  static bool _isHandlingUnauthorized = false;

  static Future<void> handleUnauthorized(int statusCode) async {
    if (statusCode != 401 ||
        onUnauthorized == null ||
        _isHandlingUnauthorized) {
      return;
    }

    _isHandlingUnauthorized = true;
    try {
      await onUnauthorized!();
    } finally {
      _isHandlingUnauthorized = false;
    }
  }

  Future<dynamic> get(
    String path, {
    String? bearerToken,
    Map<String, String>? headers,
    Map<String, dynamic>? queryParameters,
  }) {
    return _send(
      'GET',
      path,
      bearerToken: bearerToken,
      headers: headers,
      queryParameters: queryParameters,
    );
  }

  Future<dynamic> post(
    String path, {
    Object? body,
    String? bearerToken,
    Map<String, String>? headers,
    Map<String, dynamic>? queryParameters,
  }) {
    return _send(
      'POST',
      path,
      body: body,
      bearerToken: bearerToken,
      headers: headers,
      queryParameters: queryParameters,
    );
  }

  Future<dynamic> put(
    String path, {
    Object? body,
    String? bearerToken,
    Map<String, String>? headers,
    Map<String, dynamic>? queryParameters,
  }) {
    return _send(
      'PUT',
      path,
      body: body,
      bearerToken: bearerToken,
      headers: headers,
      queryParameters: queryParameters,
    );
  }

  Future<dynamic> patch(
    String path, {
    Object? body,
    String? bearerToken,
    Map<String, String>? headers,
    Map<String, dynamic>? queryParameters,
  }) {
    return _send(
      'PATCH',
      path,
      body: body,
      bearerToken: bearerToken,
      headers: headers,
      queryParameters: queryParameters,
    );
  }

  Future<dynamic> delete(
    String path, {
    Object? body,
    String? bearerToken,
    Map<String, String>? headers,
    Map<String, dynamic>? queryParameters,
  }) {
    return _send(
      'DELETE',
      path,
      body: body,
      bearerToken: bearerToken,
      headers: headers,
      queryParameters: queryParameters,
    );
  }

  Map<String, String> authHeaders(String token) {
    return jsonHeaders(bearerToken: token);
  }

  Map<String, String> jsonHeaders({
    String? bearerToken,
    Map<String, String>? headers,
  }) {
    return {
      'accept': 'application/json',
      'content-type': 'application/json',
      if (bearerToken != null && bearerToken.isNotEmpty)
        'authorization': 'Bearer $bearerToken',
      ...?headers,
    };
  }

  Uri uri(String path, {Map<String, dynamic>? queryParameters}) {
    final normalizedBaseUrl = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    final normalizedPath = path.startsWith('/') ? path.substring(1) : path;
    final uri = Uri.parse('$normalizedBaseUrl/$normalizedPath');
    final filteredQueryParameters = queryParameters?.map(
      (key, value) => MapEntry(key, value?.toString() ?? ''),
    );

    if (filteredQueryParameters == null || filteredQueryParameters.isEmpty) {
      return uri;
    }

    return uri.replace(
      queryParameters: {
        ...uri.queryParameters,
        ...filteredQueryParameters,
      },
    );
  }

  Future<dynamic> _send(
    String method,
    String path, {
    Object? body,
    String? bearerToken,
    Map<String, String>? headers,
    Map<String, dynamic>? queryParameters,
  }) async {
    final request = http.Request(
      method,
      uri(path, queryParameters: queryParameters),
    );
    request.headers.addAll(
      jsonHeaders(bearerToken: bearerToken, headers: headers),
    );

    if (body != null) {
      request.body = jsonEncode(body);
    }

    try {
      final streamedResponse = await _httpClient.send(request).timeout(timeout);
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        await handleUnauthorized(response.statusCode);
        throw ApiException.fromResponse(response);
      }

      return decodeResponse(response);
    } on TimeoutException {
      throw const ApiException(message: 'Request timed out (server took too long).');
    } on http.ClientException catch (error) {
      throw ApiException(message: 'Server unavailable (${error.message}).');
    } on FormatException catch (error) {
      throw ApiException(message: 'Invalid API response.', cause: error);
    }
  }

  dynamic decodeResponse(http.Response response) {
    if (response.body.trim().isEmpty) {
      return null;
    }

    return jsonDecode(response.body);
  }

  static Map<String, dynamic> asMap(dynamic response) {
    if (response is Map<String, dynamic>) {
      return response;
    }

    if (response is Map) {
      return response.cast<String, dynamic>();
    }

    throw ApiException(
      message: 'Expected an object API response.',
      cause: response,
    );
  }

  static List<dynamic> asList(dynamic response) {
    if (response is List) {
      return response;
    }

    final data = unwrapData(response);
    if (data is List) {
      return data;
    }

    throw ApiException(
      message: 'Expected a list API response.',
      cause: response,
    );
  }

  static List<T> parseList<T>(
    dynamic response,
    T Function(Map<String, dynamic> json) fromJson,
  ) {
    return asList(response)
        .map((item) => fromJson(asMap(item)))
        .toList(growable: false);
  }

  static T parseObject<T>(
    dynamic response,
    T Function(Map<String, dynamic> json) fromJson,
  ) {
    return fromJson(asMap(unwrapData(response)));
  }

  static dynamic unwrapData(dynamic response) {
    if (response is Map) {
      final map = response.cast<String, dynamic>();
      if (map.containsKey('data')) {
        return map['data'];
      }
    }

    return response;
  }

  static List<dynamic> unwrapList(dynamic response) {
    return asList(response);
  }

  static Map<String, dynamic> unwrapObject(dynamic response) {
    return asMap(unwrapData(response));
  }

  static List<dynamic> unwrapPaginatedList(dynamic response) {
    final data = unwrapData(response);

    if (data is Map && data.containsKey('data')) {
      final nestedData = data.cast<String, dynamic>()['data'];
      if (nestedData is List) {
        return nestedData;
      }
    }

    if (data is List) {
      return data;
    }

    throw ApiException(
      message: 'Expected a paginated list API response.',
      cause: response,
    );
  }

  static AuthResponse parseAuthResponse(dynamic response) {
    final map = asMap(response);
    final token = map['access_token']?.toString() ?? '';
    final data = map['data'];
    final user = map['user'] ?? (data is Map ? data['user'] : null);
    final profile = (data is Map ? data['profile'] : null) ??
        (user is Map ? user['business_profile'] : null);

    if (token.isEmpty || user is! Map) {
      throw ApiException(
        message: 'Expected an auth response with access_token and user.',
        cause: response,
      );
    }

    return AuthResponse(
      accessToken: token,
      tokenType: map['token_type']?.toString() ?? 'Bearer',
      user: user.cast<String, dynamic>(),
      profile: profile is Map ? profile.cast<String, dynamic>() : null,
      status: map['status'],
      message: map['message']?.toString(),
    );
  }
}

class AuthResponse {
  const AuthResponse({
    required this.accessToken,
    required this.tokenType,
    required this.user,
    this.profile,
    this.status,
    this.message,
  });

  final String accessToken;
  final String tokenType;
  final Map<String, dynamic> user;
  final Map<String, dynamic>? profile;
  final dynamic status;
  final String? message;
}

class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
    this.errors,
    this.cause,
  });

  factory ApiException.fromResponse(http.Response response) {
    dynamic decodedBody;

    try {
      decodedBody = response.body.trim().isEmpty
          ? null
          : jsonDecode(response.body);
    } on FormatException {
      decodedBody = null;
    }

    return ApiException(
      message: _messageForStatus(response.statusCode, decodedBody),
      statusCode: response.statusCode,
      errors: _extractErrors(decodedBody),
    );
  }

  final String message;
  final int? statusCode;
  final Map<String, dynamic>? errors;
  final Object? cause;

  static Map<String, dynamic>? _extractErrors(dynamic decodedBody) {
    if (decodedBody is Map<String, dynamic> &&
        decodedBody['errors'] is Map<String, dynamic>) {
      return decodedBody['errors'] as Map<String, dynamic>;
    }

    return null;
  }

  static String? _extractMessage(dynamic decodedBody) {
    if (decodedBody is Map<String, dynamic>) {
      final message = decodedBody['message'];
      if (message is String && message.isNotEmpty) {
        return message;
      }

      final errors = decodedBody['errors'];
      if (errors is Map && errors.isNotEmpty) {
        final firstError = errors.values.first;
        if (firstError is List && firstError.isNotEmpty) {
          return firstError.first.toString();
        }
        return firstError.toString();
      }
    }

    return null;
  }

  static String _messageForStatus(int statusCode, dynamic decodedBody) {
    final bodyMessage = _extractMessage(decodedBody);
    if (bodyMessage != null) return bodyMessage;

    if (statusCode == 422) {
      final errors = _extractErrors(decodedBody);
      if (errors != null && errors.isNotEmpty) {
        final firstError = errors.values.first;
        if (firstError is List && firstError.isNotEmpty) {
          return firstError.first.toString();
        }
        return firstError.toString();
      }
      return 'Please check the entered information and try again.';
    }
    if (statusCode == 401) return 'Your session expired. Please sign in again.';
    if (statusCode == 403) return 'Access denied (403). Please check your permissions or re-login.';
    if (statusCode >= 500) return 'Server error ($statusCode). Please try again later.';
    return 'The request could not be completed. Please try again.';
  }

  @override
  String toString() {
    if (statusCode == null) {
      return 'ApiException: $message';
    }

    return 'ApiException($statusCode): $message';
  }
}

String apiErrorMessage(Object error, {String? fallback}) {
  if (error is ApiException) {
    return error.statusCode != null
        ? '${error.message} (${error.statusCode})'
        : error.message;
  }
  return fallback ?? 'Connection error. Please check your network.';
}
