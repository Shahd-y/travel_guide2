import '../models/place_model.dart';
import '../core/category_mapping.dart';
import 'api_client.dart';
import 'base_api_service.dart';

class PlaceService extends BaseApiService {
  PlaceService({super.apiClient});

  Future<DiscoverResponse> discover() async {
    try {
      final response = await apiClient.get('/discover');
      final data = ApiClient.unwrapObject(response);
      return DiscoverResponse.fromJson(data);
    } catch (error) {
      logServiceError('discover', error);
      rethrow;
    }
  }

  Future<List<PlaceModel>> search(String query) async {
    try {
      final response = await apiClient.get(
        '/search',
        queryParameters: {'query': query},
      );
      return _parsePlaceList(response);
    } catch (error) {
      logServiceError('search', error);
      rethrow;
    }
  }

  Future<List<PlaceModel>> getHotels() async {
    try {
      final response = await apiClient.get('/hotels');
      return _parsePlaceList(response, categoryId: '1', type: 'hotel');
    } catch (error) {
      logServiceError('getHotels', error);
      rethrow;
    }
  }

  Future<List<PlaceModel>> getRestaurants() async {
    try {
      final response = await apiClient.get('/restaurants');
      return _parsePlaceList(response, categoryId: '2', type: 'restaurant');
    } catch (error) {
      logServiceError('getRestaurants', error);
      rethrow;
    }
  }

  Future<PlaceModel> getRestaurant(String id) async {
    try {
      final response = await apiClient.get('/restaurants/$id');
      return PlaceModel.fromJson(
        _withCategoryFallbacks(
          ApiClient.unwrapObject(response),
          categoryId: '2',
          type: 'restaurant',
        ),
      );
    } catch (error) {
      logServiceError('getRestaurant', error);
      rethrow;
    }
  }

  Future<List<PlaceModel>> getAttractions() async {
    try {
      final response = await apiClient.get('/attractions');
      return _parsePlaceList(response, categoryId: '3', type: 'attraction');
    } catch (error) {
      logServiceError('getAttractions', error);
      rethrow;
    }
  }

  Future<PlaceModel> getAttraction(String id) async {
    try {
      final response = await apiClient.get('/attraction-details/$id');
      return PlaceModel.fromJson(
        _withCategoryFallbacks(
          ApiClient.unwrapObject(response),
          categoryId: '3',
          type: 'attraction',
        ),
      );
    } catch (error) {
      logServiceError('getAttraction', error);
      rethrow;
    }
  }

  Future<List<PlaceModel>> getTours() async {
    try {
      final response = await apiClient.get('/tours');
      return _parsePlaceList(response, categoryId: '4', type: 'tour');
    } catch (error) {
      logServiceError('getTours', error);
      rethrow;
    }
  }

  Future<PlaceModel> getTour(String id) async {
    try {
      final response = await apiClient.get('/tours/$id');
      return PlaceModel.fromJson(
        _withCategoryFallbacks(
          ApiClient.unwrapObject(response),
          categoryId: '4',
          type: 'tour',
        ),
      );
    } catch (error) {
      logServiceError('getTour', error);
      rethrow;
    }
  }

  Future<List<PlaceModel>> searchPlaces({
    required String categoryId,
    required String name,
  }) async {
    try {
      final response = await apiClient.get(
        '/places/search',
        queryParameters: {'category_id': categoryId, 'name': name},
      );
      return _parsePlaceList(response);
    } catch (error) {
      logServiceError('searchPlaces', error);
      rethrow;
    }
  }

  Future<CategoryPlacesResponse> getPlacesByCategory(
    String categoryId, {
    String? categoryName,
  }) async {
    try {
      final response = await apiClient.get('/category/$categoryId');
      final map = ApiClient.asMap(response);
      return CategoryPlacesResponse.fromJson(
        map,
        categoryId: categoryId,
        categoryName: categoryName,
      );
    } catch (error) {
      logServiceError('getPlacesByCategory', error);
      rethrow;
    }
  }

  Future<PlaceModel> getPlace(
    String id, {
    String? type,
    String? bearerToken,
  }) async {
    try {
      final response = await apiClient.get(
        '/places/$id',
        bearerToken: bearerToken,
        queryParameters: {if (type != null) 'type': type},
      );
      return PlaceModel.fromJson(ApiClient.unwrapObject(response));
    } catch (error) {
      logServiceError('getPlace', error);
      rethrow;
    }
  }

  Future<List<MapPlaceModel>> getAllMapPlaces() async {
    try {
      final response = await apiClient.get('/map/all-places');
      return _parseMapPlaceList(response);
    } catch (error) {
      logServiceError('getAllMapPlaces', error);
      rethrow;
    }
  }

  Future<List<MapPlaceModel>> searchMapPlaces(String query) async {
    try {
      final response = await apiClient.get(
        '/map/search',
        queryParameters: {'query': query},
      );
      return _parseMapPlaceList(response);
    } catch (error) {
      logServiceError('searchMapPlaces', error);
      rethrow;
    }
  }

  List<PlaceModel> _parsePlaceList(
    dynamic response, {
    String? categoryId,
    String? type,
  }) {
    final fallbackType = normalizePlaceType(type, categoryId: categoryId);
    return ApiClient.unwrapList(response)
        .map(
          (item) => PlaceModel.fromJson(
            _withCategoryFallbacks(
              ApiClient.asMap(item),
              categoryId: categoryId,
              type: fallbackType,
            ),
          ),
        )
        .toList(growable: false);
  }

