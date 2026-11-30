import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../core/favorites/favorite_actions.dart';
import '../../models/place_model.dart';
import '../../providers/favorites_provider.dart';
import '../../providers/reviews_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/notification_provider.dart';
import '../../Services/place_service.dart';
import '../../screens/booking/restaurant_reservation_page.dart';
import '../../screens/FullMapPage.dart';

class RestaurantDetailsPage extends StatefulWidget {
  final PlaceModel place;
  final PlaceService? placeService;

  const RestaurantDetailsPage({
    super.key,
    required this.place,
    this.placeService,
  });

  @override
  State<RestaurantDetailsPage> createState() => _RestaurantDetailsPageState();
}

class _RestaurantDetailsPageState extends State<RestaurantDetailsPage> {
  late final PlaceService _placeService;
  late PlaceModel _place;
  bool _isLoadingDetails = false;
  String? _detailsError;

  //  Review Form State
  int _selectedRating = 0;
  bool _showReviewForm = false;
  final _commentController = TextEditingController();
  final _nameController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _placeService = widget.placeService ?? PlaceService();
    _place = widget.place;
    _fetchRestaurantDetails();
    scheduleFavoritesLoad(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      
      // Pre-fill user name for review
      final authUser = context.read<AuthProvider>().user;
      if (authUser != null) {
        final name = authUser['name']?.toString() ?? '';
        if (name.isNotEmpty) {
          _nameController.text = name;
        }
      }

      context.read<ReviewsProvider>().ensureReviewsLoaded(
        _place.id,
        placeType: _place.type,
      );
    });
  }

  @override
  void dispose() {
    _commentController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _fetchRestaurantDetails() async {
    setState(() {
      _isLoadingDetails = true;
      _detailsError = null;
    });

    try {
      final place = await _placeService.getPlace(widget.place.id, type: 'restaurant');
      if (!mounted) return;
      setState(() => _place = place);
    } catch (_) {
      if (!mounted) return;
      setState(() => _detailsError = 'Failed to refresh restaurant details.');
    } finally {
      if (mounted) setState(() => _isLoadingDetails = false);
    }
  }

  //  Submit Review
  Future<void> _submitReview() async {
    final name = _nameController.text.trim();
    final comment = _commentController.text.trim();

    final l10n = AppLocalizations.of(context);
    if (name.isEmpty || comment.isEmpty || _selectedRating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.fillNameRatingComment),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    if (!mounted) return;

    final success = await context.read<ReviewsProvider>().addReview(
      placeId: _place.id,
      placeType: _place.type,
      guestName: name,
      rating: _selectedRating,
      comment: comment,
    );

    if (!mounted) return;

    if (!success) {
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.read<ReviewsProvider>().reviewError(_place.id) ??
                'Failed to submit review. Please try again.',
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    _commentController.clear();
    _nameController.clear();
    if (mounted) {
      context.read<NotificationProvider>().refresh();
    }
    setState(() {
      _selectedRating = 0;
      _showReviewForm = false;
      _isSubmitting = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.reviewSubmittedSuccessfully),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final favoritesProvider = Provider.of<FavoritesProvider>(context);
    final isFav = favoritesProvider.isFavorite(_place.id);
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              //  Hero Image
              Stack(
                children: [
                  Image.network(
                    _place.image,
                    height: 250,
                    width: double.infinity,
                    fit: BoxFit.cover,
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
                    //  Name + Favorite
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
                        IconButton(
                          icon: Icon(
                            isFav ? Icons.favorite : Icons.favorite_border,
                            color: Colors.red,
                          ),
                          onPressed: () =>
                              toggleFavoriteWithFeedback(context, _place),
                        ),
                      ],
                    ),

                    //  Location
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
                      ],
                    ),

                    const SizedBox(height: 10),

                    //  Rating
                    Row(
                      children: [
                        const Icon(Icons.star, color: Colors.orange),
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
                            onPressed: _fetchRestaurantDetails,
                            child: Text(l10n.retry),
                          ),
                        ],
                      ),
                    ],

                    //  Price
                    if (_place.price != null) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(
                            Icons.attach_money,
                            size: 16,
                            color: Colors.deepOrangeAccent,
                          ),
                          Text(
                            l10n.avgPerson(_place.price!.toStringAsFixed(0)),
                            style: const TextStyle(
                              color: Colors.deepOrangeAccent,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ],

                    const SizedBox(height: 20),

                    //  Description
                    Text(
                      l10n.aboutThisRestaurant,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _place.description.isNotEmpty
                          ? _place.description
                          : l10n.noDescriptionAvailable,
                      style: const TextStyle(color: Colors.grey, height: 1.5),
                    ),

                    const SizedBox(height: 20),

                    _buildMiniMap(l10n),

                    const SizedBox(height: 25),

                    //  Reserve Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  RestaurantReservationPage(place: _place),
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
                          l10n.reserveTable,
                          style: TextStyle(fontSize: 16, color: Colors.white),
                        ),
                      ),
                    ),

                    const SizedBox(height: 30),

                    //  Reviews Section
                    _buildReviewsSection(),

                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),

      //  FAB: كتابة تعليق
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => setState(() => _showReviewForm = !_showReviewForm),
        backgroundColor: Colors.deepOrangeAccent,
        icon: Icon(
          _showReviewForm ? Icons.close : Icons.rate_review,
          color: Colors.white,
        ),
        label: Text(
          _showReviewForm ? l10n.cancel : l10n.writeReview,
          style: const TextStyle(color: Colors.white),
        ),
      ),
    );
  }

  //  Reviews Section
  Widget _buildReviewsSection() {
    final l10n = AppLocalizations.of(context);
    return Consumer<ReviewsProvider>(
      builder: (context, reviewsProvider, _) {
        final reviews = reviewsProvider.getReviews(_place.id);
        final isLoading = reviewsProvider.isLoadingReviews(_place.id);
        final error = reviewsProvider.reviewError(_place.id);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // نموذج التعليق
            if (_showReviewForm) _buildReviewForm(),

            // Header
            Row(
              children: [
                Text(
                  l10n.guestReviews,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.deepOrangeAccent,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${reviews.length}',
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Empty State
            if (isLoading && reviews.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (error != null && reviews.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Column(
                  children: [
                    Text(error, style: TextStyle(color: Colors.grey)),
                    TextButton(
                      onPressed: () => reviewsProvider.fetchReviews(
                        placeId: _place.id,
                        placeType: _place.type,
                        force: true,
                      ),
                      child: Text(l10n.retry),
                    ),
                  ],
                ),
              )
            else if (reviews.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Column(
                    children: [
                      Icon(
                        Icons.rate_review_outlined,
                        size: 56,
                        color: Colors.grey[300],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        l10n.noReviewsYet,
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: reviews.length,
                itemBuilder: (_, i) => _reviewCard(reviews[i]),
              ),
          ],
        );
      },
    );
  }

  //  Write Review Form
  Widget _buildReviewForm() {
    final l10n = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.deepOrangeAccent.withOpacity(0.3),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.rate_review,
                color: Colors.deepOrangeAccent,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                l10n.shareExperience,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Name
          TextField(
            controller: _nameController,
            decoration: InputDecoration(
              labelText: l10n.yourName,
              prefixIcon: const Icon(
                Icons.person_outline,
                color: Colors.deepOrangeAccent,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: Colors.deepOrangeAccent,
                  width: 1.5,
                ),
              ),
              filled: true,
              fillColor: const Color(0xFFF5F6FA),
            ),
          ),
          const SizedBox(height: 14),

          // Stars
          Text(
            l10n.yourRating,
            style: TextStyle(color: Colors.grey[700], fontSize: 13),
          ),
          const SizedBox(height: 8),
          Row(
            children: List.generate(5, (i) {
              final star = i + 1;
              return GestureDetector(
                onTap: () => setState(() => _selectedRating = star),
                child: AnimatedScale(
                  scale: _selectedRating >= star ? 1.2 : 1.0,
                  duration: const Duration(milliseconds: 150),
                  child: Icon(
                    _selectedRating >= star ? Icons.star : Icons.star_border,
                    color: _selectedRating >= star
                        ? Colors.amber
                        : Colors.grey[400],
                    size: 36,
                  ),
                ),
              );
            }),
          ),
          if (_selectedRating > 0) ...[
            const SizedBox(height: 4),
            Text(
              _ratingLabel(context, _selectedRating),
              style: TextStyle(
                color: Colors.deepOrangeAccent,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
          const SizedBox(height: 14),

          // Comment
          TextField(
            controller: _commentController,
            maxLines: 4,
            maxLength: 300,
            decoration: InputDecoration(
              hintText: l10n.tellOthersExperience,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: Colors.deepOrangeAccent,
                  width: 1.5,
                ),
              ),
              filled: true,
              fillColor: const Color(0xFFF5F6FA),
            ),
          ),
          const SizedBox(height: 4),

          // Submit
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _isSubmitting ? null : _submitReview,
              icon: _isSubmitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.send, color: Colors.white, size: 18),
              label: Text(
                _isSubmitting ? l10n.submitting : l10n.submitReview,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepOrangeAccent,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  //  Review Card
  Widget _reviewCard(Map<String, dynamic> review) {
    final l10n = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: Colors.deepOrangeAccent.withOpacity(0.1),
                child: Text(
                  (review['guestName'] as String)[0].toUpperCase(),
                  style: const TextStyle(
                    color: Colors.deepOrangeAccent,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          review['guestName'],
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          review['date'],
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: List.generate(
                        5,
                        (i) => Icon(
                          i < (review['rating'] as int)
                              ? Icons.star
                              : Icons.star_border,
                          color: Colors.amber,
                          size: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          Text(
            review['comment'],
            style: TextStyle(
              color: Colors.black87,
              fontSize: 13,
              height: 1.5,
            ),
          ),

          // رد الإدارة
          if (review['reply'] != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.deepOrangeAccent.withOpacity(0.05),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: Colors.deepOrangeAccent.withOpacity(0.2),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.restaurant,
                        size: 13,
                        color: Colors.deepOrangeAccent,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        l10n.managementResponse,
                        style: TextStyle(
                          color: Colors.deepOrangeAccent,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    review['reply'],
                    style: TextStyle(
                      color: Colors.black87,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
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
                    categoryId: '2',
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

  String _ratingLabel(BuildContext context, int rating) {
    final l10n = AppLocalizations.of(context);
    switch (rating) {
      case 1:
        return l10n.poor;
      case 2:
        return l10n.fair;
      case 3:
        return l10n.good;
      case 4:
        return l10n.veryGood;
      case 5:
        return l10n.excellent;
      default:
        return '';
    }
  }
}
