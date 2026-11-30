import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/favorites/favorite_actions.dart';
import 'package:travel_guide/l10n/generated/app_localizations.dart';
import '../models/place_model.dart';
import '../providers/favorites_provider.dart';
import '../providers/trip_provider.dart';
import '../Services/place_service.dart';
import '../Services/api_client.dart';
import '../widgets/new_trip_dialog.dart';
import 'Details/tour_details_page.dart';

class ToursPage extends StatefulWidget {
  const ToursPage({
    super.key,
    this.categoryId,
    this.categoryName,
    this.placeService,
  });

  final String? categoryId;
  final String? categoryName;
  final PlaceService? placeService;

  @override
  State<ToursPage> createState() => _ToursPageState();
}

class _ToursPageState extends State<ToursPage> {
  late final PlaceService _placeService;
  List<PlaceModel> _tours = const [];
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _placeService = widget.placeService ?? PlaceService();
    _fetchTours();
    scheduleFavoritesLoad(context);
  }

  Future<void> _fetchTours() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Tours are stored in their own table and are served by /tours;
      // /category/4 only searches the generic places table.
      final tours =
          widget.categoryId == null ||
              widget.categoryId!.isEmpty ||
              widget.categoryId == '4'
          ? await _placeService.getTours()
          : (await _placeService.getPlacesByCategory(
              widget.categoryId!,
              categoryName: widget.categoryName ?? 'Tours',
            )).places;
      if (!mounted) return;
      setState(() => _tours = tours);
    } catch (error) {
      if (!mounted) return;
      setState(() => _errorMessage = apiErrorMessage(error));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final favoritesProvider = Provider.of<FavoritesProvider>(context);
    final tripProvider = Provider.of<TripProvider>(context, listen: false);
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: Colors.grey[200],
      appBar: AppBar(
        title: Text(l10n.tours),
        backgroundColor: Colors.deepOrangeAccent,
        foregroundColor: Colors.white,
      ),
      body: _buildBody(favoritesProvider),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.deepOrangeAccent,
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
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Trip created successfully'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                },
          ),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildBody(FavoritesProvider favoritesProvider) {
    final l10n = AppLocalizations.of(context);
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.wifi_off_rounded, size: 60, color: Colors.grey),
            const SizedBox(height: 12),
            Text(_errorMessage!, style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _fetchTours,
              icon: const Icon(Icons.refresh),
              label: Text(l10n.tryAgain),
            ),
          ],
        ),
      );
    }

    if (_tours.isEmpty) {
      return Center(child: Text(AppLocalizations.of(context).noToursFound));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _tours.length,
      itemBuilder: (context, index) {
        final tour = _tours[index];
        final isFavorite = favoritesProvider.isFavorite(tour.id);

        return GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => TourDetailsPage(place: tour)),
          ),
          child: Card(
            margin: const EdgeInsets.only(bottom: 16),
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(15),
                      ),
                      child: Image.network(
                        tour.image,
                        height: 180,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Container(
                          height: 180,
                          color: Colors.grey[300],
                          child: const Icon(
                            Icons.broken_image,
                            size: 50,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 10,
                      right: 10,
                      child: CircleAvatar(
                        backgroundColor: Colors.white,
                        child: IconButton(
                          icon: Icon(
                            isFavorite ? Icons.favorite : Icons.favorite_border,
                            color: Colors.deepOrangeAccent,
                          ),
                          onPressed: () =>
                              toggleFavoriteWithFeedback(context, tour),
                        ),
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              tour.name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.deepOrange[50],
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              _localizedTypeName(context, tour.type),
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.deepOrangeAccent,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on,
                            size: 16,
                            color: Colors.grey,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            tour.location,
                            style: const TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(
                            Icons.star,
                            color: Colors.deepOrangeAccent,
                            size: 18,
                          ),
                          const SizedBox(width: 4),
                          Text(tour.rating.toString()),
                        ],
                      ),
                      if (tour.price != null) ...[
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(
                              Icons.confirmation_number_outlined,
                              color: Colors.deepOrangeAccent,
                              size: 18,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '\$${tour.price!.toStringAsFixed(2)} / person',
                              style: const TextStyle(
                                color: Colors.deepOrangeAccent,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _localizedTypeName(BuildContext context, String type) {
    final l10n = AppLocalizations.of(context);
    switch (type.toLowerCase()) {
      case "hotel":
        return l10n.hotel;
      case "restaurant":
        return l10n.restaurant;
      case "tour":
        return l10n.tours;
      case "attraction":
        return l10n.attractions;
      default:
        return type;
    }
  }
}
