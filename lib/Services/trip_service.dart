import '../models/trip_model.dart';
import '../core/constants/api_constants.dart';
import 'base_api_service.dart';
import 'auth_service.dart';

class TripService extends BaseApiService {
  TripService({super.apiClient});

  static final TripService _default = TripService();

  static Future<List<TripModel>> fetchTrips() async {
    return _default._fetchTrips();
  }

  Future<List<TripModel>> _fetchTrips() async {
    try {
      final token = await AuthService.getToken();
      return await getList(
        ApiConstants.trips,
        TripModel.fromJson,
        bearerToken: token,
      );
    } catch (e) {
      logServiceError('fetchTrips', e);
      rethrow;
    }
  }

  static Future<TripModel> createTrip(
    String name,
    String location, {
    String? image,
    required String startDate,
    required String endDate,
  }) async {
    return _default._createTrip(
      name,
      location,
      image: image,
      startDate: startDate,
      endDate: endDate,
    );
  }

  Future<TripModel> _createTrip(
    String name,
    String location, {
    String? image,
    required String startDate,
    required String endDate,
  }) async {
    try {
      final body = TripCreateRequest(
        name: name,
        location: location,
        image: image,
        startDate: startDate,
        endDate: endDate,
      ).toJson();

      final token = await AuthService.getToken();
      return await postObject(
        ApiConstants.trips,
        body,
        TripModel.fromJson,
        bearerToken: token,
      );
    } catch (e) {
      logServiceError('createTrip', e);
      rethrow;
    }
  }

  static Future<void> deleteTrip(String id) async {
    return _default._deleteTrip(id);
  }

  Future<void> _deleteTrip(String id) async {
    try {
      final token = await AuthService.getToken();
      await deleteResource(
        '${ApiConstants.trips}/$id',
        bearerToken: token,
      );
    } catch (e) {
      logServiceError('deleteTrip', e);
      rethrow;
    }
  }

  static Future<TripModel> updateTrip(
    String id, {
    String? name,
    String? location,
    String? image,
    String? status,
  }) async {
    return _default._updateTrip(
      id,
      name: name,
      location: location,
      image: image,
      status: status,
    );
  }

  Future<TripModel> _updateTrip(
    String id, {
    String? name,
    String? location,
    String? image,
    String? status,
  }) async {
    try {
      final body = TripUpdateRequest(
        name: name,
        location: location,
        image: image,
        status: status,
      ).toJson();

      final token = await AuthService.getToken();
      return await putObject(
        '${ApiConstants.trips}/$id',
        body,
        TripModel.fromJson,
        bearerToken: token,
      );
    } catch (e) {
      logServiceError('updateTrip', e);
      rethrow;
    }
  }
}

class TripCreateRequest {
  const TripCreateRequest({
    required this.name,
    required this.location,
    required this.startDate,
    required this.endDate,
    this.image,
  });

  final String name;
  final String location;
  final String startDate;
  final String endDate;
  final String? image;

  Map<String, dynamic> toJson() => {
    'name': name.trim(),
    'location': location.trim(),
    'image': image?.trim().isNotEmpty == true
        ? image!.trim()
        : 'https://picsum.photos/300/200',
    'startDate': startDate,
    'endDate': endDate,
  };
}

class TripUpdateRequest {
  const TripUpdateRequest({this.name, this.location, this.image, this.status});

  final String? name;
  final String? location;
  final String? image;
  final String? status;

  Map<String, dynamic> toJson() => {
    if (name != null) 'name': name!.trim(),
    if (location != null) 'location': location!.trim(),
    if (image != null) 'image': image!.trim(),
    if (status != null) 'status': status!.trim(),
  };
}
