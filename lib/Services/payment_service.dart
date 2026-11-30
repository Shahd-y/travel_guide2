import 'api_client.dart';
import 'auth_service.dart';
import 'base_api_service.dart';

class PaymentService extends BaseApiService {
  PaymentService({super.apiClient});

  Future<PaymentResponse> processPayment(
    PaymentRequest request, {
    String? bearerToken,
  }) async {
    try {
      final token = bearerToken ?? await AuthService.getToken();
      final response = await apiClient.post(
        '/process-payment',
        bearerToken: token,
        body: request.toJson(),
      );

      return PaymentResponse.fromJson(ApiClient.asMap(response));
    } catch (error) {
      logServiceError('processPayment', error);
      rethrow;
    }
  }
}

class PaymentRequest {
  const PaymentRequest({
    required this.bookingId,
    required this.bookingType,
    required this.amount,
    required this.paymentMethod,
    this.currency = 'USD',
    this.cardNumber,
    this.cardHolderName,
    this.expiryDate,
    this.cvv,
  });

  final String bookingId;
  final String bookingType;
  final double amount;
  final String paymentMethod;
  final String currency;
  final String? cardNumber;
  final String? cardHolderName;
  final String? expiryDate;
  final String? cvv;

  Map<String, dynamic> toJson() {
    return {
      'booking_id': bookingId,
      'booking_type': bookingType,
      'amount': amount,
      'currency': currency,
      'payment_method': paymentMethod,
      if (_isCardPayment) ...{
        'card_number': cardNumber?.replaceAll(' ', '') ?? '',
        'card_holder_name': cardHolderName ?? '',
        'expiry_date': expiryDate ?? '',
        'cvv': cvv ?? '',
      },
    };
  }

  bool get _isCardPayment =>
      paymentMethod == 'credit_card' || paymentMethod == 'debit_card';
}

class PaymentResponse {
  const PaymentResponse({
    required this.transactionId,
    required this.status,
    this.paymentId,
    this.message,
  });

  final String transactionId;
  final String status;
  final String? paymentId;
  final String? message;

  factory PaymentResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    final dataMap = data is Map ? data.cast<String, dynamic>() : json;

    return PaymentResponse(
      paymentId: dataMap['id']?.toString(),
      transactionId:
          dataMap['transaction_id']?.toString() ??
          json['transaction_id']?.toString() ??
          '',
      status: dataMap['status']?.toString() ?? json['status']?.toString() ?? '',
      message: json['message']?.toString(),
    );
  }
}
