import 'package:flutter/material.dart';
import 'package:travel_guide/l10n/generated/app_localizations.dart';

import '../../Services/support_service.dart';

class ContactSupportPage extends StatefulWidget {
  const ContactSupportPage({super.key});

  @override
  State<ContactSupportPage> createState() => _ContactSupportPageState();
}

class _ContactSupportPageState extends State<ContactSupportPage> {
  final _formKey = GlobalKey<FormState>();
  final SupportService _supportService = SupportService();
  final subjectController = TextEditingController();
  final messageController = TextEditingController();
  bool isLoading = false;

  String selectedCategory = "general";

  final List<Map<String, String>> categories = [
    {"code": "general", "label": "General Inquiry"},
    {"code": "booking", "label": "Booking Issue"},
    {"code": "payment", "label": "Payment Issue"},
    {"code": "account", "label": "Account Issue"},
    {"code": "other", "label": "Other"},
  ];

  @override
  void dispose() {
    subjectController.dispose();
    messageController.dispose();
    super.dispose();
  }

  Future<void> sendMessage() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);
    final l10n = AppLocalizations.of(context);

    try {
      final response = await _supportService.sendContactRequest(
        SupportContactRequest(
          category: selectedCategory,
          subject: subjectController.text.trim(),
          message: messageController.text.trim(),
        ),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            response.message ?? l10n.messageSentSuccess,
          ),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.failedToSendMessage(e.toString())),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  //  حقل الإدخال
  Widget buildFormField({
    required TextEditingController controller,
    required String label,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      cursorColor: Colors.deepOrangeAccent, //  لون المؤشر
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        alignLabelWithHint: maxLines > 1,
        //  رمادي label لون
        labelStyle: const TextStyle(color: Colors.grey),
        //   رمادي border لون
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.grey),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.grey),
        ),
        //  border عند التركيز على
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: Colors.deepOrangeAccent,
            width: 2,
          ),
        ),
        //  label  عند التركيز على
        floatingLabelStyle: const TextStyle(color: Colors.deepOrangeAccent),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final List<Map<String, String>> categories = [
      {"code": "general", "label": l10n.generalInquiry},
      {"code": "booking", "label": l10n.bookingIssue},
      {"code": "payment", "label": l10n.paymentIssue},
      {"code": "account", "label": l10n.accountIssue},
      {"code": "other", "label": l10n.other},
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.contactSupport)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.howCanWeHelp,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 20),

              // الفئة
              Text(
                l10n.category,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: selectedCategory,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Colors.black),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Colors.black),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: Colors.deepOrangeAccent,
                      width: 2,
                    ),
                  ),
                ),
                items: categories
                    .map(
                      (cat) => DropdownMenuItem(
                        value: cat["code"],
                        child: Text(cat["label"]!),
                      ),
                    )
                    .toList(),
                onChanged: (value) => setState(() => selectedCategory = value!),
              ),

              const SizedBox(height: 16),

              // الموضوع
              buildFormField(
                controller: subjectController,
                label: l10n.subject,
                validator: (value) => value == null || value.trim().isEmpty
                    ? l10n.enterSubject
                    : null,
              ),

              const SizedBox(height: 16),

              // الرسالة
              buildFormField(
                controller: messageController,
                label: l10n.message,
                maxLines: 5,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return l10n.enterMessage;
                  }
                  if (value.trim().length < 10) {
                    return l10n.messageTooShort;
                  }
                  return null;
                },
              ),

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: isLoading ? null : sendMessage,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepOrangeAccent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(l10n.submit, style: const TextStyle(fontSize: 18)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
