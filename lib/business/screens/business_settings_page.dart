import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

// ══════════════════════════════════════════════════════════════════════════════
//  business_settings_page.dart
//  Travel Guide App — Business Side
// ══════════════════════════════════════════════════════════════════════════════

class BusinessSettingsPage extends StatefulWidget {
  const BusinessSettingsPage({super.key});

  @override
  State<BusinessSettingsPage> createState() => _BusinessSettingsPageState();
}

class _BusinessSettingsPageState extends State<BusinessSettingsPage> {
  // ── Toggle states ──────────────────────────────────────────────────────────
  bool _bookingNotifications = true;
  bool _reviewNotifications = true;
  bool _promoNotifications = false;
  bool _systemNotifications = true;
  bool _autoConfirmBookings = false;
  bool _showInSearch = true;
  bool _acceptOnlinePayments = true;
  bool _twoFactorAuth = false;
  bool _publicProfile = true;
  bool _weeklyReport = true;

  // ── Design tokens ──────────────────────────────────────────────────────────
  static const _bg = Color(0xFF0F1117);
  static const _card = Color(0xFF1A1D27);
  static const _accent = Color(0xFFE8A020);
  static const _danger = Color(0xFFFF6B6B);
  static const _textPrimary = Color(0xFFF0F0F0);
  static const _textSecondary = Color(0xFF8A8FA8);
  static const _divider = Color(0xFF252836);

