// ============================================================
// booking_details_page.dart — صفحة تفاصيل الحجز الكاملة
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:travel_guide/l10n/generated/app_localizations.dart';

class BookingDetailsPage extends StatelessWidget {
  final Map<String, dynamic> booking;

  const BookingDetailsPage({super.key, required this.booking});

  Color get _statusColor {
    final status = booking['status']?.toString().toLowerCase();
    switch (status) {
      case 'confirmed':
        return const Color(0xff10B981);
      case 'pending':
        return const Color(0xffF59E0B);
      case 'completed':
        return const Color(0xff3B82F6);
      case 'cancelled':
      case 'canceled':
      case 'rejected':
        return const Color(0xffEF4444);
      default:
        return Colors.grey;
    }
  }

  IconData get _typeIcon => booking['type']?.toString().toLowerCase() == 'hotel'
      ? Icons.hotel_rounded
      : Icons.restaurant_rounded;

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

    return Scaffold(
      backgroundColor: const Color(0xffF5F7FB),
      body: CustomScrollView(
        slivers: [
          // ── SliverAppBar مع خلفية ملونة ──────────────────────
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: const Color(0xff111827),
            leading: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.arrow_back_ios_new,
                  color: Colors.white,
                  size: 16,
                ),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xff1A1A2E), Color(0xff111827)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 56, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        // أيقونة النوع
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: _statusColor.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(_typeIcon, color: _statusColor, size: 26),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          booking['customerName']?.toString() ?? 'Guest',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Text(
                              booking['businessName']?.toString() ?? '',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.6),
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: _statusColor.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: _statusColor.withOpacity(0.4),
                                ),
                              ),
                              child: Text(
                                localizedStatus,
                                style: TextStyle(
                                  color: _statusColor,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // ── المحتوى ───────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // بطاقة معلومات الحجز الأساسية
                  _InfoCard(
                    title: l10n.bookingInfo,
                    icon: Icons.receipt_long_outlined,
                    children: [
                      _InfoRow(
                        Icons.calendar_today_rounded,
                        l10n.date,
                        booking['date']?.toString() ?? '',
                      ),
                      _InfoRow(
                        Icons.access_time_rounded,
                        l10n.time,
                        booking['time']?.toString() ?? '',
                      ),
                      _InfoRow(
                        Icons.people_alt_rounded,
                        l10n.participants,
                        l10n.guests(booking['guests']?.toString() ?? '0'),
                      ),
                      _InfoRow(
                        Icons.payments_rounded,
                        l10n.amount,
                        booking['price']?.toString() ?? '',
                        valueColor: const Color(0xff10B981),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // بطاقة تفاصيل الإقامة
                  _InfoCard(
                    title: l10n.stayDetails,
                    icon: Icons.meeting_room_outlined,
                    children: [
                      _InfoRow(
                        Icons.meeting_room_outlined,
                        l10n.roomTable,
                        booking['room']?.toString() ?? l10n.notAssigned,
                      ),
                      _InfoRow(
                        Icons.category_outlined,
                        l10n.category,
                        booking['type']?.toString() ?? '',
                      ),
                      _InfoRow(
                        Icons.note_alt_outlined,
                        l10n.subject, // Using subject for Special Request or add a specific key
                        booking['specialRequest']?.toString() ?? 'None',
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // بطاقة الدفع
                  _InfoCard(
                    title: l10n.paymentIssue, // Using existing key or add "Payment"
                    icon: Icons.credit_card_rounded,
                    children: [
                      _InfoRow(
                        Icons.credit_card_rounded,
                        l10n.method,
                        booking['paymentMethod']?.toString() ?? l10n.notSpecified,
                      ),
                      _InfoRow(
                        Icons.attach_money_rounded,
                        l10n.total,
                        booking['price']?.toString() ?? '',
                        valueColor: const Color(0xff10B981),
                      ),
                      _InfoRow(
                        Icons.history_rounded,
                        l10n.bookedOn,
                        booking['bookedOn']?.toString() ?? '—',
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // بطاقة رقم الحجز (قابل للنسخ)
                  GestureDetector(
                    onTap: () {
                      Clipboard.setData(
                        ClipboardData(
                          text: '#BK-${booking['customerName']?.toString().hashCode.abs()}',
                        ),
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(l10n.bookingIdCopied),
                          backgroundColor: const Color(0xff111827),
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xff111827),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.tag_rounded,
                            color: Colors.white54,
                            size: 18,
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.bookingId,
                                style: const TextStyle(
                                  color: Colors.white54,
                                  fontSize: 11,
                                ),
                              ),
                              Text(
                                '#BK-${booking['customerName']?.toString().hashCode.abs()}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.copy_rounded,
                                  color: Colors.white70,
                                  size: 14,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  l10n.copy,
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // زر الرجوع
                  SliverGoBackButton(label: l10n.goBack),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SliverGoBackButton extends StatelessWidget {
  final String label;
  const SliverGoBackButton({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: () => Navigator.pop(context),
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          side: const BorderSide(color: Color(0xffD1D5DB)),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: Color(0xff111827),
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

// ── بطاقة معلومات قابلة لإعادة الاستخدام ─────────────────────
class _InfoCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const _InfoCard({
    required this.title,
    required this.icon,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
            child: Row(
              children: [
                Icon(icon, size: 16, color: const Color(0xff6B7280)),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xff6B7280),
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xffF3F4F6)),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }
}

// ── صف معلومة واحدة ───────────────────────────────────────────
class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  const _InfoRow(this.icon, this.label, this.value, {this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xffF3F4F6),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 16, color: const Color(0xff6B7280)),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: const TextStyle(
                color: Color(0xff9CA3AF),
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: valueColor ?? const Color(0xff111827),
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
