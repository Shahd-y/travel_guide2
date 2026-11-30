import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/favorites_provider.dart';
import '../providers/trip_provider.dart';
import '../models/place_model.dart';
import '../models/trip_model.dart';
import '../widgets/new_trip_dialog.dart';
import '../widgets/api_state_view.dart';
import 'Details/trip_details_page.dart';

class TripsPage extends StatefulWidget {
  const TripsPage({super.key});

  @override
  State<TripsPage> createState() => _TripsPageState();
}

class _TripsPageState extends State<TripsPage> {
  @override
  void initState() {
    super.initState();
    //  تحميل الرحلات من API عند فتح الصفحة
    Future.microtask(
      () => Provider.of<TripProvider>(context, listen: false).fetchTrips(),
    );
  }

  //  Trip Dialog

  //  فتح Dialog لإنشاء رحلة جديدة
  void _showNewTripDialog(BuildContext context, TripProvider tripProvider) {
    showDialog(
      context: context,
      builder: (_) => NewTripDialog(
        onCreate:
            (
              String name,
              String location, {
              String? image,
              required DateTime startDate, // اجباري تمرير تاريخ البداية
              required DateTime endDate, // اجباري تمرير تاريخ النهاية
            }) async {
              // إضافة الرحلة مباشرة للواجهة مع تمرير التواريخ بصيغة ISO8601
              // *** API_TRIP: tripProvider.addTrip يرسل للـ API تلقائياً عند ربطه
              await tripProvider.addTrip(
                name,
                location,
                image: image,
                startDate: startDate.toIso8601String(),
                endDate: endDate.toIso8601String(),
              );
            },
      ),
    );
  }

  //  Build

  @override
  Widget build(BuildContext context) {
    final favoritesProvider = Provider.of<FavoritesProvider>(context);
    final tripProvider = Provider.of<TripProvider>(context);

    return Scaffold(
      backgroundColor: Colors.grey[200],
      body: SafeArea(child: _buildBody(favoritesProvider, tripProvider)),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showNewTripDialog(context, tripProvider),
        child: const Icon(Icons.add),
      ),
    );
  }

  //  Body States

  Widget _buildBody(
    FavoritesProvider favoritesProvider,
    TripProvider tripProvider,
  ) {
    // *** API_LOADING: مؤشر تحميل — يظهر تلقائياً أثناء fetchTrips
    if (tripProvider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (tripProvider.errorMessage != null && tripProvider.trips.isEmpty) {
      return ApiStateView(
        isLoading: false,
        isEmpty: true,
        errorMessage: tripProvider.errorMessage,
        onRetry: tripProvider.fetchTrips,
        child: const SizedBox.shrink(),
      );
    }

    // *** API_ERROR: حالة الخطأ — اضافة errorMessage لـ TripProvider لتفعيلها
    // if (tripProvider.errorMessage != null) {
    //   return Center(
    //     child: Column(
    //       mainAxisAlignment: MainAxisAlignment.center,
    //       children: [
    //         const Icon(Icons.wifi_off_rounded, size: 60, color: Colors.grey),
    //         Text(tripProvider.errorMessage!),
    //         ElevatedButton.icon(
    //           onPressed: () => tripProvider.fetchTrips(),
    //           icon: const Icon(Icons.refresh),
    //           label: const Text("Try Again"),
    //         ),
    //       ],
    //     ),
    //   );
    // }

    if (tripProvider.trips.isEmpty) {
      return const Center(
        child: Text(
          "No trips yet. Tap + to add one!",
          style: TextStyle(color: Colors.deepOrangeAccent),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: tripProvider.fetchTrips,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: tripProvider.trips.length,
        itemBuilder: (context, index) {
          final TripModel trip = tripProvider.trips[index];
          return _buildTripCard(trip, favoritesProvider);
        },
      ),
    );
  }

  //  Trip Card

  Widget _buildTripCard(TripModel trip, FavoritesProvider favoritesProvider) {
    final PlaceModel tripModel = PlaceModel(
      id: trip.id,
      name: trip.name,
      location: trip.location,
      rating: 0,
      image: trip.image,
      description: "Trip from ${trip.startDate} to ${trip.endDate}",
      type: "trip",
    );

    final isFavorite = favoritesProvider.isFavorite(tripModel.id);
    final tripProvider = Provider.of<TripProvider>(context, listen: false);

    return Dismissible(
      key: Key(trip.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: Colors.redAccent,
          borderRadius: BorderRadius.circular(15),
        ),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (direction) async {
        return await showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text("Delete Trip"),
            content: Text("Are you sure you want to delete '${trip.name}'?"),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text("Cancel"),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                child: const Text("Delete"),
              ),
            ],
          ),
        );
      },
      onDismissed: (_) => tripProvider.deleteTrip(trip.id),
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => TripDetailsPage(place: tripModel)),
          );
        },
        child: Card(
          margin: const EdgeInsets.only(bottom: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          elevation: 3,
          child: ListTile(
            contentPadding: const EdgeInsets.all(12),
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                tripModel.image,
                width: 60,
                height: 60,
                fit: BoxFit.cover,
                // *** API_IMAGE: معالجة فشل تحميل الصورة من API
                errorBuilder: (_, _, _) => Container(
                  width: 60,
                  height: 60,
                  color: Colors.grey[300],
                  child: const Icon(Icons.broken_image, color: Colors.grey),
                ),
              ),
            ),
            title: Text(
              trip.name,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(trip.location),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    "Trip",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: Icon(
                    isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: Colors.red,
                  ),
                  onPressed: () {
                    // *** API_TOGGLE: toggleFavorite ترسل للـ API تلقائياً
                    favoritesProvider.toggleFavorite(tripModel);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
