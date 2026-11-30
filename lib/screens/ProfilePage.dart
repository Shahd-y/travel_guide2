import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:travel_guide/providers/user_provider.dart';
import 'package:travel_guide/providers/auth_provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:travel_guide/screens/LoginScreen.dart';

import 'package:travel_guide/screens/Profiles/EditProfilePage.dart';
import 'package:travel_guide/screens/Profiles/TripHistoryPage.dart';
import 'package:travel_guide/screens/Profiles/SettingsPage.dart';
import 'package:travel_guide/screens/Profiles/HelpCenterPage.dart';
import 'package:travel_guide/screens/booking/my_bookings_page.dart';
import 'package:travel_guide/screens/Profiles/PrivacyPolicyPage.dart';
import 'package:travel_guide/screens/Profiles/TermsOfServicePage.dart';
import 'package:travel_guide/l10n/generated/app_localizations.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<AuthProvider>().refreshUserProfile();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final userProvider = context.watch<UserProvider>();
    final authProvider = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (authProvider.profileError != null)
              _buildErrorBanner(context, authProvider.profileError!),
            _buildProfileHeader(context, userProvider),
            const SizedBox(height: 12),
            _buildStatsRow(context),
            const SizedBox(height: 12),
            _buildSectionCard(
              children: [
                _buildMenuTile(
                  context,
                  icon: Icons.person_outline,
                  iconColor: Colors.blue,
                  title: l10n.editProfile,
                  subtitle: l10n.updateYourPersonalInformation,
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const EditProfilePage(),
                      ),
                    );
                    if (!context.mounted) return;
                    context.read<AuthProvider>().refreshUserProfile();
                  },
                ),
                _divider(),
                _buildMenuTile(
                  context,
                  icon: Icons.receipt_long_outlined,
                  iconColor: Colors.deepOrangeAccent,
                  title: l10n.myBookings,
                  subtitle: l10n.hotelsRestaurantsAttractions,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const MyBookingsPage()),
                  ),
                ),
                _divider(),
                _buildMenuTile(
                  context,
                  icon: Icons.history_outlined,
                  iconColor: Colors.green,
                  title: l10n.tripHistory,
                  subtitle: l10n.viewYourPastTrips,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const TripHistoryPage()),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildSectionTitle(l10n.preferences),
            _buildSectionCard(
              children: [
                _buildMenuTile(
                  context,
                  icon: Icons.settings_outlined,
                  iconColor: Colors.grey[700]!,
                  title: l10n.settings,
                  subtitle: l10n.languageCurrencyNotifications,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SettingsPage()),
                  ),
                ),
                _divider(),
                _buildNotificationToggle(context, userProvider),
              ],
            ),
            const SizedBox(height: 12),
            _buildSectionTitle(l10n.about),
            _buildSectionCard(
              children: [
                _buildMenuTile(
                  context,
                  icon: Icons.help_outline,
                  iconColor: Colors.teal,
                  title: l10n.helpCenter,
                  subtitle: l10n.faqsAndSupport,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const HelpCenterPage()),
                  ),
                ),
                _divider(),
                _buildMenuTile(
                  context,
                  icon: Icons.privacy_tip_outlined,
                  iconColor: Colors.purple,
                  title: l10n.privacyPolicy,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const PrivacyPolicyPage(),
                    ),
                  ),
                ),
                _divider(),
                _buildMenuTile(
                  context,
                  icon: Icons.description_outlined,
                  iconColor: Colors.indigo,
                  title: l10n.termsOfService,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const TermsOfServicePage(),
                    ),
                  ),
                ),
                _divider(),
                _buildMenuTile(
                  context,
                  icon: Icons.info_outline,
                  iconColor: Colors.grey,
                  title: l10n.appVersion,
                  subtitle: 'v1.0.0',
                  showArrow: false,
                  onTap: null,
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildLogoutButton(context),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context, UserProvider userProvider) {
    final l10n = AppLocalizations.of(context);
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.user;

    final name = user?['name'] ?? l10n.guest;
    final email = user?['email'] ?? '';
    final memberSince = user?['member_since']?.toString() ?? '';
    final avatarUrl = user?['avatar']?.toString() ?? '';
    final isUpdatingAvatar = authProvider.isUpdatingAvatar;

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Colors.white,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFEFEA), Colors.white],
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      child: Column(
        children: [
          Stack(
            children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.deepOrangeAccent.withOpacity(0.3),
                    width: 3,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.grey[200],
                  backgroundImage: userProvider.profileImageBytes != null
                      ? MemoryImage(userProvider.profileImageBytes!)
                          as ImageProvider
                      : (avatarUrl.isNotEmpty
                          ? NetworkImage(avatarUrl)
                          : const NetworkImage(
                              'https://i.pravatar.cc/150?img=3',
                            )),
                  child: isUpdatingAvatar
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
              ),
              Positioned(
                bottom: 2,
                right: 2,
                child: GestureDetector(
                  onTap: () => _showImagePickerSheet(context, userProvider),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: Colors.deepOrangeAccent,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: const Icon(
                      Icons.camera_alt,
                      size: 16,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            name,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 4),
          Text(email, style: const TextStyle(color: Colors.grey, fontSize: 14)),
          if (memberSince.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.deepOrangeAccent.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Colors.deepOrangeAccent.withOpacity(0.3),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.verified_outlined,
                    size: 14,
                    color: Colors.deepOrangeAccent,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${l10n.memberSince} $memberSince',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.deepOrangeAccent,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.user;
    final stats = user?['stats'];

    final trips = stats?['trips']?.toString() ?? '0';
    final bookings = stats?['bookings']?.toString() ?? '0';
    final reviews = stats?['reviews']?.toString() ?? '0';

    final statsList = [
      {'label': l10n.trips, 'value': trips, 'icon': Icons.card_travel},
      {'label': l10n.bookings, 'value': bookings, 'icon': Icons.receipt_long},
      {'label': l10n.reviews, 'value': reviews, 'icon': Icons.star_outline},
    ];

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        children: statsList.asMap().entries.map((entry) {
          final i = entry.key;
          final stat = entry.value;
          return Expanded(
            child: Container(
              decoration: BoxDecoration(
                border: Border(
                  right: i < statsList.length - 1
                      ? BorderSide(color: Colors.grey[200]!)
                      : BorderSide.none,
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    stat['icon'] as IconData,
                    color: Colors.deepOrangeAccent,
                    size: 22,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    stat['value'] as String,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  Text(
                    stat['label'] as String,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSectionCard({required List<Widget> children}) {
    return Container(
      color: Colors.white,
      child: Column(children: children),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: Colors.grey[500],
          letterSpacing: 1,
        ),
      ),
    );
  }

  Widget _buildMenuTile(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String title,
    String? subtitle,
    bool showArrow = true,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle,
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                ],
              ),
            ),
            if (showArrow)
              const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationToggle(
    BuildContext context,
    UserProvider userProvider,
  ) {
    final l10n = AppLocalizations.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: Colors.deepOrangeAccent.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.notifications_outlined,
              color: Colors.deepOrangeAccent,
              size: 20,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.pushNotifications,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  l10n.receiveAlertsAndUpdates,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
          Switch(
            value: userProvider.pushNotifications,
            activeThumbColor: Colors.deepOrangeAccent,
            onChanged: (val) =>
                userProvider.updateNotificationSettings(push: val),
          ),
        ],
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          icon: const Icon(Icons.logout, color: Colors.red),
          label: Text(
            l10n.logOut,
            style: const TextStyle(
              color: Colors.red,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          onPressed: () => _showLogoutDialog(context),
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: Colors.red),
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorBanner(BuildContext context, String message) {
    return Container(
      width: double.infinity,
      color: Colors.red.shade50,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: Colors.red.shade700, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: Colors.red.shade700, fontSize: 13),
            ),
          ),
          TextButton(
            onPressed: () => context.read<AuthProvider>().refreshUserProfile(),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  void _showImagePickerSheet(BuildContext context, UserProvider userProvider) {
    final l10n = AppLocalizations.of(context);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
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
              padding: const EdgeInsets.all(16),
              child: Text(
                l10n.changeProfilePhoto,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.deepOrangeAccent.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.photo_library,
                  color: Colors.deepOrangeAccent,
                ),
              ),
              title: Text(l10n.chooseFromGallery),
              onTap: () async {
                Navigator.pop(context);
                await _pickAndUploadAvatar(context, ImageSource.gallery);
              },
            ),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.camera_alt, color: Colors.blue),
              ),
              title: Text(l10n.takeAPhoto),
              onTap: () async {
                Navigator.pop(context);
                await _pickAndUploadAvatar(context, ImageSource.camera);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _pickAndUploadAvatar(
    BuildContext context,
    ImageSource source,
  ) async {
    final userProvider = context.read<UserProvider>();
    final authProvider = context.read<AuthProvider>();
    final image = await userProvider.pickImage(source);
    if (image == null) return;

    final error = await authProvider.updateAvatar(image);
    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(error ?? 'Profile photo updated successfully'),
        backgroundColor: error == null ? Colors.green : Colors.red,
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          l10n.logOut,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Text(l10n.areYouSureLogout),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              l10n.cancel,
              style: const TextStyle(color: Colors.grey),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              final authProvider = Provider.of<AuthProvider>(
                context,
                listen: false,
              );
              await authProvider.logout();
              if (!context.mounted) return;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(l10n.logOut),
          ),
        ],
      ),
    );
  }

  Widget _divider() => Divider(height: 0, indent: 68, color: Colors.grey[100]);
}
