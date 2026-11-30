import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:travel_guide/l10n/generated/app_localizations.dart';

import '../../Services/payment_service.dart';
import '../../Services/api_client.dart';

// نموذج طريقة الدفع

enum PaymentMethod { creditCard, debitCard, paypal, applePay, googlePay }

class PaymentPage extends StatefulWidget {
  final double amount; // المبلغ الإجمالي
  final String bookingRef; // رقم الحجز
  final String bookingId;
  final String bookingType;
  final String placeName; // اسم المكان
  final String? placeImage; // صورة المكان
  final Map<String, String>? bookingDetails; // تفاصيل الحجز

  // Callback on payment success — pass transaction ID from API
  final Function(String transactionId)? onPaymentSuccess;

  const PaymentPage({
    super.key,
    required this.amount,
    required this.bookingRef,
    required this.bookingId,
    required this.bookingType,
    required this.placeName,
    this.placeImage,
    this.bookingDetails,
    this.onPaymentSuccess,
  });

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  //  Form & Controllers
  final _formKey = GlobalKey<FormState>();
  final _cardNumberController = TextEditingController();
  final _cardHolderController = TextEditingController();
  final _expiryController = TextEditingController();
  final _cvvController = TextEditingController();

  //  State
  PaymentMethod _selectedMethod = PaymentMethod.creditCard;
  bool _isLoading = false;
  bool _saveCard = false;
  bool _showCvv = false; // إخفاء/إظهار CVV / Toggle CVV visibility
  late final PaymentService _paymentService;

  //  Card display vars
  String _displayCardNumber = '**** **** **** ****';
  String _displayCardHolder = 'FULL NAME';
  String _displayExpiry = 'MM/YY';

  @override
  void initState() {
    super.initState();
    _paymentService = PaymentService();
    _cardNumberController.addListener(() {
      setState(() {
        final val = _cardNumberController.text.replaceAll(' ', '');
        _displayCardNumber = val.isEmpty
            ? '**** **** **** ****'
            : val
                  .padRight(16, '*')
                  .replaceAllMapped(RegExp(r'.{4}'), (m) => '${m.group(0)} ')
                  .trim();
      });
    });
    _cardHolderController.addListener(() {
      setState(() {
        _displayCardHolder = _cardHolderController.text.isEmpty
            ? 'FULL NAME'
            : _cardHolderController.text.toUpperCase();
      });
    });
    _expiryController.addListener(() {
      setState(() {
        _displayExpiry = _expiryController.text.isEmpty
            ? 'MM/YY'
            : _expiryController.text;
      });
    });
  }

