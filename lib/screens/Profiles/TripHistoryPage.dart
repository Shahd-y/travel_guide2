import 'package:flutter/material.dart';
import 'package:travel_guide/l10n/generated/app_localizations.dart';

class TripHistoryPage extends StatefulWidget {
  const TripHistoryPage({super.key});

  @override
  State<TripHistoryPage> createState() => _TripHistoryPageState();
}

class _TripHistoryPageState extends State<TripHistoryPage> {
  bool isLoading = true;
  String filter = "all";

  List trips = [];

  @override
  void initState() {
    super.initState();
    fetchTrips();
  }

  Future<void> fetchTrips() async {
    setState(() {
      isLoading = true;
    });

    try {
      await Future.delayed(const Duration(seconds: 1));

      trips = [
        {
          "destination": "Paris",
          "date": "12 Aug 2025",
          "duration": "3 days",
          "price": "\$450",
          "status": "Completed",
        },
        {
          "destination": "Rome",
          "date": "21 Jul 2025",
          "duration": "5 days",
          "price": "\$700",
          "status": "Completed",
        },
        {
          "destination": "Dubai",
          "date": "10 Jun 2025",
          "duration": "2 days",
          "price": "\$350",
          "status": "Cancelled",
        },
      ];
    } catch (e) {
      debugPrint(e.toString());
    }

    setState(() {
      isLoading = false;
    });
  }

  List get filteredTrips {
    if (filter == "completed") {
      return trips.where((t) => t["status"] == "Completed").toList();
    }

    if (filter == "cancelled") {
      return trips.where((t) => t["status"] == "Cancelled").toList();
    }

    return trips;
  }

  Widget filterButton(String title, String value) {
    final isActive = filter == value;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            filter = value;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: isActive ? Colors.blue : Colors.grey.shade200,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(
            child: Text(
              title,
              style: TextStyle(color: isActive ? Colors.white : Colors.black),
            ),
          ),
        ),
      ),
    );
  }

  Widget tripCard(Map trip, AppLocalizations l10n) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),

      child: ListTile(
        leading: const Icon(
          Icons.flight_takeoff,
          size: 30,
          color: Colors.deepOrangeAccent,
        ),

        title: Text(trip["destination"]),

        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(trip["date"]),

            Text("${l10n.duration}: ${trip["duration"]}"),

            Text("${l10n.price}: ${trip["price"]}"),
          ],
        ),

        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              trip["status"] == "Completed" ? l10n.completed : l10n.cancelled,
              style: TextStyle(
                color: trip["status"] == "Completed"
                    ? Colors.green
                    : Colors.red,
              ),
            ),

            const Icon(Icons.arrow_forward_ios, size: 14),
          ],
        ),

        onTap: () {
          /// عندما نضغط على السهم  ننتقل إلى صفحة تفاصيل الرحلة
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.tripHistory)),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          children: [
            Row(
              children: [
                filterButton(l10n.all, "all"),
                filterButton(l10n.completed, "completed"),
                filterButton(l10n.cancelled, "cancelled"),
              ],
            ),
            const SizedBox(height: 16),

            /// المحتوى
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : filteredTrips.isEmpty
                  ? Center(child: Text(l10n.noTripsYet))
                  : ListView.builder(
                      itemCount: filteredTrips.length,

                      itemBuilder: (context, index) {
                        return tripCard(filteredTrips[index], l10n);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
