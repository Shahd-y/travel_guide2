// ============================================================
// restaurant_tables_page.dart — صفحة إدارة الطاولات للمطعم
// ============================================================

import 'package:flutter/material.dart';
import 'package:travel_guide/l10n/generated/app_localizations.dart';

import '../dashboard/business_main.dart';
import '../../Services/business_service.dart';
import '../../Services/api_client.dart';

class RestaurantTablesPage extends StatefulWidget {
  final BusinessManager manager;
  const RestaurantTablesPage({super.key, required this.manager});

  @override
  State<RestaurantTablesPage> createState() => _RestaurantTablesPageState();
}

class _RestaurantTablesPageState extends State<RestaurantTablesPage> {
  final BusinessService _businessService = BusinessService();
  bool _isLoading = true;
  String? _errorMessage;
  final List<Map<String, dynamic>> _tables = [];

  @override
  void initState() {
    super.initState();
    _loadTables();
  }

  Future<void> _loadTables() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final data = await _businessService.getRestaurantTables();
      if (!mounted) return;
      setState(() {
        _tables
          ..clear()
          ..addAll(data);
      });
    } catch (error) {
      if (mounted) setState(() => _errorMessage = apiErrorMessage(error));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteTable(Map<String, dynamic> table) async {
    try {
      await _businessService.deleteRestaurantTable(table['id'].toString());
      if (mounted) setState(() => _tables.remove(table));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(apiErrorMessage(error)),
          backgroundColor: Colors.red,
        ),
      );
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
          l10n.tables,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        actions: [
          TextButton.icon(
            onPressed: _showAddTableSheet,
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
          : _errorMessage != null && _tables.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_errorMessage!),
                  TextButton(onPressed: _loadTables, child: Text(l10n.retry)),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: _loadTables,
              child: _tables.isEmpty
                  ? const Center(child: Text("No tables added yet"))
                  : ListView.builder(
                      padding: const EdgeInsets.all(20),
                      itemCount: _tables.length,
                      itemBuilder: (context, index) =>
                          _buildTableCard(_tables[index], l10n),
                    ),
            ),
    );
  }

  Widget _buildTableCard(Map<String, dynamic> table, AppLocalizations l10n) {
    final number = table['table_number']?.toString() ?? 'N/A';
    final capacity = table['capacity']?.toString() ?? '0';
    final zone = table['zone']?.toString() ?? 'indoor';
    final price = table['price']?.toString() ?? '0.00';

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
                  child: const Icon(
                    Icons.restaurant,
                    color: Colors.deepOrangeAccent,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "${l10n.tableReservedReminder.split(' ').first} $number", // Using "Table" if possible
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        "${l10n.numberOfGuests}: $capacity",
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "${l10n.price}: \$$price",
                        style: const TextStyle(
                          color: Colors.deepOrangeAccent,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.teal.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    zone.toUpperCase(),
                    style: const TextStyle(
                      color: Colors.teal,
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
                  onPressed: () => _showEditTableSheet(table),
                  icon: const Icon(Icons.edit, size: 16, color: Colors.blue),
                  label: Text(
                    l10n.edit,
                    style: const TextStyle(color: Colors.blue),
                  ),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: () => _deleteTable(table),
                  icon: const Icon(
                    Icons.delete_outline,
                    size: 16,
                    color: Colors.red,
                  ),
                  label: Text(
                    l10n.delete,
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showAddTableSheet() {
    _showTableSheet(null);
  }

  void _showEditTableSheet(Map<String, dynamic> table) {
    _showTableSheet(table);
  }

  void _showTableSheet(Map<String, dynamic>? existing) {
    final l10n = AppLocalizations.of(context);
    final numberController = TextEditingController(
      text: existing?['table_number']?.toString() ?? '',
    );
    final capacityController = TextEditingController(
      text: existing?['capacity']?.toString() ?? '',
    );
    final priceController = TextEditingController(
      text: existing?['price']?.toString() ?? '',
    );
    String selectedZone = existing?['zone']?.toString() ?? 'indoor';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setModalState) => Container(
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
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              _inputField(numberController, "Table Number", Icons.tag),
              const SizedBox(height: 12),
              _inputField(
                capacityController,
                l10n.numberOfGuests,
                Icons.group_outlined,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              _inputField(
                priceController,
                l10n.price,
                Icons.attach_money,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                "Zone",
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _zoneChip(
                    "indoor",
                    selectedZone,
                    (v) => setModalState(() => selectedZone = v),
                  ),
                  const SizedBox(width: 8),
                  _zoneChip(
                    "outdoor",
                    selectedZone,
                    (v) => setModalState(() => selectedZone = v),
                  ),
                  const SizedBox(width: 8),
                  _zoneChip(
                    "VIP",
                    selectedZone,
                    (v) => setModalState(() => selectedZone = v),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    final price = double.tryParse(priceController.text.trim());
                    if (price == null || price < 0) {
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text(l10n.price)));
                      return;
                    }
                    try {
                      await _businessService.saveRestaurantTable({
                        if (existing != null) 'id': existing['id'],
                        'table_number': numberController.text.trim(),
                        'capacity': int.tryParse(capacityController.text) ?? 1,
                        'zone': selectedZone,
                        'price': price,
                      });
                      if (!mounted) return;
                      Navigator.pop(context);
                      await _loadTables();
                    } catch (error) {
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(apiErrorMessage(error)),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepOrangeAccent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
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
      ),
    );
  }

  Widget _zoneChip(
    String zone,
    String current,
    ValueChanged<String> onSelected,
  ) {
    final isSelected = zone == current;
    return GestureDetector(
      onTap: () => onSelected(zone),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.deepOrangeAccent : Colors.grey[100],
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? Colors.deepOrangeAccent : Colors.grey[300]!,
          ),
        ),
        child: Text(
          zone.toUpperCase(),
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black87,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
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
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
      ),
    );
  }
}
