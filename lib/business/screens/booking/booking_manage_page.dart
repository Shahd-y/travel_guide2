// ============================================================
// booking_manage_page.dart — صفحة إدارة الحجز
// الإجراءات المتاحة تتغير تلقائياً حسب حالة الحجز:
//   Pending   → قبول أو رفض
//   Confirmed → إتمام أو إلغاء
//   Completed / Cancelled → عرض للقراءة فقط
// ============================================================

import 'package:flutter/material.dart';
import 'package:travel_guide/l10n/generated/app_localizations.dart';
import '../../../Services/business_service.dart';
import '../../../Services/api_client.dart';

class BookingManagePage extends StatefulWidget {
  final Map<String, dynamic> booking;
  final void Function(String newStatus) onStatusChanged;

  const BookingManagePage({
    super.key,
    required this.booking,
    required this.onStatusChanged,
  });

  @override
  State<BookingManagePage> createState() => _BookingManagePageState();
}

class _BookingManagePageState extends State<BookingManagePage> {
  late String _currentStatus;
  final TextEditingController _messageController = TextEditingController();
  bool _sendingMessage = false;
  final BusinessService _businessService = BusinessService();

  @override
  void initState() {
    super.initState();
    _currentStatus = widget.booking['status']?.toString() ?? 'Pending';
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Color get _statusColor {
    final status = _currentStatus.toLowerCase();
    if (status == 'confirmed') return const Color(0xff10B981);
    if (status == 'pending') return const Color(0xffF59E0B);
    if (status == 'completed') return const Color(0xff3B82F6);
    if (status == 'cancelled' || status == 'canceled' || status == 'rejected') return const Color(0xffEF4444);
    return Colors.grey;
  }

  // ── تغيير الحالة مع تأكيد ─────────────────────────────────
  void _changeStatus(String newStatus, String actionLabel, Color color) {
    final l10n = AppLocalizations.of(context);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          l10n.confirmAction,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
        content: Text(
          l10n.confirmActionPrompt(actionLabel),
          style: const TextStyle(color: Color(0xff6B7280)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              l10n.cancel,
              style: const TextStyle(color: Color(0xff6B7280)),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context); // أغلق الـ Dialog
              setState(() => _currentStatus = newStatus);
              widget.onStatusChanged(newStatus);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(l10n.actionSuccess(actionLabel)),
                  backgroundColor: color,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: color,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              actionLabel,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── إرسال رسالة للعميل ────────────────────────────────────
  void _sendMessage() async {
    final l10n = AppLocalizations.of(context);
    if (_messageController.text.trim().isEmpty) return;
    setState(() => _sendingMessage = true);
    try {
      await _businessService.sendBookingMessage(
        widget.booking['id']?.toString() ?? '',
        _messageController.text,
      );
      if (!mounted) return;
      final name = widget.booking['customerName']?.toString() ?? 'Guest';
      _messageController.clear();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('${l10n.message} sent to $name'), // Should use a proper key but using message sent pattern
        backgroundColor: const Color(0xff111827),
      ));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(apiErrorMessage(error)),
        backgroundColor: Colors.red,
      ));
    } finally {
      if (mounted) setState(() => _sendingMessage = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final statusLower = _currentStatus.toLowerCase();
    final isReadOnly = statusLower == 'completed' || statusLower == 'cancelled' || statusLower == 'canceled' || statusLower == 'rejected';

    return Scaffold(
      backgroundColor: const Color(0xffF5F7FB),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(
            Icons.arrow_back_ios_new,
            size: 18,
            color: Color(0xff111827),
          ),
        ),
        title: Text(
          l10n.manageBooking,
          style: const TextStyle(
            color: Color(0xff111827),
            fontWeight: FontWeight.w700,
            fontSize: 20,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── بطاقة ملخص الحجز ──────────────────────────────
            _buildSummaryCard(l10n),
            const SizedBox(height: 20),

            // ── الحالة الحالية ─────────────────────────────────
            _buildStatusBanner(isReadOnly, l10n),
            const SizedBox(height: 20),

            // ── أزرار الإجراءات (حسب الحالة) ──────────────────
            if (!isReadOnly) ...[
              _buildSectionLabel(l10n.actions),
              const SizedBox(height: 12),
              _buildActions(l10n),
              const SizedBox(height: 20),
            ],

            // ── إرسال رسالة للعميل ─────────────────────────────
            _buildSectionLabel(l10n.messageCustomer),
            const SizedBox(height: 12),
            _buildMessageSection(l10n),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(18),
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
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: _statusColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              widget.booking['type']?.toString().toLowerCase() == 'hotel'
                  ? Icons.hotel_rounded
                  : Icons.restaurant_rounded,
              color: _statusColor,
              size: 26,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.booking['customerName']?.toString() ?? 'Guest',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Color(0xff111827),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  widget.booking['businessName']?.toString() ?? '',
                  style: const TextStyle(
                    color: Color(0xff6B7280),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${widget.booking['date']} · ${widget.booking['time']} · ${l10n.guests(widget.booking['guests']?.toString() ?? '0')}',
                  style: const TextStyle(
                    color: Color(0xff9CA3AF),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Text(
            widget.booking['price']?.toString() ?? '',
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 18,
              color: Color(0xff111827),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBanner(bool isReadOnly, AppLocalizations l10n) {
    final statusLabel = _currentStatus;
    final localizedStatus = statusLabel.toLowerCase() == 'confirmed' 
        ? l10n.confirmed 
        : statusLabel.toLowerCase() == 'pending' 
            ? l10n.pending 
            : statusLabel.toLowerCase() == 'completed' 
                ? l10n.completed 
                : (statusLabel.toLowerCase() == 'cancelled' || statusLabel.toLowerCase() == 'canceled' || statusLabel.toLowerCase() == 'rejected') 
                    ? l10n.cancelled 
                    : statusLabel;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _statusColor.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _statusColor.withOpacity(0.25)),
      ),
      child: Row(
        children: [
          Icon(
            isReadOnly
                ? Icons.lock_outline_rounded
                : Icons.pending_actions_rounded,
            color: _statusColor,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.currentStatusLabel(localizedStatus),
                  style: TextStyle(
                    color: _statusColor,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isReadOnly
                      ? l10n.bookingClosed
                      : _currentStatus.toLowerCase() == 'pending'
                      ? l10n.waitingForApproval
                      : l10n.canCompleteOrCancel,
                  style: TextStyle(
                    color: _statusColor.withOpacity(0.7),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActions(AppLocalizations l10n) {
    final status = _currentStatus.toLowerCase();
    if (status == 'pending') {
      return Column(
        children: [
          _ActionButton(
            label: l10n.confirmBookingLabel,
            sublabel: l10n.acceptReservationRequest,
            icon: Icons.check_circle_outline_rounded,
            color: const Color(0xff10B981),
            onTap: () =>
                _changeStatus('Confirmed', l10n.confirmed.toLowerCase(), const Color(0xff10B981)),
          ),
          const SizedBox(height: 12),
          _ActionButton(
            label: l10n.rejectBookingLabel,
            sublabel: l10n.declineReservationRequest,
            icon: Icons.cancel_outlined,
            color: const Color(0xffEF4444),
            onTap: () =>
                _changeStatus('Cancelled', l10n.cancelled.toLowerCase(), const Color(0xffEF4444)),
          ),
        ],
      );
    } else if (status == 'confirmed') {
      return Column(
        children: [
          _ActionButton(
            label: l10n.markAsCompletedLabel,
            sublabel: l10n.guestCheckedOut,
            icon: Icons.task_alt_rounded,
            color: const Color(0xff3B82F6),
            onTap: () =>
                _changeStatus('Completed', l10n.completed.toLowerCase(), const Color(0xff3B82F6)),
          ),
          const SizedBox(height: 12),
          _ActionButton(
            label: l10n.cancelBookingLabel,
            sublabel: l10n.cancelConfirmedReservation,
            icon: Icons.cancel_outlined,
            color: const Color(0xffEF4444),
            onTap: () =>
                _changeStatus('Cancelled', l10n.cancelled.toLowerCase(), const Color(0xffEF4444)),
          ),
        ],
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildMessageSection(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(16),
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
          Text(
            l10n.sendMessageTo(widget.booking['customerName']?.toString() ?? 'Guest'),
            style: const TextStyle(
              color: Color(0xff6B7280),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _messageController,
            maxLines: 3,
            style: const TextStyle(fontSize: 14, color: Color(0xff111827)),
            decoration: InputDecoration(
              hintText: l10n.typeMessageHere,
              hintStyle: const TextStyle(
                color: Color(0xff9CA3AF),
                fontSize: 13,
              ),
              filled: true,
              fillColor: const Color(0xffF9FAFB),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: Color(0xffE5E7EB)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: Color(0xffE5E7EB)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: Color(0xff111827)),
              ),
              contentPadding: const EdgeInsets.all(14),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _sendingMessage ? null : _sendMessage,
              icon: _sendingMessage
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.send_rounded, size: 18),
              label: Text(_sendingMessage ? l10n.sending : l10n.sendMessage),
              style: ElevatedButton.styleFrom(
                elevation: 0,
                backgroundColor: const Color(0xff111827),
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                textStyle: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(String label) => Text(
    label,
    style: const TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w800,
      color: Color(0xff111827),
    ),
  );
}

// ── زر إجراء واحد ─────────────────────────────────────────────
class _ActionButton extends StatelessWidget {
  final String label;
  final String sublabel;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.label,
    required this.sublabel,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: color.withOpacity(0.07),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: color.withOpacity(0.25)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    sublabel,
                    style: TextStyle(
                      color: color.withOpacity(0.6),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: color.withOpacity(0.5),
              size: 22,
            ),
          ],
        ),
      ),
    );
  }
}
