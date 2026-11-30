import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/notification_provider.dart';
import '../../Services/auth_service.dart';
import '../../Services/booking_service.dart';
import '../../Services/api_client.dart';
import '../../models/place_model.dart';
import '../../l10n/generated/app_localizations.dart';
import 'booking_confirmation_page.dart';
import 'payment_page.dart';

class AttractionBookingPage extends StatefulWidget {
  final PlaceModel place;
  final double ticketPrice;

  const AttractionBookingPage({
    super.key,
    required this.place,
    required this.ticketPrice,
  });

  @override
  State<AttractionBookingPage> createState() => _AttractionBookingPageState();
}

class _AttractionBookingPageState extends State<AttractionBookingPage> {
  //  Stepper
  int _currentStep = 0;
  final int _totalSteps = 4;

  //  Step 1: Date & Session
  DateTime? _selectedDate;
  String? _selectedSession;

  final List<Map<String, dynamic>> _sessions = [
    {'time': '9:00 AM', 'label': 'Morning', 'available': true},
    {'time': '11:00 AM', 'label': 'Mid-Morning', 'available': true},
    {'time': '2:00 PM', 'label': 'Afternoon', 'available': true},
    {'time': '4:00 PM', 'label': 'Late Afternoon', 'available': true},
    {'time': '6:00 PM', 'label': 'Evening', 'available': true},
  ];

  //  Step 2: Tickets
  int _adults = 1;
  int _children = 0;
  int _seniors = 0;

  // Ticket prices with backend fallbacks
  double get _adultPrice => widget.place.price ?? widget.ticketPrice;
  double get _childPrice => widget.place.childPrice ?? (_adultPrice * 0.6); 
  double get _seniorPrice => widget.place.seniorPrice ?? (_adultPrice * 0.75);

  double get _subtotal =>
      (_adults * _adultPrice) +
      (_children * _childPrice) +
      (_seniors * _seniorPrice);
  double get _serviceFee => _subtotal * 0.05; // 5% service fee
  double get _totalPrice => _subtotal + _serviceFee;

  //  Step 3: Guest Info
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();

