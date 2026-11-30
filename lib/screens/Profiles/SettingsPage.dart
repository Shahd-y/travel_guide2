import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'package:travel_guide/screens/Profiles/CurrencyPage.dart';
import 'package:travel_guide/screens/Profiles/LanguageSetting.dart';
import 'package:travel_guide/screens/Profiles/DistanceUnitsPage.dart';
import 'package:travel_guide/screens/Profiles/ChangePasswordPage.dart';
import 'package:travel_guide/screens/Profiles/PrivacyPolicyPage.dart';
import 'package:travel_guide/screens/ProfilePage.dart';
import 'package:travel_guide/screens/Profiles/TermsOfServicePage.dart';
import 'package:travel_guide/screens/Profiles/HelpCenterPage.dart';
import 'package:travel_guide/screens/Profiles/ContactSupportPage.dart';

import 'package:travel_guide/providers/user_provider.dart';
import 'package:travel_guide/providers/auth_provider.dart';
import 'package:travel_guide/l10n/generated/app_localizations.dart';
import 'package:provider/provider.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool isLoading = false;

  Future<void> logoutUser() async {
    setState(() => isLoading = true);

    try {
      await Future.delayed(const Duration(seconds: 2));

      if (!mounted) return;

      Navigator.pushNamedAndRemoveUntil(context, "/login", (route) => false);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${AppLocalizations.of(context).logoutFailed} ${e.toString()}',
          ),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Text(
        title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget settingTile({
    required String title,
    IconData? icon,
    VoidCallback? onTap,
  }) {
    return ListTile(
      leading: icon != null ? Icon(icon) : null,
      title: Text(title),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }

  Widget switchTile({
    required String title,
    required bool value,
    required Function(bool)? onChanged,
  }) {
    return SwitchListTile(
      title: Text(title),
      value: value,
      activeThumbColor: Colors.deepOrangeAccent,
      onChanged: onChanged,
    );
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final l10n = AppLocalizations.of(context);
    final user = authProvider.user;

    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(l10n.settings, style: const TextStyle(color: Colors.black)),
        iconTheme: const IconThemeData(color: Colors.black),
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // معلومات الحساب
          ListTile(
            leading: GestureDetector(
              onTap: () {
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
                        onTap: () {
                          userProvider.pickImage(ImageSource.gallery);
                          Navigator.pop(context);
                        },
                      ),
                      ListTile(
                        leading: const Icon(
                          Icons.camera_alt,
                          color: Colors.deepOrangeAccent,
                        ),
                        title: Text(l10n.takeAPhoto),
                        onTap: () {
                          userProvider.pickImage(ImageSource.camera);
                          Navigator.pop(context);
                        },
                      ),
                    ],
                  ),
                );
              },
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundImage: userProvider.profileImageBytes != null
                        ? MemoryImage(userProvider.profileImageBytes!)
                        : const AssetImage('images/icon1.jpg'),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                        color: Colors.deepOrangeAccent,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.camera_alt,
                        size: 12,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            title: Text(user?['name'] ?? "Guest"),
            subtitle: Text(user?['email'] ?? ""),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfilePage()),
              );
            },
          ),

          const Divider(),

          sectionTitle(l10n.tripPreferences),

          settingTile(
            title: l10n.currency,
            icon: Icons.attach_money,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CurrencyPage()),
              );
            },
          ),

          settingTile(
            title: l10n.language,
            icon: Icons.language,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const LanguageSetting(),
                ),
              );
            },
          ),

          settingTile(
            title: l10n.distanceUnits,
            icon: Icons.route,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const DistanceUnitsPage(),
                ),
              );
            },
          ),

          const Divider(),

          //   userProvider هنا تم ربط الاشعارات مع
          sectionTitle(l10n.notifications),

          switchTile(
            title: l10n.pushNotifications,
            value: userProvider.pushNotifications,
            onChanged: (value) =>
                userProvider.updateNotificationSettings(push: value),
          ),

          switchTile(
            title: l10n.tripUpdates,
            value: userProvider.tripUpdates,
            onChanged: userProvider.pushNotifications
                ? (value) =>
                      userProvider.updateNotificationSettings(trip: value)
                : null,
          ),

          switchTile(
            title: l10n.promotions,
            value: userProvider.promotions,
            onChanged: userProvider.pushNotifications
                ? (value) =>
                      userProvider.updateNotificationSettings(promo: value)
                : null,
          ),

          const Divider(),

          // القسم الخاص بالأمان
          sectionTitle(l10n.security),

          settingTile(
            title: l10n.changePassword,
            icon: Icons.lock,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ChangePasswordPage(),
                ),
              );
            },
          ),

          settingTile(
            title: l10n.privacyPolicy,
            icon: Icons.privacy_tip,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const PrivacyPolicyPage(),
                ),
              );
            },
          ),

          settingTile(
            title: l10n.termsOfService,
            icon: Icons.description,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const TermsOfServicePage(),
                ),
              );
            },
          ),

          const Divider(),

          // القسم الخاص بالدعم
          sectionTitle(l10n.support),

          settingTile(
            title: l10n.helpCenter,
            icon: Icons.help_outline,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const HelpCenterPage()),
              );
            },
          ),

          settingTile(
            title: l10n.contactSupport,
            icon: Icons.support_agent,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ContactSupportPage(),
                ),
              );
            },
          ),

          const SizedBox(height: 20),

          // زر تسجيل الخروج
          ElevatedButton.icon(
            onPressed: isLoading ? null : logoutUser,
            icon: const Icon(Icons.logout),
            label: Text(l10n.logout),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.deepOrangeAccent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ],
      ),
    );
  }
}
