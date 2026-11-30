import 'api_client.dart';
import 'base_api_service.dart';

class PromotionService extends BaseApiService {
  PromotionService({super.apiClient});

  Future<List<Map<String, dynamic>>> getActivePromotions() async {
    try {
      final response = await apiClient.get('/promotions');
      return ApiClient.unwrapList(response)
          .map((item) => ApiClient.asMap(item))
          .toList(growable: false);
    } catch (error) {
      logServiceError('getActivePromotions', error);
      rethrow;
    }
  }
}
