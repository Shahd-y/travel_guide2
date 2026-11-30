import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:travel_guide/l10n/generated/app_localizations.dart';

import '../../core/favorites/favorite_actions.dart';
import '../../models/place_model.dart';
import '../../providers/favorites_provider.dart';
import '../../providers/trip_provider.dart';
import '../../Services/place_service.dart';
import '../../widgets/new_trip_dialog.dart';
import '../../widgets/place_image_header.dart';
import '../booking/tour_booking_page.dart';

class TourDetailsPage extends StatefulWidget {
  final PlaceModel place;
  final PlaceService? placeService;

  const TourDetailsPage({super.key, required this.place, this.placeService});

  @override
  State<TourDetailsPage> createState() => _TourDetailsPageState();
}

class _TourDetailsPageState extends State<TourDetailsPage> {
  late final PlaceService _placeService;
  late PlaceModel _place;
  bool _isLoadingDetails = false;
  String? _detailsError;

  @override
  void initState() {
    super.initState();
    _placeService = widget.placeService ?? PlaceService();
    _place = widget.place;
    _fetchTourDetails();
    scheduleFavoritesLoad(context);
  }

  Future<void> _fetchTourDetails() async {
    setState(() {
      _isLoadingDetails = true;
      _detailsError = null;
    });

    try {
      final place = await _placeService.getTour(widget.place.id);
      if (!mounted) return;
      setState(() => _place = place);
    } catch (_) {
      if (!mounted) return;
      setState(() => _detailsError = 'Failed to refresh tour details.');
    } finally {
      if (mounted) setState(() => _isLoadingDetails = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final favoritesProvider = Provider.of<FavoritesProvider>(context);
    final tripProvider = Provider.of<TripProvider>(context, listen: false);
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
                            color: Colors.deepOrange[50],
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
                        const Icon(Icons.star, color: Colors.orange, size: 16),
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
                            onPressed: _fetchTourDetails,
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
                            l10n.person,
                            style: const TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ],

                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      children: [
                        _statChip(
                          Icons.schedule,
                          "4 ${l10n.hours}",
                          Colors.deepOrangeAccent,
                        ),
                        _statChip(
                          Icons.group,
                          "Max 12",
                          Colors.deepOrangeAccent,
                        ),
                        _statChip(
                          Icons.language,
                          "English",
                          Colors.deepOrangeAccent,
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    Text(
                      l10n.aboutThisTour,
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

                    Text(
                      l10n.participants,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),

                    Row(
                      children: const [
                        CircleAvatar(child: Icon(Icons.person)),
                        SizedBox(width: 8),
                        CircleAvatar(child: Icon(Icons.person)),
                        SizedBox(width: 8),
                        CircleAvatar(
                          backgroundColor: Colors.deepOrangeAccent,
                          child: Text(
                            "+4",
                            style: TextStyle(color: Colors.white, fontSize: 12),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 30),

                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            icon: const Icon(
                              Icons.add,
                              color: Colors.deepOrangeAccent,
                            ),
                            label: Text(
                              l10n.addToTrip,
                              style: const TextStyle(
                                color: Colors.deepOrangeAccent,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(
                                color: Colors.deepOrangeAccent,
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () => showDialog(
                              context: context,
                              builder: (_) => NewTripDialog(
                                onCreate:
                                    (
                                      name,
                                      location, {
                                      image,
                                      required startDate,
                                      required endDate,
                                    }) async {
                                      await tripProvider.addTrip(
                                        name,
                                        location,
                                        image: image,
                                        startDate: startDate.toIso8601String(),
                                        endDate: endDate.toIso8601String(),
                                      );
                                    },
                              ),
                            ),
                          ),
                        ),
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
                                builder: (_) => TourBookingPage(place: _place),
                              ),
                            ),
                            child: Text(
                              l10n.bookTour,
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

  Widget _statChip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(fontSize: 12, color: color)),
        ],
      ),
    );
  }
}
