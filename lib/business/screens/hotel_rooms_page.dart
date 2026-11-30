// ============================================================
// hotel_rooms_page.dart — صفحة إدارة الغرف للفندق
// ============================================================

import 'package:flutter/material.dart';
import 'package:travel_guide/l10n/generated/app_localizations.dart';

import '../dashboard/business_main.dart';
import '../../Services/business_service.dart';
import '../../Services/api_client.dart';

class HotelRoomsPage extends StatefulWidget {
  final BusinessManager manager;
  const HotelRoomsPage({super.key, required this.manager});

  @override
  State<HotelRoomsPage> createState() => _HotelRoomsPageState();
}

class _HotelRoomsPageState extends State<HotelRoomsPage> {
  final BusinessService _businessService = BusinessService();
  bool _isLoading = true;
  String? _errorMessage;
  final List<Map<String, dynamic>> _rooms = [];

  @override
  void initState() {
    super.initState();
    _loadRooms();
  }

  Future<void> _loadRooms() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final data = await _businessService.getHotelRooms();
      if (!mounted) return;
      setState(() {
        _rooms
          ..clear()
          ..addAll(data);
      });
    } catch (error) {
      if (mounted) setState(() => _errorMessage = apiErrorMessage(error));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteRoom(Map<String, dynamic> room) async {
    try {
      await _businessService.deleteRoom(room['id'].toString());
      if (mounted) setState(() => _rooms.remove(room));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(apiErrorMessage(error)),
        backgroundColor: Colors.red,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            size: 18,
            color: Colors.black87,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          l10n.roomAvailability, // Or add a specific key for Manage Rooms
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        actions: [
          TextButton.icon(
            onPressed: _showAddRoomSheet,
            icon: const Icon(Icons.add, color: Colors.deepOrangeAccent),
            label: Text(
              l10n.newLabel,
              style: const TextStyle(
                color: Colors.deepOrangeAccent,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null && _rooms.isEmpty
          ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(_errorMessage!),
              TextButton(onPressed: _loadRooms, child: Text(l10n.retry)),
            ]))
          : RefreshIndicator(
              onRefresh: _loadRooms,
              child: _rooms.isEmpty 
                ? Center(child: Text(l10n.noRoomAvailabilityData))
                : ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: _rooms.length,
                    itemBuilder: (context, index) => _buildRoomCard(_rooms[index], l10n),
                  ),
          ),
    );
  }

  Widget _buildRoomCard(Map<String, dynamic> room, AppLocalizations l10n) {
    final name = room['name']?.toString() ?? 'Room';
    final price = room['price_per_night']?.toString() ?? '0';
    final available = room['available_rooms']?.toString() ?? '0';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.deepOrangeAccent.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.hotel, color: Colors.deepOrangeAccent, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        '\$$price / ${l10n.night}',
                        style: const TextStyle(
                          color: Colors.deepOrangeAccent,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '$available ${l10n.available.toLowerCase()}',
                    style: const TextStyle(
                      color: Colors.blue,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(height: 1),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: () => _showEditRoomSheet(room),
                  icon: const Icon(Icons.edit, size: 16, color: Colors.blue),
                  label: Text(l10n.edit, style: const TextStyle(color: Colors.blue)),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: () => _deleteRoom(room),
                  icon: const Icon(Icons.delete_outline, size: 16, color: Colors.red),
                  label: Text(l10n.delete, style: const TextStyle(color: Colors.red)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showAddRoomSheet() {
    _showRoomSheet(null);
  }

  void _showEditRoomSheet(Map<String, dynamic> room) {
    _showRoomSheet(room);
  }

  void _showRoomSheet(Map<String, dynamic>? existing) {
    final l10n = AppLocalizations.of(context);
    final nameController = TextEditingController(text: existing?['name']?.toString() ?? '');
    final priceController = TextEditingController(text: existing?['price_per_night']?.toString() ?? '');
    final availableController = TextEditingController(text: existing?['available_rooms']?.toString() ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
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
              existing == null ? l10n.newLabel : l10n.edit,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            _inputField(nameController, l10n.roomType, Icons.hotel_outlined),
            const SizedBox(height: 12),
            _inputField(priceController, l10n.pricePerNightWithCurrency, Icons.attach_money, keyboardType: TextInputType.number),
            const SizedBox(height: 12),
            _inputField(availableController, l10n.available, Icons.numbers, keyboardType: TextInputType.number),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  try {
                    await _businessService.saveRoom({
                      if (existing != null) 'id': existing['id'],
                      'name': nameController.text.trim(),
                      'price_per_night': double.tryParse(priceController.text) ?? 0,
                      'available_rooms': int.tryParse(availableController.text) ?? 0,
                    });
                    if (!mounted) return;
                    Navigator.pop(context);
                    await _loadRooms();
                  } catch (error) {
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text(apiErrorMessage(error)),
                      backgroundColor: Colors.red,
                    ));
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepOrangeAccent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(
                  existing == null ? l10n.newLabel : l10n.saveChanges,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _inputField(
    TextEditingController controller,
    String hint,
    IconData icon, {
    int maxLines = 1,
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      style: const TextStyle(fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.grey, fontSize: 13),
        prefixIcon: Icon(icon, color: Colors.deepOrangeAccent, size: 18),
        filled: true,
        fillColor: const Color(0xFFF5F6FA),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    );
  }
}
