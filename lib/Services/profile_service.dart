import 'dart:async';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import 'api_client.dart';

class ProfileService {
  ProfileService({ApiClient? apiClient, http.Client? httpClient})
    : apiClient = apiClient ?? ApiClient(),
      _httpClient = httpClient ?? http.Client();

  final ApiClient apiClient;
  final http.Client _httpClient;

  Future<Map<String, dynamic>> getProfile(String token) {
    return _getProfile('/profile', token);
  }

  Future<Map<String, dynamic>> getUserProfile(String token) {
    return _getProfile('/user/profile', token);
  }

  Future<Map<String, dynamic>> updateProfile(
    String token,
    Map<String, dynamic> profileData,
  ) async {
    final response = await apiClient.put(
      '/user/update-profile',
      body: profileData,
      bearerToken: token,
    );

    return response == null ? <String, dynamic>{} : ApiClient.asMap(response);
  }

  Future<Map<String, dynamic>> updateUserProfile(
    String token,
    ProfileUpdateRequest request,
  ) => updateProfile(token, request.toJson());

  Future<String> updateAvatar(String token, XFile avatar) async {
    final request = http.MultipartRequest(
      'POST',
      apiClient.uri('/user/update-avatar'),
    );
    request.headers.addAll({
      'accept': 'application/json',
      if (token.isNotEmpty) 'authorization': 'Bearer $token',
    });
    request.files.add(
      http.MultipartFile.fromBytes(
        'avatar',
        await avatar.readAsBytes(),
        filename: avatar.name.isNotEmpty ? avatar.name : 'avatar.jpg',
      ),
    );

    try {
      final streamedResponse = await _httpClient
          .send(request)
          .timeout(apiClient.timeout);
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        await ApiClient.handleUnauthorized(response.statusCode);
        throw ApiException.fromResponse(response);
      }

      final decoded = apiClient.decodeResponse(response);
      final map = decoded == null
          ? <String, dynamic>{}
          : ApiClient.asMap(decoded);
      final avatarUrl =
          map['avatar_url']?.toString() ??
          (map['data'] is Map
              ? (map['data'] as Map)['avatar']?.toString()
              : null) ??
          (map['data'] is Map
              ? (map['data'] as Map)['avatar_url']?.toString()
              : null);

      if (avatarUrl == null || avatarUrl.isEmpty) {
        throw ApiException(
          message: 'Expected avatar_url in update avatar response.',
          cause: decoded,
        );
      }

      return avatarUrl;
    } on TimeoutException {
      throw const ApiException(message: 'Request timed out.');
    } on http.ClientException {
      throw const ApiException(message: 'Server unavailable.');
    } on FormatException catch (error) {
      throw ApiException(message: 'Invalid API response.', cause: error);
    }
  }

  Future<Map<String, dynamic>> _getProfile(String path, String token) async {
    final response = await apiClient.get(path, bearerToken: token);
    return ApiClient.unwrapObject(response);
  }
}

class ProfileUpdateRequest {
  const ProfileUpdateRequest({
    this.name,
    this.email,
    this.phone,
    this.country,
    this.city,
  });

  final String? name;
  final String? email;
  final String? phone;
  final String? country;
  final String? city;

  Map<String, dynamic> toJson() => {
    if (_hasValue(name)) 'name': name!.trim(),
    if (_hasValue(email)) 'email': email!.trim(),
    if (_hasValue(phone)) 'phone': phone!.trim(),
    if (_hasValue(country)) 'country': country!.trim(),
    if (_hasValue(city)) 'city': city!.trim(),
  };

  static bool _hasValue(String? value) =>
      value != null && value.trim().isNotEmpty;
}