  //  Misc
  late final BookingService _bookingService;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _bookingService = BookingService();
  }

  int get _totalTickets => _adults + _children + _seniors;

  //  Validation
  bool get _step1Valid => _selectedDate != null && _selectedSession != null;
  bool get _step2Valid => _totalTickets > 0;
  bool get _step3Valid =>
      _nameController.text.trim().isNotEmpty &&
      _emailController.text.contains('@') &&
      _phoneController.text.trim().isNotEmpty;

  bool get _canContinue {
    switch (_currentStep) {
      case 0:
        return _step1Valid;
      case 1:
        return _step2Valid;
      case 2:
        return _step3Valid;
      default:
        return true;
    }
  }

  void _next() {
    if (_currentStep < _totalSteps - 1) {
      if (_currentStep == 2 && !(_formKey.currentState?.validate() ?? false)) {
        return;
      }
      setState(() => _currentStep++);
    } else {
      _submitBooking();
    }
  }

  void _back() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
    } else {
      Navigator.pop(context);
    }
  }

  String _fmtDate(DateTime d) =>
      '${d.day} ${['', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'][d.month]} ${d.year}';

  //  Date Bottom Sheet
  void _showDateSheet() {
    final now = DateTime.now();
    final dates = List.generate(90, (i) => now.add(Duration(days: i)));
    final l10n = AppLocalizations.of(context);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.55,
        maxChildSize: 0.85,
        minChildSize: 0.4,
        expand: false,
        builder: (_, ctrl) => Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 10, bottom: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  l10n.selectVisitDate,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: ctrl,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: dates.length,
                itemBuilder: (_, i) {
                  final d = dates[i];
                  final isSel =
                      _selectedDate != null &&
                      _fmtDate(_selectedDate!) == _fmtDate(d);
                  return ListTile(
                    title: Text(_fmtDate(d)),
                    trailing: isSel
                        ? const Icon(
                            Icons.check,
                            color: Colors.deepOrangeAccent,
                          )
                        : null,
                    tileColor: isSel
                        ? Colors.teal.shade100.withOpacity(0.08)
                        : null,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    onTap: () {
                      setState(() {
                        _selectedDate = d;
                        _selectedSession = null;
                      });
                      Navigator.pop(context);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  //  Submit
  Future<void> _submitBooking() async {
    final l10n = AppLocalizations.of(context);
    // Validation check: ensure we have date, session, and at least one ticket
    if (_selectedDate == null) {
      _showError(l10n.selectDateError);
      setState(() => _currentStep = 0);
      return;
    }
    if (_selectedSession == null) {
      _showError(l10n.selectSessionError);
      setState(() => _currentStep = 0);
      return;
    }
    if (!_step2Valid) {
      _showError(l10n.selectTicketError);
      setState(() => _currentStep = 1);
      return;
    }
    
    // Visitor info validation
    if (!_step3Valid) {
      _showError(l10n.completeLeadVisitorError);
      setState(() => _currentStep = 2); 
      return;
    }

    setState(() => _isLoading = true);
    try {
      final session = await AuthService.getSessionData();
      final booking = await _bookingService.createAttractionBooking(
        AttractionBookingRequest(
          attractionId: widget.place.id,
          visitDate: _selectedDate!,
          selectedSession: _selectedSession!,
          adultQty: _adults,
          childQty: _children,
          seniorQty: _seniors,
          leadFullName: _nameController.text.trim(),
          leadEmail: _emailController.text.trim(),
          leadPhone: _phoneController.text.trim(),
          subtotal: _subtotal,
          serviceFee: _serviceFee,
          totalPrice: _totalPrice,
          userId: session['user_id'],
        ),
      );

      if (!mounted) return;
      context.read<NotificationProvider>().refresh();
      _navigateToPayment(booking);
    } catch (error) {
      if (!mounted) return;
      _showError(apiErrorMessage(error));
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _navigateToPayment(AttractionBookingResponse booking) {
    final l10n = AppLocalizations.of(context);
    final bookingRef = booking.reference.isNotEmpty
        ? booking.reference
        : 'ATT-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
    final details = {
      if (booking.bookingId.isNotEmpty) l10n.bookingId: booking.bookingId,
      l10n.date: _fmtDate(_selectedDate!),
      l10n.time: _selectedSession!,
      l10n.adult: '$_adults × \$${_adultPrice.toStringAsFixed(0)}',
      if (_children > 0)
        l10n.child: '$_children × \$${_childPrice.toStringAsFixed(0)}',
      if (_seniors > 0)
        l10n.senior: '$_seniors × \$${_seniorPrice.toStringAsFixed(0)}',
      l10n.serviceFee: '\$${_serviceFee.toStringAsFixed(2)}',
      l10n.total: '\$${_totalPrice.toStringAsFixed(2)}',
    };

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PaymentPage(
          amount: _totalPrice,
          bookingRef: bookingRef,
          bookingId: booking.bookingId,
          bookingType: 'Attraction',
          placeName: widget.place.name,
          placeImage: widget.place.image,
          bookingDetails: details,
          onPaymentSuccess: (txId) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => BookingConfirmationPage(
                  place: widget.place,
                  bookingReference: bookingRef,
                  bookingType: BookingType.attraction,
                  details: {...details, 'Transaction': txId},
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
  }

  @override
  Widget build(BuildContext context) {
    const accent = Colors.deepOrangeAccent;
    final l10n = AppLocalizations.of(context);
    final stepLabels = [l10n.dateTime, l10n.selectTickets, l10n.yourInfo, l10n.review];

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: _back,
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.bookTickets,
              style: const TextStyle(
                color: Colors.black87,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              widget.place.name,
              style: const TextStyle(color: Colors.grey, fontSize: 12),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            _buildStepIndicator(accent, stepLabels),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: _buildCurrentStep(),
              ),
            ),
            _buildBottomBar(accent),
          ],
        ),
      ),
    );
  }

  //  Step indicator
  Widget _buildStepIndicator(Color accent, List<String> labels) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: List.generate(_totalSteps * 2 - 1, (i) {
          if (i.isOdd) {
            final idx = i ~/ 2;
            return Expanded(
              child: Container(
                height: 2,
                color: idx < _currentStep ? accent : Colors.grey[200],
              ),
            );
          }
          final step = i ~/ 2;
          final isDone = step < _currentStep;
          final isActive = step == _currentStep;
          return Column(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isDone
                      ? accent
                      : isActive
                      ? Colors.white
                      : Colors.grey[100],
                  border: Border.all(
                    color: (isDone || isActive) ? accent : Colors.grey[300]!,
                    width: isActive ? 2 : 1,
                  ),
                ),
                child: Center(
                  child: isDone
                      ? const Icon(Icons.check, size: 14, color: Colors.white)
                      : Text(
                          '${step + 1}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: isActive ? accent : Colors.grey[400],
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                labels[step],
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                  color: isActive ? accent : Colors.grey[400],
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildCurrentStep() {
    switch (_currentStep) {
      case 0:
        return _buildStep1DateSession();
      case 1:
        return _buildStep2Tickets();
      case 2:
        return _buildStep3Info();
      case 3:
        return _buildStep4Review();
      default:
        return const SizedBox();
    }
  }

  //   1: Date & Session
  Widget _buildStep1DateSession() {
    final l10n = AppLocalizations.of(context);
    final Map<String, String> sessionLabels = {
      'Morning': l10n.morning,
      'Mid-Morning': l10n.midMorning,
      'Afternoon': l10n.afternoon,
      'Late Afternoon': l10n.lateAfternoon,
      'Evening': l10n.evening,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(l10n.visitDate, Icons.calendar_today_outlined),
        const SizedBox(height: 12),
        GestureDetector(
          onTap: _showDateSheet,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _selectedDate != null ? Colors.teal : Colors.grey[300]!,
                width: _selectedDate != null ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_month,
                  color: _selectedDate != null ? Colors.teal : Colors.grey,
                ),
                const SizedBox(width: 12),
                Text(
                  _selectedDate != null
                      ? _fmtDate(_selectedDate!)
                      : l10n.chooseVisitDate,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: _selectedDate != null
                        ? Colors.black87
                        : Colors.grey[400],
                  ),
                ),
                const Spacer(),
                const Icon(Icons.chevron_right, color: Colors.grey),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),

        _sectionTitle(l10n.selectSession, Icons.access_time_outlined),
        const SizedBox(height: 12),

        if (_selectedDate == null)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.info_outline, color: Colors.grey, size: 16),
                const SizedBox(width: 8),
                Text(
                  l10n.selectDateFirstSessions,
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
          )
        else
          //  Session cards
          Column(
            children: _sessions.map((session) {
              final isSelected = _selectedSession == session['time'];
              final isAvailable = session['available'] as bool;
              return GestureDetector(
                onTap: isAvailable
                    ? () => setState(() => _selectedSession = session['time'])
                    : null,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Colors.teal.withOpacity(0.08)
                        : isAvailable
                        ? Colors.white
                        : Colors.grey[50],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? Colors.teal : Colors.grey[300]!,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.schedule,
                        color: isSelected
                            ? Colors.teal
                            : isAvailable
                            ? Colors.grey
                            : Colors.grey[300],
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            session['time'],
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: isAvailable
                                  ? Colors.black87
                                  : Colors.grey[400],
                            ),
                          ),
                          Text(
                            sessionLabels[session['label']] ?? session['label'],
                            style: TextStyle(
                              fontSize: 12,
                              color: isAvailable
                                  ? Colors.grey
                                  : Colors.grey[300],
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      if (!isAvailable)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            l10n.full,
                            style: const TextStyle(color: Colors.red, fontSize: 11),
                          ),
                        )
                      else if (isSelected)
                        const Icon(
                          Icons.check_circle,
                          color: Colors.teal,
                          size: 20,
                        ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
      ],
    );
  }

  //   2: Tickets
  Widget _buildStep2Tickets() {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(l10n.selectTickets, Icons.confirmation_number_outlined),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 6,
              ),
            ],
          ),
          child: Column(
            children: [
              _ticketRow(
                type: l10n.adult,
                subtitle: l10n.ages13Plus,
                price: _adultPrice,
                count: _adults,
                min: 1,
                max: 10,
                onChange: (v) => setState(() => _adults = v),
              ),
              Divider(height: 0, color: Colors.grey[100]),
              _ticketRow(
                type: l10n.child,
                subtitle: l10n.ages3To12,
                price: _childPrice,
                count: _children,
                min: 0,
                max: 10,
                onChange: (v) => setState(() => _children = v),
              ),
              Divider(height: 0, color: Colors.grey[100]),
              _ticketRow(
                type: l10n.senior,
                subtitle: l10n.ages60Plus,
                price: _seniorPrice,
                count: _seniors,
                min: 0,
                max: 10,
                onChange: (v) => setState(() => _seniors = v),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Live price preview
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.teal.withOpacity(0.06),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.teal.withOpacity(0.25)),
          ),
          child: Column(
            children: [
              if (_adults > 0)
                _priceRow(
                  '$_adults ${l10n.adult}',
                  _adults * _adultPrice,
                ),
              if (_children > 0)
                _priceRow(
                  '$_children ${l10n.child}',
                  _children * _childPrice,
                ),
              if (_seniors > 0)
                _priceRow(
                  '$_seniors ${l10n.senior}',
                  _seniors * _seniorPrice,
                ),
              _priceRow(l10n.serviceFeeWithPct, _serviceFee),
              const Divider(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.total,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  Text(
                    '\$${_totalPrice.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                      color: Colors.teal,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _ticketRow({
    required String type,
    required String subtitle,
    required double price,
    required int count,
    required int min,
    required int max,
    required ValueChanged<int> onChange,
  }) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                type,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
              Text(
                '\$${price.toStringAsFixed(0)}${l10n.person}',
                style: const TextStyle(
                  color: Colors.teal,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const Spacer(),
          Row(
            children: [
              _counterBtn(
                Icons.remove,
                count > min ? () => onChange(count - 1) : null,
              ),
              SizedBox(
                width: 36,
                child: Text(
                  '$count',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              _counterBtn(
                Icons.add,
                count < max ? () => onChange(count + 1) : null,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _priceRow(String label, double amount) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
        Text(
          '\$${amount.toStringAsFixed(2)}',
          style: const TextStyle(fontSize: 13),
        ),
      ],
    ),
  );

  Widget _counterBtn(IconData icon, VoidCallback? onTap) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: onTap != null
            ? Colors.teal.withOpacity(0.1)
            : Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: onTap != null
              ? Colors.teal.withOpacity(0.4)
              : Colors.grey[300]!,
        ),
      ),
      child: Icon(
        icon,
        size: 16,
        color: onTap != null ? Colors.teal : Colors.grey[400],
      ),
    ),
  );

  //   3: Guest Info
  Widget _buildStep3Info() {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(l10n.leadVisitor, Icons.person_outline),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 6,
              ),
            ],
          ),
          child: Column(
            children: [
              _field(
                controller: _nameController,
                label: l10n.fullName,
                icon: Icons.person_outline,
                onChanged: (_) => setState(() {}),
                validator: (v) =>
                    v!.trim().isEmpty ? l10n.fullNameRequired : null,
              ),
              const SizedBox(height: 12),
              _field(
                controller: _emailController,
                label: l10n.emailTicketHint,
                icon: Icons.email_outlined,
                keyboard: TextInputType.emailAddress,
                onChanged: (_) => setState(() {}),
                validator: (v) =>
                    !v!.contains('@') ? l10n.enterValidEmail : null,
              ),
              const SizedBox(height: 12),
              _field(
                controller: _phoneController,
                label: l10n.phone,
                icon: Icons.phone_outlined,
                keyboard: TextInputType.phone,
                onChanged: (_) => setState(() {}),
                validator: (v) =>
                    v!.trim().isEmpty ? l10n.phone : null, // Reusing phone label as error for now or add specific
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.blue.withOpacity(0.06),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.blue.withOpacity(0.2)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.info_outline, color: Colors.blue, size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.ticketQrNote,
                  style: const TextStyle(color: Colors.blue, fontSize: 13),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  //   4: Review
  Widget _buildStep4Review() {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(l10n.bookingSummary, Icons.receipt_long_outlined),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 6,
              ),
            ],
          ),
          child: Column(
            children: [
              _summaryRow(l10n.attractions, widget.place.name),
              _summaryRow(l10n.date, _fmtDate(_selectedDate!)),
              _summaryRow(l10n.time, _selectedSession!),
              if (_adults > 0)
                _summaryRow(
                  l10n.adult,
                  '$_adults × \$${_adultPrice.toStringAsFixed(0)}',
                ),
              if (_children > 0)
                _summaryRow(
                  l10n.child,
                  '$_children × \$${_childPrice.toStringAsFixed(0)}',
                ),
              if (_seniors > 0)
                _summaryRow(
                  l10n.senior,
                  '$_seniors × \$${_seniorPrice.toStringAsFixed(0)}',
                ),
              _summaryRow(l10n.fullName, _nameController.text),
              _summaryRow(l10n.email, _emailController.text),
              _summaryRow(l10n.phone, _phoneController.text, isLast: true),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Total
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.teal.withOpacity(0.3)),
          ),
          child: Column(
            children: [
              _priceRow(l10n.subtotal, _subtotal),
              _priceRow(l10n.serviceFee, _serviceFee),
              const Divider(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.total,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  Text(
                    '\$${_totalPrice.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: Colors.teal,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.green.withOpacity(0.08),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.green.withOpacity(0.25)),
          ),
          child: Row(
            children: [
              const Icon(Icons.check_circle_outline, color: Colors.green, size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.freeCancellationNote,
                  style: const TextStyle(color: Colors.green, fontSize: 13),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _summaryRow(String label, String value, {bool isLast = false}) =>
      Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  label,
                  style: const TextStyle(color: Colors.grey, fontSize: 14),
                ),
                Flexible(
                  child: Text(
                    value,
                    textAlign: TextAlign.end,
                    style: const TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (!isLast) Divider(height: 0, color: Colors.grey[100]),
        ],
      );

  //  Bottom bar
  Widget _buildBottomBar(Color accent) {
    final l10n = AppLocalizations.of(context);
    final btnLabels = [
      l10n.continueToTickets,
      l10n.continueToYourInfo,
      l10n.reviewBooking,
      l10n.proceedToPayment,
    ];
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      child: SafeArea(
        top: false,
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: (_canContinue && !_isLoading) ? _next : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: accent,
              disabledBackgroundColor: accent.withOpacity(0.4),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            child: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : Text(
                    _currentStep == 3
                        ? '${l10n.proceedToPayment} · \$${_totalPrice.toStringAsFixed(2)}'
                        : btnLabels[_currentStep],
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  //  Shared
  Widget _sectionTitle(String title, IconData icon) => Row(
    children: [
      Icon(icon, size: 18, color: Colors.teal),
      const SizedBox(width: 6),
      Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
      ),
    ],
  );

  Widget _field({
    required TextEditingController controller,
    required String label,
    IconData? icon,
    TextInputType? keyboard,
    ValueChanged<String>? onChanged,
    String? Function(String?)? validator,
  }) => TextFormField(
    controller: controller,
    keyboardType: keyboard,
    onChanged: onChanged,
    validator: validator,
    decoration: InputDecoration(
      labelText: label,
      prefixIcon: icon != null
          ? Icon(icon, size: 20, color: Colors.grey)
          : null,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.grey[300]!),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.teal, width: 1.5),
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    ),
  );

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }
}
