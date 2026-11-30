import 'package:flutter/foundation.dart';

// ══════════════════════════════════════════════════════════════════════════════
//  booking_provider.dart
//  Travel Guide App — Business Side
//  Manages bookings made AT the business (incoming) AND
//  bookings the owner made AT other venues (outgoing).
// ══════════════════════════════════════════════════════════════════════════════

// ── Enums ─────────────────────────────────────────────────────────────────────

enum BookingStatus {
  pending,
  confirmed,
  declined,
  cancelled,
  completed,
  noShow,
}

enum BookingType { restaurant, hotel, attraction, experience }

// ── Models ────────────────────────────────────────────────────────────────────

class GuestInfo {
  final String id;
  final String name;
  final String avatarUrl;
  final String phone;
  final String email;
  final double rating; // guest's overall rating as a customer

  const GuestInfo({
    required this.id,
    required this.name,
    required this.avatarUrl,
    required this.phone,
    required this.email,
    required this.rating,
  });
}

class Booking {
  final String id;
  final BookingType type;
  BookingStatus status;
  final GuestInfo guest;

  // Timing
  final DateTime bookingDate; // when booking was made
  final DateTime visitDate; // when guest will visit
  final String timeSlot; // e.g. "7:30 PM – 9:00 PM"

  // Details
  final int guestCount;
  final String? specialRequests;
  final String? tableOrRoomLabel; // e.g. "Table 4", "Room 201"

  // Financials
  final double totalAmount;
  final bool isPaid;
  final String? paymentMethod;

  // Meta
  final String businessId;
  final String businessName;
  final bool isOutgoing; // true = owner booked elsewhere as a regular user

  Booking({
    required this.id,
    required this.type,
    required this.status,
    required this.guest,
    required this.bookingDate,
    required this.visitDate,
    required this.timeSlot,
    required this.guestCount,
    this.specialRequests,
    this.tableOrRoomLabel,
    required this.totalAmount,
    required this.isPaid,
    this.paymentMethod,
    required this.businessId,
    required this.businessName,
    this.isOutgoing = false,
  });
}

// ── Provider ──────────────────────────────────────────────────────────────────

class BookingProvider extends ChangeNotifier {
  // ── State ──────────────────────────────────────────────────────────────────
  bool _isLoading = false;
  String? _error;
  BookingStatus? _statusFilter;
  BookingType? _typeFilter;
  String _searchQuery = '';
  bool _showOutgoing = false;

  final List<Booking> _bookings = [];

  // ── Getters ────────────────────────────────────────────────────────────────
  bool get isLoading => _isLoading;
  String? get error => _error;
  BookingStatus? get statusFilter => _statusFilter;
  BookingType? get typeFilter => _typeFilter;
  String get searchQuery => _searchQuery;
  bool get showOutgoing => _showOutgoing;

  List<Booking> get allBookings => _bookings;

