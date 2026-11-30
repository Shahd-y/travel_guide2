import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:travel_guide/l10n/generated/app_localizations.dart';
import '../core/favorites/favorite_actions.dart';
import '../providers/favorites_provider.dart';
import '../models/place_model.dart';
import '../screens/Details/hotel_details_page.dart';
import '../screens/Details/restaurant_details_page.dart';
import '../screens/Details/tour_details_page.dart';
import '../screens/Details/attraction_details_page.dart';
import '../screens/Home.dart';

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<FavoritesProvider>().fetchFavoritesFromAPI();
    });
  }

  void _navigateToDetails(BuildContext context, PlaceModel place) {
    Widget page;
    switch (place.type) {
      case "hotel":
        page = HotelDetailsPage(place: place);
        break;
      case "restaurant":
        page = RestaurantDetailsPage(place: place);
        break;
      case "tour":
        page = TourDetailsPage(place: place);
        break;
      case "attraction":
        page = AttractionDetailsPage(place: place);
        break;
      default:
        page = HotelDetailsPage(place: place);
    }
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FavoritesProvider>();

    return Scaffold(
      backgroundColor: Colors.grey[200],
      body: SafeArea(child: _buildBody(provider)),
    );
  }

  Widget _buildBody(FavoritesProvider provider) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.errorMessage != null && provider.favorites.isEmpty) {
      return _buildErrorState(provider.errorMessage!);
    }

    if (provider.favorites.isEmpty) {
      return _buildEmptyState();
    }

    return _buildFavoritesList(provider);
  }

  Widget _buildEmptyState() {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.favorite_border, size: 70, color: Colors.grey),
          const SizedBox(height: 15),
          Text(
            l10n.noFavoritesYet,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                l10n.startAddingPlaces,
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(width: 6),
              const Icon(Icons.favorite, color: Colors.red, size: 18),
            ],
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const Home(initialIndex: 0)),
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
            child: Text(l10n.explorePlaces),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String message) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.wifi_off_rounded, size: 60, color: Colors.grey),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () {
              context.read<FavoritesProvider>().fetchFavoritesFromAPI();
            },
            icon: const Icon(Icons.refresh),
            label: Text(l10n.tryAgain),
          ),
        ],
      ),
    );
  }

  Widget _buildFavoritesList(FavoritesProvider provider) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: provider.favorites.length,
      itemBuilder: (context, index) {
        final PlaceModel place = provider.favorites[index];
        return _buildFavoriteCard(place, provider);
      },
    );
  }

  Widget _buildFavoriteCard(PlaceModel place, FavoritesProvider provider) {
    return GestureDetector(
      onTap: () => _navigateToDetails(context, place),
      child: Card(
        margin: const EdgeInsets.only(bottom: 16),
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [_buildCardImage(place, provider), _buildCardInfo(place)],
        ),
      ),
    );
  }

  Widget _buildCardImage(PlaceModel place, FavoritesProvider provider) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
          child: Image.network(
            place.image,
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
            loadingBuilder: (_, child, progress) {
              if (progress == null) return child;
              return Container(
                height: 180,
                color: Colors.grey[200],
                child: const Center(
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              );
            },
          ),
        ),
        Positioned(
          top: 10,
          right: 10,
          child: CircleAvatar(
            backgroundColor: Colors.white,
            child: IconButton(
              icon: const Icon(Icons.favorite, color: Colors.red),
              onPressed: () => toggleFavoriteWithFeedback(context, place),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCardInfo(PlaceModel place) {
    Color typeColor;
    Color typeBgColor;

    switch (place.type) {
      case "hotel":
        typeColor = Colors.blue;
        typeBgColor = Colors.blue[50]!;
        break;
      case "restaurant":
        typeColor = Colors.green;
        typeBgColor = Colors.green[50]!;
        break;
      case "tour":
        typeColor = Colors.deepOrange;
        typeBgColor = Colors.deepOrange[50]!;
        break;
      case "attraction":
        typeColor = Colors.teal;
        typeBgColor = Colors.teal[50]!;
        break;
      default:
        typeColor = Colors.blue;
        typeBgColor = Colors.blue[50]!;
    }
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  place.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: typeBgColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _localizedTypeName(context, place.type),
                  style: TextStyle(fontSize: 12, color: typeColor),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.location_on, size: 16, color: Colors.grey),
              const SizedBox(width: 4),
              Text(place.location, style: const TextStyle(color: Colors.grey)),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.star, color: Colors.orange, size: 18),
              const SizedBox(width: 4),
              Text(place.rating.toString()),
            ],
          ),
        ],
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
