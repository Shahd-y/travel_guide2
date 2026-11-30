// ============================================================
// business_login_screen.dart — شاشة تسجيل دخول الجهة التجارية
// يتم تحديد نوع المدير تلقائياً من الإيميل
// ============================================================

import 'package:flutter/material.dart';
import 'package:travel_guide/l10n/generated/app_localizations.dart';

import '../dashboard/business_main.dart';
import '../dashboard/hotel_dashboard.dart';
import '../dashboard/restaurant_dashboard.dart';
import '../../Services/business_service.dart';
import '../../Services/api_client.dart';

class BusinessLoginScreen extends StatefulWidget {
  const BusinessLoginScreen({super.key});

  @override
  State<BusinessLoginScreen> createState() => _BusinessLoginScreenState();
}

class _BusinessLoginScreenState extends State<BusinessLoginScreen>
    with SingleTickerProviderStateMixin {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _obscurePassword = true;
  bool _isLoading = false;
  String? _serverError;
  final BusinessService _businessService = BusinessService();

  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeIn);
    _animController.forward();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _animController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    setState(() => _serverError = null);
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final data = await _businessService.login(
        _emailController.text,
        _passwordController.text,
      );
      if (!mounted) return;
      _navigateToDashboard(BusinessManager.fromJson(data));
    } catch (error) {
      if (!mounted) return;
      setState(() => _serverError = apiErrorMessage(error));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleLegacyLogin() async {
    setState(() => _serverError = null);
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    // API_LOGIN_BUSINESS:
    // try {
    //   final response = await http.post(
    //     Uri.parse('https://api.com/auth/business/login'),
    //     headers: {'Content-Type': 'application/json'},
    //     body: jsonEncode({
    //       'email': _emailController.text.trim(),
    //       'password': _passwordController.text,
    //     }),
    //   );
    //   if (response.statusCode == 200) {
    //     final data = jsonDecode(response.body);
    //     final manager = BusinessManager.fromJson(data['manager']);
    //     // حفظ التوكن
    //     final prefs = await SharedPreferences.getInstance();
    //     await prefs.setString('business_token', data['token']);
    //     _navigateToDashboard(manager);
    //   } else {
    //     final data = jsonDecode(response.body);
    //     setState(() => _serverError = data['message'] ?? 'Login failed');
    //   }
    // } catch (e) {
    //   setState(() => _serverError = 'Connection error. Please try again.');
    // } finally {
    //   if (mounted) setState(() => _isLoading = false);
    // }

    // محاكاة مؤقتة — تحديد النوع من الإيميل
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    setState(() => _isLoading = false);

    final email = _emailController.text.trim();
    final businessType = detectBusinessTypeFromEmail(email);

    // بيانات وهمية للاختبار
    final mockManager = BusinessManager(
      id: "mgr_1", // id المدير في قاعدة البيانات
      placeId: "h1", // ✅ id الفندق — يطابق PlaceModel.id عند المستخدم
      name: "Ahmad Manager",
      email: "hotel@grand.com",
      businessType: "hotel",
      businessName: "Grand Hotel",
      businessImage: "https://picsum.photos/300/200",
      phone: "+963 999 000 111",
      rating: 4.5,
      totalReviews: 24, profileId: '',
    );

    _navigateToDashboard(mockManager);
  }

  void _navigateToDashboard(BusinessManager manager) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => manager.isHotelManager
            ? HotelDashboard(manager: manager)
            : RestaurantDashboard(manager: manager),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1A1A2E), Color(0xFF16213E), Color(0xFF0F3460)],
          ),
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnim,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 40),

                    // ── Logo ─────────────────────────────────────
                    Center(
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: Colors.deepOrangeAccent.withOpacity(
                            0.15,
                          ),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.deepOrangeAccent.withOpacity(
                              0.4,
                            ),
                          ),
                        ),
                        child: const Icon(
                          Icons.business_center,
                          color: Colors.deepOrangeAccent,
                          size: 40,
                        ),
                      ),
                    ),

                    const SizedBox(height: 32),

                    // ── Headline ─────────────────────────────────
                    Text(
                      AppLocalizations.of(context).businessPortal,
                      style: TextStyle(
                        fontSize: 42,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      AppLocalizations.of(context).manageBusinessEase,
                      style: TextStyle(
                        color: Colors.white54,
                        fontSize: 15,
                      ),
                    ),

                    const SizedBox(height: 48),

                    // ── Email Field ───────────────────────────────
                    _buildLabel(AppLocalizations.of(context).businessEmail),
                    const SizedBox(height: 8),
                    _buildTextField(
                      controller: _emailController,
                      hint: 'manager@hotel.com',
                      icon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      validator: (v) {
                        if (v == null || v.isEmpty) return AppLocalizations.of(context).emailRequired;
                        if (!v.contains('@')) return AppLocalizations.of(context).enterValidEmail;
                        return null;
                      },
                    ),

                    const SizedBox(height: 20),

                    // ── Password Field ────────────────────────────
                    _buildLabel(AppLocalizations.of(context).password),
                    const SizedBox(height: 8),
                    _buildTextField(
                      controller: _passwordController,
                      hint: '••••••••',
                      icon: Icons.lock_outline,
                      obscure: _obscurePassword,
                      validator: (v) {
                        if (v == null || v.isEmpty) {
                          return AppLocalizations.of(context).passwordRequired;
                        }
                        if (v.length < 6) return AppLocalizations.of(context).passwordMinLength;
                        return null;
                      },
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_off
                              : Icons.visibility,
                          color: Colors.white38,
                          size: 20,
                        ),
                        onPressed: () => setState(
                          () => _obscurePassword = !_obscurePassword,
                        ),
                      ),
                    ),

                    // ── Server Error ──────────────────────────────
                    if (_serverError != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Text(
                          _serverError!,
                          style: const TextStyle(
                            color: Colors.redAccent,
                            fontSize: 13,
                          ),
                        ),
                      ),

                    const SizedBox(height: 32),

                    // ── Login Button ──────────────────────────────
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _handleLogin,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.deepOrangeAccent,
                          disabledBackgroundColor: Colors.deepOrangeAccent
                              .withOpacity(0.5),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 0,
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(
                                AppLocalizations.of(context).signInDashboard,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(height: 32),

                    // ── Info Note ─────────────────────────────────
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.1),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.info_outline,
                            color: Colors.white38,
                            size: 18,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              AppLocalizations.of(context).dashboardTypeAutoDetect,
                              style: TextStyle(
                                color: Colors.white38,
                                fontSize: 12,
                                height: 1.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) => Text(
    text,
    style: TextStyle(
      color: Colors.white70,
      fontSize: 13,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.5,
    ),
  );

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool obscure = false,
    TextInputType? keyboardType,
    Widget? suffixIcon,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      validator: validator,
      style: TextStyle(color: Colors.white, fontSize: 15),
      cursorColor: Colors.deepOrangeAccent,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.white24),
        prefixIcon: Icon(icon, color: Colors.white38, size: 20),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: Colors.white.withOpacity(0.07),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: Colors.deepOrangeAccent,
            width: 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
        ),
        errorStyle: const TextStyle(color: Colors.redAccent, fontSize: 12),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
    );
  }
}
