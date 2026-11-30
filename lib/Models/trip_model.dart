import '../core/json_value.dart';

class TripModel {
  final String id;
  final String name;
  final String location;
  final String startDate;
  final String endDate;
  final String status;
  final String image;

  TripModel({
    required this.id,
    required this.name,
    required this.location,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.image,
  });

  int get daysLeft {
    final start = DateTime.tryParse(startDate);
    if (start == null) return 0;
    final diff = start.difference(DateTime.now()).inDays;
    return diff >= 0 ? diff : 0;
  }

  factory TripModel.fromJson(Map<String, dynamic> json) {
    final destination = JsonValue.map(json['destination']);
    return TripModel(
      id: JsonValue.string(json['id']),
      name: JsonValue.string(json['name'], fallback: 'Trip'),
      location: JsonValue.string(
        json['location'] ?? destination?['name'],
      ),
      startDate: JsonValue.string(
        json['startDate'] ?? json['start_date'],
        fallback: DateTime.now().toIso8601String(),
      ),
      endDate: JsonValue.string(
        json['endDate'] ?? json['end_date'],
        fallback: DateTime.now().toIso8601String(),
      ),
      status: JsonValue.string(json['status'], fallback: 'Upcoming'),
      image: JsonValue.string(
        json['image'] ?? json['image_url'] ?? json['imgs'],
        fallback: 'https://picsum.photos/300/200',
      ),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'location': location,
    'startDate': startDate,
    'endDate': endDate,
    'status': status,
    'image': image,
  };
}
