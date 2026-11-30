import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:travel_guide/l10n/generated/app_localizations.dart';

import '../../core/favorites/favorite_actions.dart';
import '../../models/place_model.dart';
import '../../providers/favorites_provider.dart';
import '../../Services/place_service.dart';

import '../../widgets/place_image_header.dart';
import '../map/attraction_map_page.dart';
import '../booking/attraction_booking_page.dart';

class AttractionDetailsPage extends StatefulWidget {
  final PlaceModel place;
  final PlaceService? placeService;

  const AttractionDetailsPage({
    super.key,
    required this.place,
    this.placeService,
  });

  @override
  State<AttractionDetailsPage> createState() => _AttractionDetailsPageState();
}

class _AttractionDetailsPageState extends State<AttractionDetailsPage> {
  late final PlaceService _placeService;
  late PlaceModel _place;
  bool _isLoadingDetails = false;
  String? _detailsError;

  @override
  void initState() {
    super.initState();
    _placeService = widget.placeService ?? PlaceService();
    _place = widget.place;
    _fetchAttractionDetails();
    scheduleFavoritesLoad(context);
  }

  Future<void> _fetchAttractionDetails() async {
    setState(() {
      _isLoadingDetails = true;
      _detailsError = null;
    });

    try {
      final place = await _placeService.getPlace(widget.place.id, type: 'attraction');
      if (!mounted) return;
      setState(() => _place = place);
    } catch (_) {
      if (!mounted) return;
      setState(() => _detailsError = 'Failed to refresh attraction details.');
    } finally {
      if (mounted) setState(() => _isLoadingDetails = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final favoritesProvider = Provider.of<FavoritesProvider>(context);
    final isFav = favoritesProvider.isFavorite(_place.id);
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PlaceImageHeader(
                imageUrl: _place.image,
                isFavorite: isFav,
                onBack: () => Navigator.pop(context),
                onFavoriteToggle: () =>
                    toggleFavoriteWithFeedback(context, _place),
              ),

              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            _place.name,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.teal[50],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            _place.type,
                            style: const TextStyle(
                              color: Colors.deepOrangeAccent,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    Row(
                      children: [
                        const Icon(
                          Icons.location_on,
                          size: 16,
                          color: Colors.grey,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _place.location,
                          style: const TextStyle(color: Colors.grey),
                        ),
                        const SizedBox(width: 16),
                        const Icon(
                          Icons.star,
                          color: Colors.deepOrangeAccent,
                          size: 16,
                        ),
                        const SizedBox(width: 4),
                        Text(_place.rating.toString()),
                      ],
                    ),

                    if (_isLoadingDetails) ...[
                      const SizedBox(height: 8),
                      const LinearProgressIndicator(minHeight: 2),
                    ] else if (_detailsError != null) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              _detailsError!,
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: _fetchAttractionDetails,
                            child: Text(l10n.retry),
                          ),
                        ],
                      ),
                    ],

                    if (_place.price != null) ...[
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Text(
                            '\$${_place.price!.toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.deepOrangeAccent,
                            ),
                          ),
                          Text(
                            l10n.ticket,
                            style: const TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ],

                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.teal[50],
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.access_time,
                            color: Colors.deepOrangeAccent,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            l10n.openTime,
                            style: const TextStyle(color: Colors.teal),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    Text(
                      l10n.aboutThisAttraction,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _place.description.isNotEmpty
                          ? _place.description
                          : l10n.noDescriptionAvailable,
                      style: const TextStyle(color: Colors.grey, height: 1.6),
                    ),

                    const SizedBox(height: 20),

                    _buildMiniMap(l10n),

                    const SizedBox(height: 30),

                    Row(
                      children: [
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.deepOrangeAccent,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => AttractionBookingPage(
                                  place: _place,
                                  ticketPrice: _place.price ?? 0.0,
                                ),
                              ),
                            ),
                            child: Text(
                              l10n.bookTicket,
                              style: const TextStyle(
                                fontSize: 16,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMiniMap(AppLocalizations l10n) {
    final lat = _place.latitude;
    final lng = _place.longitude;

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AttractionMapPage(place: _place),
        ),
      ),
      child: Container(
        height: 150,
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Stack(
            children: [
              if (lat != null && lng != null)
                FlutterMap(
                  options: MapOptions(
                    initialCenter: LatLng(lat, lng),
                    initialZoom: 13,
                    interactionOptions: const InteractionOptions(
                      flags: InteractiveFlag.none,
                    ),
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.travelguide.app',
                    ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: LatLng(lat, lng),
                          width: 40,
                          height: 40,
                          child: const Icon(
                            Icons.location_pin,
                            color: Colors.deepOrangeAccent,
                            size: 30,
                          ),
                        ),
                      ],
                    ),
                  ],
                )
              else
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.map_outlined, color: Colors.grey, size: 32),
                      const SizedBox(height: 8),
                      Text(
                        l10n.mapWillAppearHere,
                        style: const TextStyle(color: Colors.grey, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              // Fullscreen indicator
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.fullscreen,
                    color: Colors.deepOrangeAccent,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
