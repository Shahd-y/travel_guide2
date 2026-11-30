import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:travel_guide/l10n/generated/app_localizations.dart';
import 'package:travel_guide/screens/LoginScreen.dart';
import 'package:travel_guide/screens/Home.dart';
import 'package:travel_guide/providers/auth_provider.dart';
import 'package:travel_guide/business/dashboard/business_main.dart';
import 'package:travel_guide/business/dashboard/hotel_dashboard.dart';
import 'package:travel_guide/business/dashboard/restaurant_dashboard.dart';

enum AccountType { user, business }

enum BusinessType { hotel, restaurant }

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _businessNameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;
  String? _serverError;

  AccountType _accountType = AccountType.user;
  BusinessType _businessType = BusinessType.hotel;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _businessNameController.dispose();
    super.dispose();
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  Future<void> _handleSignUp() async {
    setState(() => _serverError = null);
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final error = _accountType == AccountType.business
        ? await authProvider.registerBusiness(
            name: _nameController.text.trim(),
            email: _emailController.text.trim(),
            password: _passwordController.text,
            businessType: _businessType.name,
            businessName: _businessNameController.text.trim(),
          )
        : await authProvider.register(
            _nameController.text.trim(),
            _emailController.text.trim(),
            _passwordController.text,
          );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (error != null) {
      setState(() => _serverError = error);
      return;
    }

    _navigateAfterSignUp(
      authProvider.user,
      businessProfile: authProvider.businessProfile,
    );
  }

  void _navigateAfterSignUp(
    Map<String, dynamic>? apiData, {
    Map<String, dynamic>? businessProfile,
  }) {
    if (_accountType == AccountType.user) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const Home()),
        (route) => false,
      );
    } else {
      final user = apiData ?? {};
      final businessType =
          businessProfile?['business_type']?.toString() ?? _businessType.name;
      final businessName = businessProfile?['business_name']?.toString() ??
          _businessNameController.text.trim();
      final manager = BusinessManager(
        id: user['id']?.toString() ?? '',
        placeId: user['destination_id']?.toString() ?? '',
        profileId: businessProfile?['id']?.toString() ?? '',
        name: user['name']?.toString() ?? _nameController.text.trim(),
        email: user['email']?.toString() ?? _emailController.text.trim(),
        businessType: businessType.toLowerCase(), 
        businessName: businessName,
        businessImage: user['avatar']?.toString() ?? '',
        phone: user['phone']?.toString() ?? '',
        rating: 0.0,
        totalReviews: 0,
      );

      final Widget dashboard = businessType.toLowerCase() == 'hotel'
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.black),
              onPressed: () => Navigator.pop(context),
            ),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 10),
                        Text(
                          l10n.signUp.toUpperCase(),
                          style: TextStyle(
                            fontSize: 40,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          l10n.createNewAccount,
                          style: TextStyle(fontSize: 18),
                        ),
                        const SizedBox(height: 28),
                        _buildAccountTypeSelector(l10n),
                        const SizedBox(height: 20),
                        _buildTextField(
                          controller: _nameController,
                          hint: _accountType == AccountType.user
                              ? l10n.fullName
                              : l10n.managerFullName,
                          validator: (v) => v == null || v.isEmpty
                              ? l10n.fullNameRequired
                              : null,
                        ),
                        const SizedBox(height: 10),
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
                            if (v.length < 6) return l10n.atLeast6Characters;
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
                        const SizedBox(height: 10),
                        _buildTextField(
                          controller: _confirmPasswordController,
                          hint: l10n.confirmPassword,
                          obscure: _obscureConfirmPassword,
                          validator: (v) {
                            if (v == null || v.isEmpty) {
                              return l10n.confirmPasswordRequired;
                            }
                            if (v != _passwordController.text) {
                              return l10n.passwordsDoNotMatch;
                            }
                            return null;
                          },
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscureConfirmPassword
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              color: Colors.grey,
                            ),
                            onPressed: () => setState(
                              () => _obscureConfirmPassword =
                                  !_obscureConfirmPassword,
                            ),
                          ),
                        ),
                        if (_accountType == AccountType.business) ...[
                          const SizedBox(height: 16),
                          _buildBusinessFields(l10n),
                        ],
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
                        const SizedBox(height: 20),
                        _buildSubmitButton(
                          label: l10n.signUp,
                          isLoading: _isLoading,
                          onTap: _handleSignUp,
                        ),
                        const SizedBox(height: 25),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              l10n.alreadyHaveAccount,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            GestureDetector(
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const LoginScreen(),
                                ),
                              ),
                              child: Text(
                                l10n.signIn,
                                style: TextStyle(
                                  color: Colors.green,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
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

  Widget _buildAccountTypeSelector(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.registeringAs,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _AccountTypeCard(
                  icon: Icons.person_outline,
                  label: l10n.traveler,
                  subtitle: l10n.bookHotelsRestaurants,
                  isSelected: _accountType == AccountType.user,
                  onTap: () => setState(() => _accountType = AccountType.user),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _AccountTypeCard(
                  icon: Icons.business_outlined,
                  label: l10n.business,
                  subtitle: l10n.manageMyProperty,
                  isSelected: _accountType == AccountType.business,
                  onTap: () =>
                      setState(() => _accountType = AccountType.business),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBusinessFields(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.businessType,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _BusinessTypeChip(
                  icon: Icons.hotel_outlined,
                  label: l10n.hotel,
                  isSelected: _businessType == BusinessType.hotel,
                  onTap: () =>
                      setState(() => _businessType = BusinessType.hotel),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _BusinessTypeChip(
                  icon: Icons.restaurant_outlined,
                  label: l10n.restaurant,
                  isSelected: _businessType == BusinessType.restaurant,
                  onTap: () =>
                      setState(() => _businessType = BusinessType.restaurant),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextFormField(
                controller: _businessNameController,
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: _businessType == BusinessType.hotel
                      ? l10n.hotel + ' Name'
                      : l10n.restaurant + ' Name',
                ),
                validator: (v) =>
                    _accountType == AccountType.business &&
                        (v == null || v.trim().isEmpty)
                    ? l10n.businessNameRequired
                    : null,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(
                Icons.info_outline,
                size: 13,
                color: Colors.deepOrangeAccent,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.completeBusinessProfileNote,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.deepOrangeAccent,
                  ),
                ),
              ),
            ],
          ),
        ],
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

class _AccountTypeCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  const _AccountTypeCard({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? Colors.deepOrangeAccent.withOpacity(0.1)
              : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? Colors.deepOrangeAccent : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 32,
              color: isSelected ? Colors.deepOrangeAccent : Colors.grey[500],
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: isSelected ? Colors.deepOrangeAccent : Colors.black87,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                color: isSelected
                    ? Colors.deepOrangeAccent.withOpacity(0.8)
                    : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BusinessTypeChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _BusinessTypeChip({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.deepOrangeAccent : Colors.grey[100],
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? Colors.deepOrangeAccent : Colors.grey[300]!,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected ? Colors.white : Colors.grey[600],
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: isSelected ? Colors.white : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
