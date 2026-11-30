import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:travel_guide/Services/place_service.dart';
import 'package:travel_guide/l10n/generated/app_localizations.dart';
import 'package:travel_guide/models/place_model.dart';
import 'package:travel_guide/screens/Details/attraction_details_page.dart';
import 'package:travel_guide/screens/Details/hotel_details_page.dart';
import 'package:travel_guide/screens/Details/restaurant_details_page.dart';
import 'package:travel_guide/screens/Details/tour_details_page.dart';

class FullMapPage extends StatefulWidget {
  final List<MapPlaceModel> places;
  final LatLng? initialCenter;

  const FullMapPage({super.key, required this.places, this.initialCenter});

  @override
  State<FullMapPage> createState() => _FullMapPageState();
}

class _FullMapPageState extends State<FullMapPage> {
  late final MapController _mapController;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final visiblePlaces = widget.places
        .where((p) => p.latitude != null && p.longitude != null)
        .toList();

    final center = widget.initialCenter ??
        (visiblePlaces.isNotEmpty
            ? LatLng(visiblePlaces.first.latitude!, visiblePlaces.first.longitude!)
            : const LatLng(33.5138, 36.2765)); // Default to Damascus if empty

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.explorePlaces),
        backgroundColor: Colors.deepOrangeAccent,
        foregroundColor: Colors.white,
      ),
      body: FlutterMap(
        mapController: _mapController,
        options: MapOptions(
          initialCenter: center,
          initialZoom: 13,
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.travelguide.app',
          ),
          MarkerLayer(
            markers: visiblePlaces.map((place) {
              return Marker(
                point: LatLng(place.latitude!, place.longitude!),
                width: 60,
                height: 60,
                child: GestureDetector(
                  onTap: () => _showPlacePreview(context, place),
                  child: const Icon(
                    Icons.location_pin,
                    color: Colors.deepOrangeAccent,
                    size: 45,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  void _showPlacePreview(BuildContext context, MapPlaceModel mapPlace) {
    final l10n = AppLocalizations.of(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    mapPlace.image,
                    width: 100,
                    height: 100,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 100,
                      height: 100,
                      color: Colors.grey[300],
                      child: const Icon(Icons.broken_image),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        mapPlace.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.location_on, size: 14, color: Colors.grey),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              mapPlace.location,
                              style: const TextStyle(color: Colors.grey, fontSize: 13),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepOrangeAccent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  Navigator.pop(context);
                  _navigateToDetails(context, mapPlace);
                },
                child: Text(l10n.viewDetails),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToDetails(BuildContext context, MapPlaceModel mapPlace) {
    // Convert MapPlaceModel to PlaceModel
    final place = PlaceModel(
      id: mapPlace.id,
      placeId: mapPlace.placeId,
      name: mapPlace.name,
      location: mapPlace.location,
      image: mapPlace.image,
      rating: 0,
      type: _detectType(mapPlace),
      description: '',
      latitude: mapPlace.latitude,
      longitude: mapPlace.longitude,
    );

    final Widget page = switch (place.type) {
      'restaurant' => RestaurantDetailsPage(place: place),
      'attraction' => AttractionDetailsPage(place: place),
      'tour' => TourDetailsPage(place: place),
      _ => HotelDetailsPage(place: place),
    };

    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  String _detectType(MapPlaceModel place) {
    // This is a simple heuristic. In a real app, MapPlaceModel should have a 'type' field.
    // Assuming categoryId mapping from category_mapping.dart
    return switch (place.categoryId) {
      '1' => 'hotel',
      '2' => 'restaurant',
      '3' => 'attraction',
      '4' => 'tour',
      _ => 'hotel',
    };
  }
}
