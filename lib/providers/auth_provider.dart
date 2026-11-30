import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:travel_guide/Services/api_client.dart';
import 'package:travel_guide/Services/auth_service.dart';
import 'package:travel_guide/Services/profile_service.dart';
import 'package:travel_guide/Services/business_service.dart';
import '../core/constants/api_constants.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider({ProfileService? profileService})
    : _profileService = profileService ?? ProfileService();

  final ProfileService _profileService;
  final BusinessService _businessService = BusinessService();

  String? _token;
  Map<String, dynamic>? _user;
  Map<String, dynamic>? _businessProfile;
  bool _isProfileLoading = false;
  bool _isUpdatingProfile = false;
  bool _isUpdatingAvatar = false;
  String? _profileError;

  String? get token => _token;
  Map<String, dynamic>? get user => _user;
  Map<String, dynamic>? get businessProfile => _businessProfile;
  bool get isLoggedIn => _token != null;
  bool get isProfileLoading => _isProfileLoading;
  bool get isUpdatingProfile => _isUpdatingProfile;
  bool get isUpdatingAvatar => _isUpdatingAvatar;
  String? get profileError => _profileError;

  static const String baseUrl = ApiConstants.baseUrl;

  Future<String?> login(String email, String password) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/login'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({'email': email, 'password': password}),
          )
          .timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);

      return await _handleAuthResponse(data, fallbackMessage: 'Login failed');
    } catch (e) {
      return 'Connection error. Is the server running?';
    }
  }

  Future<String?> register(String name, String email, String password) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/register'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({
              'name': name,
              'email': email,
              'password': password,
              'password_confirmation': password,
            }),
          )
          .timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);

      return await _handleAuthResponse(
        data,
        fallbackMessage: 'Registration failed',
      );
    } catch (e) {
      return 'Connection error. Is the server running?';
    }
  }

  Future<String?> registerBusiness({
    required String name,
    required String email,
    required String password,
    required String businessType,
    required String businessName,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/register/business'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({
              'name': name,
              'email': email,
              'password': password,
              'password_confirmation': password,
              'business_type': businessType,
              'business_name': businessName,
            }),
          )
          .timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);

      return await _handleAuthResponse(
        data,
        fallbackMessage: 'Business registration failed',
      );
    } catch (e) {
      return 'Connection error. Is the server running?';
    }
  }

  Future<String?> _handleAuthResponse(
    dynamic data, {
    required String fallbackMessage,
  }) async {
    if (data is! Map) {
      return fallbackMessage;
    }

    final responseData = data.cast<String, dynamic>();

    if (responseData['status'] == true) {
      final authResponse = ApiClient.parseAuthResponse(responseData);
      _token = authResponse.accessToken;
      _user = authResponse.user;
      _businessProfile = authResponse.profile;
      await AuthService.saveSessionFromLoginResponse(responseData);
      notifyListeners();

      final roleType = _user?['role_type']?.toString() ??
          (_businessProfile != null ? 'business' : 'tourist');

      if (roleType == 'tourist') {
        await _fetchProfile();
      } else {
        final businessData = await _businessService.getProfile();
        final profile =
            (businessData['profile'] as Map?)?.cast<String, dynamic>();
        final place =
            businessData[profile?['business_type'] == 'restaurant'
                ? 'restaurant'
                : 'hotel'];
        final placeMap = place is Map ? place.cast<String, dynamic>() : null;
        
        final rating = double.tryParse((placeMap?['rating'] ?? businessData['rating'] ?? 0).toString()) ?? 0.0;
        final reviewsCount = int.tryParse((businessData['total_reviews'] ?? 0).toString()) ?? 0;
        final placeId = placeMap?['id']?.toString() ?? businessData['place_id']?.toString() ?? '';
        final profileId = profile?['id']?.toString() ?? businessData['profile_id']?.toString() ?? '';

        _businessProfile = profile;
        _user = {
          ...?_user,
          ...?profile,
          'role_type': profile?['business_type']?.toString() ?? roleType,
          'business_type': profile?['business_type']?.toString() ?? roleType,
          'business_name': profile?['business_name']?.toString() ?? '',
          'destination_id': placeMap?['id'],
          'avatar': profile?['logo'] ?? placeMap?['image'] ?? '',
        };
        await AuthService.saveBusinessSession(
          token: authResponse.accessToken,
          tokenType: authResponse.tokenType,
          userId: int.tryParse(_user?['id']?.toString() ?? '') ?? 0,
          name: _user?['name']?.toString() ?? '',
          email: _user?['email']?.toString() ?? '',
          businessType: profile?['business_type']?.toString() ?? roleType,
          businessName: profile?['business_name']?.toString() ?? '',
          businessImage: _user?['avatar']?.toString() ?? '',
          placeId: placeId,
          profileId: profileId,
          rating: rating,
          totalReviews: reviewsCount,
          phone: profile?['phone_number']?.toString() ?? '',
        );
        notifyListeners();
      }
      return null;
    }

    final errors = responseData['errors'];
    if (errors is Map && errors.isNotEmpty) {
      final firstError = errors.values.first;
      if (firstError is List && firstError.isNotEmpty) {
        return firstError.first.toString();
      }
      return firstError.toString();
    }

    return responseData['message']?.toString() ?? fallbackMessage;
  }

  Future<void> _fetchProfile() async {
    try {
      final token = await _ensureToken();
      final profile = await _profileService.getProfile(token);
      await _applyProfile(profile);
    } catch (e) {
      debugPrint('AuthProvider._fetchProfile error: $e');
    }
  }

  Future<Map<String, dynamic>?> getProfile() async {
    final error = await refreshUserProfile(useUserProfileEndpoint: false);
    if (error != null) {
      return null;
    }

    return _user;
  }

  Future<String?> refreshUserProfile({
    bool useUserProfileEndpoint = true,
  }) async {
    _isProfileLoading = true;
    _profileError = null;
    notifyListeners();

    try {
      final token = await _ensureToken();
      final profile = useUserProfileEndpoint
          ? await _profileService.getUserProfile(token)
          : await _profileService.getProfile(token);
      await _applyProfile(profile);
      return null;
    } catch (e) {
      _profileError = _messageForError(e);
      return _profileError;
    } finally {
      _isProfileLoading = false;
      notifyListeners();
    }
  }

  Future<String?> updateProfile(Map<String, dynamic> profileData) async {
    _isUpdatingProfile = true;
    _profileError = null;
    notifyListeners();

    try {
      final token = await _ensureToken();
      await _profileService.updateProfile(token, profileData);
      await _applyProfile(profileData);
      return null;
    } catch (e) {
      _profileError = _messageForError(e);
      return _profileError;
    } finally {
      _isUpdatingProfile = false;
      notifyListeners();
    }
  }

  Future<String?> updateAvatar(XFile avatar) async {
    _isUpdatingAvatar = true;
    _profileError = null;
    notifyListeners();

    try {
      final token = await _ensureToken();
      final avatarUrl = await _profileService.updateAvatar(token, avatar);
      await _applyProfile({'avatar': avatarUrl});
      return null;
    } catch (e) {
      _profileError = _messageForError(e);
      return _profileError;
    } finally {
      _isUpdatingAvatar = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    final token = _token;
    await AuthService.logoutAndClear(token: token);
    _token = null;
    _user = null;
    _businessProfile = null;
    _profileError = null;
    _isProfileLoading = false;
    _isUpdatingProfile = false;
    _isUpdatingAvatar = false;
    notifyListeners();
  }

  Future<void> expireUserSession() async {
    await AuthService.clearSession();
    _token = null;
    _user = null;
    _businessProfile = null;
    _profileError = 'Your session expired. Please sign in again.';
    _isProfileLoading = false;
    _isUpdatingProfile = false;
    _isUpdatingAvatar = false;
    notifyListeners();
  }

  Future<String> _ensureToken() async {
    if (_token != null && _token!.isNotEmpty) {
      return _token!;
    }

    final session = await AuthService.getSessionData();
    final storedToken = session['token'] ?? '';
    if (storedToken.isEmpty) {
      throw const ApiException(message: 'Please log in to continue.');
    }

    _token = storedToken;
    _user ??= {
      'id': int.tryParse(session['user_id'] ?? '') ?? 0,
      'name': session['user_name'] ?? '',
      'email': session['user_email'] ?? '',
      'avatar': session['user_avatar'] ?? '',
      'phone': session['user_phone'] ?? '',
      'address': session['user_address'] ?? '',
      'bio': session['user_bio'] ?? '',
      'role_type': session['role_type'] ?? 'tourist',
    };
    return storedToken;
  }

  Future<void> _applyProfile(Map<String, dynamic> profile) async {
    _user = {...?_user, ...profile};
    await AuthService.updateCachedUserProfile(_user ?? profile);
    notifyListeners();
  }

  String _messageForError(Object error) {
    if (error is ApiException) {
      return error.message;
    }

    return 'Connection error. Is the server running?';
  }
}
