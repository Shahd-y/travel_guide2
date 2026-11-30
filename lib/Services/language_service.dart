import 'api_client.dart';
import 'auth_service.dart';
import 'base_api_service.dart';

class LanguageService extends BaseApiService {
  LanguageService({super.apiClient});

  static const selectedLanguageCodeKey = 'selected_language';
  static const selectedLanguageIdKey = 'selected_language_id';
  static const cachedLanguagesKey = 'cached_languages';

  Future<List<LanguageOption>> getLanguages() async {
    try {
      final response = await apiClient.get('/languages');

      return ApiClient.asList(ApiClient.unwrapData(response))
          .map((item) => LanguageOption.fromJson(ApiClient.asMap(item)))
          .toList(growable: false);
    } catch (error) {
      logServiceError('getLanguages', error);
      rethrow;
    }
  }

  Future<LanguageUpdateResponse> updateLanguage(
    LanguageOption language, {
    String? bearerToken,
  }) async {
    try {
      final token = bearerToken ?? await AuthService.getToken();
      final response = await apiClient.post(
        '/user/update-language',
        bearerToken: token,
        body: {'language_id': language.id},
      );

      return LanguageUpdateResponse.fromJson(ApiClient.asMap(response));
    } catch (error) {
      logServiceError('updateLanguage', error);
      rethrow;
    }
  }
}

class LanguageOption {
  const LanguageOption({
    required this.id,
    required this.code,
    required this.name,
    required this.nativeName,
    this.flag,
    this.isActive = true,
  });

  final String id;
  final String code;
  final String name;
  final String nativeName;
  final String? flag;
  final bool isActive;

  factory LanguageOption.fromJson(Map<String, dynamic> json) {
    final name = json['name']?.toString() ?? '';

    return LanguageOption(
      id: json['id']?.toString() ?? '',
      code: json['code']?.toString() ?? '',
      name: name,
      nativeName:
          json['native_name']?.toString() ??
          json['nativeName']?.toString() ??
          name,
      flag: json['flag']?.toString(),
      isActive: _parseBool(json['is_active']) ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'name': name,
      'native_name': nativeName,
      if (flag != null) 'flag': flag,
      'is_active': isActive,
    };
  }

  static bool? _parseBool(dynamic value) {
    if (value == null) {
      return null;
    }

    if (value is bool) {
      return value;
    }

    if (value is num) {
      return value != 0;
    }

    final normalized = value.toString().toLowerCase();
    if (normalized == 'true' || normalized == '1') {
      return true;
    }
    if (normalized == 'false' || normalized == '0') {
      return false;
    }

    return null;
  }
}

class LanguageUpdateResponse {
  const LanguageUpdateResponse({
    required this.status,
    this.message,
    this.currentLanguage,
  });

  final bool status;
  final String? message;
  final String? currentLanguage;

  factory LanguageUpdateResponse.fromJson(Map<String, dynamic> json) {
    return LanguageUpdateResponse(
      status: LanguageOption._parseBool(json['status']) ?? true,
      message: json['message']?.toString(),
      currentLanguage: json['current_language']?.toString(),
    );
  }
}
