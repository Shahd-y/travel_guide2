import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:travel_guide/l10n/generated/app_localizations.dart';
import 'package:travel_guide/providers/auth_provider.dart';
import 'package:travel_guide/providers/user_provider.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController bioController = TextEditingController();

  bool isLoading = false;
  bool isAvatarUploading = false;
  bool _didPopulateInitialValues = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_didPopulateInitialValues) return;
    final authProvider = context.read<AuthProvider>();
    _populateControllers(authProvider.user);
    _didPopulateInitialValues = true;

    authProvider.refreshUserProfile().then((error) {
      if (!mounted || error != null) return;
      _populateControllers(context.read<AuthProvider>().user);
    });
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    addressController.dispose();
    bioController.dispose();
    super.dispose();
  }

  Future<void> saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);
    final l10n = AppLocalizations.of(context);

    final profileData = {
      'name': nameController.text.trim(),
      'email': emailController.text.trim(),
      'phone': phoneController.text.trim(),
      'address': addressController.text.trim(),
      'bio': bioController.text.trim(),
    };

    try {
      final error = await context.read<AuthProvider>().updateProfile(
        profileData,
      );

      if (!mounted) return;

      if (error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error), backgroundColor: Colors.red),
        );
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.profileUpdated),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context);
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Widget buildTextField({
    required String label,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        validator: validator,
        keyboardType: keyboardType,
        maxLines: maxLines,
        cursorColor: Colors.deepOrangeAccent,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.grey),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: Colors.deepOrangeAccent,
              width: 2,
            ),
          ),
          floatingLabelStyle: const TextStyle(color: Colors.deepOrangeAccent),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final authProvider = context.watch<AuthProvider>();
    final l10n = AppLocalizations.of(context);
    final avatarUrl = authProvider.user?['avatar']?.toString() ?? '';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          l10n.editProfile,
          style: const TextStyle(color: Colors.black),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Stack(
                children: [
                  CircleAvatar(
                    radius: 55,
                    backgroundImage: userProvider.profileImageBytes != null
                        ? MemoryImage(userProvider.profileImageBytes!)
                        : (avatarUrl.isNotEmpty
                              ? NetworkImage(avatarUrl)
                              : const AssetImage('images/icon1.jpg')),
                    child: isAvatarUploading
                        ? Container(
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.35),
                              shape: BoxShape.circle,
                            ),
                            child: const Center(
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            ),
                          )
                        : null,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: CircleAvatar(
                      backgroundColor: Colors.deepOrangeAccent,
                      child: IconButton(
                        icon: const Icon(Icons.camera_alt, color: Colors.white),
                        onPressed: () => _showImagePickerSheet(l10n),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              buildTextField(
                label: l10n.fullName,
                controller: nameController,
                validator: (value) => value == null || value.trim().isEmpty
                    ? l10n.enterName
                    : null,
              ),
              buildTextField(
                label: l10n.email,
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return l10n.enterEmail;
                  }
                  final emailRegex = RegExp(
                    r'^[\w\-\.]+@([\w\-]+\.)+[\w]{2,4}$',
                  );
                  if (!emailRegex.hasMatch(value.trim())) {
                    return l10n.enterValidEmail;
                  }
                  return null;
                },
              ),
              buildTextField(
                label: l10n.phone,
                controller: phoneController,
                keyboardType: TextInputType.phone,
              ),
              buildTextField(label: l10n.address, controller: addressController),
              buildTextField(
                label: l10n.bio,
                controller: bioController,
                maxLines: 3,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: isLoading ? null : saveProfile,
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

  void _showImagePickerSheet(AppLocalizations l10n) {
    showModalBottomSheet(
      context: context,
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(
              Icons.photo_library,
              color: Colors.deepOrangeAccent,
            ),
            title: Text(l10n.chooseFromGallery),
            onTap: () async {
              Navigator.pop(context);
              await _pickAndUploadAvatar(ImageSource.gallery);
            },
          ),
          ListTile(
            leading: const Icon(
              Icons.camera_alt,
              color: Colors.deepOrangeAccent,
            ),
            title: Text(l10n.takeAPhoto),
            onTap: () async {
              Navigator.pop(context);
              await _pickAndUploadAvatar(ImageSource.camera);
            },
          ),
        ],
      ),
    );
  }

  void _populateControllers(Map<String, dynamic>? user) {
    if (user == null) return;

    nameController.text = user['name']?.toString() ?? '';
    emailController.text = user['email']?.toString() ?? '';
    phoneController.text = user['phone']?.toString() ?? '';
    addressController.text = user['address']?.toString() ?? '';
    bioController.text = user['bio']?.toString() ?? '';
  }

  Future<void> _pickAndUploadAvatar(ImageSource source) async {
    setState(() => isAvatarUploading = true);
    final userProvider = context.read<UserProvider>();
    final authProvider = context.read<AuthProvider>();

    try {
      final image = await userProvider.pickImage(source);
      if (image == null) return;

      final error = await authProvider.updateAvatar(image);
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error ?? 'Profile photo updated successfully'),
          backgroundColor: error == null ? Colors.green : Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => isAvatarUploading = false);
    }
  }
}
