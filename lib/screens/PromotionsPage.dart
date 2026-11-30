import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:travel_guide/l10n/generated/app_localizations.dart';
import '../Services/promotion_service.dart';
import '../Services/api_client.dart';

class PromotionModel {
  final String id;
  final String title;
  final String description;
  final String code;
  final String discount;
  final DateTime expiryDate;
  final bool isUsed;
  final String? businessName;
  final String? businessLogo;

  PromotionModel({
    required this.id,
    required this.title,
    required this.description,
    required this.code,
    required this.discount,
    required this.expiryDate,
    this.isUsed = false,
    this.businessName,
    this.businessLogo,
  });

  factory PromotionModel.fromJson(Map<String, dynamic> json) {
    return PromotionModel(
      id: json['id'].toString(),
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      code: json['promo_code']?.toString() ?? json['code']?.toString() ?? '',
      discount: json['discount']?.toString() ?? '0',
      expiryDate: DateTime.tryParse(json['expiry_date']?.toString() ?? '') ?? DateTime.now(),
      isUsed: json['is_used'] == true || json['is_used'] == 1,
      businessName: json['business_name']?.toString(),
      businessLogo: json['business_logo']?.toString(),
    );
  }
}

//  صفحة العروض

class PromotionsPage extends StatefulWidget {
  const PromotionsPage({super.key});

  @override
  State<PromotionsPage> createState() => _PromotionsPageState();
}

class _PromotionsPageState extends State<PromotionsPage> {
  bool isLoading = true;
  List<PromotionModel> promotions = [];
  final _promotionService = PromotionService();

  @override
  void initState() {
    super.initState();
    fetchPromotions();
  }

  Future<void> fetchPromotions() async {
    setState(() => isLoading = true);
    try {
      final data = await _promotionService.getActivePromotions();
      if (!mounted) return;
      setState(() {
        promotions = data.map((e) => PromotionModel.fromJson(e)).toList();
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(apiErrorMessage(e)),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  //  نسخ كود العرض
  Future<void> copyCode(String code) async {
    final normalizedCode = code.trim();
    if (normalizedCode.isEmpty) return;

    await Clipboard.setData(ClipboardData(text: normalizedCode));
    if (!mounted) return;

    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.codeCopied(code)),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  //  تنسيق تاريخ الانتهاء
  String formatExpiry(BuildContext context, DateTime date) {
    final l10n = AppLocalizations.of(context);
    final diff = date.difference(DateTime.now()).inDays;
    if (diff < 0) return l10n.expired;
    if (diff == 0) return l10n.expiresToday;
    if (diff == 1) return l10n.expiresTomorrow;
    return l10n.expiresInDays(diff);
  }

  //  لون حسب الحالة
  Color expiryColor(DateTime date, bool isUsed) {
    if (isUsed) return Colors.grey;
    final today = DateTime.now();
    final expiryDay = DateTime(date.year, date.month, date.day);
    final todayDay = DateTime(today.year, today.month, today.day);
    if (expiryDay.isBefore(todayDay)) return Colors.red;
    return Colors.green;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.promotions)),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : promotions.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.local_offer_outlined,
                    size: 70,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.noPromotionsAvailable,
                    style: const TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: fetchPromotions,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: promotions.length,
                itemBuilder: (context, index) {
                  final promo = promotions[index];
                  final now = DateTime.now();
                  final expiryDay = DateTime(
                    promo.expiryDate.year,
                    promo.expiryDate.month,
                    promo.expiryDate.day,
                  );
                  final today = DateTime(now.year, now.month, now.day);
                  final isExpired = expiryDay.isBefore(today);
                  final isDisabled = promo.isUsed || isExpired;

                  return Opacity(
                    opacity: isDisabled ? 0.5 : 1.0,
                    child: Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Business Info Header
                            if (promo.businessName != null) ...[
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 12,
                                    backgroundColor: Colors.deepOrangeAccent.withOpacity(0.1),
                                    backgroundImage: promo.businessLogo != null 
                                      ? NetworkImage(promo.businessLogo!) 
                                      : null,
                                    child: promo.businessLogo == null
                                      ? Text(
                                          promo.businessName![0].toUpperCase(),
                                          style: const TextStyle(fontSize: 10, color: Colors.deepOrangeAccent, fontWeight: FontWeight.bold),
                                        )
                                      : null,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    promo.businessName!,
                                    style: TextStyle(
                                      color: Colors.grey.shade700,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                            ],

                            // العنوان والخصم
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.deepOrangeAccent,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    "${promo.discount} ${l10n.off}",
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    promo.title,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                if (promo.isUsed)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade200,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      l10n.used,
                                      style: const TextStyle(
                                        color: Colors.grey,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                              ],
                            ),

                            const SizedBox(height: 10),

                            // الوصف
                            Text(
                              promo.description,
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 13,
                                height: 1.5,
                              ),
                            ),

                            const SizedBox(height: 14),

                            const Divider(height: 1),

                            const SizedBox(height: 14),

                            // الكود و زر النسخ
                            Row(
                              children: [
                                Expanded(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 10,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade100,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: Colors.grey.shade300,
                                        style: BorderStyle.solid,
                                      ),
                                    ),
                                    child: Text(
                                      promo.code,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                        letterSpacing: 2,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                ElevatedButton.icon(
                                  onPressed: isDisabled
                                      ? null
                                      : () => copyCode(promo.code),
                                  icon: const Icon(Icons.copy, size: 16),
                                  label: Text(l10n.copy),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.deepOrangeAccent,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 10),

                            // تاريخ الانتهاء
                            Row(
                              children: [
                                Icon(
                                  Icons.access_time,
                                  size: 14,
                                  color: expiryColor(
                                    promo.expiryDate,
                                    promo.isUsed,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  formatExpiry(context, promo.expiryDate),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: expiryColor(
                                      promo.expiryDate,
                                      promo.isUsed,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
