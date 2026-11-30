import 'dart:io';
import 'package:http/http.dart' as http;

import 'api_client.dart';
import 'auth_service.dart';

class BusinessService {
  BusinessService({ApiClient? apiClient}) : _api = apiClient ?? ApiClient();
  final ApiClient _api;

  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = ApiClient.asMap(
      await _api.post(
        '/login',
        body: {'email': email.trim(), 'password': password},
      ),
    );
    final user = ApiClient.asMap(response['user']);
    final role = user['role_type']?.toString().toLowerCase();
    if (role != 'business' && role != 'hotel' && role != 'restaurant') {
      throw const ApiException(
        message: 'This account is not a business account.',
      );
    }
    await AuthService.saveSessionFromLoginResponse(response);
    final profileData = await getProfile();
    final profile = ApiClient.asMap(profileData['profile']);
    final place =
        profileData[profile['business_type'] == 'restaurant'
            ? 'restaurant'
            : 'hotel'];
    final placeMap = place is Map
        ? place.cast<String, dynamic>()
        : const <String, dynamic>{};
    final auth = ApiClient.parseAuthResponse(response);
    await AuthService.saveBusinessSession(
      token: auth.accessToken,
      tokenType: auth.tokenType,
      userId: int.tryParse(user['id']?.toString() ?? '') ?? 0,
      name: user['name']?.toString() ?? '',
      email: user['email']?.toString() ?? '',
      businessType: profile['business_type']?.toString() ?? '',
      businessName: profile['business_name']?.toString() ?? '',
      businessImage:
          profile['logo']?.toString() ?? placeMap['image']?.toString() ?? '',
      phone: profile['phone_number']?.toString() ?? '',
      placeId: placeMap['id']?.toString() ?? '',
      profileId: profile['id']?.toString() ?? '',
      rating: double.tryParse(placeMap['rating']?.toString() ?? '0') ?? 0.0,
      totalReviews:
          int.tryParse(placeMap['total_reviews']?.toString() ?? '0') ?? 0,
    );
    return profileData;
  }

  Future<Map<String, dynamic>> getProfile() => _getObject('/business/me');

  Future<Map<String, dynamic>> updateProfile(
    Map<String, dynamic> body, {
    File? logo,
  }) async {
    if (logo == null) {
      return _postObject('/business/profile/update-all', body);
    }

    final token = await AuthService.getToken();
    final request = http.MultipartRequest(
      'POST',
      _api.uri('/business/profile/update-all'),
    );
    request.headers.addAll({
      'accept': 'application/json',
      if (token.isNotEmpty) 'authorization': 'Bearer $token',
    });
    body.forEach((key, value) {
      if (value != null) request.fields[key] = value.toString();
    });
    request.files.add(await http.MultipartFile.fromPath('logo', logo.path));

    final streamedResponse = await request.send().timeout(_api.timeout);
    final response = await http.Response.fromStream(streamedResponse);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      await ApiClient.handleUnauthorized(response.statusCode);
      throw ApiException.fromResponse(response);
    }

    final decoded = _api.decodeResponse(response);
    final map = ApiClient.asMap(decoded);
    final data = map['data'];
    return data is Map ? data.cast<String, dynamic>() : map;
  }

  Future<Map<String, dynamic>> getDashboardOverview() =>
      _getObject('/business/dashboard-overview');

  Future<Map<String, dynamic>> getAnalytics() =>
      _getObject('/business/analytics');

  Future<Map<String, dynamic>> getAdvancedStats({String? period}) => _getObject(
    '/business/advanced-stats',
    query: {if (period != null) 'period': period},
  );

  Future<List<Map<String, dynamic>>> getBookings() =>
      _getList('/business/bookings');

  Future<Map<String, dynamic>> updateBookingStatus(String id, String status) =>
      _postObject('/bookings/$id/update-status', {'status': status});

  Future<Map<String, dynamic>> sendBookingMessage(String id, String message) =>
      _postObject('/bookings/$id/messages', {'message': message.trim()});

  Future<List<Map<String, dynamic>>> getPromotions() =>
      _getList('/business/promotions');

  Future<void> savePromotion(Map<String, dynamic> body) async {
    await _postObject('/business/promotions/store', body);
  }

  Future<void> deletePromotion(String id) async {
    final token = await AuthService.getToken();
    await _api.delete('/business/promotions/delete/$id', bearerToken: token);
  }

  Future<List<Map<String, dynamic>>> getMeals() =>
      _getList('/restaurant/meals');

  Future<Map<String, dynamic>> saveMeal(Map<String, dynamic> body) =>
      _postObject('/restaurant/meals/save', body);

  Future<Map<String, dynamic>> syncMeals(List<Map<String, dynamic>> meals) =>
      _postObject('/restaurant/meals/sync', {'meals': meals});

  Future<void> deleteMeal(String id) async {
    final token = await AuthService.getToken();
    await _api.delete('/restaurant/meals/$id', bearerToken: token);
  }

  Future<List<Map<String, dynamic>>> getRestaurantTables() =>
      _getList('/restaurant/tables');

  Future<Map<String, dynamic>> saveRestaurantTable(Map<String, dynamic> body) =>
      _postObject('/restaurant/tables/save', body);

  Future<void> deleteRestaurantTable(String id) async {
    final token = await AuthService.getToken();
    await _api.delete('/restaurant/tables/$id', bearerToken: token);
  }

  Future<List<Map<String, dynamic>>> getHotelRooms() =>
      _getList('/hotel/rooms');

  Future<Map<String, dynamic>> saveRoom(Map<String, dynamic> body) =>
      _postObject('/hotel/rooms/save', body);

  Future<void> deleteRoom(String id) async {
    final token = await AuthService.getToken();
    await _api.delete('/hotel/rooms/$id', bearerToken: token);
  }

  Future<Map<String, dynamic>> _getObject(
    String path, {
    Map<String, dynamic>? query,
  }) async {
    final token = await AuthService.getToken();
    final response = await _api.get(
      path,
      bearerToken: token,
      queryParameters: query,
    );
    return ApiClient.unwrapObject(response);
  }

  Future<Map<String, dynamic>> _postObject(
    String path,
    Map<String, dynamic> body,
  ) async {
    final token = await AuthService.getToken();
    final response = await _api.post(path, bearerToken: token, body: body);
    final map = ApiClient.asMap(response);
    final data = map['data'];
    return data is Map ? data.cast<String, dynamic>() : map;
  }

  Future<List<Map<String, dynamic>>> _getList(String path) async {
    final token = await AuthService.getToken();
    final response = await _api.get(path, bearerToken: token);
    return ApiClient.unwrapList(
      response,
    ).map((item) => ApiClient.asMap(item)).toList(growable: false);
  }
}
