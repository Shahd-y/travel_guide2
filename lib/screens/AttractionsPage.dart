import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/favorites/favorite_actions.dart';
import 'package:travel_guide/l10n/generated/app_localizations.dart';
import '../models/place_model.dart';
import '../providers/favorites_provider.dart';
import '../Services/place_service.dart';
import '../Services/api_client.dart';

import 'Details/attraction_details_page.dart';

class AttractionsPage extends StatefulWidget {
  const AttractionsPage({
    super.key,
    this.categoryId,
    this.categoryName,
    this.placeService,
  });

  final String? categoryId;
  final String? categoryName;
  final PlaceService? placeService;

  @override
  State<AttractionsPage> createState() => _AttractionsPageState();
}

class _AttractionsPageState extends State<AttractionsPage> {
  late final PlaceService _placeService;

  List<PlaceModel> _attractions = const [];

  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _placeService = widget.placeService ?? PlaceService();
    _fetchAttractions();
    scheduleFavoritesLoad(context);
  }

  Future<void> _fetchAttractions() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final attractions =
          widget.categoryId == null || widget.categoryId!.isEmpty
          ? await _placeService.getAttractions()
          : (await _placeService.getPlacesByCategory(
              widget.categoryId!,
              categoryName: widget.categoryName ?? 'Attractions',
            )).places;
      if (!mounted) return;
      setState(() => _attractions = attractions);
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
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: Colors.grey[200],
      appBar: AppBar(
        title: Text(l10n.attractions),
        backgroundColor: Colors.deepOrangeAccent,
        foregroundColor: Colors.white,
      ),
      body: _buildBody(favoritesProvider),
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
              onPressed: _fetchAttractions,
              icon: const Icon(Icons.refresh),
              label: Text(l10n.tryAgain),
            ),
          ],
        ),
      );
    }

    if (_attractions.isEmpty) {
      return Center(child: Text(AppLocalizations.of(context).noAttractionsFound));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _attractions.length,
      itemBuilder: (context, index) {
        final attraction = _attractions[index];
        final isFavorite = favoritesProvider.isFavorite(attraction.id);
        return _buildCard(attraction, isFavorite, favoritesProvider);
      },
    );
  }

  Widget _buildCard(
    PlaceModel attraction,
    bool isFavorite,
    FavoritesProvider favoritesProvider,
  ) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AttractionDetailsPage(place: attraction),
        ),
      ),
      child: Card(
        margin: const EdgeInsets.only(bottom: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        elevation: 3,
        child: Stack(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(15),
              ),
              child: Image.network(
                attraction.image,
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
                      toggleFavoriteWithFeedback(context, attraction),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 140),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          attraction.name,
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
                          color: Colors.teal[50],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _localizedTypeName(context, attraction.type),
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.deepOrangeAccent,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on,
                        size: 16,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        attraction.location,
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.star,
                        color: Colors.deepOrangeAccent,
                        size: 18,
                      ),
                      const SizedBox(width: 4),
                      Text(attraction.rating.toString()),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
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
