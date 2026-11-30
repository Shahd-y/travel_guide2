import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:travel_guide/l10n/generated/app_localizations.dart';
import 'package:travel_guide/providers/auth_provider.dart';
import 'package:travel_guide/screens/SignUpScreen.dart';
import 'package:travel_guide/screens/Home.dart';

import 'package:travel_guide/business/dashboard/business_main.dart';
import 'package:travel_guide/business/dashboard/hotel_dashboard.dart';
import 'package:travel_guide/business/dashboard/restaurant_dashboard.dart';

//
//    1. المستخدم يدخل email + password
//    2. API يرجع { access_token, token_type, user { role_type, ... } }
//    3. نحفظ البيانات في SharedPreferences
//    4. ننتقل للصفحة المناسبة حسب role_type

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  //  Controllers & Keys
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  //  State
  bool _obscurePassword = true;
  bool _isLoading = false;
  String? _serverError;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  //  Validation
  bool _isValidEmail(String email) =>
      RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);

  Future<void> _handleLogin() async {
    setState(() => _serverError = null);
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final authProvider = context.read<AuthProvider>();
    final error = await authProvider.login(
      _emailController.text.trim(),
      _passwordController.text,
    );

    if (!mounted) return;

    if (error != null) {
      setState(() {
        _serverError = error;
        _isLoading = false;
      });
      return;
    }

    setState(() => _isLoading = false);
    _navigateByRoleType(authProvider.user ?? {});
  }

  //  التوجيه حسب role_type القادم من السيرفر
  //
  //  role_type = 'tourist'      صفحة المستخدم العادي (Home)
  //  role_type = 'hotel'        داشبورد الفندق
  //  role_type = 'restaurant'   داشبورد المطعم

  void _navigateByRoleType(Map<String, dynamic> user) {
    final roleType = user['role_type'] ?? 'tourist';

    if (roleType == 'tourist') {
      //  مستخدم عادي  الصفحة الرئيسية
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const Home()),
        (route) => false,
      );
    } else {
      //  جهة تجارية
      final manager = BusinessManager(
        id: user['id']?.toString() ?? '1',
        placeId: user['destination_id']?.toString() ?? '',
        profileId: user['business_profile_id']?.toString() ?? '',
        name: user['name'] ?? '',
        email: user['email'] ?? '',
        businessType: roleType, // hotel أو restaurant
        businessName: user['name'] ?? '',
        businessImage: user['avatar'] ?? '',
        phone: user['phone']?.toString() ?? '',
        rating: 0.0,
        totalReviews: 0,
      );

      final Widget dashboard = manager.isHotelManager
          ? HotelDashboard(manager: manager)
          : RestaurantDashboard(manager: manager);

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => dashboard),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: Colors.grey[200],
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.topLeft,
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.black),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 20),

                        Text(
                          l10n.signIn.toUpperCase(),
                          style: TextStyle(
                            fontSize: 40,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          l10n.welcomeBack,
                          style: TextStyle(fontSize: 18),
                        ),

                        const SizedBox(height: 50),

                        _buildTextField(
                          controller: _emailController,
                          hint: l10n.email,
                          keyboardType: TextInputType.emailAddress,
                          validator: (v) {
                            if (v == null || v.isEmpty) {
                              return l10n.emailRequired;
                            }
                            if (!_isValidEmail(v.trim())) {
                              return l10n.enterValidEmail;
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 10),

                        _buildTextField(
                          controller: _passwordController,
                          hint: l10n.password,
                          obscure: _obscurePassword,
                          validator: (v) {
                            if (v == null || v.isEmpty) {
                              return l10n.passwordRequired;
                            }
                            if (v.length < 6) {
                              return l10n.passwordMinLength;
                            }
                            return null;
                          },
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              color: Colors.grey,
                            ),
                            onPressed: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                          ),
                        ),

                        if (_serverError != null)
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 25,
                              vertical: 8,
                            ),
                            child: Text(
                              _serverError!,
                              style: const TextStyle(
                                color: Colors.red,
                                fontSize: 13,
                              ),
                            ),
                          ),

                        const SizedBox(height: 15),

                        _buildSubmitButton(
                          label: l10n.signIn,
                          isLoading: _isLoading,
                          onTap: _handleLogin,
                        ),

                        const SizedBox(height: 25),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              l10n.notYetMember,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            GestureDetector(
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const SignUpScreen(),
                                ),
                              ),
                              child: Text(
                                l10n.signUpNow,
                                style: TextStyle(
                                  color: Colors.green,
                                  fontWeight: FontWeight.bold,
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
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    bool obscure = false,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    Widget? suffixIcon,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: TextFormField(
            controller: controller,
            obscureText: obscure,
            keyboardType: keyboardType,
            decoration: InputDecoration(
              border: InputBorder.none,
              hintText: hint,
              suffixIcon: suffixIcon,
            ),
            validator: validator,
          ),
        ),
      ),
    );
  }

  Widget _buildSubmitButton({
    required String label,
    required bool isLoading,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25),
      child: GestureDetector(
        onTap: isLoading ? null : onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isLoading
                ? Colors.deepOrangeAccent.withOpacity(0.6)
                : Colors.deepOrangeAccent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : Text(
                    label,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
