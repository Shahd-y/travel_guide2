// ============================================================
// business_bookings_page.dart
// ============================================================

import 'package:flutter/material.dart';
import 'package:travel_guide/l10n/generated/app_localizations.dart';
import 'package:travel_guide/business/dashboard/business_main.dart';
import '../screens/business_notifications_page.dart';
import 'package:travel_guide/business/screens/booking/booking_details_page.dart';
import '../screens/booking/booking_manage_page.dart';
import '../../Services/business_service.dart';
import '../../Services/api_client.dart';

class BusinessBookingsPage extends StatefulWidget {
  final BusinessManager manager;
  const BusinessBookingsPage({super.key, required this.manager});

  @override
  State<BusinessBookingsPage> createState() => _BusinessBookingsPageState();
}

class _BusinessBookingsPageState extends State<BusinessBookingsPage> {
  int selectedTab = 0;
  String _searchQuery = '';
  final BusinessService _businessService = BusinessService();
  bool _isLoading = true;
  String? _errorMessage;

  // API_BOOKINGS: GET /api/business/{manager.id}/bookings
  final List<Map<String, dynamic>> bookings = [];

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  Future<void> _loadBookings() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final data = await _businessService.getBookings();
      if (!mounted) return;
      setState(() {
        bookings
          ..clear()
          ..addAll(data);
      });
    } catch (error) {
      if (mounted) setState(() => _errorMessage = apiErrorMessage(error));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _changeStatus(
    Map<String, dynamic> booking,
    String newStatus,
  ) async {
    final previous = booking['status']?.toString() ?? 'Pending';
    setState(() => booking['status'] = newStatus);
    try {
      final apiStatus = newStatus.toLowerCase() == 'cancelled'
          ? 'canceled'
          : newStatus.toLowerCase() == 'declined'
          ? 'rejected'
          : newStatus.toLowerCase();
      await _businessService.updateBookingStatus(
        booking['id'].toString(),
        apiStatus,
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => booking['status'] = previous);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(apiErrorMessage(error)),
        backgroundColor: Colors.red,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final List<String> tabs = [
      l10n.all,
      l10n.pending,
      l10n.confirmed,
      l10n.completed,
      l10n.cancelled,
    ];

    final filteredBookings = bookings.where((b) {
      final matchesTab = selectedTab == 0 || b['status'] == tabs[selectedTab];
      final matchesSearch =
          _searchQuery.isEmpty ||
          (b['customerName'] as String).toLowerCase().contains(
            _searchQuery.toLowerCase(),
          ) ||
          (b['businessName'] as String).toLowerCase().contains(
            _searchQuery.toLowerCase(),
          );
      return matchesTab && matchesSearch;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xffF5F7FB),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        centerTitle: true,
        title: Text(
          l10n.bookings,
          style: const TextStyle(
            color: Color(0xff111827),
            fontWeight: FontWeight.w700,
            fontSize: 20,
          ),
        ),
        actions: [
          Stack(
            children: [
              IconButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        BusinessNotificationsPage(manager: widget.manager),
                  ),
                ),
                icon: const Icon(
                  Icons.notifications_none_rounded,
                  color: Color(0xff111827),
                ),
              ),
              Positioned(
                right: 8,
                top: 8,
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Text(
                      '3',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 18),
            child: Column(
              children: [
                _buildSearchField(context, l10n),
                const SizedBox(height: 18),
                SizedBox(
                  height: 42,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemBuilder: (context, index) {
                      final isSelected = selectedTab == index;
                      return GestureDetector(
                        onTap: () => setState(() => selectedTab = index),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0xff111827)
                                : const Color(0xffEEF2F7),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Center(
                            child: Text(
                              tabs[index],
                              style: TextStyle(
                                color: isSelected
                                    ? Colors.white
                                    : const Color(0xff6B7280),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                    separatorBuilder: (_, _) => const SizedBox(width: 10),
                    itemCount: tabs.length,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _errorMessage != null && bookings.isEmpty
                ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text(_errorMessage!),
                    TextButton(onPressed: _loadBookings, child: Text(l10n.retry)),
                  ]))
                : filteredBookings.isEmpty
                ? _buildEmptyState(context, l10n)
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredBookings.length,
                    itemBuilder: (context, index) {
                      final booking = filteredBookings[index];
                      return _BookingCard(
                        booking: booking,
                        manager: widget.manager,
                        onStatusChanged: (newStatus) =>
                            _changeStatus(booking, newStatus),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField(BuildContext context, AppLocalizations l10n) {
    return Container(
      height: 54,
      decoration: BoxDecoration(
        color: const Color(0xffF3F4F6),
        borderRadius: BorderRadius.circular(16),
      ),
      child: TextField(
        onChanged: (v) => setState(() => _searchQuery = v),
        decoration: InputDecoration(
          border: InputBorder.none,
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: Color(0xff6B7280),
          ),
          hintText: l10n.searchBookings,
          hintStyle: TextStyle(
            color: Colors.grey.shade500,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, AppLocalizations l10n) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox_outlined, size: 56, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          Text(
            l10n.noBookingsFound,
            style: TextStyle(
              color: Colors.grey.shade400,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// بطاقة الحجز
// ─────────────────────────────────────────────────────────────
class _BookingCard extends StatelessWidget {
  final Map<String, dynamic> booking;
  final BusinessManager manager;
  final void Function(String newStatus) onStatusChanged;

  const _BookingCard({
    required this.booking,
    required this.manager,
    required this.onStatusChanged,
  });

  Color get _statusColor {
    final status = booking['status']?.toString().toLowerCase();
    if (status == 'confirmed') return const Color(0xff10B981);
    if (status == 'pending') return const Color(0xffF59E0B);
    if (status == 'completed') return const Color(0xff3B82F6);
    if (status == 'cancelled' || status == 'canceled' || status == 'rejected') return const Color(0xffEF4444);
    return Colors.grey;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final statusLabel = booking['status']?.toString().toLowerCase() ?? '';
    final localizedStatus = statusLabel == 'confirmed' 
        ? l10n.confirmed 
        : statusLabel == 'pending' 
            ? l10n.pending 
            : statusLabel == 'completed' 
                ? l10n.completed 
                : (statusLabel == 'cancelled' || statusLabel == 'canceled' || statusLabel == 'rejected') 
                    ? l10n.cancelled 
                    : statusLabel;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          // رأس البطاقة
          Row(
            children: [
              Container(
                height: 58,
                width: 58,
                decoration: BoxDecoration(
                  color: _statusColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(
                  booking['type']?.toString().toLowerCase() == 'hotel'
                      ? Icons.hotel_rounded
                      : Icons.restaurant_rounded,
                  color: _statusColor,
                  size: 28,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking['customerName']?.toString() ?? 'Guest',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: Color(0xff111827),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      booking['businessName']?.toString() ?? '',
                      style: const TextStyle(
                        color: Color(0xff6B7280),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: _statusColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(
                  localizedStatus,
                  style: TextStyle(
                    color: _statusColor,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // معلومات الحجز
          Row(
            children: [
              Expanded(
                child: _BookingInfoItem(
                  icon: Icons.calendar_today_rounded,
                  title: l10n.date,
                  value: booking['date']?.toString() ?? '',
                ),
              ),
              Expanded(
                child: _BookingInfoItem(
                  icon: Icons.access_time_rounded,
                  title: l10n.time,
                  value: booking['time']?.toString() ?? '',
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _BookingInfoItem(
                  icon: Icons.people_alt_rounded,
                  title: l10n.participants,
                  value: l10n.guests(booking['guests']?.toString() ?? '0'),
                ),
              ),
              Expanded(
                child: _BookingInfoItem(
                  icon: Icons.payments_rounded,
                  title: l10n.price,
                  value: booking['price']?.toString() ?? '',
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // ── الأزرار ─────────────────────────────────────────
          Row(
            children: [
              // Details → BookingDetailsPage
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BookingDetailsPage(booking: booking),
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    side: const BorderSide(color: Color(0xffD1D5DB)),
                  ),
                  child: Text(
                    l10n.viewDetails,
                    style: const TextStyle(
                      color: Color(0xff111827),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Manage → BookingManagePage
              Expanded(
                child: ElevatedButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BookingManagePage(
                        booking: booking,
                        onStatusChanged: onStatusChanged,
                      ),
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    backgroundColor: const Color(0xff111827),
                    minimumSize: const Size(double.infinity, 52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    l10n.manage,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// عنصر معلومة واحدة
// ─────────────────────────────────────────────────────────────
class _BookingInfoItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _BookingInfoItem({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xffF3F4F6),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, size: 18, color: const Color(0xff6B7280)),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xff9CA3AF),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: Color(0xff111827),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
