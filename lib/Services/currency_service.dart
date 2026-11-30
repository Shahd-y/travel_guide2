import 'api_client.dart';
import 'auth_service.dart';
import 'base_api_service.dart';

class CurrencyService extends BaseApiService {
  CurrencyService({super.apiClient});

  static const selectedCurrencyCodeKey = 'selected_currency';
  static const selectedCurrencyIdKey = 'selected_currency_id';
  static const cachedCurrenciesKey = 'cached_currencies';

  Future<List<CurrencyOption>> getCurrencies() async {
    try {
      final response = await apiClient.get('/currencies');

      return ApiClient.asList(ApiClient.unwrapData(response))
          .map((item) => CurrencyOption.fromJson(ApiClient.asMap(item)))
          .toList(growable: false);
    } catch (error) {
      logServiceError('getCurrencies', error);
      rethrow;
    }
  }

  Future<CurrencyUpdateResponse> updateCurrency(
    CurrencyOption currency, {
    String? bearerToken,
    String? userId,
  }) async {
    try {
      final token = bearerToken ?? await AuthService.getToken();
      final resolvedUserId =
          userId ?? (await AuthService.getSessionData())['user_id'];
      final response = await apiClient.post(
        '/user/update-currency',
        bearerToken: token,
        body: {
          'currency_id': currency.id,
          if (resolvedUserId != null &&
              resolvedUserId.isNotEmpty &&
              resolvedUserId != '0')
            'user_id': resolvedUserId,
        },
      );

      return CurrencyUpdateResponse.fromJson(ApiClient.asMap(response));
    } catch (error) {
      logServiceError('updateCurrency', error);
      rethrow;
    }
  }
}

class CurrencyOption {
  const CurrencyOption({
    required this.id,
    required this.code,
    required this.name,
    required this.symbol,
    this.exchangeRate,
    this.isActive = true,
  });

  final String id;
  final String code;
  final String name;
  final String symbol;
  final double? exchangeRate;
  final bool isActive;

  factory CurrencyOption.fromJson(Map<String, dynamic> json) {
    return CurrencyOption(
      id: json['id']?.toString() ?? '',
      code: json['code']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      symbol: json['symbol']?.toString() ?? '',
      exchangeRate: _parseDouble(json['exchange_rate']),
      isActive: _parseBool(json['is_active']) ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'name': name,
      'symbol': symbol,
      if (exchangeRate != null) 'exchange_rate': exchangeRate,
      'is_active': isActive,
    };
  }

  static double? _parseDouble(dynamic value) {
    if (value == null) {
      return null;
    }

    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(value.toString());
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

class CurrencyUpdateResponse {
  const CurrencyUpdateResponse({required this.status, this.message});

  final bool status;
  final String? message;

  factory CurrencyUpdateResponse.fromJson(Map<String, dynamic> json) {
    return CurrencyUpdateResponse(
      status: CurrencyOption._parseBool(json['status']) ?? true,
      message: json['message']?.toString(),
    );
  }
}
