import 'package:flutter/material.dart';
import 'package:travel_guide/l10n/generated/app_localizations.dart';
import 'package:travel_guide/models/place_model.dart';
import 'package:travel_guide/screens/Details/attraction_details_page.dart';
import 'package:travel_guide/screens/Details/hotel_details_page.dart';
import 'package:travel_guide/screens/Details/restaurant_details_page.dart';
import 'package:travel_guide/screens/Details/tour_details_page.dart';

import 'place_card.dart';

class PopularPlacesWidget extends StatelessWidget {
  const PopularPlacesWidget({
    super.key,
    required this.places,
    required this.isLoading,
    required this.errorMessage,
    required this.onRetry,
  });

  final List<PlaceModel> places;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            l10n.popularPlaces,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 15),
        if (isLoading)
          const SizedBox(
            height: 220,
            child: Center(child: CircularProgressIndicator()),
          )
        else if (errorMessage != null)
          SizedBox(
            height: 220,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.wifi_off_rounded, color: Colors.grey),
                  const SizedBox(height: 8),
                  Text(
                    errorMessage!,
                    style: const TextStyle(color: Colors.grey),
                  ),
                  TextButton.icon(
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh),
                    label: Text(l10n.tryAgain),
                  ),
                ],
              ),
            ),
          )
        else if (places.isEmpty)
          SizedBox(
            height: 220,
            child: Center(
              child: Text(
                l10n.noPopularPlacesYet,
                style: TextStyle(color: Colors.grey),
              ),
            ),
          )
        else
          SizedBox(
            height: 220,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: places.length,
              itemBuilder: (context, index) {
                final place = places[index];
                return PlaceCard(
                  name: place.name,
                  image: place.image,
                  isNetwork: true,
                  onTap: () => _navigateToDetails(context, place),
                );
              },
            ),
          ),
      ],
    );
  }

  void _navigateToDetails(BuildContext context, PlaceModel place) {
    final Widget page = switch (place.type) {
      'restaurant' => RestaurantDetailsPage(place: place),
      'attraction' => AttractionDetailsPage(place: place),
      'tour' => TourDetailsPage(place: place),
      'place' => HotelDetailsPage(place: place), // Use HotelDetailsPage as generic place viewer
      _ => HotelDetailsPage(place: place),
    };

    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }
}
