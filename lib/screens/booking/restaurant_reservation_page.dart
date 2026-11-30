import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:travel_guide/providers/notification_provider.dart';
import 'package:travel_guide/l10n/generated/app_localizations.dart';
import '../../models/place_model.dart';
import '../../Services/booking_service.dart';
import '../../Services/api_client.dart';
import 'booking_confirmation_page.dart';
import 'payment_page.dart';

class RestaurantReservationPage extends StatefulWidget {
  final PlaceModel place;
  const RestaurantReservationPage({super.key, required this.place});

  @override
  State<RestaurantReservationPage> createState() =>
      _RestaurantReservationPageState();
}

class _RestaurantReservationPageState extends State<RestaurantReservationPage> {
  //  Stepper
  int _currentStep = 0;
  final int _totalSteps = 4;

  //  Step 1: Date & Time
  DateTime? _selectedDate;
  String? _selectedTime;

  final List<String> _allTimes = [
    '12:00 PM',
    '12:30 PM',
    '1:00 PM',
    '1:30 PM',
    '2:00 PM',
    '6:00 PM',
    '6:30 PM',
    '7:00 PM',
    '7:30 PM',
    '8:00 PM',
    '8:30 PM',
    '9:00 PM',
  ];
  late final BookingService _bookingService;
  Set<String> _bookedTimes = const {};
  List<Map<String, dynamic>> _availableTables = const [];
  String? _selectedTableId;
  bool _isTablesLoading = false;
  String? _tablesError;
  bool _isTimesLoading = false;
  String? _timesError;

  //  Step 2: Preferences
  int _guests = 2;
  String _selectedSeating = 'Indoor';
  String? _selectedOccasion;

  final List<String> _seatingOptions = [
    'Indoor',
    'Outdoor',
    'Bar',
    'Private Room',
  ];
  final List<String> _occasions = [
    'None',
    'Birthday',
    'Anniversary',
    'Business Dinner',
    'Date Night',
    'Family Gathering',
  ];

