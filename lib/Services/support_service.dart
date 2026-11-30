import 'api_client.dart';
import 'auth_service.dart';
import 'base_api_service.dart';

class SupportService extends BaseApiService {
  SupportService({super.apiClient});

  Future<SupportContactResponse> sendContactRequest(
    SupportContactRequest request, {
    String? bearerToken,
  }) async {
    try {
      final token = bearerToken ?? await AuthService.getToken();
      final response = await apiClient.post(
        '/support/contact',
        bearerToken: token,
        body: request.toJson(),
      );

      return SupportContactResponse.fromJson(ApiClient.asMap(response));
    } catch (error) {
      logServiceError('sendContactRequest', error);
      rethrow;
    }
  }
}

class SupportContactRequest {
  const SupportContactRequest({
    required this.category,
    required this.subject,
    required this.message,
  });

  final String category;
  final String subject;
  final String message;

  Map<String, dynamic> toJson() {
    return {'category': category, 'subject': subject, 'message': message};
  }
}

class SupportContactResponse {
  const SupportContactResponse({required this.status, this.message});

  final bool status;
  final String? message;

  factory SupportContactResponse.fromJson(Map<String, dynamic> json) {
    return SupportContactResponse(
      status: _parseBool(json['status']) ?? true,
      message: json['message']?.toString(),
    );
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
