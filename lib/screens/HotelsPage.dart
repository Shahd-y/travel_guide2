import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/favorites/favorite_actions.dart';
import 'package:travel_guide/l10n/generated/app_localizations.dart';
import '../models/place_model.dart';
import '../providers/favorites_provider.dart';
import '../providers/reviews_provider.dart';
import '../screens/Details/hotel_details_page.dart';
import '../Services/place_service.dart';
import '../Services/api_client.dart';

class HotelsPage extends StatefulWidget {
  const HotelsPage({
    super.key,
    this.categoryId,
    this.categoryName,
    this.placeService,
  });

  final String? categoryId;
  final String? categoryName;
  final PlaceService? placeService;

  @override
  State<HotelsPage> createState() => _HotelsPageState();
}

class _HotelsPageState extends State<HotelsPage> {
  late final PlaceService _placeService;
  List<PlaceModel> _hotels = const [];

  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _placeService = widget.placeService ?? PlaceService();
    _fetchHotels();
    scheduleFavoritesLoad(context);
  }

  //  Data Fetching

  Future<void> _fetchHotels() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final hotels = widget.categoryId == null || widget.categoryId!.isEmpty
          ? await _placeService.getHotels()
          : (await _placeService.getPlacesByCategory(
              widget.categoryId!,
              categoryName: widget.categoryName ?? 'Hotels',
            )).places;
      if (!mounted) return;
      setState(() => _hotels = hotels);
      unawaited(
        context.read<ReviewsProvider>().prefetchReviews(
          hotels,
          fallbackPlaceType: 'hotel',
        ),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _errorMessage = apiErrorMessage(error));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  //  Build

  @override
  Widget build(BuildContext context) {
    final favoritesProvider = Provider.of<FavoritesProvider>(context);
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.hotels),
        backgroundColor: Colors.deepOrangeAccent,
      ),
      backgroundColor: Colors.grey[200],
      body: _buildBody(favoritesProvider),
    );
  }

  Widget _buildBody(FavoritesProvider favoritesProvider) {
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
              onPressed: _fetchHotels,
              icon: const Icon(Icons.refresh),
              label: const Text("Try Again"),
            ),
          ],
        ),
      );
    }

    if (_hotels.isEmpty) {
      return Center(child: Text(AppLocalizations.of(context).noHotelsFound));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _hotels.length,
      itemBuilder: (context, index) {
        final hotel = _hotels[index];
        return _buildHotelCard(hotel, favoritesProvider);
      },
    );
  }

  //  Hotel Card

  Widget _buildHotelCard(
    PlaceModel hotel,
    FavoritesProvider favoritesProvider,
  ) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            //  نمرر hotelId حتى تعرف صفحة التفاصيل أي فندق تعرض تعليقاته
            builder: (_) => HotelDetailsPage(place: hotel),
          ),
        );
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        elevation: 4,
        child: Stack(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(15),
              ),
              child: Image.network(
                hotel.image,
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
                    Icons.favorite,
                    color: favoritesProvider.isFavorite(hotel.id)
                        ? Colors.red
                        : Colors.grey,
                  ),
                  onPressed: () => toggleFavoriteWithFeedback(context, hotel),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 180 - 30),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          hotel.name,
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
                          color: Colors.blue[50],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          hotel.type,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.blue,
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
                        hotel.location,
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  //  عرض عدد التعليقات بجانب التقييم
                  Consumer<ReviewsProvider>(
                    builder: (context, reviewsProvider, _) {
                      final count = reviewsProvider.reviewCount(hotel.id);
                      return Row(
                        children: [
                          const Icon(
                            Icons.star,
                            color: Colors.deepOrangeAccent,
                            size: 18,
                          ),
                          const SizedBox(width: 4),
                          Text(hotel.rating.toString()),
                          const SizedBox(width: 12),
                          const Icon(
                            Icons.rate_review_outlined,
                            size: 16,
                            color: Colors.grey,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '$count ${count == 1 ? 'review' : 'reviews'}',
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
