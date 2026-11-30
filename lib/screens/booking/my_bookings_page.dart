import 'package:flutter/material.dart';

import 'package:travel_guide/l10n/generated/app_localizations.dart';
import '../../Services/booking_service.dart';
import '../../Services/api_client.dart';

// نموذج بيانات الحجز
// API_BOOKING_MODEL: هذا النموذج يمثل استجابة ال API

class BookingModel {
  final String id;
  final String placeId;
  final String placeName;
  final String placeImage;
  final String placeLocation;
  final String bookingType; // 'hotel' أو 'restaurant'
  final String status; // 'upcoming' | 'completed' | 'cancelled'
  final String bookingRef;
  final Map<String, String> details; // تفاصيل الحجز
  final DateTime createdAt;

  const BookingModel({
    required this.id,
    required this.placeId,
    required this.placeName,
    required this.placeImage,
    required this.placeLocation,
    required this.bookingType,
    required this.status,
    required this.bookingRef,
    required this.details,
    required this.createdAt,
  });

  // API_FROM_JSON:
  // Parse API response to BookingModel
  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      id: json['id'].toString(),
      placeId: json['place_id'].toString(),
      placeName: json['place_name'] ?? '',
      placeImage: json['place_image'] ?? json['image_url'] ?? '',
      placeLocation: json['place_location'] ?? '',
      bookingType: json['booking_type'] ?? 'hotel',
      status: json['status'] ?? 'upcoming',
      bookingRef: json['booking_reference'] ?? json['reservation_id'] ?? '',
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      details: Map<String, String>.from(json['details'] ?? {}),
    );
  }

  factory BookingModel.fromUserBooking(UserBooking booking) {
    return BookingModel(
      id: booking.id,
      placeId: booking.placeId,
      placeName: booking.placeName,
      placeImage: booking.placeImage,
      placeLocation: booking.placeLocation,
      bookingType: booking.bookingType,
      status: booking.status,
      bookingRef: booking.bookingRef,
      details: booking.details,
      createdAt: booking.createdAt,
    );
  }

  bool get isHotel => bookingType == 'hotel';
  bool get isRestaurant => bookingType == 'restaurant';
  bool get isAttraction => bookingType == 'attraction';
  bool get isTour => bookingType == 'tour';
  bool get isUpcoming => status == 'upcoming';
  bool get isCompleted => status == 'completed';
  bool get isCancelled => status == 'cancelled';

  String typeLabel(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (isHotel) return l10n.hotel;
    if (isRestaurant) return l10n.restaurant;
    if (isAttraction) return l10n.attractions;
    if (isTour) return l10n.tours;
    return l10n.bookings;
  }

  IconData get typeIcon {
    if (isHotel) return Icons.hotel;
    if (isRestaurant) return Icons.restaurant;
    if (isAttraction) return Icons.local_activity;
    if (isTour) return Icons.map;
    return Icons.event_available;
  }

  Color get typeColor {
    if (isHotel) return Colors.blue;
    if (isRestaurant) return Colors.orange;
    if (isAttraction) return Colors.teal;
    if (isTour) return Colors.purple;
    return Colors.deepOrangeAccent;
  }
}

// الصفحة الرئيسية

class MyBookingsPage extends StatefulWidget {
  const MyBookingsPage({super.key});

  @override
  State<MyBookingsPage> createState() => _MyBookingsPageState();
}