  // ── Build ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
                children: [
                  _buildSection('Business Profile', [
                    _buildNavItem(
                      icon: Icons.store_rounded,
                      label: 'Edit Business Info',
                      subtitle: 'Name, category, description',
                      iconColor: const Color(0xFF4A9EFF),
                      onTap: () => _showComingSoon('Edit Business Info'),
                    ),
                    _buildNavItem(
                      icon: Icons.photo_library_rounded,
                      label: 'Manage Photos',
                      subtitle: 'Gallery & cover image',
                      iconColor: const Color(0xFFBB86FC),
                      onTap: () => _showComingSoon('Manage Photos'),
                    ),
                    _buildNavItem(
                      icon: Icons.schedule_rounded,
                      label: 'Working Hours',
                      subtitle: 'Set your availability',
                      iconColor: const Color(0xFF06D6A0),
                      onTap: () => _showComingSoon('Working Hours'),
                    ),
                    _buildNavItem(
                      icon: Icons.location_on_rounded,
                      label: 'Location & Address',
                      subtitle: 'Update on map',
                      iconColor: _accent,
                      onTap: () => _showComingSoon('Location & Address'),
                    ),
                  ]),
                  _buildSection('Notifications', [
                    _buildToggle(
                      icon: Icons.calendar_today_rounded,
                      iconColor: const Color(0xFF4A9EFF),
                      label: 'Booking Alerts',
                      subtitle: 'New & cancelled bookings',
                      value: _bookingNotifications,
                      onChanged: (v) =>
                          setState(() => _bookingNotifications = v),
                    ),
                    _buildToggle(
                      icon: Icons.star_rounded,
                      iconColor: const Color(0xFFFFD166),
                      label: 'Review Alerts',
                      subtitle: 'When customers leave reviews',
                      value: _reviewNotifications,
                      onChanged: (v) =>
                          setState(() => _reviewNotifications = v),
                    ),
                    _buildToggle(
                      icon: Icons.local_offer_rounded,
                      iconColor: const Color(0xFFBB86FC),
                      label: 'Promotions & Tips',
                      subtitle: 'Marketing suggestions',
                      value: _promoNotifications,
                      onChanged: (v) => setState(() => _promoNotifications = v),
                    ),
                    _buildToggle(
                      icon: Icons.info_outline_rounded,
                      iconColor: const Color(0xFF06D6A0),
                      label: 'System Notifications',
                      subtitle: 'Updates & maintenance',
                      value: _systemNotifications,
                      onChanged: (v) =>
                          setState(() => _systemNotifications = v),
                    ),
                  ]),
                  _buildSection('Booking Settings', [
                    _buildToggle(
                      icon: Icons.auto_mode_rounded,
                      iconColor: _accent,
                      label: 'Auto-Confirm Bookings',
                      subtitle: 'Skip manual approval',
                      value: _autoConfirmBookings,
                      onChanged: (v) =>
                          setState(() => _autoConfirmBookings = v),
                    ),
                    _buildNavItem(
                      icon: Icons.people_alt_rounded,
                      label: 'Capacity Settings',
                      subtitle: 'Max guests per slot',
                      iconColor: const Color(0xFF4A9EFF),
                      onTap: () => _showComingSoon('Capacity Settings'),
                    ),
                    _buildNavItem(
                      icon: Icons.timelapse_rounded,
                      label: 'Booking Window',
                      subtitle: 'How far ahead guests can book',
                      iconColor: const Color(0xFF06D6A0),
                      onTap: () => _showComingSoon('Booking Window'),
                    ),
                    _buildToggle(
                      icon: Icons.payment_rounded,
                      iconColor: const Color(0xFFBB86FC),
                      label: 'Online Payments',
                      subtitle: 'Accept card at booking',
                      value: _acceptOnlinePayments,
                      onChanged: (v) =>
                          setState(() => _acceptOnlinePayments = v),
                    ),
                  ]),
                  _buildSection('Visibility & Privacy', [
                    _buildToggle(
                      icon: Icons.search_rounded,
                      iconColor: _accent,
                      label: 'Appear in Search',
                      subtitle: 'Discoverable by travelers',
                      value: _showInSearch,
                      onChanged: (v) => setState(() => _showInSearch = v),
                    ),
                    _buildToggle(
                      icon: Icons.public_rounded,
                      iconColor: const Color(0xFF4A9EFF),
                      label: 'Public Profile',
                      subtitle: 'Visible without login',
                      value: _publicProfile,
                      onChanged: (v) => setState(() => _publicProfile = v),
                    ),
                  ]),
                  _buildSection('Reports & Analytics', [
                    _buildToggle(
                      icon: Icons.bar_chart_rounded,
                      iconColor: const Color(0xFF06D6A0),
                      label: 'Weekly Summary Email',
                      subtitle: 'Performance digest every Monday',
                      value: _weeklyReport,
                      onChanged: (v) => setState(() => _weeklyReport = v),
                    ),
                    _buildNavItem(
                      icon: Icons.download_rounded,
                      label: 'Export Data',
                      subtitle: 'Download bookings & reviews',
                      iconColor: const Color(0xFFBB86FC),
                      onTap: () => _showComingSoon('Export Data'),
                    ),
                  ]),
                  _buildSection('Security', [
                    _buildToggle(
                      icon: Icons.lock_rounded,
                      iconColor: _accent,
                      label: 'Two-Factor Authentication',
                      subtitle: 'Extra layer of protection',
                      value: _twoFactorAuth,
                      onChanged: (v) => setState(() => _twoFactorAuth = v),
                    ),
                    _buildNavItem(
                      icon: Icons.password_rounded,
                      label: 'Change Password',
                      subtitle: 'Update your credentials',
                      iconColor: const Color(0xFF4A9EFF),
                      onTap: () => _showComingSoon('Change Password'),
                    ),
                    _buildNavItem(
                      icon: Icons.devices_rounded,
                      label: 'Active Sessions',
                      subtitle: 'Manage logged-in devices',
                      iconColor: const Color(0xFF06D6A0),
                      onTap: () => _showComingSoon('Active Sessions'),
                    ),
                  ]),
                  _buildSection('Account', [
                    _buildNavItem(
                      icon: Icons.help_outline_rounded,
                      label: 'Help & Support',
                      subtitle: 'Contact our team',
                      iconColor: const Color(0xFFBB86FC),
                      onTap: () => _showComingSoon('Support'),
                    ),
                    _buildNavItem(
                      icon: Icons.description_rounded,
                      label: 'Terms & Privacy',
                      iconColor: _textSecondary,
                      onTap: () => _showComingSoon('Terms'),
                    ),
                    _buildDangerItem(
                      icon: Icons.logout_rounded,
                      label: 'Sign Out',
                      onTap: _confirmSignOut,
                    ),
                    _buildDangerItem(
                      icon: Icons.delete_forever_rounded,
                      label: 'Delete Business Account',
                      onTap: _confirmDelete,
                    ),
                  ]),
                  const SizedBox(height: 16),
                  Center(
                    child: Text(
                      'Travel Guide Business v2.4.1',
                      style: TextStyle(
                        color: _textSecondary.withOpacity(0.4),
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Header ─────────────────────────────────────────────────────────────────
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.maybePop(context),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: _card,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: _textPrimary,
                size: 18,
              ),
            ),
          ),
          const SizedBox(width: 14),
          const Text(
            'Settings',
            style: TextStyle(
              color: _textPrimary,
              fontSize: 22,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
            ),
          ),
        ],
      ),
    );
  }

  // ── Section wrapper ────────────────────────────────────────────────────────
  Widget _buildSection(String title, List<Widget> items) {
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 10),
            child: Text(
              title.toUpperCase(),
              style: const TextStyle(
                color: _textSecondary,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: _card,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: List.generate(items.length, (i) {
                return Column(
                  children: [
                    items[i],
                    if (i < items.length - 1)
                      const Divider(
                        color: _divider,
                        height: 1,
                        thickness: 1,
                        indent: 58,
                      ),
                  ],
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  // ── Row types ──────────────────────────────────────────────────────────────
  Widget _buildToggle({
    required IconData icon,
    required Color iconColor,
    required String label,
    String? subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          _iconBox(icon, iconColor),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: _textPrimary,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(color: _textSecondary, fontSize: 12),
                  ),
                ],
              ],
            ),
          ),
          CupertinoSwitch(
            value: value,
            onChanged: (v) {
              HapticFeedback.selectionClick();
              onChanged(v);
            },
            activeTrackColor: _accent,
            inactiveTrackColor: _divider,
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required Color iconColor,
    required String label,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              _iconBox(icon, iconColor),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        color: _textPrimary,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          color: _textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: _textSecondary,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDangerItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              _iconBox(icon, _danger),
              const SizedBox(width: 14),
              Text(
                label,
                style: const TextStyle(
                  color: _danger,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _iconBox(IconData icon, Color color) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, color: color, size: 19),
    );
  }

  // ── Dialogs ────────────────────────────────────────────────────────────────
  void _showComingSoon(String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature — coming soon'),
        backgroundColor: _card,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _confirmSignOut() {
    _showConfirmDialog(
      title: 'Sign Out',
      message: 'Are you sure you want to sign out of your business account?',
      confirmLabel: 'Sign Out',
      onConfirm: () => Navigator.maybePop(context),
    );
  }

  void _confirmDelete() {
    _showConfirmDialog(
      title: 'Delete Account',
      message:
          'This will permanently delete your business profile, bookings, and all data. This action cannot be undone.',
      confirmLabel: 'Delete',
      isDanger: true,
      onConfirm: () {},
    );
  }

  void _showConfirmDialog({
    required String title,
    required String message,
    required String confirmLabel,
    bool isDanger = false,
    required VoidCallback onConfirm,
  }) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: _card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          title,
          style: const TextStyle(
            color: _textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          message,
          style: const TextStyle(color: _textSecondary, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Cancel',
              style: TextStyle(color: _textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              onConfirm();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: isDanger ? _danger : _accent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
  }
}
