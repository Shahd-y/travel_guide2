import 'package:flutter/material.dart';
import 'package:travel_guide/l10n/generated/app_localizations.dart';
import '../../Services/auth_service.dart';
import '../../Services/api_client.dart';

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final currentPasswordController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool isLoading = false;
  bool showCurrent = false;
  bool showNew = false;
  bool showConfirm = false;

  @override
  void dispose() {
    currentPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> changePassword() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);
    final l10n = AppLocalizations.of(context);

    try {
      await AuthService.changePassword(
        currentPassword: currentPasswordController.text,
        newPassword: newPasswordController.text,
        confirmPassword: confirmPasswordController.text,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.passwordChanged),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      final message = e is ApiException ? e.message : e.toString();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Widget buildPasswordField({
    required String label,
    required TextEditingController controller,
    required bool isVisible,
    required VoidCallback onToggle,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        obscureText: !isVisible,
        validator: validator,
        cursorColor: Colors.deepOrangeAccent, // لون المؤشر
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.grey),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          //  border عند التركيزعلى
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: Colors.deepOrangeAccent,
              width: 2,
            ),
          ),
          //  label عند التركيز على
          floatingLabelStyle: const TextStyle(color: Colors.deepOrangeAccent),
          suffixIcon: IconButton(
            icon: Icon(isVisible ? Icons.visibility_off : Icons.visibility),
            color: Colors.grey, //  لون أيقونة العين
            onPressed: onToggle,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.changePassword)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const SizedBox(height: 20),

              const Icon(
                Icons.lock_outline,
                size: 70,
                color: Colors.deepOrangeAccent,
              ),

              const SizedBox(height: 30),

              buildPasswordField(
                label: l10n.currentPassword,
                controller: currentPasswordController,
                isVisible: showCurrent,
                onToggle: () => setState(() => showCurrent = !showCurrent),
                validator: (value) => value == null || value.isEmpty
                    ? l10n.enterCurrentPassword
                    : null,
              ),

              buildPasswordField(
                label: l10n.newPassword,
                controller: newPasswordController,
                isVisible: showNew,
                onToggle: () => setState(() => showNew = !showNew),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return l10n.enterNewPassword;
                  }
                  if (value.length < 8) {
                    return l10n.passwordMinLength;
                  }
                  return null;
                },
              ),

              buildPasswordField(
                label: l10n.confirmNewPassword,
                controller: confirmPasswordController,
                isVisible: showConfirm,
                onToggle: () => setState(() => showConfirm = !showConfirm),
                validator: (value) {
                  if (value != newPasswordController.text) {
                    return l10n.passwordsDoNotMatch;
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: isLoading ? null : changePassword,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepOrangeAccent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                          l10n.saveChanges,
                          style: const TextStyle(fontSize: 18),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
