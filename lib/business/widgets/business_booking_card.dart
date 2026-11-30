// ══════════════════════════════════════════════════════════════════════════════
//  business_booking_card.dart
//  Travel Guide App — Business Side › Widgets
//  Path: lib/business/bashboard/widgets/business_booking_card.dart
// ══════════════════════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';

class BusinessBookingCard extends StatelessWidget {
  final String customerName;
  final String businessName;
  final String date;
  final String time;
  final int guests;
  final String price;
  final String status;
  final String type;
  final VoidCallback? onDetails;
  final VoidCallback? onManage;

  const BusinessBookingCard({
    super.key,
    required this.customerName,
    required this.businessName,
    required this.date,
    required this.time,
    required this.guests,
    required this.price,
    required this.status,
    required this.type,
    this.onDetails,
    this.onManage,
  });

  // ── Status colour ──────────────────────────────────────────────────────────

  Color get _statusColor {
    switch (status) {
      case 'Confirmed':
        return const Color(0xff10B981);
      case 'Pending':
        return const Color(0xffF59E0B);
      case 'Completed':
        return const Color(0xff3B82F6);
      case 'Cancelled':
        return const Color(0xffEF4444);
      default:
        return Colors.grey;
    }
  }

  // ── Type icon ──────────────────────────────────────────────────────────────

  IconData get _typeIcon {
    switch (type) {
      case 'Hotel':
        return Icons.hotel_rounded;
      case 'Restaurant':
        return Icons.restaurant_rounded;
      case 'Café':
      case 'Cafe':
        return Icons.local_cafe_rounded;
      case 'Spa':
        return Icons.spa_rounded;
      case 'Experience':
        return Icons.explore_rounded;
      default:
        return Icons.store_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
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
          // ── Top row: avatar + name + status badge ────────────────────
          _TopRow(
            customerName: customerName,
            businessName: businessName,
            status: status,
            statusColor: _statusColor,
            typeIcon: _typeIcon,
          ),

          const SizedBox(height: 20),

          // ── Info grid ────────────────────────────────────────────────
          Row(
            children: [
              Expanded(
                child: _BookingInfoItem(
                  icon: Icons.calendar_today_rounded,
                  title: 'Date',
                  value: date,
                ),
              ),
              Expanded(
                child: _BookingInfoItem(
                  icon: Icons.access_time_rounded,
                  title: 'Time',
                  value: time,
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
                  title: 'Guests',
                  value: '$guests ${guests == 1 ? 'Person' : 'People'}',
                ),
              ),
              Expanded(
                child: _BookingInfoItem(
                  icon: Icons.payments_rounded,
                  title: 'Amount',
                  value: price,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // ── Action buttons ───────────────────────────────────────────
          _ActionButtons(onDetails: onDetails, onManage: onManage),
        ],
      ),
    );
  }
}

// ── Top row ───────────────────────────────────────────────────────────────────

class _TopRow extends StatelessWidget {
  final String customerName;
  final String businessName;
  final String status;
  final Color statusColor;
  final IconData typeIcon;

  const _TopRow({
    required this.customerName,
    required this.businessName,
    required this.status,
    required this.statusColor,
    required this.typeIcon,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Type icon container
        Container(
          height: 58,
          width: 58,
          decoration: BoxDecoration(
            color: statusColor.withOpacity(0.12),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Icon(typeIcon, color: statusColor, size: 28),
        ),

        const SizedBox(width: 14),

        // Name + business
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                customerName,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: Color(0xff111827),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                businessName,
                style: const TextStyle(
                  color: Color(0xff6B7280),
                  fontWeight: FontWeight.w500,
                  fontSize: 13.5,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),

        const SizedBox(width: 10),

        // Status badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: statusColor.withOpacity(0.12),
            borderRadius: BorderRadius.circular(30),
          ),
          child: Text(
            status,
            style: TextStyle(
              color: statusColor,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }
}

// ── Info item ─────────────────────────────────────────────────────────────────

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
                  fontSize: 13.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ── Action buttons ────────────────────────────────────────────────────────────

class _ActionButtons extends StatelessWidget {
  final VoidCallback? onDetails;
  final VoidCallback? onManage;

  const _ActionButtons({this.onDetails, this.onManage});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: onDetails ?? () {},
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              side: const BorderSide(color: Color(0xffD1D5DB)),
            ),
            child: const Text(
              'Details',
              style: TextStyle(
                color: Color(0xff111827),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton(
            onPressed: onManage ?? () {},
            style: ElevatedButton.styleFrom(
              elevation: 0,
              backgroundColor: const Color(0xff111827),
              minimumSize: const Size(double.infinity, 52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Text(
              'Manage',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
