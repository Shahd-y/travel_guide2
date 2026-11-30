// ============================================================
// business_promotions_page.dart — صفحة العروض والترويج
// ============================================================

import 'package:flutter/material.dart';
import 'package:travel_guide/l10n/generated/app_localizations.dart';

import '../dashboard/business_main.dart';
import '../../Services/business_service.dart';
import '../../Services/api_client.dart';

class BusinessPromotionsPage extends StatefulWidget {
  final BusinessManager manager;
  const BusinessPromotionsPage({super.key, required this.manager});

  @override
  State<BusinessPromotionsPage> createState() => _BusinessPromotionsPageState();
}

class _BusinessPromotionsPageState extends State<BusinessPromotionsPage> {
  final BusinessService _businessService = BusinessService();
  bool _isLoading = true;
  String? _errorMessage;
  final List<Map<String, dynamic>> _promotions = [];

  @override
  void initState() {
    super.initState();
    _loadPromotions();
  }

  Future<void> _loadPromotions() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final data = await _businessService.getPromotions();
      if (!mounted) return;
      setState(() {
        _promotions
          ..clear()
          ..addAll(
            data.map((item) {
              final daysLeft = _daysLeft(item);
              final expired = daysLeft != null
                  ? daysLeft < 0
                  : item['expires_in']?.toString().toLowerCase() == 'expired';
              final expiring = !expired && daysLeft != null && daysLeft <= 7;
              return {
                ...item,
                'discount':
                    '${item['discount'] ?? item['discount_value'] ?? 0}%',
                'startDate': item['start_date']?.toString() ?? '',
                'endDate':
                    item['expires_in']?.toString() ??
                    item['expiry_date']?.toString() ??
                    '',
                'status': expired
                    ? 'expired'
                    : (expiring ? 'expiring' : 'active'),
                'color': expired
                    ? Colors.grey
                    : (expiring ? Colors.orange : Colors.green),
                'usageCount':
                    int.tryParse(item['usage_count']?.toString() ?? '') ?? 0,
              };
            }),
          );
      });
    } catch (error) {
      if (mounted) setState(() => _errorMessage = apiErrorMessage(error));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _date(DateTime value) =>
      '${value.year.toString().padLeft(4, '0')}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';

  int? _daysLeft(Map<String, dynamic> item) {
    final expiryDate = DateTime.tryParse(item['expiry_date']?.toString() ?? '');
    if (expiryDate != null) {
      final today = DateTime.now();
      final startOfToday = DateTime(today.year, today.month, today.day);
      final expiryDay = DateTime(
        expiryDate.year,
        expiryDate.month,
        expiryDate.day,
      );
      return expiryDay.difference(startOfToday).inDays;
    }

    final expiresIn = item['expires_in']?.toString().toLowerCase();
    if (expiresIn == null) return null;
    if (expiresIn == 'expired') return -1;

    final match = RegExp(r'expires in (\d+) days?').firstMatch(expiresIn);
    return match == null ? null : int.tryParse(match.group(1)!);
  }

  Future<void> _deletePromotion(Map<String, dynamic> promotion) async {
    try {
      await _businessService.deletePromotion(promotion['id'].toString());
      if (mounted) setState(() => _promotions.remove(promotion));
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
          l10n.promotions,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        actions: [
          TextButton.icon(
            onPressed: _showAddPromotionSheet,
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
          : _errorMessage != null && _promotions.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_errorMessage!),
                  TextButton(
                    onPressed: _loadPromotions,
                    child: Text(l10n.retry),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: _loadPromotions,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Summary Cards ──────────────────────────────────
                    _buildSummaryRow(l10n),
                    const SizedBox(height: 24),

                    // ── Promotions List ────────────────────────────────
                    Text(
                      l10n.allPromotions,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ..._promotions.map((p) => _buildPromotionCard(p, l10n)),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildSummaryRow(AppLocalizations l10n) {
    final active = _promotions.where((p) => p['status'] == 'active').length;
    final expiring = _promotions.where((p) => p['status'] == 'expiring').length;
    final totalUsage = _promotions.fold<int>(
      0,
      (sum, p) => sum + (p['usageCount'] as int),
    );

    return Row(
      children: [
        _summaryCard(
          l10n.active,
          '$active',
          Colors.green,
          Icons.check_circle_outline,
        ),
        const SizedBox(width: 10),
        _summaryCard(
          l10n.expiringSoon,
          '$expiring',
          Colors.orange,
          Icons.timer_outlined,
        ),
        const SizedBox(width: 10),
        _summaryCard(
          l10n.totalUses,
          '$totalUsage',
          Colors.blue,
          Icons.bar_chart,
        ),
      ],
    );
  }

  Widget _summaryCard(String label, String value, Color color, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            Text(
              label,
              style: const TextStyle(color: Colors.grey, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPromotionCard(
    Map<String, dynamic> promo,
    AppLocalizations l10n,
  ) {
    final color = promo['color'] as Color;
    final isExpired = promo['status'] == 'expired';
    final isExpiring = promo['status'] == 'expiring';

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
        border: isExpiring
            ? Border.all(color: Colors.orange.withOpacity(0.4), width: 1.5)
            : null,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Discount Badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    promo['discount'],
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        promo['title'],
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        promo['description'],
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                // Status badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    isExpired
                        ? l10n.expiredStatus
                        : isExpiring
                        ? l10n.expiringStatus
                        : l10n.active,
                    style: TextStyle(
                      color: color,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 13,
                  color: Colors.grey,
                ),
                const SizedBox(width: 4),
                Text(
                  '${promo['startDate']} → ${promo['endDate']}',
                  style: const TextStyle(color: Colors.grey, fontSize: 11),
                ),
                const Spacer(),
                const Icon(Icons.people_outline, size: 13, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  l10n.uses(promo['usageCount']?.toString() ?? '0'),
                  style: const TextStyle(color: Colors.grey, fontSize: 11),
                ),
                if (!isExpired) ...[
                  const SizedBox(width: 12),
                  GestureDetector(
                    onTap: () => _showEditPromotionSheet(promo),
                    child: Text(
                      l10n.edit,
                      style: const TextStyle(
                        color: Colors.deepOrangeAccent,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: () => _deletePromotion(promo),
                  child: Text(
                    l10n.delete,
                    style: const TextStyle(
                      color: Colors.red,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showAddPromotionSheet() {
    _showPromotionSheet(null);
  }

  void _showEditPromotionSheet(Map<String, dynamic> promo) {
    _showPromotionSheet(promo);
  }

  void _showPromotionSheet(Map<String, dynamic>? existing) {
    final l10n = AppLocalizations.of(context);
    final titleController = TextEditingController(
      text: existing?['title'] ?? '',
    );
    final discountController = TextEditingController(
      text: existing?['discount']?.toString().replaceAll('%', '') ?? '',
    );
    final descController = TextEditingController(
      text: existing?['description'] ?? '',
    );
    final codeController = TextEditingController(
      text: existing?['promo_code']?.toString() ?? '',
    );

    DateTime startDate =
        DateTime.tryParse(existing?['start_date']?.toString() ?? '') ??
        DateTime.now();
    DateTime expiryDate =
        DateTime.tryParse(existing?['expiry_date']?.toString() ?? '') ??
        DateTime.now().add(const Duration(days: 30));

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => Container(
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
          child: SingleChildScrollView(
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
                  existing == null ? l10n.newPromotion : l10n.editPromotion,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                _inputField(titleController, l10n.promotionTitle, Icons.title),
                const SizedBox(height: 12),
                _inputField(
                  codeController,
                  "Promo Code (e.g. SAVE20)",
                  Icons.qr_code,
                ),
                const SizedBox(height: 12),
                _inputField(
                  discountController,
                  l10n.discountHint,
                  Icons.discount_outlined,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                _inputField(
                  descController,
                  l10n.context,
                  Icons.description_outlined,
                  maxLines: 2,
                ),
                const SizedBox(height: 16),

                // Date Pickers
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Start Date",
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                          const SizedBox(height: 4),
                          InkWell(
                            onTap: () async {
                              final picked = await showDatePicker(
                                context: context,
                                initialDate: startDate,
                                firstDate: DateTime.now().subtract(
                                  const Duration(days: 365),
                                ),
                                lastDate: DateTime.now().add(
                                  const Duration(days: 365),
                                ),
                              );
                              if (picked != null) {
                                setModalState(() => startDate = picked);
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.grey[100],
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(_date(startDate)),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Expiry Date",
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                          const SizedBox(height: 4),
                          InkWell(
                            onTap: () async {
                              final picked = await showDatePicker(
                                context: context,
                                initialDate: expiryDate,
                                firstDate: startDate,
                                lastDate: DateTime.now().add(
                                  const Duration(days: 365 * 2),
                                ),
                              );
                              if (picked != null) {
                                setModalState(() => expiryDate = picked);
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.grey[100],
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(_date(expiryDate)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      try {
                        await _businessService.savePromotion({
                          if (existing != null) 'id': existing['id'],
                          'title': titleController.text.trim(),
                          'description': descController.text.trim(),
                          'discount_value':
                              double.tryParse(discountController.text) ?? 0,
                          'code': codeController.text.trim().toUpperCase(),
                          'start_date': _date(startDate),
                          'expiry_date': _date(expiryDate),
                        });
                        if (!mounted) return;
                        Navigator.pop(ctx);
                        await _loadPromotions();
                      } catch (error) {
                        ScaffoldMessenger.of(ctx).showSnackBar(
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
                      existing == null
                          ? l10n.createPromotion
                          : l10n.saveChanges,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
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