  //  Process Payment
  Future<void> _processPayment() async {
    if (_selectedMethod == PaymentMethod.creditCard ||
        _selectedMethod == PaymentMethod.debitCard) {
      if (!_formKey.currentState!.validate()) return;
    }

    setState(() => _isLoading = true);

    try {
      final payment = await _paymentService.processPayment(
        PaymentRequest(
          bookingId: widget.bookingId,
          bookingType: widget.bookingType,
          amount: widget.amount,
          paymentMethod: _paymentMethodCode(_selectedMethod),
          cardNumber: _cardNumberController.text,
          cardHolderName: _cardHolderController.text.trim(),
          expiryDate: _expiryController.text.trim(),
          cvv: _cvvController.text.trim(),
        ),
      );

      if (!mounted) return;
      final transactionId = payment.transactionId.isNotEmpty
          ? payment.transactionId
          : widget.bookingRef;
          
      if (widget.onPaymentSuccess != null) {
        widget.onPaymentSuccess!.call(transactionId);
      } else {
        _showSuccessDialog(transactionId);
      }
    } catch (error) {
      if (!mounted) return;
      _showError(apiErrorMessage(error));
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  String _paymentMethodCode(PaymentMethod method) {
    switch (method) {
      case PaymentMethod.creditCard:
        return 'credit_card';
      case PaymentMethod.debitCard:
        return 'debit_card';
      case PaymentMethod.paypal:
        return 'paypal';
      case PaymentMethod.applePay:
        return 'apple_pay';
      case PaymentMethod.googlePay:
        return 'google_pay';
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
  }

  void _showSuccessDialog(String transactionId) {
    final l10n = AppLocalizations.of(context);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle,
                color: Colors.green,
                size: 40,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.paymentSuccessful,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.transactionIdLabel(transactionId),
              style: const TextStyle(color: Colors.grey, fontSize: 12),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.paidFor('\$${widget.amount.toStringAsFixed(2)}', widget.placeName),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
            style: TextButton.styleFrom(
              foregroundColor: Colors.deepOrangeAccent,
            ),
            child: Text(
              l10n.done,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _cardNumberController.dispose();
    _cardHolderController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          l10n.payment,
          style: const TextStyle(
            color: Colors.black87,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        // أيقونة الأمان
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Row(
              children: [
                const Icon(Icons.lock_outline, size: 16, color: Colors.green),
                const SizedBox(width: 4),
                Text(
                  l10n.secure,
                  style: const TextStyle(color: Colors.green, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            //  Order Summary
            _buildOrderSummary(),
            const SizedBox(height: 20),

            //  Payment Method Selector
            _buildSectionTitle(l10n.payment, Icons.payment),
            const SizedBox(height: 12),
            _buildPaymentMethodSelector(),
            const SizedBox(height: 20),

            //  Card Form (يظهر فقط للبطاقات)
            if (_selectedMethod == PaymentMethod.creditCard ||
                _selectedMethod == PaymentMethod.debitCard) ...[
              _buildSectionTitle(l10n.cardDetails, Icons.credit_card),
              const SizedBox(height: 12),
              _buildCardPreview(),
              const SizedBox(height: 16),
              _buildCardForm(),
              const SizedBox(height: 12),
              _buildSaveCardToggle(),
              const SizedBox(height: 20),
            ],

            //  Alternative Payments
            if (_selectedMethod == PaymentMethod.paypal)
              _buildAlternativePaymentInfo('PayPal'),
            if (_selectedMethod == PaymentMethod.applePay)
              _buildAlternativePaymentInfo('Apple Pay'),
            if (_selectedMethod == PaymentMethod.googlePay)
              _buildAlternativePaymentInfo('Google Pay'),

            const SizedBox(height: 12),

            //  Security Note
            _buildSecurityNote(),
            const SizedBox(height: 24),

            //  Pay Button
            _buildPayButton(),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderSummary() {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (widget.placeImage != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    widget.placeImage!,
                    width: 50,
                    height: 50,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      width: 50,
                      height: 50,
                      color: Colors.grey[200],
                    ),
                  ),
                ),
              if (widget.placeImage != null) const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.orderSummary,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      widget.placeName,
                      style: const TextStyle(color: Colors.grey, fontSize: 13),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 20),
          // تفاصيل الحجز
          if (widget.bookingDetails != null)
            ...widget.bookingDetails!.entries
                .take(3)
                .map(
                  (e) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          e.key,
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 13,
                          ),
                        ),
                        Text(e.value, style: const TextStyle(fontSize: 13)),
                      ],
                    ),
                  ),
                ),
          const Divider(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.totalAmount,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              Text(
                '\$${widget.amount.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                  color: Colors.deepOrangeAccent,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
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
  }

  Widget _buildPaymentMethodSelector() {
    final l10n = AppLocalizations.of(context);
    final methods = [
      {
        'method': PaymentMethod.creditCard,
        'label': l10n.creditCard,
        'icon': Icons.credit_card,
      },
      {
        'method': PaymentMethod.debitCard,
        'label': l10n.debitCard,
        'icon': Icons.credit_card_outlined,
      },
      {
        'method': PaymentMethod.paypal,
        'label': 'PayPal',
        'icon': Icons.account_balance_wallet_outlined,
      },
      {
        'method': PaymentMethod.applePay,
        'label': 'Apple Pay',
        'icon': Icons.apple,
      },
      {
        'method': PaymentMethod.googlePay,
        'label': 'Google Pay',
        'icon': Icons.g_mobiledata,
      },
    ];

    return Column(
      children: methods.map((m) {
        final method = m['method'] as PaymentMethod;
        final isSelected = _selectedMethod == method;
        return GestureDetector(
          onTap: () => setState(() => _selectedMethod = method),
          child: Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? Colors.deepOrangeAccent : Colors.grey[200]!,
                width: isSelected ? 2 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 4,
                ),
              ],
            ),
            child: Row(
              children: [
                Icon(
                  m['icon'] as IconData,
                  color: isSelected ? Colors.deepOrangeAccent : Colors.grey,
                  size: 22,
                ),
                const SizedBox(width: 12),
                Text(
                  m['label'] as String,
                  style: TextStyle(
                    fontWeight: isSelected
                        ? FontWeight.w600
                        : FontWeight.normal,
                    color: isSelected
                        ? Colors.deepOrangeAccent
                        : Colors.black87,
                    fontSize: 15,
                  ),
                ),
                const Spacer(),
                // Radio indicator
                Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected
                          ? Colors.deepOrangeAccent
                          : Colors.grey[400]!,
                      width: 2,
                    ),
                  ),
                  child: isSelected
                      ? Center(
                          child: Container(
                            width: 10,
                            height: 10,
                            decoration: const BoxDecoration(
                              color: Colors.deepOrangeAccent,
                              shape: BoxShape.circle,
                            ),
                          ),
                        )
                      : null,
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  // معاينة البطاقة المصرفية / Credit card preview
  Widget _buildCardPreview() {
    final l10n = AppLocalizations.of(context);
    return Container(
      width: double.infinity,
      height: 180,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          colors: [Color(0xFFFF6B35), Color(0xFFFF8C42)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.deepOrangeAccent.withOpacity(0.4),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _selectedMethod == PaymentMethod.creditCard
                    ? l10n.creditCard
                    : l10n.debitCard,
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const Icon(Icons.wifi, color: Colors.white70, size: 22),
            ],
          ),
          const Spacer(),
          Text(
            _displayCardNumber,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w600,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.cardHolderName,
                    style: const TextStyle(color: Colors.white60, fontSize: 10),
                  ),
                  Text(
                    _displayCardHolder,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    'Expires',
                    style: TextStyle(color: Colors.white60, fontSize: 10),
                  ),
                  Text(
                    _displayExpiry,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCardForm() {
    final l10n = AppLocalizations.of(context);
    return Form(
      key: _formKey,
      child: Container(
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
            // رقم البطاقة
            _buildCardTextField(
              controller: _cardNumberController,
              label: l10n.cardNumber,
              icon: Icons.credit_card,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(16),
                _CardNumberFormatter(),
              ],
              validator: (v) {
                if (v == null || v.isEmpty) return l10n.enterCardNumber;
                if (v.replaceAll(' ', '').length < 16) {
                  return l10n.enterCompleteCardNumber;
                }
                return null;
              },
            ),
            const SizedBox(height: 12),

            //  Card holder name
            _buildCardTextField(
              controller: _cardHolderController,
              label: l10n.cardHolderName,
              icon: Icons.person_outline,
              keyboardType: TextInputType.name,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z ]')),
              ],
              validator: (v) => v == null || v.trim().isEmpty
                  ? l10n.enterCardHolderName
                  : null,
            ),
            const SizedBox(height: 12),

            // تاريخ الانتهاء وال CVV في صف واحد
            // Expiry date and CVV in one row
            Row(
              children: [
                Expanded(
                  child: _buildCardTextField(
                    controller: _expiryController,
                    label: 'MM/YY',
                    icon: Icons.calendar_today,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(4),
                      _ExpiryFormatter(),
                    ],
                    validator: (v) {
                      if (v == null || v.isEmpty) return l10n.retry.split(' ').first; // Reusing or add specific
                      if (v.length < 5) return l10n.emailRequired.split(' ').first; // Reusing
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildCardTextField(
                    controller: _cvvController,
                    label: 'CVV',
                    icon: Icons.lock_outline,
                    keyboardType: TextInputType.number,
                    obscureText: !_showCvv,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(4),
                    ],
                    suffixIcon: IconButton(
                      icon: Icon(
                        _showCvv ? Icons.visibility_off : Icons.visibility,
                        size: 18,
                        color: Colors.grey,
                      ),
                      onPressed: () => setState(() => _showCvv = !_showCvv),
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) return l10n.retry.split(' ').first;
                      if (v.length < 3) return l10n.emailRequired.split(' ').first;
                      return null;
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCardTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    bool obscureText = false,
    Widget? suffixIcon,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      obscureText: obscureText,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20, color: Colors.grey),
        suffixIcon: suffixIcon,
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
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        filled: true,
        fillColor: Colors.white,
      ),
    );
  }

  Widget _buildSaveCardToggle() {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 4),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.save_alt_outlined, size: 18, color: Colors.grey),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.saveCardForFuture,
                  style: const TextStyle(fontSize: 14),
                ),
                Text(
                  l10n.cardEncryptedSecure,
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
              ],
            ),
          ),
          Switch(
            value: _saveCard,
            onChanged: (v) => setState(() => _saveCard = v),
            activeThumbColor: Colors.deepOrangeAccent,
          ),
        ],
      ),
    );
  }

