import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:travel_guide/business/dashboard/business_main.dart';
import 'package:travel_guide/l10n/generated/app_localizations.dart';
import '../../Services/notification_service.dart';
import '../../Services/api_client.dart';

// ══════════════════════════════════════════════════════════════════════════════
//  business_notifications_page.dart
//  Travel Guide App — Business Side
// ══════════════════════════════════════════════════════════════════════════════

enum NotificationType { booking, review, system, promo, alert }

class BusinessNotification {
  final String id;
  final String title;
  final String body;
  final NotificationType type;
  final DateTime createdAt;
  bool isRead;

  BusinessNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.createdAt,
    this.isRead = false,
  });
}

class BusinessNotificationsPage extends StatefulWidget {
  final BusinessManager manager;
  const BusinessNotificationsPage({super.key, required this.manager});

  @override
  State<BusinessNotificationsPage> createState() =>
      _BusinessNotificationsPageState();
}

class _BusinessNotificationsPageState extends State<BusinessNotificationsPage>
    with TickerProviderStateMixin {
  late TabController _tabController;
  final NotificationService _notificationService = NotificationService();
  
  List<AppNotification> _notifications = [];
  bool _isLoading = true;
  String? _error;

  List<AppNotification> get _filteredNotifications {
    if (_tabController.index == 0) return _notifications;
    
    // Using simple string matching for types from AppNotification
    final typeMap = [
      'all',
      'booking',
      'review',
      'system',
    ];
    
    final targetType = typeMap[_tabController.index];
    return _notifications
        .where((n) => n.type.toLowerCase().contains(targetType) || 
                     (targetType == 'booking' && n.type.toLowerCase().contains('reminder')))
        .toList();
  }

  int get _unreadCount => _notifications.where((n) => !n.isRead).length;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this)
      ..addListener(() => setState(() {}));
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final data = await _notificationService.getTabNotifications();
      if (!mounted) return;
      setState(() {
        _notifications = data.all;
      });
    } catch (error) {
      if (mounted) setState(() => _error = apiErrorMessage(error));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _markAllRead() async {
    HapticFeedback.lightImpact();
    try {
      await _notificationService.markAllAsRead();
      await _loadNotifications();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(apiErrorMessage(error))),
      );
    }
  }

  Future<void> _markRead(String id) async {
    try {
      await _notificationService.markNotificationAsRead(id);
      setState(() {
        final idx = _notifications.indexWhere((n) => n.id == id);
        if (idx != -1) {
          _notifications[idx] = _notifications[idx].copyWith(isRead: true);
        }
      });
    } catch (error) {
      // Silent error or snackbar
    }
  }

  void _deleteNotification(String id) {
    HapticFeedback.mediumImpact();
    setState(() => _notifications.removeWhere((n) => n.id == id));
  }

  // ── Colors & helpers ───────────────────────────────────────────────────────
  static const _bg = Color(0xFF0F1117);
  static const _card = Color(0xFF1A1D27);
  static const _accent = Color(0xFFE8A020);
  static const _textPrimary = Color(0xFFF0F0F0);
  static const _textSecondary = Color(0xFF8A8FA8);
  static const _divider = Color(0xFF252836);

  Color _typeColor(String type) {
    final t = type.toLowerCase();
    if (t.contains('booking')) return const Color(0xFF4A9EFF);
    if (t.contains('review')) return const Color(0xFFFFD166);
    if (t.contains('system')) return const Color(0xFF06D6A0);
    if (t.contains('promo')) return const Color(0xFFBB86FC);
    return const Color(0xFFFF6B6B);
  }

  IconData _typeIcon(String type) {
    final t = type.toLowerCase();
    if (t.contains('booking')) return Icons.calendar_today_rounded;
    if (t.contains('review')) return Icons.star_rounded;
    if (t.contains('system')) return Icons.verified_rounded;
    if (t.contains('promo')) return Icons.local_offer_rounded;
    return Icons.warning_amber_rounded;
  }

  String _timeAgo(DateTime dt, AppLocalizations l10n) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return l10n.minutesAgo(diff.inMinutes);
    if (diff.inHours < 24) return l10n.hoursAgo(diff.inHours);
    return l10n.daysAgo(diff.inDays);
  }

  // ── Build ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(l10n),
            _buildTabBar(l10n),
            Expanded(child: _buildList(l10n)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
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
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.notifications,
                  style: const TextStyle(
                    color: _textPrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                  ),
                ),
                if (_unreadCount > 0)
                  Text(
                    l10n.unreadCount(_unreadCount),
                    style: const TextStyle(
                      color: _accent,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
              ],
            ),
          ),
          if (_unreadCount > 0)
            TextButton(
              onPressed: _markAllRead,
              style: TextButton.styleFrom(
                foregroundColor: _accent,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
              ),
              child: Text(
                l10n.markAllRead,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTabBar(AppLocalizations l10n) {
    final tabs = [
      l10n.all,
      l10n.bookings,
      l10n.reviews,
      l10n.system,
    ];
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      height: 40,
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(12),
      ),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          color: _accent,
          borderRadius: BorderRadius.circular(10),
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        labelColor: Colors.white,
        unselectedLabelColor: _textSecondary,
        labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        padding: const EdgeInsets.all(4),
        tabs: tabs.map((t) => Tab(text: t)).toList(),
      ),
    );
  }

  Widget _buildList(AppLocalizations l10n) {
    if (_isLoading && _notifications.isEmpty) {
      return const Center(child: CircularProgressIndicator(color: _accent));
    }
    
    if (_error != null && _notifications.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!, style: const TextStyle(color: _textSecondary)),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: _loadNotifications, child: Text(l10n.retry)),
          ],
        ),
      );
    }

    final items = _filteredNotifications;
    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.notifications_off_outlined,
              color: _textSecondary.withOpacity(0.4),
              size: 56,
            ),
            const SizedBox(height: 12),
            Text(
              l10n.noNotifications,
              style: const TextStyle(color: _textSecondary, fontSize: 15),
            ),
          ],
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      itemCount: items.length,
      separatorBuilder: (_, _) =>
          const Divider(color: _divider, height: 1, thickness: 1),
      itemBuilder: (ctx, i) => _buildNotificationTile(items[i], l10n),
    );
  }

  Widget _buildNotificationTile(AppNotification n, AppLocalizations l10n) {
    final color = _typeColor(n.type);
    return Dismissible(
      key: Key(n.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: const Color(0xFFFF6B6B).withOpacity(0.15),
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Icon(
          Icons.delete_outline_rounded,
          color: Color(0xFFFF6B6B),
          size: 22,
        ),
      ),
      onDismissed: (_) => _deleteNotification(n.id),
      child: GestureDetector(
        onTap: () => _markRead(n.id),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(vertical: 6),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: n.isRead ? _card : _card.withOpacity(0.95),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: n.isRead ? Colors.transparent : color.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon badge
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(_typeIcon(n.type), color: color, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            n.title,
                            style: TextStyle(
                              color: _textPrimary,
                              fontSize: 14,
                              fontWeight:
                                  n.isRead ? FontWeight.w500 : FontWeight.w700,
                            ),
                          ),
                        ),
                        if (!n.isRead)
                          Container(
                            width: 8,
                            height: 8,
                            margin: const EdgeInsets.only(left: 6),
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      n.body,
                      style: const TextStyle(
                        color: _textSecondary,
                        fontSize: 12.5,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      n.createdAt ?? '',
                      style: TextStyle(
                        color: _textSecondary.withOpacity(0.6),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
