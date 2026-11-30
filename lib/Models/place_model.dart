import '../core/category_mapping.dart';
import '../core/json_value.dart';

class PlaceModel {
  final String id;
  final String? placeId;
  final String name;
  final String location;
  final String image;
  final double rating;
  final String type;
  final String description;
  final double? price;
  final double? childPrice;
  final double? seniorPrice;
  final List<String> gallery;
  final double? latitude;
  final double? longitude;
  final String? mapUrl;
  final bool isPopular;
  final String? sourceTable;

  const PlaceModel({
    required this.id,
    this.placeId,
    required this.name,
    required this.location,
    required this.image,
    required this.rating,
    required this.type,
    required this.description,
    this.price,
    this.childPrice,
    this.seniorPrice,
    this.gallery = const [],
    this.latitude,
    this.longitude,
    this.mapUrl,
    this.isPopular = false,
    this.sourceTable,
  });

  factory PlaceModel.fromJson(Map<String, dynamic> json) {
    final gallery = JsonValue.stringList(
      json['gallery'] ?? json['images'] ?? json['photos'],
    );
    final mapCoordinates = json['map_coordinates'];
    final map = mapCoordinates is Map ? mapCoordinates : null;
    final image =
        _firstImage(json['image']) ??
        _firstImage(json['image_url']) ??
        _firstImage(json['imgs']) ??
        _firstImage(json['photo']) ??
        (gallery.isNotEmpty ? gallery.first : '');

    return PlaceModel(
      id: JsonValue.string(
        json['id'] ?? json['place_id'] ?? json['hotel_id'] ??
            json['restaurant_id'] ?? json['attraction_id'] ?? json['tour_id'],
      ),
      placeId: JsonValue.string(json['place_id']).isNotEmpty ? JsonValue.string(json['place_id']) : null,
      name: json['name']?.toString() ?? '',
      location:
          json['location']?.toString() ??
          json['address']?.toString() ??
          json['city']?.toString() ??
          '',
      image: image,
      rating:
          _parseDouble(json['rating']) ??
          _parseDouble(json['rating_avg']) ??
          _parseDouble(json['stars']) ??
          0,
      type: _parseType(json),
      description:
          json['description']?.toString() ??
          json['about']?.toString() ??
          json['overview']?.toString() ??
          '',
      price:
          _parseDouble(json['price']) ??
          _parseDouble(json['adult_price']) ??
          _parseDouble(json['cost_per_night']) ??
          _parseDouble(json['price_per_night']) ??
          _parseDouble(json['ticket_price']) ??
          _parseDouble(json['avg_price_per_person']) ??
          _parseDouble(json['display_price']),
      childPrice: _parseDouble(json['child_price']),
      seniorPrice: _parseDouble(json['senior_price']),
      gallery: gallery,
      latitude:
          _parseDouble(json['latitude']) ??
          _parseDouble(json['lat']) ??
          _parseDouble(map?['latitude']),
      longitude:
          _parseDouble(json['longitude']) ??
          _parseDouble(json['lng']) ??
          _parseDouble(json['long']) ??
          _parseDouble(map?['longitude']),
      mapUrl:
          json['google_maps_url']?.toString() ??
          map?['google_maps_url']?.toString(),
      isPopular: 
          json['is_popular'] == true || 
          json['is_popular'] == 1 || 
          json['is_popular']?.toString().toLowerCase() == 'true',
      sourceTable: json['source_table']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'location': location,
      'image': image,
      'rating': rating,
      'type': type,
      'description': description,
      if (price != null) 'price': price,
      if (gallery.isNotEmpty) 'gallery': gallery,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (mapUrl != null) 'google_maps_url': mapUrl,
      'is_popular': isPopular,
    };
  }

  bool get isHotel => type == 'hotel';
  bool get isRestaurant => type == 'restaurant';

  static double? _parseDouble(dynamic value) {
    if (value == null) {
      return null;
    }

    return JsonValue.decimal(value);
  }

  static String _parseType(Map<String, dynamic> json) {
    final directType = json['type']?.toString();
    if (directType != null && directType.isNotEmpty) {
      return normalizePlaceType(directType);
    }

    final category = json['category'];
    if (category is Map) {
      final categoryName = category['name']?.toString();
      if (categoryName != null && categoryName.isNotEmpty) {
        return normalizePlaceType(categoryName);
      }
    } else if (category is String && category.isNotEmpty) {
      return normalizePlaceType(category);
    }

    return normalizePlaceType(
      json['category_name']?.toString(),
      categoryId: json['category_id']?.toString(),
    );
  }

  static String? _firstImage(dynamic value) {
    final images = JsonValue.stringList(value);
    if (images.isNotEmpty) return images.first;
    final scalar = JsonValue.string(value);
    return scalar.isEmpty ? null : scalar;
  }
}
