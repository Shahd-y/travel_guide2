import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:travel_guide/Services/place_service.dart';
import 'package:travel_guide/l10n/generated/app_localizations.dart';
import 'package:provider/provider.dart';
import '../../core/favorites/favorite_actions.dart';
import '../../models/place_model.dart';
import '../../providers/favorites_provider.dart';
import '../../providers/reviews_provider.dart';

// import صفحتي الحجز والتعليقات

import '../booking/hotel_booking_page.dart';
import 'package:travel_guide/screens/hotel_reviews_page.dart';
import '../FullMapPage.dart';

class HotelDetailsPage extends StatefulWidget {
  final PlaceModel place;

  const HotelDetailsPage({super.key, required this.place});

  @override
  State<HotelDetailsPage> createState() => _HotelDetailsPageState();
}

class _HotelDetailsPageState extends State<HotelDetailsPage> {
  late PlaceModel _place;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _place = widget.place;
    _fetchDetails();
    scheduleFavoritesLoad(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ReviewsProvider>().ensureReviewsLoaded(
        widget.place.id,
        placeType: 'hotel',
      );
    });
  }

  Future<void> _fetchDetails() async {
    setState(() => _isLoading = true);
    try {
      final details = await PlaceService().getPlace(_place.id, type: 'hotel');
      if (mounted) {
        setState(() {
          _place = details;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final place = _place;
    final favoritesProvider = Provider.of<FavoritesProvider>(context);
    final isFav = favoritesProvider.isFavorite(place.id);
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // صورة الفندق / Hotel image
              Stack(
                children: [
                  Image.network(
                    place.image,
                    height: 250,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    // API_IMAGE: معالجة فشل تحميل الصورة من API
                    errorBuilder: (_, _, _) => Container(
                      height: 250,
                      color: Colors.grey[300],
                      child: const Icon(
                        Icons.broken_image,
                        size: 60,
                        color: Colors.grey,
                      ),
                    ),
                  ),

                  // زر الرجوع / Back button
                  Positioned(
                    top: 10,
                    left: 10,
                    child: CircleAvatar(
                      backgroundColor: Colors.white,
                      child: IconButton(
                        icon: const Icon(Icons.arrow_back),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                  ),
                ],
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
                            place.name,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: Icon(
                            isFav ? Icons.favorite : Icons.favorite_border,
                            color: Colors.red,
                          ),
                          onPressed: () {
                            // API_TOGGLE: toggleFavorite ترسل للـ API تلقائياً
                            toggleFavoriteWithFeedback(context, place);
                          },
                        ),
                      ],
                    ),

                    Row(
                      children: [
                        const Icon(
                          Icons.location_on,
                          size: 16,
                          color: Colors.grey,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          place.location,
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),

                    const SizedBox(
                      height: 10,
                    ), //  كان: عرض rating فقط بدون عدد التعليقات
                    // نفس النمط المستخدم بصفحة HotelsPage
                    Consumer<ReviewsProvider>(
                      builder: (context, reviewsProvider, _) {
                        final count = reviewsProvider.reviewCount(place.id);
                        return GestureDetector(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => HotelReviewsPage(
                                placeId: place.id,
                                placeName: place.name,
                              ),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.star, color: Colors.orange),
                              const SizedBox(width: 4),
                              Text(place.rating.toString()),
                              const SizedBox(width: 10),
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
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),

                    // عرض السعر إذا كان موجوداً في ال API
                    if (place.price != null) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Text(
                            '\$${place.price!.toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.deepOrangeAccent,
                            ),
                          ),
                          Text(
                            l10n.night,
                            style: TextStyle(color: Colors.grey, fontSize: 14),
                          ),
                        ],
                      ),
                    ],

                    const SizedBox(height: 20),

                    _buildMiniMap(l10n),

                    const SizedBox(height: 25),

                    const SizedBox(height: 8),

                    // API_DESCRIPTION: place.description يأتي من حقل 'description' في الـ API
                    Text(
                      place.description.isNotEmpty
                          ? place.description
                          : l10n.noDescriptionAvailable,
                      style: const TextStyle(color: Colors.grey, height: 1.5),
                    ),

                    const SizedBox(height: 20),

                    Text(
                      l10n.aboutThisHotel,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(
                      height: 25,
                    ), //  الآن: زرين جنب بعض -> Book Now + Reviews

                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      HotelBookingPage(place: place),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.deepOrangeAccent,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: Text(
                              l10n.bookNow,
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: OutlinedButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => HotelReviewsPage(
                                    placeId: place.id,
                                    placeName: place.name,
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(
                              Icons.rate_review_outlined,
                              color: Colors.deepOrangeAccent,
                              size: 18,
                            ),
                            label: Text(
                              l10n.reviews,
                              style: TextStyle(color: Colors.deepOrangeAccent),
                            ),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              side: const BorderSide(
                                color: Colors.deepOrangeAccent,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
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
      onTap: () {
        if (lat != null && lng != null) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => FullMapPage(
                places: [
                  MapPlaceModel(
                    id: _place.id,
                    name: _place.name,
                    location: _place.location,
                    image: _place.image,
                    categoryId: '1',
                    latitude: lat,
                    longitude: lng,
                  )
                ],
                initialCenter: LatLng(lat, lng),
              ),
            ),
          );
        }
      },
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
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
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
                      const Icon(
                        Icons.map_outlined,
                        color: Colors.grey,
                        size: 32,
                      ),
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