  List<Booking> get filteredBookings {
    return _bookings.where((b) {
      if (_showOutgoing != b.isOutgoing) return false;
      if (_statusFilter != null && b.status != _statusFilter) return false;
      if (_typeFilter != null && b.type != _typeFilter) return false;
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        if (!b.guest.name.toLowerCase().contains(q) &&
            !b.id.toLowerCase().contains(q) &&
            !b.businessName.toLowerCase().contains(q)) {
          return false;
        }
      }
      return true;
    }).toList()
      ..sort((a, b) => b.visitDate.compareTo(a.visitDate));
  }

  List<Booking> get pendingBookings =>
      _bookings.where((b) => b.status == BookingStatus.pending && !b.isOutgoing).toList();

  List<Booking> get todayBookings {
    final now = DateTime.now();
    return filteredBookings.where((b) {
      final vd = b.visitDate;
      return vd.year == now.year && vd.month == now.month && vd.day == now.day;
    }).toList();
  }

  int get pendingCount => pendingBookings.length;

  double get totalRevenueToday => todayBookings
      .where((b) => b.status == BookingStatus.confirmed || b.status == BookingStatus.completed)
      .fold(0, (sum, b) => sum + b.totalAmount);

  // ── Public actions ─────────────────────────────────────────────────────────

  Future<void> initialize() async => loadBookings();

  Future<void> loadBookings() async {
    _setLoading(true);
    _error = null;
    try {
      await Future.delayed(const Duration(milliseconds: 700));
      _injectMockData();
    } catch (e) {
      _error = 'Failed to load bookings. Please try again.';
      debugPrint('[BookingProvider] Error: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> refresh() => loadBookings();

  // Filters
  void setStatusFilter(BookingStatus? status) {
    _statusFilter = status;
    notifyListeners();
  }

  void setTypeFilter(BookingType? type) {
    _typeFilter = type;
    notifyListeners();
  }

  void setSearchQuery(String q) {
    _searchQuery = q;
    notifyListeners();
  }

  void toggleOutgoing(bool value) {
    _showOutgoing = value;
    notifyListeners();
  }

  void clearFilters() {
    _statusFilter = null;
    _typeFilter = null;
    _searchQuery = '';
    notifyListeners();
  }

  // Booking management (incoming)
  Future<bool> confirmBooking(String bookingId) async {
    return _updateStatus(bookingId, BookingStatus.confirmed);
  }

  Future<bool> declineBooking(String bookingId, {String? reason}) async {
    return _updateStatus(bookingId, BookingStatus.declined);
  }

  Future<bool> markCompleted(String bookingId) async {
    return _updateStatus(bookingId, BookingStatus.completed);
  }

  Future<bool> markNoShow(String bookingId) async {
    return _updateStatus(bookingId, BookingStatus.noShow);
  }

  Future<bool> cancelBooking(String bookingId) async {
    return _updateStatus(bookingId, BookingStatus.cancelled);
  }

  Booking? getBookingById(String id) {
    try {
      return _bookings.firstWhere((b) => b.id == id);
    } catch (_) {
      return null;
    }
  }

  // ── Internal helpers ───────────────────────────────────────────────────────
  Future<bool> _updateStatus(String id, BookingStatus status) async {
    try {
      await Future.delayed(const Duration(milliseconds: 400));
      final idx = _bookings.indexWhere((b) => b.id == id);
      if (idx == -1) return false;
      _bookings[idx].status = status;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('[BookingProvider] Update error: $e');
      return false;
    }
  }

  void _setLoading(bool v) {
    _isLoading = v;
    notifyListeners();
  }

  // ── Mock data (replace with your repository/API calls) ────────────────────
  void _injectMockData() {
    final now = DateTime.now();

    const guest1 = GuestInfo(
      id: 'g1',
      name: 'Ahmed Al-Rashid',
      avatarUrl: 'https://i.pravatar.cc/100?img=11',
      phone: '+971 50 123 4567',
      email: 'ahmed@example.com',
      rating: 4.8,
    );
    const guest2 = GuestInfo(
      id: 'g2',
      name: 'Sara Khalil',
      avatarUrl: 'https://i.pravatar.cc/100?img=47',
      phone: '+971 55 987 6543',
      email: 'sara@example.com',
      rating: 4.5,
    );
    const guest3 = GuestInfo(
      id: 'g3',
      name: 'Omar Faris',
      avatarUrl: 'https://i.pravatar.cc/100?img=8',
      phone: '+971 52 456 7890',
      email: 'omar@example.com',
      rating: 3.9,
    );
    const guest4 = GuestInfo(
      id: 'g4',
      name: 'Lina Matar',
      avatarUrl: 'https://i.pravatar.cc/100?img=32',
      phone: '+971 56 321 0987',
      email: 'lina@example.com',
      rating: 5.0,
    );

    _bookings
      ..clear()
      ..addAll([
        // ── Incoming bookings ────────────────────────────────────────────────
        Booking(
          id: 'BK-2048',
          type: BookingType.restaurant,
          status: BookingStatus.pending,
          guest: guest1,
          bookingDate: now.subtract(const Duration(minutes: 10)),
          visitDate: now.add(const Duration(days: 1)),
          timeSlot: '8:00 PM – 10:00 PM',
          guestCount: 4,
          specialRequests: 'Anniversary dinner, please prepare a surprise dessert.',
          tableOrRoomLabel: 'Table 7',
          totalAmount: 280.0,
          isPaid: false,
          paymentMethod: 'Pay on arrival',
          businessId: 'biz_001',
          businessName: 'My Restaurant',
        ),
        Booking(
          id: 'BK-2047',
          type: BookingType.restaurant,
          status: BookingStatus.pending,
          guest: guest2,
          bookingDate: now.subtract(const Duration(hours: 2)),
          visitDate: now.add(const Duration(hours: 6)),
          timeSlot: '1:00 PM – 2:30 PM',
          guestCount: 2,
          tableOrRoomLabel: 'Table 3',
          totalAmount: 120.0,
          isPaid: true,
          paymentMethod: 'Visa ••••4321',
          businessId: 'biz_001',
          businessName: 'My Restaurant',
        ),
        Booking(
          id: 'BK-2046',
          type: BookingType.hotel,
          status: BookingStatus.confirmed,
          guest: guest4,
          bookingDate: now.subtract(const Duration(days: 1)),
          visitDate: now.add(const Duration(days: 3)),
          timeSlot: 'Check-in: 2:00 PM',
          guestCount: 2,
          specialRequests: 'High floor preferred.',
          tableOrRoomLabel: 'Deluxe Suite 402',
          totalAmount: 960.0,
          isPaid: true,
          paymentMethod: 'Mastercard ••••8801',
          businessId: 'biz_001',
          businessName: 'My Hotel',
        ),
        Booking(
          id: 'BK-2045',
          type: BookingType.restaurant,
          status: BookingStatus.confirmed,
          guest: guest3,
          bookingDate: now.subtract(const Duration(days: 2)),
          visitDate: now,
          timeSlot: '7:30 PM – 9:30 PM',
          guestCount: 6,
          tableOrRoomLabel: 'Private Room',
          totalAmount: 540.0,
          isPaid: true,
          paymentMethod: 'Cash',
          businessId: 'biz_001',
          businessName: 'My Restaurant',
        ),
        Booking(
          id: 'BK-2039',
          type: BookingType.restaurant,
          status: BookingStatus.cancelled,
          guest: guest3,
          bookingDate: now.subtract(const Duration(days: 5)),
          visitDate: now.subtract(const Duration(days: 2)),
          timeSlot: '8:00 PM – 10:00 PM',
          guestCount: 3,
          totalAmount: 180.0,
          isPaid: false,
          businessId: 'biz_001',
          businessName: 'My Restaurant',
        ),
        Booking(
          id: 'BK-2030',
          type: BookingType.hotel,
          status: BookingStatus.completed,
          guest: guest1,
          bookingDate: now.subtract(const Duration(days: 14)),
          visitDate: now.subtract(const Duration(days: 7)),
          timeSlot: 'Check-in: 3:00 PM',
          guestCount: 2,
          tableOrRoomLabel: 'Standard Room 215',
          totalAmount: 480.0,
          isPaid: true,
          paymentMethod: 'Visa ••••1122',
          businessId: 'biz_001',
          businessName: 'My Hotel',
        ),

        // ── Outgoing bookings (owner as regular user) ────────────────────────
        Booking(
          id: 'OUT-1041',
          type: BookingType.restaurant,
          status: BookingStatus.confirmed,
          guest: const GuestInfo(
            id: 'owner',
            name: 'Khalid Mansour (You)',
            avatarUrl: 'https://i.pravatar.cc/100?img=22',
            phone: '+971 50 000 0001',
            email: 'khalid@mybusiness.com',
            rating: 5.0,
          ),
          bookingDate: now.subtract(const Duration(days: 1)),
          visitDate: now.add(const Duration(days: 5)),
          timeSlot: '8:30 PM – 10:30 PM',
          guestCount: 3,
          totalAmount: 320.0,
          isPaid: true,
          paymentMethod: 'Visa ••••5678',
          businessId: 'biz_ext_01',
          businessName: 'Nobu Dubai',
          isOutgoing: true,
        ),
        Booking(
          id: 'OUT-1040',
          type: BookingType.hotel,
          status: BookingStatus.completed,
          guest: const GuestInfo(
            id: 'owner',
            name: 'Khalid Mansour (You)',
            avatarUrl: 'https://i.pravatar.cc/100?img=22',
            phone: '+971 50 000 0001',
            email: 'khalid@mybusiness.com',
            rating: 5.0,
          ),
          bookingDate: now.subtract(const Duration(days: 20)),
          visitDate: now.subtract(const Duration(days: 10)),
          timeSlot: 'Check-in: 3:00 PM',
          guestCount: 2,
          tableOrRoomLabel: 'Ocean View Suite',
          totalAmount: 1200.0,
          isPaid: true,
          paymentMethod: 'Mastercard ••••9900',
          businessId: 'biz_ext_02',
          businessName: 'Atlantis The Palm',
          isOutgoing: true,
        ),
      ]);

    notifyListeners();
  }
}