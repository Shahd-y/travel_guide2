import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/favorites/favorite_actions.dart';
import 'package:travel_guide/l10n/generated/app_localizations.dart';
import '../models/place_model.dart';
import '../providers/favorites_provider.dart';
import '../providers/reviews_provider.dart';
import '../screens/Details/restaurant_details_page.dart';
import '../Services/place_service.dart';
import '../Services/api_client.dart';

class RestaurantsPage extends StatefulWidget {
  const RestaurantsPage({
    super.key,
    this.categoryId,
    this.categoryName,
    this.placeService,
  });

  final String? categoryId;
  final String? categoryName;
  final PlaceService? placeService;

  @override
  State<RestaurantsPage> createState() => _RestaurantsPageState();
}

class _RestaurantsPageState extends State<RestaurantsPage> {
  late final PlaceService _placeService;

  List<PlaceModel> _restaurants = const [];

  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _placeService = widget.placeService ?? PlaceService();
    _fetchRestaurants();
    scheduleFavoritesLoad(context);
  }

  Future<void> _fetchRestaurants() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final restaurants =
          widget.categoryId == null || widget.categoryId!.isEmpty
          ? await _placeService.getRestaurants()
          : (await _placeService.getPlacesByCategory(
              widget.categoryId!,
              categoryName: widget.categoryName ?? 'Restaurants',
            )).places;
      if (!mounted) return;
      setState(() => _restaurants = restaurants);
      unawaited(
        context.read<ReviewsProvider>().prefetchReviews(
          restaurants,
          fallbackPlaceType: 'restaurant',
        ),
      );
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
      appBar: AppBar(
        title: Text(l10n.restaurants),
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
              onPressed: _fetchRestaurants,
              icon: const Icon(Icons.refresh),
              label: const Text("Try Again"),
            ),
          ],
        ),
      );
    }

    if (_restaurants.isEmpty) {
      return Center(child: Text(AppLocalizations.of(context).noRestaurantsFound));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _restaurants.length,
      itemBuilder: (context, index) {
        final restaurant = _restaurants[index];
        return _buildRestaurantCard(restaurant, favoritesProvider);
      },
    );
  }

  Widget _buildRestaurantCard(
    PlaceModel restaurant,
    FavoritesProvider favoritesProvider,
  ) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => RestaurantDetailsPage(place: restaurant),
          ),
        );
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        elevation: 4,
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
                    restaurant.image,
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
                        color: favoritesProvider.isFavorite(restaurant.id)
                            ? Colors.red
                            : Colors.grey,
                      ),
                      onPressed: () =>
                          toggleFavoriteWithFeedback(context, restaurant),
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
                          restaurant.name,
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
                          restaurant.type,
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
                        restaurant.location,
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  //  عداد التعليقات
                  Consumer<ReviewsProvider>(
                    builder: (context, reviewsProvider, _) {
                      final count = reviewsProvider.reviewCount(restaurant.id);
                      return Row(
                        children: [
                          const Icon(
                            Icons.star,
                            color: Colors.deepOrangeAccent,
                            size: 18,
                          ),
                          const SizedBox(width: 4),
                          Text(restaurant.rating.toString()),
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