  Widget _buildAlternativePaymentInfo(String method) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6),
        ],
      ),
      child: Column(
        children: [
          Icon(
            method == 'Apple Pay'
                ? Icons.apple
                : Icons.account_balance_wallet_outlined,
            size: 40,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 12),
          Text(
            l10n.redirectedToPayment(method),
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildSecurityNote() {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(0.05),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.blue.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          const Icon(Icons.security, color: Colors.blue, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              l10n.paymentSecurityNote,
              style: const TextStyle(color: Colors.blue, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPayButton() {
    final l10n = AppLocalizations.of(context);
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _processPayment,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.deepOrangeAccent,
          disabledBackgroundColor: Colors.deepOrangeAccent.withOpacity(0.5),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 3,
        ),
        child: _isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.lock, size: 18, color: Colors.white),
                  const SizedBox(width: 8),
                  Text(
                    l10n.payWithAmount('\$${widget.amount.toStringAsFixed(2)}'),
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

// لتنسيق إدخال البطاقة
// Card number formatter: XXXX XXXX XXXX XXXX

class _CardNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue old,
    TextEditingValue newVal,
  ) {
    final text = newVal.text.replaceAll(' ', '');
    final buffer = StringBuffer();
    for (int i = 0; i < text.length; i++) {
      if (i > 0 && i % 4 == 0) buffer.write(' ');
      buffer.write(text[i]);
    }
    final string = buffer.toString();
    return newVal.copyWith(
      text: string,
      selection: TextSelection.collapsed(offset: string.length),
    );
  }
}

// تنسيق تاريخ انتهاء البطاقة: MM/YY

class _ExpiryFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue old,
    TextEditingValue newVal,
  ) {
    final text = newVal.text;
    if (text.length == 2 && !text.contains('/')) {
      return newVal.copyWith(
        text: '$text/',
        selection: const TextSelection.collapsed(offset: 3),
      );
    }
    return newVal;
  }
}
