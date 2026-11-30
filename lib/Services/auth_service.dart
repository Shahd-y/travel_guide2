import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api_client.dart';

class AuthService {
  static const tokenKey = 'auth_token';
  static const tokenTypeKey = 'token_type';
  static const accountTypeKey = 'account_type';
  static const roleTypeKey = 'role_type';
  static const businessTypeKey = 'business_type';
  static const businessNameKey = 'business_name';
  static const businessImageKey = 'business_image';
  static const businessPlaceIdKey = 'business_place_id';
  static const businessProfileIdKey = 'business_profile_id';
  static const businessRatingKey = 'business_rating';
  static const businessReviewsKey = 'business_reviews';
  static const userIdKey = 'user_id';
  static const userNameKey = 'user_name';
  static const userEmailKey = 'user_email';
  static const userAvatarKey = 'user_avatar';
  static const userPhoneKey = 'user_phone';
  static const userAddressKey = 'user_address';
  static const userBioKey = 'user_bio';

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(tokenKey, token);
  }

  static Future<String> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(tokenKey) ?? '';
  }

  static Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(tokenKey);
  }

  static Map<String, String> authHeaders(String token) {
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  static Future<void> saveUserSession({
    required String token,
    required String name,
    required String email,
    String tokenType = 'Bearer',
    String roleType = 'tourist',
    String avatar = '',
    String phone = '',
    String address = '',
    String bio = '',
    int userId = 0,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(tokenKey, token);
    await prefs.setString(tokenTypeKey, tokenType);
    await prefs.setString(accountTypeKey, 'user');
    await prefs.setString(roleTypeKey, roleType);
    await prefs.setString(userNameKey, name);
    await prefs.setString(userEmailKey, email);
    await prefs.setString(userAvatarKey, avatar);
    await prefs.setString(userPhoneKey, phone);
    await prefs.setString(userAddressKey, address);
    await prefs.setString(userBioKey, bio);
    await prefs.setInt(userIdKey, userId);
  }

  static Future<void> saveBusinessSession({
    required String token,
    required String name,
    required String email,
    required String businessType,
    required String businessName,
    String businessImage = '',
    String placeId = '',
    String profileId = '',
    double rating = 0.0,
    int totalReviews = 0,
    String tokenType = 'Bearer',
    String roleType = 'business',
    String avatar = '',
    String phone = '',
    String address = '',
    String bio = '',
    int userId = 0,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(tokenKey, token);
    await prefs.setString(tokenTypeKey, tokenType);
    await prefs.setString(accountTypeKey, 'business');
    await prefs.setString(roleTypeKey, roleType);
    await prefs.setString(userNameKey, name);
    await prefs.setString(userEmailKey, email);
    await prefs.setString(userAvatarKey, avatar);
    await prefs.setString(userPhoneKey, phone);
    await prefs.setString(userAddressKey, address);
    await prefs.setString(userBioKey, bio);
    await prefs.setInt(userIdKey, userId);
    await prefs.setString(businessTypeKey, businessType);
    await prefs.setString(businessNameKey, businessName);
    await prefs.setString(businessImageKey, businessImage);
    await prefs.setString(businessPlaceIdKey, placeId);
    await prefs.setString(businessProfileIdKey, profileId);
    await prefs.setDouble(businessRatingKey, rating);
    await prefs.setInt(businessReviewsKey, totalReviews);
  }

  static Future<void> saveSessionFromLoginResponse(
    Map<String, dynamic> data,
  ) async {
    final authResponse = ApiClient.parseAuthResponse(data);
    final user = authResponse.user;
    final profile = authResponse.profile;

    final roleType =
        user['role_type']?.toString() ??
        (profile != null ? 'business' : 'tourist');
    final token = authResponse.accessToken;
    final tokenType = authResponse.tokenType;
    final userId = _parseInt(user['id']);
    final name = user['name']?.toString() ?? '';
    final email = user['email']?.toString() ?? '';
    final avatar = user['avatar']?.toString() ?? '';
    final phone = user['phone']?.toString() ?? '';
    final address = user['address']?.toString() ?? '';
    final bio = user['bio']?.toString() ?? '';

    if (roleType == 'tourist') {
      await saveUserSession(
        token: token,
        tokenType: tokenType,
        roleType: roleType,
        userId: userId,
        name: name,
        email: email,
        avatar: avatar,
        phone: phone,
        address: address,
        bio: bio,
      );
      return;
    }

    await saveBusinessSession(
      token: token,
      tokenType: tokenType,
      roleType: roleType,
      userId: userId,
      name: name,
      email: email,
      avatar: avatar,
      phone: phone,
      address: address,
      bio: bio,
      businessType: profile?['business_type']?.toString() ?? roleType,
      businessName:
          profile?['business_name']?.toString() ??
          user['business_name']?.toString() ??
          name,
      businessImage: avatar,
      profileId: profile?['id']?.toString() ?? '',
    );
  }

  static Future<String> getAccountType() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(accountTypeKey) ?? 'user';
  }

  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token.isNotEmpty;
  }

  static Future<Map<String, String>> getSessionData() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'token': prefs.getString(tokenKey) ?? '',
      'token_type': prefs.getString(tokenTypeKey) ?? 'Bearer',
      'account_type': prefs.getString(accountTypeKey) ?? 'user',
      'role_type': prefs.getString(roleTypeKey) ?? 'tourist',
      'user_id': (prefs.getInt(userIdKey) ?? 0).toString(),
      'user_name': prefs.getString(userNameKey) ?? '',
      'user_email': prefs.getString(userEmailKey) ?? '',
      'user_avatar': prefs.getString(userAvatarKey) ?? '',
      'user_phone': prefs.getString(userPhoneKey) ?? '',
      'user_address': prefs.getString(userAddressKey) ?? '',
      'user_bio': prefs.getString(userBioKey) ?? '',
      'business_type': prefs.getString(businessTypeKey) ?? 'hotel',
      'business_name': prefs.getString(businessNameKey) ?? '',
      'business_image': prefs.getString(businessImageKey) ?? '',
      'business_place_id': prefs.getString(businessPlaceIdKey) ?? '0',
      'business_profile_id': prefs.getString(businessProfileIdKey) ?? '0',
      'business_rating': (prefs.getDouble(businessRatingKey) ?? 0.0).toString(),
      'business_reviews': (prefs.getInt(businessReviewsKey) ?? 0).toString(),
    };
  }

  static Future<void> updateCachedUserProfile(
    Map<String, dynamic> profile,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    Future<void> setStringIfPresent(String key, dynamic value) async {
      if (value != null) {
        await prefs.setString(key, value.toString());
      }
    }

    await setStringIfPresent(userNameKey, profile['name']);
    await setStringIfPresent(userEmailKey, profile['email']);
    await setStringIfPresent(userAvatarKey, profile['avatar']);
    await setStringIfPresent(userPhoneKey, profile['phone']);
    await setStringIfPresent(userAddressKey, profile['address']);
    await setStringIfPresent(userBioKey, profile['bio']);
  }

  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(tokenKey);
    await prefs.remove(tokenTypeKey);
    await prefs.remove(accountTypeKey);
    await prefs.remove(roleTypeKey);
    await prefs.remove(userIdKey);
    await prefs.remove(userNameKey);
    await prefs.remove(userEmailKey);
    await prefs.remove(userAvatarKey);
    await prefs.remove(userPhoneKey);
    await prefs.remove(userAddressKey);
    await prefs.remove(userBioKey);
    await prefs.remove(businessTypeKey);
    await prefs.remove(businessNameKey);
    await prefs.remove(businessImageKey);
    await prefs.remove(businessPlaceIdKey);
    await prefs.remove(businessRatingKey);
    await prefs.remove(businessReviewsKey);
  }

  static Future<void> logoutFromApi({
    ApiClient? apiClient,
    String? token,
  }) async {
    final resolvedToken = token ?? await getToken();
    if (resolvedToken.isEmpty) {
      return;
    }

    await (apiClient ?? ApiClient()).post(
      '/logout',
      bearerToken: resolvedToken,
    );
  }

  static Future<void> logoutAndClear({
    ApiClient? apiClient,
    String? token,
  }) async {
    try {
      await logoutFromApi(apiClient: apiClient, token: token);
    } catch (error) {
      debugPrint('AuthService.logoutAndClear error: $error');
    } finally {
      await clearSession();
    }
  }

  static Future<void> logout(BuildContext context) async {
    await logoutAndClear();

    if (context.mounted) {
      Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
    }
  }

  static Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    final token = await getToken();
    if (token.isEmpty) {
      throw const ApiException(message: 'Please log in to change password.');
    }

    await ApiClient().post(
      '/user/change-password',
      bearerToken: token,
      body: {
        'current_password': currentPassword,
        'new_password': newPassword,
        'new_password_confirmation': confirmPassword,
      },
    );
  }

  static int _parseInt(dynamic value) {
    if (value is int) {
      return value;
    }

    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}