class _MyBookingsPageState extends State<MyBookingsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = true;
  String? _error;
  late final BookingService _bookingService;

  // قائمة الحجوزات — تملئ من ال API
  // Bookings list — populated from API
  List<BookingModel> _bookings = [];

  @override
  void initState() {
    super.initState();
    _bookingService = BookingService();
    _tabController = TabController(length: 3, vsync: this);
    _fetchBookings();
  }

  // Fetch bookings from API
  Future<void> _fetchBookings() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final bookings = await _bookingService.getMyBookings();
      if (!mounted) return;
      setState(() {
        _bookings = bookings.map(BookingModel.fromUserBooking).toList();
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = apiErrorMessage(error);
        _isLoading = false;
      });
    }
  }

  // إلغاء الحجز

  Future<void> _cancelBooking(BookingModel booking) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l10n.cancelBooking),
        content: Text(
          l10n.areYouSureCancel(booking.placeName),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(l10n.cancelBooking),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await _bookingService.cancelUserBooking(booking.bookingType, booking.id);
      await _fetchBookings();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.cancelled), // reuse success msg or add specific
          backgroundColor: Colors.green,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.tryAgain),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // فلترة الحجوزات حسب التاب

  List<BookingModel> _filteredBookings(String status) =>
      _bookings.where((b) => b.status == status).toList();

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          l10n.myBookings,
          style: const TextStyle(
            color: Colors.black87,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          //  Refresh button
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.grey),
            onPressed: _fetchBookings,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.deepOrangeAccent,
          unselectedLabelColor: Colors.grey,
          indicatorColor: Colors.deepOrangeAccent,
          indicatorWeight: 3,
          tabs: [
            Tab(text: '${l10n.upcoming} (${_filteredBookings('upcoming').length})'),
            Tab(text: '${l10n.completed} (${_filteredBookings('completed').length})'),
            Tab(text: '${l10n.cancelled} (${_filteredBookings('cancelled').length})'),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Colors.deepOrangeAccent),
            )
          : _error != null
          ? _buildErrorState(l10n)
          : TabBarView(
              controller: _tabController,
              children: [
                _buildBookingsList('upcoming', l10n),
                _buildBookingsList('completed', l10n),
                _buildBookingsList('cancelled', l10n),
              ],
            ),
    );
  }

  Widget _buildErrorState(AppLocalizations l10n) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.wifi_off, size: 60, color: Colors.grey),
          const SizedBox(height: 16),
          Text(_error!, style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _fetchBookings,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.deepOrangeAccent,
            ),
            child: Text(
              l10n.tryAgain,
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBookingsList(String status, AppLocalizations l10n) {
    final bookings = _filteredBookings(status);

    if (bookings.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              status == 'upcoming'
                  ? Icons.calendar_today_outlined
                  : status == 'completed'
                  ? Icons.check_circle_outline
                  : Icons.cancel_outlined,
              size: 64,
              color: Colors.grey[300],
            ),
            const SizedBox(height: 16),
            Text(
              status == 'upcoming'
                  ? l10n.noUpcomingBookings
                  : status == 'completed'
                  ? l10n.noCompletedBookings
                  : l10n.noCancelledBookings,
              style: const TextStyle(color: Colors.grey, fontSize: 16),
            ),
            if (status == 'upcoming') ...[
              const SizedBox(height: 12),
              Text(
                l10n.exploreToMakeBooking,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey, fontSize: 13),
              ),
            ],
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: Colors.deepOrangeAccent,

      // API_PULL_TO_REFRESH: تحديث القائمة بالسحب للأسفل
      onRefresh: _fetchBookings,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: bookings.length,
        itemBuilder: (context, index) => _buildBookingCard(bookings[index], l10n),
      ),
    );
  }

  Widget _buildBookingCard(BookingModel booking, AppLocalizations l10n) {
    // لون الحالة
    Color statusColor;
    IconData statusIcon;
    String statusLabel;

    switch (booking.status) {
      case 'upcoming':
        statusColor = Colors.blue;
        statusIcon = Icons.upcoming_outlined;
        statusLabel = l10n.upcoming;
        break;
      case 'completed':
        statusColor = Colors.green;
        statusIcon = Icons.check_circle_outline;
        statusLabel = l10n.completed;
        break;
      default:
        statusColor = Colors.red;
        statusIcon = Icons.cancel_outlined;
        statusLabel = l10n.cancelled;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          //  صورة + بيانات أساسية
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(14),
                  bottomLeft: Radius.circular(14),
                ),
                child: Image.network(
                  booking.placeImage,
                  width: 100,
                  height: 110,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                    width: 100,
                    height: 110,
                    color: Colors.grey[200],
                    child: Icon(booking.typeIcon, color: Colors.grey),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // نوع الحجز
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: booking.typeColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  booking.typeIcon,
                                  size: 10,
                                  color: booking.typeColor,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  booking.typeLabel(context),
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: booking.typeColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                          // حالة الحجز
                          Row(
                            children: [
                              Icon(statusIcon, size: 12, color: statusColor),
                              const SizedBox(width: 3),
                              Text(
                                statusLabel,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: statusColor,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        booking.placeName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on,
                            size: 12,
                            color: Colors.grey,
                          ),
                          const SizedBox(width: 2),
                          Expanded(
                            child: Text(
                              booking.placeLocation,
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 11,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      // رقم الحجز
                      Text(
                        'Ref: ${booking.bookingRef}',
                        style: const TextStyle(
                          color: Colors.deepOrangeAccent,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          //  تفاصيل الحجز
          if (booking.details.isNotEmpty) ...[
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 12),
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: Colors.grey[100]!)),
              ),
              child: Wrap(
                spacing: 16,
                runSpacing: 6,
                children: booking.details.entries
                    .take(3)
                    .map(
                      (e) => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            e.key,
                            style: const TextStyle(
                              fontSize: 10,
                              color: Colors.grey,
                            ),
                          ),
                          Text(
                            e.value,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    )
                    .toList(),
              ),
            ),
          ],

          //  أزرار الإجراءات
          Container(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: Row(
              children: [
                // زر التفاصيل
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      // API_VIEW_DETAILS: عرض تفاصيل الحجز الكاملة
                      _showBookingDetails(booking);
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.deepOrangeAccent,
                      side: const BorderSide(color: Colors.deepOrangeAccent),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      l10n.viewDetails,
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                ),

                // زر الإلغاء — يظهر فقط للحجوزات القادمة
                if (booking.isUpcoming) ...[
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _cancelBooking(booking),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: const BorderSide(color: Colors.red),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        l10n.cancel,
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  //  Bottom Sheet لتفاصيل الحجز
  void _showBookingDetails(BookingModel booking) {
    final l10n = AppLocalizations.of(context);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        builder: (_, scrollController) => SingleChildScrollView(
          controller: scrollController,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                booking.placeName,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${l10n.bookingReference}: ${booking.bookingRef}',
                style: const TextStyle(
                  color: Colors.deepOrangeAccent,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                l10n.bookingDetails,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              ...booking.details.entries.map(
                (e) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(e.key, style: const TextStyle(color: Colors.grey)),
                      Text(
                        e.value,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  //  بيانات وهمية للاختبار

  List<BookingModel> _mockBookings() {
    return [
      BookingModel(
        id: '1',
        placeId: 'h1',
        placeName: 'Grand Palace Hotel',
        placeImage:
            'https://images.unsplash.com/photo-1566073771259-6a8506099945?w=400',
        placeLocation: 'Dubai, UAE',
        bookingType: 'hotel',
        status: 'upcoming',
        bookingRef: 'HTL-4829301',
        createdAt: DateTime.now(),
        details: {
          'Check-in': '20 Apr 2026',
          'Check-out': '23 Apr 2026',
          'Nights': '3 nights',
          'Guests': '2 adults',
          'Room': 'Deluxe Room',
          'Total': '\$387.00',
        },
      ),
      BookingModel(
        id: '2',
        placeId: 'r1',
        placeName: 'La Maison Rouge',
        placeImage:
            'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=400',
        placeLocation: 'Paris, France',
        bookingType: 'restaurant',
        status: 'upcoming',
        bookingRef: 'RST-9183726',
        createdAt: DateTime.now(),
        details: {
          'Date': '15 Apr 2026',
          'Time': '7:30 PM',
          'Guests': '4 guests',
          'Seating': 'Outdoor',
          'Occasion': 'Anniversary',
        },
      ),
      BookingModel(
        id: '3',
        placeId: 'h2',
        placeName: 'Sunset Beach Resort',
        placeImage:
            'https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?w=400',
        placeLocation: 'Bali, Indonesia',
        bookingType: 'hotel',
        status: 'completed',
        bookingRef: 'HTL-1122334',
        createdAt: DateTime.now().subtract(const Duration(days: 30)),
        details: {
          'Check-in': '10 Mar 2026',
          'Check-out': '15 Mar 2026',
          'Nights': '5 nights',
          'Guests': '2 adults',
          'Room': 'Suite',
          'Total': '\$995.00',
        },
      ),
      BookingModel(
        id: '4',
        placeId: 'r2',
        placeName: 'Sakura Garden',
        placeImage:
            'https://images.unsplash.com/photo-1414235077428-338989a2e8c0?w=400',
        placeLocation: 'Tokyo, Japan',
        bookingType: 'restaurant',
        status: 'cancelled',
        bookingRef: 'RST-5544321',
        createdAt: DateTime.now().subtract(const Duration(days: 7)),
        details: {
          'Date': '5 Apr 2026',
          'Time': '8:00 PM',
          'Guests': '2 guests',
          'Seating': 'Indoor',
        },
      ),
    ];
  }
}
