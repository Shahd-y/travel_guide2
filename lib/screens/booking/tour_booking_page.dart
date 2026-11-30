import 'package:flutter/material.dart';

import '../../Services/auth_service.dart';
import '../../Services/booking_service.dart';
import '../../Services/api_client.dart';
import '../../models/place_model.dart';
import '../../widgets/ticket_counter.dart';

class TourBookingPage extends StatefulWidget {
  final PlaceModel place;
  const TourBookingPage({super.key, required this.place});

  @override
  State<TourBookingPage> createState() => _TourBookingPageState();
}

class _TourBookingPageState extends State<TourBookingPage> {
  DateTime? _selectedDate;
  int _participants = 1;
  bool _isLoading = false;
  late final BookingService _bookingService;

  double get _total => (widget.place.price ?? 0) * _participants;

  @override
  void initState() {
    super.initState();
    _bookingService = BookingService();
  }

  Future<String?> _askForPromotionCode() async {
    final controller = TextEditingController();
    final code = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Promotion code'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.characters,
          decoration: const InputDecoration(
            hintText: 'Enter code if you have one',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, ''),
            child: const Text('Skip'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text),
            child: const Text('Apply'),
          ),
        ],
      ),
    );
    controller.dispose();
    return code;
  }

  Future<void> _confirmBooking() async {
    if (_selectedDate == null) {
      _showError("Please select a date");
      return;
    }

    final promoCode = await _askForPromotionCode();
    if (!mounted || promoCode == null) return;

    setState(() => _isLoading = true);
    late final TourBookingResponse booking;
    try {
      final session = await AuthService.getSessionData();
      booking = await _bookingService.createTourBooking(
        TourBookingRequest(
          tourId: widget.place.id,
          ticketsCount: _participants,
          bookingDate: _selectedDate!,
          userId: session['user_id'],
          promoCode: promoCode.trim().isEmpty ? null : promoCode.trim(),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      _showError(apiErrorMessage(error));
      return;
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.check_circle,
              color: Colors.deepOrangeAccent,
              size: 60,
            ),
            const SizedBox(height: 12),
            const Text(
              "Booking Confirmed!",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(widget.place.name, style: const TextStyle(color: Colors.grey)),
            if (booking.ticketCode.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                "Ref: ${booking.ticketCode}",
                style: const TextStyle(
                  color: Colors.black87,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 4),
            Text(
              "${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}  ·  $_participants person(s)",
              style: const TextStyle(color: Colors.grey, fontSize: 13),
            ),
            const SizedBox(height: 12),
            if (booking.promoError != null &&
                booking.promoError!.trim().isNotEmpty)
              Text(
                booking.promoError!,
                style: const TextStyle(color: Colors.red),
                textAlign: TextAlign.center,
              ),
            if (booking.originalFormattedTotal != null) ...[
              const SizedBox(height: 8),
              Text('Before discount: ${booking.originalFormattedTotal}'),
            ],
            if (booking.promoApplied && booking.discountFormatted != null) ...[
              const SizedBox(height: 4),
              Text('Discount: ${booking.discountFormatted}'),
            ],
            const SizedBox(height: 4),
            Text(
              "Final total: ${booking.formattedTotal ?? '\$${_total.toStringAsFixed(2)}'}",
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.deepOrangeAccent,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text(
              "Done",
              style: TextStyle(color: Colors.deepOrangeAccent),
            ),
          ),
        ],
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Book Tour"),
        backgroundColor: Colors.deepOrangeAccent,
        foregroundColor: Colors.white,
      ),
      backgroundColor: Colors.grey[100],
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    widget.place.image,
                    width: 60,
                    height: 60,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) =>
                        const Icon(Icons.broken_image, size: 40),
                  ),
                ),
                title: Text(
                  widget.place.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(widget.place.location),
                trailing: widget.place.price != null
                    ? Text(
                        '\$${widget.place.price!.toStringAsFixed(0)}/pp',
                        style: const TextStyle(
                          color: Colors.deepOrangeAccent,
                          fontWeight: FontWeight.bold,
                        ),
                      )
                    : null,
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              "Select Date",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            InkWell(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now().add(const Duration(days: 1)),
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                );
                if (picked != null) setState(() => _selectedDate = picked);
              },
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.calendar_today,
                      color: Colors.deepOrangeAccent,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      _selectedDate == null
                          ? "Choose a date"
                          : "${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}",
                      style: TextStyle(
                        color: _selectedDate == null
                            ? Colors.grey
                            : Colors.black,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              "Participants",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Number of people"),
                  TicketCounter(
                    count: _participants,
                    max: 12,
                    color: Colors.deepOrange,
                    onIncrement: () => setState(() => _participants++),
                    onDecrement: () => setState(() => _participants--),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            if (widget.place.price != null)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.deepOrange[50],
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "\$${widget.place.price!.toStringAsFixed(0)} × $_participants person(s)",
                    ),
                    Text(
                      "Total: \$${_total.toStringAsFixed(0)}",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.deepOrangeAccent,
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _confirmBooking,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepOrangeAccent,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        "Confirm Booking",
                        style: TextStyle(fontSize: 16, color: Colors.white),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
