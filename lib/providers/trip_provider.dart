import 'package:flutter/material.dart';
import '../models/trip_model.dart';
import '../services/trip_service.dart';
import '../services/api_client.dart';

// import 'package:http/http.dart' as http;
// import 'dart:convert';

class TripProvider extends ChangeNotifier {

  //  State
  List<TripModel> _trips = [];
  bool _isLoading = false;
  String? _errorMessage; //  API_STATE: لعرض خطأ ال API في الواجهة

  //  Getters

  List<TripModel> get trips => List.unmodifiable(_trips);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage; //  API_STATE: نستخدمه في trips_page لعرض الخطأ

  //  Fetch Trips

  // تحميل الرحلات من API
  Future<void> fetchTrips() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners(); // تحديث واجهة المستخدم لإظهار ال loader

    try {
      _trips = await TripService.fetchTrips();
    } catch (e) {
      //  API_ERROR: الخطأ يخزن هنا ويظهر في trips_page تلقائياً
      _errorMessage = apiErrorMessage(e);
      debugPrint("Error fetching trips: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  //  Add Trip

  // إضافة رحلة جديدة
  Future<void> addTrip(
    String name,
    String location, {
    String? image,
    required String startDate, // الآن startDate و endDate مطلوبان
    required String endDate,
  }) async {
    //  إنشاء نموذج مؤقت للرحلة لإظهارها فوراً في الواجهة (Optimistic Update)
    final newTrip = TripModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      location: location,
      image: image ?? 'https://picsum.photos/300/200', // دائمًا يوجد صورة
      startDate: startDate,
      endDate: endDate,
      status: 'Upcoming',
    );

    _trips.insert(0, newTrip); // إضافة الرحلة أعلى القائمة
    notifyListeners(); // تحديث الواجهة

    //  إرسال البيانات لل API
    try {
      final createdTrip = await TripService.createTrip(
        name,
        location,
        image: image,
        startDate: startDate,
        endDate: endDate,
      );

      //  تحديث ال ID الحقيقي بعد نجاح الـ API
      final index = _trips.indexWhere((t) => t.id == newTrip.id);
      if (index != -1) {
        _trips[index] = createdTrip;
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Error creating trip: $e");
      // إزالة الرحلة المؤقتة إذا فشل ال API (Rollback)
      _trips.removeWhere((t) => t.id == newTrip.id);
      _errorMessage = apiErrorMessage(e);
      notifyListeners();
      rethrow;
    }
  }

  //  Delete Trip

  //  API_DELETE: حذف رحلة API
  Future<void> deleteTrip(String tripId) async {
    final int index = _trips.indexWhere((t) => t.id == tripId);
    if (index == -1) return;

    final tripToDelete = _trips[index];
    _trips.removeAt(index); // Optimistic Remove
    notifyListeners();

    try {
      await TripService.deleteTrip(tripId);
      _errorMessage = null;
    } catch (e) {
      _trips.insert(index, tripToDelete); // Rollback at original position
      _errorMessage = apiErrorMessage(e);
      notifyListeners();
    }
  }
}
