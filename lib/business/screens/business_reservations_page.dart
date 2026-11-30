// ============================================================
// business_reservations_page.dart — صفحة إدارة حجوزات المطعم
// ============================================================

import 'package:flutter/material.dart';
import 'package:travel_guide/l10n/generated/app_localizations.dart';
import '../dashboard/business_main.dart';
import '../../Services/business_service.dart';
import '../../Services/api_client.dart';
import 'restaurant_tables_page.dart';

class BusinessReservationsPage extends StatefulWidget {
  final BusinessManager manager;
  const BusinessReservationsPage({super.key, required this.manager});

  @override
  State<BusinessReservationsPage> createState() =>
      _BusinessReservationsPageState();
}

class _BusinessReservationsPageState extends State<BusinessReservationsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = true;
  List<Map<String, dynamic>> _reservations = [];
  String _searchQuery = '';
  String? _errorMessage;
  final BusinessService _businessService = BusinessService();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadReservations();
  }

  Future<void> _loadReservations() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final bookings = await _businessService.getBookings();
      if (!mounted) return;
      setState(() {
        _reservations = bookings
            .where(
              (item) => item['type']?.toString().toLowerCase() == 'restaurant',
            )
            .map(
              (item) => {
                ...item,
                'guestName': item['customerName']?.toString() ?? 'Guest',
                'seating': item['room']?.toString() ?? 'Table',
                'occasion': null,
                'specialReq': item['specialRequest'],
                'ref': item['booking_ref']?.toString() ?? item['id'].toString(),
                'status': item['status']?.toString().toLowerCase() ?? 'pending',
              },
            )
            .toList();
      });
    } catch (error) {
      if (mounted) setState(() => _errorMessage = apiErrorMessage(error));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  List<Map<String, dynamic>> _filteredReservations(String status) {
    return _reservations.where((r) {
      final matchStatus = r['status'] == status;
      final matchSearch =
          _searchQuery.isEmpty ||
          r['guestName'].toLowerCase().contains(_searchQuery.toLowerCase()) ||
          r['ref'].toLowerCase().contains(_searchQuery.toLowerCase());
      return matchStatus && matchSearch;
    }).toList();
  }

  Future<void> _updateStatus(String id, String newStatus) async {
    final l10n = AppLocalizations.of(context);
    final reservation = _reservations.firstWhere(
      (r) => r['id'].toString() == id,
    );
    final previous = reservation['status'];
    setState(() {
      final idx = _reservations.indexWhere((r) => r['id'].toString() == id);
      if (idx != -1) _reservations[idx]['status'] = newStatus;
    });
    try {
      await _businessService.updateBookingStatus(
        id,
        newStatus == 'cancelled' ? 'canceled' : newStatus,
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => reservation['status'] = previous);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(apiErrorMessage(error)),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    if (mounted) {
      final statusText = newStatus == 'confirmed'
          ? l10n.confirmed
          : l10n.cancelled;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.reservationStatusUpdated(statusText)),
          backgroundColor: newStatus == 'confirmed' ? Colors.green : Colors.red,
        ),
      );
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          l10n.reservationsTitle,
          style: const TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        actions: [
          Tooltip(
            message: l10n.tables,
            child: IconButton(
              icon: const Icon(
                Icons.table_restaurant,
                color: Colors.deepOrangeAccent,
              ),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => RestaurantTablesPage(manager: widget.manager),
                ),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.grey),
            onPressed: _loadReservations,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.deepOrangeAccent,
          unselectedLabelColor: Colors.grey,
          indicatorColor: Colors.deepOrangeAccent,
          indicatorWeight: 3,
          tabs: [
            Tab(
              text:
                  '${l10n.pending} (${_filteredReservations('pending').length})',
            ),
            Tab(
              text:
                  '${l10n.confirmed} (${_filteredReservations('confirmed').length})',
            ),
            Tab(
              text:
                  '${l10n.completed} (${_filteredReservations('completed').length})',
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: TextField(
              onChanged: (v) => setState(() => _searchQuery = v),
              decoration: InputDecoration(
                hintText: l10n.searchReservationsHint,
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                filled: true,
                fillColor: const Color(0xFFF5F6FA),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: Colors.deepOrangeAccent,
                    ),
                  )
                : _errorMessage != null && _reservations.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(_errorMessage!),
                        TextButton(
                          onPressed: _loadReservations,
                          child: Text(l10n.retry),
                        ),
                      ],
                    ),
                  )
                : TabBarView(
                    controller: _tabController,
                    children: [
                      _buildList('pending', l10n),
                      _buildList('confirmed', l10n),
                      _buildList('completed', l10n),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildList(String status, AppLocalizations l10n) {
    final items = _filteredReservations(status);
    if (items.isEmpty) {
      final statusLabel = status == 'pending'
          ? l10n.pending
          : status == 'confirmed'
          ? l10n.confirmed
          : l10n.completed;
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.table_restaurant_outlined,
              size: 60,
              color: Colors.grey[300],
            ),
            const SizedBox(height: 12),
            Text(
              l10n.noReservationsWithStatus(statusLabel),
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }
    return RefreshIndicator(
      color: Colors.deepOrangeAccent,
      onRefresh: _loadReservations,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: items.length,
        itemBuilder: (_, i) => _reservationCard(items[i], l10n),
      ),
    );
  }

  Widget _reservationCard(Map<String, dynamic> res, AppLocalizations l10n) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: Colors.deepOrangeAccent.withOpacity(0.1),
                  child: Text(
                    res['guestName'][0],
                    style: const TextStyle(
                      color: Colors.deepOrangeAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        res['guestName'],
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        '${l10n.guests(res['guests']?.toString() ?? '0')} · ${res['seating']}',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        l10n.refLabel(res['ref']?.toString() ?? ''),
                        style: const TextStyle(
                          color: Colors.deepOrangeAccent,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                _statusBadge(res['status'], l10n),
              ],
            ),
          ),

          // Info row
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 14),
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F6FA),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                _infoChip(
                  Icons.calendar_today_outlined,
                  res['date']?.toString() ?? '',
                ),
                const SizedBox(width: 12),
                _infoChip(
                  Icons.access_time_outlined,
                  res['time']?.toString() ?? '',
                ),
                if (res['occasion'] != null) ...[
                  const SizedBox(width: 12),
                  _infoChip(
                    Icons.celebration_outlined,
                    res['occasion']?.toString() ?? '',
                  ),
                ],
              ],
            ),
          ),

          // Special request
          if (res['specialReq'] != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.note_outlined, size: 14, color: Colors.grey),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      res['specialReq'],
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // Actions
          if (res['status'] == 'pending')
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(
                        Icons.close,
                        color: Colors.red,
                        size: 16,
                      ),
                      label: Text(
                        l10n.decline,
                        style: const TextStyle(color: Colors.red, fontSize: 13),
                      ),
                      onPressed: () =>
                          _updateStatus(res['id'].toString(), 'cancelled'),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.red),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: const Icon(
                        Icons.check,
                        color: Colors.white,
                        size: 16,
                      ),
                      label: Text(
                        l10n.confirm,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                        ),
                      ),
                      onPressed: () =>
                          _updateStatus(res['id'].toString(), 'confirmed'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        elevation: 0,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            const SizedBox(height: 10),
        ],
      ),
    );
  }

  Widget _infoChip(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: Colors.grey),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
      ],
    );
  }

  Widget _statusBadge(String status, AppLocalizations l10n) {
    Color color;
    String label;
    switch (status.toLowerCase()) {
      case 'pending':
        color = Colors.orange;
        label = l10n.pending;
        break;
      case 'confirmed':
        color = Colors.green;
        label = l10n.confirmed;
        break;
      case 'completed':
        color = Colors.grey;
        label = l10n.completed;
        break;
      default:
        color = Colors.red;
        label = l10n.cancelled;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
