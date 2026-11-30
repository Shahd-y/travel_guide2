import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:travel_guide/l10n/generated/app_localizations.dart';
import 'package:travel_guide/providers/user_provider.dart';
import 'package:travel_guide/providers/notification_provider.dart';

import '../Services/notification_service.dart';
import '../Services/reviews_service.dart';
import '../Services/api_client.dart';
import 'booking/my_bookings_page.dart';

class NotificationBell extends StatefulWidget {
  const NotificationBell({super.key});

  @override
  State<NotificationBell> createState() => _NotificationBellState();
}

class _NotificationBellState extends State<NotificationBell> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<NotificationProvider>().refresh();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<NotificationProvider>(
      builder: (context, provider, _) {
        final unreadCount = provider.unreadCount;
        return Stack(
          children: [
            IconButton(
              icon: const Icon(Icons.notifications_outlined, color: Colors.black87),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const NotificationsListPage()),
                );
              },
            ),
            if (unreadCount > 0)
              Positioned(
                right: 8,
                top: 8,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.redAccent,
                    shape: BoxShape.circle,
                  ),
                  constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                  child: Text(
                    unreadCount > 9 ? "9+" : "$unreadCount",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class NotificationsListPage extends StatefulWidget {
  const NotificationsListPage({super.key});

  @override
  State<NotificationsListPage> createState() => _NotificationsListPageState();
}

class _NotificationsListPageState extends State<NotificationsListPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<NotificationProvider>().refresh();
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final userProvider = Provider.of<UserProvider>(context);

    return Consumer<NotificationProvider>(
      builder: (context, provider, _) {
        final data = provider.data;
        final isLoading = provider.isLoading;
        final error = provider.error;

        return Scaffold(
          backgroundColor: const Color(0xFFF5F6FA),
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0.5,
            foregroundColor: Colors.black87,
            title: Text(
              l10n.notifications,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            actions: [
              if (data != null && data.unreadCount > 0)
                TextButton(
                  onPressed: () => provider.markAllAsRead(),
                  child: Text(
                    l10n.markAllAsRead,
                    style: const TextStyle(color: Colors.deepOrangeAccent),
                  ),
                ),
            ],
            bottom: TabBar(
              controller: _tabController,
              isScrollable: true,
              labelColor: Colors.deepOrangeAccent,
              unselectedLabelColor: Colors.grey,
              indicatorColor: Colors.deepOrangeAccent,
              indicatorWeight: 3,
              tabs: [
                Tab(text: l10n.all),
                Tab(text: l10n.bookings),
                Tab(text: l10n.reviews),
                Tab(text: l10n.system),
              ],
            ),
          ),
          body: Column(
            children: [
              if (!userProvider.pushNotifications) _buildDisabledWarning(l10n),
              Expanded(
                child: isLoading && data == null
                    ? const Center(child: CircularProgressIndicator())
                    : error != null && data == null
                        ? _buildError(l10n, error, provider)
                        : TabBarView(
                            controller: _tabController,
                            children: [
                              _buildList(data?.all ?? [], l10n, provider),
                              _buildList(data?.booking ?? [], l10n, provider),
                              _buildList(data?.reviews ?? [], l10n, provider),
                              _buildList(data?.system ?? [], l10n, provider),
                            ],
                          ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDisabledWarning(AppLocalizations l10n) {
    return Container(
      width: double.infinity,
      color: Colors.deepOrangeAccent.withOpacity(0.1),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          const Icon(Icons.notifications_off_outlined,
              color: Colors.deepOrangeAccent, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              l10n.notificationsDisabledNote,
              style: const TextStyle(
                color: Colors.deepOrangeAccent,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError(AppLocalizations l10n, String error, NotificationProvider provider) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 60, color: Colors.grey),
          const SizedBox(height: 16),
          Text(error, style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => provider.refresh(),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.deepOrangeAccent),
            child: Text(l10n.tryAgain, style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildList(List<AppNotification> list, AppLocalizations l10n, NotificationProvider provider) {
    if (list.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.notifications_none_rounded, size: 64, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text(
              l10n.noNotificationsYet,
              style: const TextStyle(color: Colors.grey, fontSize: 16),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => provider.refresh(),
      color: Colors.deepOrangeAccent,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: list.length,
        separatorBuilder: (_, __) => const Divider(height: 1, indent: 70),
        itemBuilder: (context, index) => _NotificationTile(
          notification: list[index],
          onTap: () => _handleTap(list[index], provider),
          onCancelReview: list[index].reviewId == null
              ? null
              : () => _cancelReview(list[index], provider, l10n),
        ),
      ),
    );
  }

  Future<void> _cancelReview(
    AppNotification notification,
    NotificationProvider provider,
    AppLocalizations l10n,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('${l10n.cancel} ${l10n.reviews}'),
        content: Text(l10n.areYouSureCancel(l10n.reviews)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(l10n.cancel),
          ),
        ],
      ),
    );

    if (confirmed != true || notification.reviewId == null) return;

    try {
      await ReviewsService().cancelReview(notification.reviewId!);
      await provider.refresh();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.reviewCancelledSuccessfully),
          backgroundColor: Colors.green,
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(apiErrorMessage(error)), backgroundColor: Colors.red),
      );
    }
  }

  void _handleTap(AppNotification n, NotificationProvider provider) async {
    if (!n.isRead) {
      await provider.markAsRead(n.id);
    }

    if (!mounted) return;

    if (n.type == 'booking' || n.type == 'reminder') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const MyBookingsPage()),
      );
    } else {
      // Just refresh to show it's read
      provider.refresh();
    }
  }
}

class _NotificationTile extends StatelessWidget {
  final AppNotification notification;
  final VoidCallback onTap;
  final VoidCallback? onCancelReview;

  const _NotificationTile({
    required this.notification,
    required this.onTap,
    this.onCancelReview,
  });

  @override
  Widget build(BuildContext context) {
    final color = _getTypeColor(notification.type);

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        color: notification.isRead ? Colors.transparent : Colors.deepOrangeAccent.withOpacity(0.03),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(_getTypeIcon(notification.type), color: color, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          notification.title,
                          style: TextStyle(
                            fontWeight: notification.isRead ? FontWeight.w500 : FontWeight.bold,
                            fontSize: 15,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                      if (notification.createdAt != null)
                        Text(
                          notification.createdAt!,
                          style: const TextStyle(color: Colors.grey, fontSize: 11),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    notification.body,
                    style: TextStyle(
                      color: Colors.grey[700],
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                  if (notification.bookingInfo != null) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.info_outline, size: 12, color: Colors.blueGrey),
                          const SizedBox(width: 6),
                          Text(
                            'For: ${notification.bookingInfo!['reserved_for']}',
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (onCancelReview != null) ...[
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: onCancelReview,
                      icon: const Icon(Icons.cancel_outlined, size: 16),
                      label: Text(AppLocalizations.of(context).cancel),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: const BorderSide(color: Colors.red),
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (!notification.isRead)
              Container(
                width: 8,
                height: 8,
                margin: const EdgeInsets.only(left: 8, top: 4),
                decoration: const BoxDecoration(
                  color: Colors.deepOrangeAccent,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Color _getTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'booking': return Colors.blue;
      case 'reminder': return Colors.orange;
      case 'review': return Colors.green;
      case 'system': return Colors.purple;
      default: return Colors.deepOrangeAccent;
    }
  }

  IconData _getTypeIcon(String type) {
    switch (type.toLowerCase()) {
      case 'booking': return Icons.calendar_today_rounded;
      case 'reminder': return Icons.access_time_rounded;
      case 'review': return Icons.star_rounded;
      case 'system': return Icons.settings_suggest_rounded;
      default: return Icons.notifications_active_rounded;
    }
  }
}