  List<MapPlaceModel> _parseMapPlaceList(dynamic response) {
    return ApiClient.unwrapList(response)
        .map((item) => MapPlaceModel.fromJson(ApiClient.asMap(item)))
        .toList(growable: false);
  }
}

class DiscoverResponse {
  const DiscoverResponse({
    required this.categories,
    required this.popularPlaces,
  });

  final List<PlaceCategoryModel> categories;
  final List<PlaceModel> popularPlaces;

  factory DiscoverResponse.fromJson(Map<String, dynamic> json) {
    return DiscoverResponse(
      categories: _asList(json['categories'])
          .map((item) => PlaceCategoryModel.fromJson(ApiClient.asMap(item)))
          .toList(growable: false),
      popularPlaces: _asList(json['popular_places'])
          .map((item) => PlaceModel.fromJson(ApiClient.asMap(item)))
          .toList(growable: false),
    );
  }
}

class CategoryPlacesResponse {
  const CategoryPlacesResponse({required this.count, required this.places});

  final int count;
  final List<PlaceModel> places;

  factory CategoryPlacesResponse.fromJson(
    Map<String, dynamic> json, {
    String? categoryId,
    String? categoryName,
  }) {
    final placesData = _extractPlacesList(json);
    final fallbackType = normalizePlaceType(
      categoryName,
      categoryId: categoryId,
    );
    final places = placesData
        .map(
          (item) => PlaceModel.fromJson(
            _withCategoryFallbacks(
              ApiClient.asMap(item),
              categoryId: categoryId,
              type: fallbackType,
            ),
          ),
        )
        .toList(growable: false);

    return CategoryPlacesResponse(
      count: _parseInt(_extractCount(json)) ?? places.length,
      places: places,
    );
  }
}

class PlaceCategoryModel {
  const PlaceCategoryModel({
    required this.id,
    required this.name,
    this.icon,
    this.image,
  });

  final String id;
  final String name;
  final String? icon;
  final String? image;

  factory PlaceCategoryModel.fromJson(Map<String, dynamic> json) {
    return PlaceCategoryModel(
      id: backendCategoryIdFor(
        id: json['id']?.toString(),
        name: json['name']?.toString(),
      ),
      name: json['name']?.toString() ?? '',
      icon: json['icon']?.toString(),
      image: json['image']?.toString(),
    );
  }
}

class MapPlaceModel {
  const MapPlaceModel({
    required this.id,
    required this.name,
    required this.location,
    required this.image,
    required this.categoryId,
    this.placeId,
    this.latitude,
    this.longitude,
  });

  final String id;
  final String? placeId;
  final String name;
  final String location;
  final String image;
  final String categoryId;
  final double? latitude;
  final double? longitude;

  factory MapPlaceModel.fromJson(Map<String, dynamic> json) {
    return MapPlaceModel(
      id: json['id'].toString(),
      placeId: json['place_id']?.toString(),
      name: json['name']?.toString() ?? '',
      location:
          json['location']?.toString() ??
          json['address']?.toString() ??
          json['city']?.toString() ??
          '',
      image: json['image']?.toString() ?? '',
      categoryId: json['category_id']?.toString() ?? '',
      latitude:
          _parseDouble(json['lat']) ??
          _parseDouble(json['latitude']),
      longitude:
          _parseDouble(json['long']) ??
          _parseDouble(json['longitude']) ??
          _parseDouble(json['lng']) ??
          _parseDouble(json['lon']),
    );
  }

  PlaceModel toPlaceModel() {
    return PlaceModel(
      id: id,
      placeId: placeId,
      name: name,
      location: location,
      image: image,
      rating: 0,
      type: 'hotel',
      description: '',
    );
  }
}

List<dynamic> _asList(dynamic value) {
  if (value is List) {
    return value;
  }

  return const [];
}

List<dynamic> _extractPlacesList(Map<String, dynamic> json) {
  final candidates = <dynamic>[
    json['data'],
    json['places'],
    json['hotels'],
    json['restaurants'],
    json['attractions'],
    json['tours'],
  ];

  final data = json['data'];
  if (data is Map) {
    final dataMap = data.cast<String, dynamic>();
    candidates.addAll([
      dataMap['data'],
      dataMap['places'],
      dataMap['hotels'],
      dataMap['restaurants'],
      dataMap['attractions'],
      dataMap['tours'],
    ]);
  }

  for (final candidate in candidates) {
    if (candidate is List) {
      return candidate;
    }
  }

  return const [];
}

Object? _extractCount(Map<String, dynamic> json) {
  final data = json['data'];
  if (data is Map) {
    final dataMap = data.cast<String, dynamic>();
    return dataMap['count'] ?? dataMap['total'];
  }

  return json['count'] ?? json['total'];
}

Map<String, dynamic> _withCategoryFallbacks(
  Map<String, dynamic> json, {
  String? categoryId,
  required String type,
}) {
  return {
    ...json,
    if ((json['category_id']?.toString().trim().isEmpty ?? true) &&
        categoryId != null &&
        categoryId.trim().isNotEmpty)
      'category_id': categoryId,
    if ((json['type']?.toString().trim().isEmpty ?? true)) 'type': type,
  };
}

int? _parseInt(dynamic value) {
  if (value == null) {
    return null;
  }

  if (value is int) {
    return value;
  }

  return int.tryParse(value.toString());
}

double? _parseDouble(dynamic value) {
  if (value == null) {
    return null;
  }

  if (value is num) {
    return value.toDouble();
  }

  return double.tryParse(value.toString());
}
