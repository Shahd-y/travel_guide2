import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/notification_provider.dart';
import '../../models/place_model.dart';
import '../../Services/auth_service.dart';
import '../../Services/booking_service.dart';
import '../../Services/api_client.dart';
import '../../l10n/generated/app_localizations.dart';
import 'booking_confirmation_page.dart';
import 'payment_page.dart';

class HotelBookingPage extends StatefulWidget {
  final PlaceModel place;
  const HotelBookingPage({super.key, required this.place});

  @override
  State<HotelBookingPage> createState() => _HotelBookingPageState();
}

class _HotelBookingPageState extends State<HotelBookingPage> {
  //  Stepper
  int _currentStep = 0;
  final int _totalSteps = 4;

  //  1: Dates
  DateTime? _checkInDate;
  DateTime? _checkOutDate;

  //  2: Room & Guests
  int _adults = 1;
  int _children = 0;
  int _rooms = 1;
  HotelRoomType? _selectedRoomType;

  late final BookingService _bookingService;
  List<HotelRoomType> _roomTypes = const [];
  bool _isRoomsLoading = false;
  String? _roomsError;

  //  3: Guest Info
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _specialReqController = TextEditingController();

  //  Misc
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _bookingService = BookingService();
    _loadRoomTypes();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _specialReqController.dispose();
    super.dispose();
  }

  //  Computed
  int get _nights {
    if (_checkInDate == null || _checkOutDate == null) return 0;
    return _checkOutDate!.difference(_checkInDate!).inDays;
  }

  double get _pricePerNight {
    return _selectedRoomType?.pricePerNight ?? widget.place.price ?? 0;
  }

  double get _subtotal => _pricePerNight * _nights * _rooms;
  double get _taxes => _subtotal * 0.12;
  double get _totalPrice => _subtotal + _taxes;
  int get _maxRooms {
    final availableRooms = _selectedRoomType?.availableRooms ?? 5;
    if (availableRooms < 1) {
      return 1;
    }

    return availableRooms > 5 ? 5 : availableRooms;
  }

  //  Validation
  bool get _step1Valid => _checkInDate != null && _checkOutDate != null;
  bool get _step2Valid => _selectedRoomType != null && !_isRoomsLoading;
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

  //  Navigation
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

  //  Helpers
  String _fmtDate(DateTime d) => '${d.day} ${_monthName(d.month)} ${d.year}';
  String _monthName(int m) => [
    '',
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ][m];

  void _showError(String msg) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
  }

  Future<void> _loadRoomTypes() async {
    setState(() {
      _isRoomsLoading = true;
      _roomsError = null;
    });

    try {
      final rooms = await _bookingService.getHotelRoomTypes(widget.place.id);
      if (!mounted) return;
      setState(() {
        _roomTypes = rooms;
        _selectedRoomType = _firstAvailableRoom(rooms);
        if (_rooms > _maxRooms) {
          _rooms = _maxRooms;
        }
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _roomsError = apiErrorMessage(error));
    } finally {
      if (mounted) {
        setState(() => _isRoomsLoading = false);
      }
    }
  }

  HotelRoomType? _firstAvailableRoom(List<HotelRoomType> rooms) {
    for (final room in rooms) {
      if (room.isAvailable) {
        return room;
      }
    }

    return null;
  }

  //  Date Bottom Sheet
  void _showDateSheet({required bool isCheckIn}) {
    final now = DateTime.now();
    final dates = List.generate(365, (i) => now.add(Duration(days: i)));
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
                  isCheckIn ? l10n.selectCheckInDate : l10n.selectCheckOutDate,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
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
                  // Disable checkout dates before/equal to checkin
                  final disabled =
                      !isCheckIn &&
                      _checkInDate != null &&
                      !d.isAfter(_checkInDate!);
                  final current = isCheckIn ? _checkInDate : _checkOutDate;
                  final isSelected =
                      current != null && _fmtDate(current) == _fmtDate(d);
                  return ListTile(
                    title: Text(
                      _fmtDate(d),
                      style: TextStyle(
                        color: disabled ? Colors.grey[300] : null,
                      ),
                    ),
                    trailing: isSelected
                        ? const Icon(
                            Icons.check,
                            color: Colors.deepOrangeAccent,
                          )
                        : null,
                    tileColor: isSelected
                        ? Colors.deepOrangeAccent.withOpacity(0.08)
                        : null,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    onTap: disabled
                        ? null
                        : () {
                            setState(() {
                              if (isCheckIn) {
                                _checkInDate = d;
                                if (_checkOutDate != null &&
                                    !_checkOutDate!.isAfter(d)) {
                                  _checkOutDate = null;
                                }
                              } else {
                                _checkOutDate = d;
                              }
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
    final selectedRoom = _selectedRoomType;
    final l10n = AppLocalizations.of(context);
    if (selectedRoom == null ||
        _checkInDate == null ||
        _checkOutDate == null ||
        (_formKey.currentState?.validate() ?? false)) {
      _showError(l10n.selectDateSessionTicketError);
      return;
    }

    setState(() => _isLoading = true);
    try {
      final session = await AuthService.getSessionData();
      final booking = await _bookingService.createHotelBooking(
        HotelBookingRequest(
          hotelId: widget.place.id,
          roomTypeId: selectedRoom.id,
          checkIn: _checkInDate!,
          checkOut: _checkOutDate!,
          fullName: _nameController.text.trim(),
          email: _emailController.text.trim(),
          phone: _phoneController.text.trim(),
          roomsCount: _rooms,
          adultsCount: _adults,
          childrenCount: _children,
          specialRequests: _specialReqController.text,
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

  void _navigateToPayment(HotelBookingResponse booking) {
    final l10n = AppLocalizations.of(context);
    final selectedRoom = _selectedRoomType!;
    final bookingRef = booking.reference.isNotEmpty
        ? booking.reference
        : 'HTL-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
    final Map<String, String> details = {
      if (booking.bookingId.isNotEmpty) l10n.bookingId: booking.bookingId,
      l10n.roomType: selectedRoom.name,
      l10n.checkIn: _fmtDate(_checkInDate!),
      l10n.checkOut: _fmtDate(_checkOutDate!),
      l10n.duration: l10n.nightsCount(_nights),
      l10n.guestsAndRooms: '${l10n.adult}: $_adults, ${l10n.child}: $_children',
      l10n.roomsLabel: '$_rooms ${l10n.roomsLabel}',
      l10n.total: booking.displayPrice ?? '\$${_totalPrice.toStringAsFixed(2)}',
    };

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PaymentPage(
          amount: _totalPrice,
          bookingRef: bookingRef,
          bookingId: booking.bookingId,
          bookingType: 'Hotel',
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
                  bookingType: BookingType.hotel,
                  details: {...details, 'Transaction': txId},
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const accent = Colors.deepOrangeAccent;
    final l10n = AppLocalizations.of(context);
    final labels = [l10n.dates, l10n.roomAndGuests, l10n.yourInfo, l10n.review];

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
              l10n.bookHotel,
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
      body: Column(
        children: [
          //  Step indicator
          _buildStepIndicator(accent, labels),

          //  Step content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: _buildCurrentStep(),
            ),
          ),

          //  Bottom action bar
          _buildBottomBar(accent, labels),
        ],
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
            final stepIndex = i ~/ 2;
            return Expanded(
              child: Container(
                height: 2,
                color: stepIndex < _currentStep ? accent : Colors.grey[200],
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
        return _buildStep1Dates();
      case 1:
        return _buildStep2RoomGuests();
      case 2:
        return _buildStep3GuestInfo();
      case 3:
        return _buildStep4Review();
      default:
        return const SizedBox();
    }
  }

  //  Step 1: Dates
  Widget _buildStep1Dates() {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Hotel summary card
        _buildHotelSummaryCard(),
        const SizedBox(height: 24),

        _sectionTitle(l10n.checkIn, Icons.login_outlined),
        const SizedBox(height: 10),
        _buildDateTile(
          label: _checkInDate != null ? _fmtDate(_checkInDate!) : l10n.selectDate,
          isSelected: _checkInDate != null,
          onTap: () => _showDateSheet(isCheckIn: true),
        ),
        const SizedBox(height: 16),

        _sectionTitle(l10n.checkOut, Icons.logout_outlined),
        const SizedBox(height: 10),
        _buildDateTile(
          label: _checkOutDate != null
              ? _fmtDate(_checkOutDate!)
              : l10n.selectDate,
          isSelected: _checkOutDate != null,
          onTap: () => _showDateSheet(isCheckIn: false),
          disabled: _checkInDate == null,
        ),

        if (_nights > 0 && _selectedRoomType != null) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.deepOrangeAccent.withOpacity(0.08),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: Colors.deepOrangeAccent.withOpacity(0.3),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.nights_stay_outlined,
                  color: Colors.deepOrangeAccent,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Text(
                  '${l10n.nightsCount(_nights)} · '
                  '${_fmtDate(_checkInDate!)} → ${_fmtDate(_checkOutDate!)}',
                  style: const TextStyle(
                    color: Colors.deepOrangeAccent,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildDateTile({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    bool disabled = false,
  }) {
    return GestureDetector(
      onTap: disabled ? null : onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: disabled ? Colors.grey[50] : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? Colors.deepOrangeAccent : Colors.grey[300]!,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.calendar_month,
              color: isSelected
                  ? Colors.deepOrangeAccent
                  : disabled
                  ? Colors.grey[300]
                  : Colors.grey,
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: isSelected
                    ? Colors.black87
                    : disabled
                    ? Colors.grey[300]
                    : Colors.grey[400],
              ),
            ),
            const Spacer(),
            Icon(
              Icons.chevron_right,
              color: disabled ? Colors.grey[300] : Colors.grey,
            ),
          ],
        ),
      ),
    );
  }

  //  Step 2: Room & Guests
  Widget _buildStep2RoomGuests() {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(l10n.roomType, Icons.king_bed_outlined),
        const SizedBox(height: 12),
        _buildRoomTypesContent(),
        const SizedBox(height: 24),

        _sectionTitle(l10n.guestsAndRooms, Icons.group_outlined),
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
              _counterRow(
                l10n.adult,
                _adults,
                1,
                10,
                (v) => setState(() => _adults = v),
              ),
              const Divider(height: 24),
              _counterRow(
                l10n.child,
                _children,
                0,
                6,
                (v) => setState(() => _children = v),
              ),
              const Divider(height: 24),
              _counterRow(
                l10n.roomsLabel,
                _rooms,
                1,
                _maxRooms,
                (v) => setState(() => _rooms = v),
              ),
            ],
          ),
        ),

        // Live price preview
        if (_nights > 0) ...[
          const SizedBox(height: 16),
          _buildPricePreviewCard(),
        ],
      ],
    );
  }

  Widget _buildRoomTypesContent() {
    final l10n = AppLocalizations.of(context);
    if (_isRoomsLoading) {
      return Container(
        height: 96,
        alignment: Alignment.center,
        child: const CircularProgressIndicator(),
      );
    }

    if (_roomsError != null) {
      return _roomStateCard(
        icon: Icons.wifi_off_rounded,
        message: _roomsError!,
        actionLabel: l10n.tryAgain,
        onAction: _loadRoomTypes,
      );
    }

    if (_roomTypes.isEmpty) {
      return _roomStateCard(
        icon: Icons.meeting_room_outlined,
        message: l10n.noRoomTypesAvailable,
        actionLabel: l10n.retry,
        onAction: _loadRoomTypes,
      );
    }

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 2.15,
      children: _roomTypes.map(_buildRoomTypeTile).toList(),
    );
  }

  Widget _buildRoomTypeTile(HotelRoomType room) {
    final selected = _selectedRoomType?.id == room.id;
    final available = room.isAvailable;
    final l10n = AppLocalizations.of(context);
    final priceLabel =
        room.displayPrice ?? '\$${room.pricePerNight.toStringAsFixed(0)}/${l10n.night}';
    final subtitleParts = [
      priceLabel,
      if (room.capacity != null) '${l10n.sleeps} ${room.capacity}',
      if (room.availableRooms != null) '${room.availableRooms} ${l10n.left}',
    ];

    return GestureDetector(
      onTap: available
          ? () => setState(() {
              _selectedRoomType = room;
              if (_rooms > _maxRooms) {
                _rooms = _maxRooms;
              }
            })
          : null,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? Colors.deepOrangeAccent : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected
                ? Colors.deepOrangeAccent
                : available
                ? Colors.grey[300]!
                : Colors.grey[200]!,
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              room.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: selected
                    ? Colors.white
                    : available
                    ? Colors.black87
                    : Colors.grey,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              available ? subtitleParts.join(' | ') : l10n.unavailable,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                color: selected ? Colors.white70 : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _roomStateCard({
    required IconData icon,
    required String message,
    required String actionLabel,
    required VoidCallback onAction,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.grey, size: 28),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 10),
          TextButton(onPressed: onAction, child: Text(actionLabel)),
        ],
      ),
    );
  }

  Widget _counterRow(
    String label,
    int value,
    int min,
    int max,
    ValueChanged<int> onChange,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 15, color: Colors.black87),
        ),
        Row(
          children: [
            _counterBtn(
              Icons.remove,
              value > min ? () => onChange(value - 1) : null,
            ),
            SizedBox(
              width: 36,
              child: Text(
                '$value',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            _counterBtn(
              Icons.add,
              value < max ? () => onChange(value + 1) : null,
            ),
          ],
        ),
      ],
    );
  }

  Widget _counterBtn(IconData icon, VoidCallback? onTap) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: onTap != null
            ? Colors.deepOrangeAccent.withOpacity(0.1)
            : Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: onTap != null
              ? Colors.deepOrangeAccent.withOpacity(0.4)
              : Colors.grey[300]!,
        ),
      ),
      child: Icon(
        icon,
        size: 16,
        color: onTap != null ? Colors.deepOrangeAccent : Colors.grey[400],
      ),
    ),
  );

  Widget _buildPricePreviewCard() {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.deepOrangeAccent.withOpacity(0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.deepOrangeAccent.withOpacity(0.25),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '\$${_pricePerNight.toStringAsFixed(0)} × ${l10n.nightsCount(_nights)} × $_rooms ${l10n.roomsLabel}',
            style: const TextStyle(color: Colors.grey, fontSize: 13),
          ),
          Text(
            '\$${_totalPrice.toStringAsFixed(2)}',
            style: const TextStyle(
              color: Colors.deepOrangeAccent,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }

  //  Step 3: Guest Info
  Widget _buildStep3GuestInfo() {
    final l10n = AppLocalizations.of(context);
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(l10n.contactInformation, Icons.person_outline),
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
                  label: l10n.emailAddress,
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
                      v!.trim().isEmpty ? l10n.phone : null,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _sectionTitle(l10n.specialRequests, Icons.note_outlined),
          const SizedBox(height: 12),
          TextFormField(
            controller: _specialReqController,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: l10n.specialRequestsOptional,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(
                  color: Colors.deepOrangeAccent,
                  width: 1.5,
                ),
              ),
              filled: true,
              fillColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  //  Step 4: Review
  Widget _buildStep4Review() {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHotelSummaryCard(),
        const SizedBox(height: 20),

        _sectionTitle(l10n.bookingSummary, Icons.receipt_long_outlined),
        const SizedBox(height: 12),

        // Details card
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
              _summaryRow(l10n.roomType, _selectedRoomType?.name ?? l10n.hotel),
              _summaryRow(l10n.checkIn, _fmtDate(_checkInDate!)),
              _summaryRow(l10n.checkOut, _fmtDate(_checkOutDate!)),
              _summaryRow(
                l10n.duration,
                l10n.nightsCount(_nights),
              ),
              _summaryRow(l10n.guestsAndRooms, '${l10n.adult}: $_adults, ${l10n.child}: $_children'),
              _summaryRow(l10n.roomsLabel, '$_rooms ${l10n.roomsLabel}'),
              _summaryRow(l10n.fullName, _nameController.text),
              _summaryRow(l10n.email, _emailController.text),
              _summaryRow(
                l10n.phone,
                _phoneController.text,
                isLast: _specialReqController.text.trim().isEmpty,
              ),
              if (_specialReqController.text.trim().isNotEmpty)
                _summaryRow(
                  l10n.requests,
                  _specialReqController.text,
                  isLast: true,
                ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Price breakdown
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Colors.deepOrangeAccent.withOpacity(0.3),
            ),
          ),
          child: Column(
            children: [
              _priceRow(
                '\$${_pricePerNight.toStringAsFixed(0)} × ${l10n.nightsCount(_nights)} × $_rooms ${l10n.roomsLabel}',
                _subtotal,
              ),
              _priceRow(l10n.taxesAndFees, _taxes),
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
                      color: Colors.deepOrangeAccent,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Free cancellation note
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
                  l10n.freeCancellationBeforeCheckIn,
                  style: const TextStyle(color: Colors.green, fontSize: 13),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _summaryRow(String label, String value, {bool isLast = false}) {
    return Column(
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
  }

  Widget _priceRow(String label, double amount) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            label,
            style: const TextStyle(color: Colors.grey, fontSize: 13),
          ),
        ),
        Text(
          '\$${amount.toStringAsFixed(2)}',
          style: const TextStyle(fontSize: 13),
        ),
      ],
    ),
  );

  //  Bottom bar
  Widget _buildBottomBar(Color accent, List<String> labels) {
    final l10n = AppLocalizations.of(context);
    final btnLabels = [
      l10n.continueToRoomGuests,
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
                    _currentStep == 3 && _nights > 0
                        ? l10n.proceedToPaymentWithTotal('\$${_totalPrice.toStringAsFixed(2)}')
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

  //  Shared widgets
  Widget _buildHotelSummaryCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(12),
              bottomLeft: Radius.circular(12),
            ),
            child: Image.network(
              widget.place.image,
              width: 90,
              height: 90,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                width: 90,
                height: 90,
                color: Colors.grey[200],
                child: const Icon(Icons.hotel, color: Colors.grey),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.place.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on,
                        size: 13,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 2),
                      Expanded(
                        child: Text(
                          widget.place.location,
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.star, size: 14, color: Colors.orange),
                      const SizedBox(width: 3),
                      Text(
                        widget.place.rating.toString(),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title, IconData icon) => Row(
    children: [
      Icon(icon, size: 18, color: Colors.deepOrangeAccent),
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
        borderSide: const BorderSide(
          color: Colors.deepOrangeAccent,
          width: 1.5,
        ),
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    ),
  );

}
