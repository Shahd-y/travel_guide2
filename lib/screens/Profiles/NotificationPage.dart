import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:travel_guide/l10n/generated/app_localizations.dart';
import 'package:travel_guide/providers/user_provider.dart';

class NotificationPage extends StatelessWidget {
  const NotificationPage({super.key});

  Widget buildSwitchTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool>? onChanged,
  }) {
    return SwitchListTile(
      title: Text(title),
      subtitle: Text(
        subtitle,
        style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
      ),
      value: value,
      activeThumbColor: Colors.deepOrangeAccent,
      onChanged: onChanged,
    );
  }

  @override
  Widget build(BuildContext context) {
    //  UserProvider هنا يتم جلب الإعدادات تلقائيا من
    final userProvider = Provider.of<UserProvider>(context);
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.notifications)),
      body: ListView(
        children: [
          //  عنوان العنصر
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
            child: Text(
              l10n.notificationPreferences,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),

          const Divider(height: 1),

          // زر تفعيل الإشعارات
          buildSwitchTile(
            title: l10n.pushNotifications,
            subtitle: l10n.pushNotificationsDesc,
            value: userProvider.pushNotifications,
            onChanged: (value) =>
                userProvider.updateNotificationSettings(push: value),
          ),

          const Divider(height: 1, indent: 16),

          //   زر اشعارات تحديث الرحلات
          buildSwitchTile(
            title: l10n.tripUpdates,
            subtitle: l10n.tripUpdatesDesc,
            value: userProvider.tripUpdates,
            onChanged: userProvider.pushNotifications
                ? (value) =>
                      userProvider.updateNotificationSettings(trip: value)
                : null,
          ),

          const Divider(height: 1, indent: 16),

          //  زر اشعارات العروض
          buildSwitchTile(
            title: l10n.promotions,
            subtitle: l10n.promotionsDesc,
            value: userProvider.promotions,
            onChanged: userProvider.pushNotifications
                ? (value) =>
                      userProvider.updateNotificationSettings(promo: value)
                : null,
          ),

          const Divider(height: 1),

          //  رسالة تحذيرية عند تعطيل زر الاشعارات
          if (!userProvider.pushNotifications)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.deepOrangeAccent.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.deepOrangeAccent.shade200),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.info_outline,
                      color: Colors.deepOrangeAccent,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.notificationsDisabledNote,
                        style: const TextStyle(
                          color: Colors.deepOrangeAccent,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
