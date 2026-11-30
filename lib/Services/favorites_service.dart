import '../models/place_model.dart';
import 'api_client.dart';
import 'auth_service.dart';
import 'base_api_service.dart';

class FavoritesService extends BaseApiService {
  FavoritesService({super.apiClient});

  Future<List<PlaceModel>> getFavorites({
    String? bearerToken,
    String? userId,
  }) async {
    try {
      final token = bearerToken ?? await AuthService.getToken();
      final resolvedUserId =
          userId ?? (await AuthService.getSessionData())['user_id'];
      final response = await apiClient.get(
        '/my-favorites',
        bearerToken: token,
        queryParameters: {
          if (resolvedUserId != null &&
              resolvedUserId.isNotEmpty &&
              resolvedUserId != '0')
            'user_id': resolvedUserId,
        },
      );

      return _parseFavorites(response);
    } catch (error) {
      logServiceError('getFavorites', error);
      rethrow;
    }
  }

  Future<FavoriteToggleResponse> toggleFavorite(
    PlaceModel place, {
    String? bearerToken,
  }) async {
    try {
      final token = bearerToken ?? await AuthService.getToken();
      final response = await apiClient.post(
        '/toggleFavorite',
        bearerToken: token,
        body: _togglePayload(place),
      );

      return FavoriteToggleResponse.fromJson(ApiClient.asMap(response));
    } catch (error) {
      logServiceError('toggleFavorite', error);
      rethrow;
    }
  }

  List<PlaceModel> _parseFavorites(dynamic response) {
    return ApiClient.unwrapList(response)
        .map((item) => _placeFromFavorite(ApiClient.asMap(item)))
        .whereType<PlaceModel>()
        .toList(growable: false);
  }

  PlaceModel? _placeFromFavorite(Map<String, dynamic> json) {
    final nested = <_FavoriteRelation>[
      const _FavoriteRelation(key: 'hotel', type: 'hotel', idKey: 'hotel_id'),
      const _FavoriteRelation(
        key: 'restaurant',
        type: 'restaurant',
        idKey: 'restaurant_id',
      ),
      const _FavoriteRelation(
        key: 'attraction',
        type: 'attraction',
        idKey: 'attraction_id',
      ),
      const _FavoriteRelation(key: 'place', type: 'place', idKey: 'place_id'),
      const _FavoriteRelation(key: 'car', type: 'car', idKey: 'car_id'),
      const _FavoriteRelation(key: 'tour', type: 'tour', idKey: 'tour_id'),
    ];

    for (final relation in nested) {
      final value = json[relation.key];
      if (value is Map) {
        return PlaceModel.fromJson({
          ...value.cast<String, dynamic>(),
          'id': value['id'] ?? json[relation.idKey],
          'type': relation.type,
        });
      }
    }

    return null;
  }

  Map<String, dynamic> _togglePayload(PlaceModel place) {
    final payload = <String, dynamic>{
      'place_id': place.id,
    };

    switch (place.type) {
      case 'hotel':
        payload['hotel_id'] = place.id;
        break;
      case 'restaurant':
        payload['restaurant_id'] = place.id;
        break;
      case 'attraction':
        payload['attraction_id'] = place.id;
        break;
      case 'car':
        payload['car_id'] = place.id;
        break;
      case 'tour':
        payload['tour_id'] = place.id;
        break;
    }

    return payload;
  }
}

class FavoriteToggleResponse {
  const FavoriteToggleResponse({
    required this.isFavorite,
    this.status,
    this.message,
  });

  final bool isFavorite;
  final dynamic status;
  final String? message;

  factory FavoriteToggleResponse.fromJson(Map<String, dynamic> json) {
    return FavoriteToggleResponse(
      isFavorite: json['is_favorite'] == true,
      status: json['status'],
      message: json['message']?.toString(),
    );
  }
}

class _FavoriteRelation {
  const _FavoriteRelation({
    required this.key,
    required this.type,
    required this.idKey,
  });

  final String key;
  final String type;
  final String idKey;
}