  //  Step 3: Contact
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
  }

  //  helpers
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

  bool get _step1Valid => _selectedDate != null && _selectedTime != null;
  bool get _step2Valid => _selectedTableId != null;
  bool get _step3Valid =>
      _nameController.text.trim().isNotEmpty &&
      _emailController.text.contains('@') &&
      _phoneController.text.trim().isNotEmpty;

  Map<String, dynamic>? get _selectedTable {
    for (final table in _availableTables) {
      if (table['id']?.toString() == _selectedTableId) return table;
    }
    return null;
  }

  double get _selectedTablePrice =>
      double.tryParse(_selectedTable?['price']?.toString() ?? '') ?? 0;

  void _changeGuests(int delta) {
    setState(() {
      _guests += delta;
      final capacity = int.tryParse(
        _selectedTable?['capacity']?.toString() ?? '',
      );
      if (capacity != null && capacity < _guests) {
        _selectedTableId = null;
      }
    });
  }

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

  //  navigation
  void _next() {
    if (_currentStep < _totalSteps - 1) {
      if (_currentStep == 2 && !(_formKey.currentState?.validate() ?? false)) {
        return;
      }
      setState(() => _currentStep++);
    } else {
      _submitReservation();
    }
  }

  void _back() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
    } else {
      Navigator.pop(context);
    }
  }

  //  submit
  Future<void> _submitReservation() async {
    final l10n = AppLocalizations.of(context);
    final formIsValid = _formKey.currentState?.validate() ?? _step3Valid;
    if (_selectedDate == null || _selectedTime == null || !formIsValid) {
      _showError(l10n.selectDateSessionTicketError);
      return;
    }

    setState(() => _isLoading = true);
    try {
      final reservation = await _bookingService.createRestaurantReservation(
        RestaurantReservationRequest(
          restaurantId: widget.place.id,
          date: _selectedDate!,
          time: _selectedTime!,
          guestsCount: _guests,
          seatingArea: _selectedSeating,
          tableId: _selectedTableId!,
          fullName: _nameController.text.trim(),
          email: _emailController.text.trim(),
          phone: _phoneController.text.trim(),
          occasion: _selectedOccasion,
          specialRequests: _specialReqController.text,
        ),
      );

      if (!mounted) return;
      context.read<NotificationProvider>().refresh();
      _navigateToPayment(reservation);
    } catch (error) {
      if (!mounted) return;
      _showError(apiErrorMessage(error));
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _loadAvailableTables() async {
    if (_selectedDate == null || _selectedTime == null) return;
    setState(() {
      _isTablesLoading = true;
      _tablesError = null;
      _selectedTableId = null;
    });
    try {
      final tables = await _bookingService.getAvailableRestaurantTables(
        widget.place.id,
        _selectedDate!,
        _selectedTime!,
      );
      if (!mounted) return;
      setState(() => _availableTables = tables);
    } catch (error) {
      if (!mounted) return;
      setState(() => _tablesError = apiErrorMessage(error));
    } finally {
      if (mounted) setState(() => _isTablesLoading = false);
    }
  }

  Future<void> _loadBookedTimes(DateTime date) async {
    setState(() {
      _isTimesLoading = true;
      _timesError = null;
      _bookedTimes = const {};
    });

    try {
      final times = await _bookingService.getRestaurantBookedTimes(
        widget.place.id,
        date,
      );
      if (!mounted) return;
      setState(() {
        _bookedTimes = times.toSet();
        if (_selectedTime != null && _bookedTimes.contains(_selectedTime)) {
          _selectedTime = null;
        }
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _timesError = apiErrorMessage(error));
    } finally {
      if (mounted) {
        setState(() => _isTimesLoading = false);
      }
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
  }

  void _navigateToPayment(RestaurantReservationResponse reservation) {
    final l10n = AppLocalizations.of(context);
    final ref = reservation.reference.isNotEmpty
        ? reservation.reference
        : 'RST-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
    final Map<String, String> details = {
      l10n.date: _fmtDate(_selectedDate!),
      l10n.time: _selectedTime!,
      'Guests': '$_guests guest',
      'Table': _selectedTable?['table_number']?.toString() ?? 'Table',
      l10n.price: '\$${(_selectedTablePrice).toStringAsFixed(2)}',
      if (_selectedOccasion != null && _selectedOccasion != 'None')
        l10n.occasion: _selectedOccasion!,
    };

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PaymentPage(
          amount: reservation.totalPrice ?? _selectedTablePrice,
          bookingRef: ref,
          bookingId: reservation.bookingId,
          bookingType: 'Restaurant',
          placeName: widget.place.name,
          placeImage: widget.place.image,
          bookingDetails: details,
          onPaymentSuccess: (transactionId) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => BookingConfirmationPage(
                  place: widget.place,
                  bookingReference: ref,
                  bookingType: BookingType.restaurant,
                  details: {...details, 'Transaction': transactionId},
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  //  date bottom sheet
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
            // handle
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
                  l10n.selectADate,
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
                  final isSelected =
                      _selectedDate != null &&
                      _fmtDate(_selectedDate!) == _fmtDate(d);
                  return ListTile(
                    title: Text(_fmtDate(d)),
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
                    onTap: () {
                      setState(() {
                        _selectedDate = d;
                        _selectedTime = null;
                      });
                      Navigator.pop(context);
                      _loadBookedTimes(d);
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

  @override
  Widget build(BuildContext context) {
    const accent = Colors.deepOrangeAccent;
    final l10n = AppLocalizations.of(context);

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
              l10n.reserveTable,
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
          // ── Step indicator د
          _buildStepIndicator(accent),

          //  Step content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: _buildCurrentStep(),
            ),
          ),

          //  Bottom bar
          _buildBottomBar(accent),
        ],
      ),
    );
  }

  //  Step indicator
  Widget _buildStepIndicator(Color accent) {
    final l10n = AppLocalizations.of(context);
    final labels = [
      l10n.dateTime,
      l10n.preferences,
      l10n.yourInfo,
      l10n.review,
    ];
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: List.generate(_totalSteps * 2 - 1, (i) {
          if (i.isOdd) {
            // connector line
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

  //  Route to step
  Widget _buildCurrentStep() {
    switch (_currentStep) {
      case 0:
        return _buildStep1();
      case 1:
        return _buildStep2();
      case 2:
        return _buildStep3();
      case 3:
        return _buildStep4Review();
      default:
        return const SizedBox();
    }
  }

  //  Step 1: Date & Time
  Widget _buildStep1() {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(l10n.date, Icons.calendar_today_outlined),
        const SizedBox(height: 12),
        // Date selector button → opens bottom sheet
        GestureDetector(
          onTap: _showDateSheet,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _selectedDate != null
                    ? Colors.deepOrangeAccent
                    : Colors.grey[300]!,
                width: _selectedDate != null ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_month,
                  color: _selectedDate != null
                      ? Colors.deepOrangeAccent
                      : Colors.grey,
                ),
                const SizedBox(width: 12),
                Text(
                  _selectedDate != null
                      ? _fmtDate(_selectedDate!)
                      : l10n.chooseDate,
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
        _sectionTitle(l10n.availableTimes, Icons.access_time_outlined),
        const SizedBox(height: 12),
        if (_selectedDate == null)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              l10n.selectDateFirstTimes,
              style: const TextStyle(color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          )
        else if (_isTimesLoading)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          )
        else if (_timesError != null)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.red.withOpacity(0.25)),
            ),
            child: Column(
              children: [
                Text(
                  _timesError!,
                  style: const TextStyle(color: Colors.red),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => _loadBookedTimes(_selectedDate!),
                  child: Text(l10n.tryAgain),
                ),
              ],
            ),
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _allTimes.map((t) {
              final booked = _bookedTimes.contains(t);
              final selected = _selectedTime == t;
              return GestureDetector(
                onTap: booked
                    ? null
                    : () {
                        setState(() => _selectedTime = t);
                        _loadAvailableTables();
                      },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: booked
                        ? Colors.grey[100]
                        : selected
                        ? Colors.deepOrangeAccent
                        : Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: booked
                          ? Colors.grey[200]!
                          : selected
                          ? Colors.deepOrangeAccent
                          : Colors.grey[300]!,
                    ),
                  ),
                  child: Text(
                    t,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: booked
                          ? Colors.grey[400]
                          : selected
                          ? Colors.white
                          : Colors.black87,
                      decoration: booked ? TextDecoration.lineThrough : null,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
      ],
    );
  }

  //  Step 2: Table selection
  Widget _buildStep2() {
    final l10n = AppLocalizations.of(context);
    final Map<String, String> occasionLabels = {
      'None': l10n.none,
      'Birthday': l10n.birthday,
      'Anniversary': l10n.anniversary,
      'Business Dinner': l10n.businessDinner,
      'Date Night': l10n.dateNight,
      'Family Gathering': l10n.familyGathering,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Available Tables', Icons.table_restaurant_outlined),
        const SizedBox(height: 12),
        if (_isTablesLoading)
          const Center(child: CircularProgressIndicator())
        else if (_tablesError != null)
          Text(_tablesError!, style: const TextStyle(color: Colors.red))
        else if (_availableTables
            .where(
              (table) =>
                  (int.tryParse(table['capacity']?.toString() ?? '') ?? 0) >=
                  _guests,
            )
            .isEmpty)
          const Text('No tables available for this party size.')
        else
          ..._availableTables
              .where(
                (table) =>
                    (int.tryParse(table['capacity']?.toString() ?? '') ?? 0) >=
                    _guests,
              )
              .map((table) => _tableOption(table, l10n)),
        const SizedBox(height: 20),

        // Guests
        _sectionTitle(l10n.numberOfGuests, Icons.group_outlined),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.guestsAndRooms.split(' ').first, // Just "Guests"
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    '$_guests ${l10n.guest}',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
              Row(
                children: [
                  _counterBtn(
                    Icons.remove,
                    _guests > 1 ? () => _changeGuests(-1) : null,
                  ),
                  SizedBox(
                    width: 40,
                    child: Text(
                      '$_guests',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  _counterBtn(
                    Icons.add,
                    _guests < 20 ? () => _changeGuests(1) : null,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Occasion
        _sectionTitle(l10n.occasionOptional, Icons.celebration_outlined),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _occasions.map((o) {
            final sel =
                _selectedOccasion == o ||
                (o == 'None' && _selectedOccasion == null);
            return GestureDetector(
              onTap: () =>
                  setState(() => _selectedOccasion = o == 'None' ? null : o),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: sel
                      ? Colors.deepOrangeAccent.withOpacity(0.1)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: sel ? Colors.deepOrangeAccent : Colors.grey[300]!,
                    width: sel ? 1.5 : 1,
                  ),
                ),
                child: Text(
                  occasionLabels[o] ?? o,
                  style: TextStyle(
                    fontSize: 13,
                    color: sel ? Colors.deepOrangeAccent : Colors.black87,
                    fontWeight: sel ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _tableOption(Map<String, dynamic> table, AppLocalizations l10n) {
    final id = table['id']?.toString();
    final selected = id == _selectedTableId;
    final number = table['table_number']?.toString() ?? 'Table';
    final zone = table['zone']?.toString() ?? 'Indoor';
    final capacity = table['capacity']?.toString() ?? '0';
    final price = double.tryParse(table['price']?.toString() ?? '') ?? 0;
    return GestureDetector(
      onTap: id == null
          ? null
          : () => setState(() {
              _selectedTableId = id;
              _selectedSeating = zone;
            }),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected
              ? Colors.deepOrangeAccent.withOpacity(0.08)
              : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? Colors.deepOrangeAccent : Colors.grey[300]!,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: selected ? Colors.deepOrangeAccent : Colors.grey,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    number,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    '$zone · $capacity ${l10n.guest}',
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
            ),
            Text(
              '\$${price.toStringAsFixed(2)}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.deepOrangeAccent,
              ),
            ),
          ],
        ),
      ),
    );
  }

  //  Step 3: Contact
  Widget _buildStep3() {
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
                BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6),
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
                  validator: (v) => v!.trim().isEmpty ? l10n.phone : null,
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
              labelText: l10n.allergiesSpecialNeeds,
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
    final rows = <Map<String, String>>[
      {'label': l10n.date, 'value': _fmtDate(_selectedDate!)},
      {'label': l10n.time, 'value': _selectedTime!},
      {'label': l10n.reservationsTitle, 'value': '$_guests ${l10n.guest}'},
      {
        'label': 'Table',
        'value': _selectedTable?['table_number']?.toString() ?? 'Table',
      },
      {
        'label': l10n.price,
        'value': '\$${_selectedTablePrice.toStringAsFixed(2)}',
      },
      if (_selectedOccasion != null && _selectedOccasion != 'None')
        {'label': l10n.occasion, 'value': _selectedOccasion!},
      {'label': l10n.fullName, 'value': _nameController.text},
      {'label': l10n.email, 'value': _emailController.text},
      {'label': l10n.phone, 'value': _phoneController.text},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Booking Summary', Icons.receipt_long_outlined),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6),
            ],
          ),
          child: Column(
            children: rows.asMap().entries.map((e) {
              final isLast = e.key == rows.length - 1;
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          e.value['label']!,
                          style: const TextStyle(color: Colors.grey),
                        ),
                        Text(
                          e.value['value']!,
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                  if (!isLast) Divider(height: 0, color: Colors.grey[100]),
                ],
              );
            }).toList(),
          ),
        ),
        if (_specialReqController.text.trim().isNotEmpty) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey[200]!),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.note_outlined, size: 16, color: Colors.grey),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _specialReqController.text,
                    style: const TextStyle(color: Colors.black87, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
        ],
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
              const Icon(
                Icons.check_circle_outline,
                color: Colors.green,
                size: 18,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.freeCancellationRestaurant,
                  style: const TextStyle(color: Colors.green, fontSize: 13),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  //  Bottom action bar
  Widget _buildBottomBar(Color accent) {
    final l10n = AppLocalizations.of(context);
    final labels = [
      l10n.continueToPreferences,
      l10n.continueToYourInfo,
      l10n.reviewBooking,
      l10n.confirmReservation,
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
                    labels[_currentStep],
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

  Widget _counterBtn(IconData icon, VoidCallback? onTap) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 34,
      height: 34,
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

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _specialReqController.dispose();
    super.dispose();
  }
}
