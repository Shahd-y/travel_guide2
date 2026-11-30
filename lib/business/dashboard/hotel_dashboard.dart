import 'package:flutter/material.dart';
import 'package:travel_guide/l10n/generated/app_localizations.dart';

import 'business_main.dart';
import '../screens/business_bookings_page.dart';
import '../screens/business_reviews_page.dart';
import '../screens/business_statistics_page.dart';
import '../screens/business_profile_page.dart';
import '../screens/business_notifications_page.dart';
import '../screens/business_promotions_page.dart';
import '../screens/hotel_rooms_page.dart';
import '../../screens/Profiles/LanguageSetting.dart';
import '../../Services/business_service.dart';
import '../../Services/api_client.dart';

class HotelDashboard extends StatefulWidget {
  final BusinessManager manager;
  const HotelDashboard({super.key, required this.manager});

  @override
  State<HotelDashboard> createState() => _HotelDashboardState();
}

class _HotelDashboardState extends State<HotelDashboard> {
  int _selectedIndex = 0;
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      _HomeTabFuture(manager: widget.manager),
      BusinessBookingsPage(manager: widget.manager),
      BusinessStatisticsPage(manager: widget.manager, businessType: 'hotel'),
      BusinessReviewsPage(
        manager: widget.manager,
        placeId: widget.manager.placeId,
      ),
      BusinessProfilePage(manager: widget.manager, businessType: 'hotel'),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: _buildBottomNav(l10n),
    );
  }

  Widget _buildBottomNav(AppLocalizations l10n) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _navItem(0, Icons.dashboard_outlined, Icons.dashboard, l10n.home),
              _navItem(1, Icons.book_outlined, Icons.book, l10n.bookings),
              _navItem(2, Icons.bar_chart_outlined, Icons.bar_chart, l10n.stats),
              _navItem(3, Icons.star_outline, Icons.star, l10n.reviews),
              _navItem(4, Icons.person_outline, Icons.person, l10n.profile),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem(int index, IconData icon, IconData activeIcon, String label) {
    final isSelected = _selectedIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedIndex = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? Colors.deepOrangeAccent.withOpacity(0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSelected ? activeIcon : icon,
              color: isSelected ? Colors.deepOrangeAccent : Colors.grey,
              size: 22,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                color: isSelected ? Colors.deepOrangeAccent : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeTabFuture extends StatefulWidget {
  final BusinessManager manager;
  const _HomeTabFuture({required this.manager});

  @override
  State<_HomeTabFuture> createState() => _HomeTabFutureState();
}

class _HomeTabFutureState extends State<_HomeTabFuture> {
  late Future<Map<String, dynamic>> _overviewFuture;

  @override
  void initState() {
    super.initState();
    _overviewFuture = BusinessService().getDashboardOverview();
  }

  void _refresh() {
    setState(() {
      _overviewFuture = BusinessService().getDashboardOverview();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: _overviewFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, color: Colors.red, size: 48),
                  const SizedBox(height: 16),
                  Text(
                    apiErrorMessage(snapshot.error!),
                    textAlign: TextAlign.center,
                  ),
                  TextButton(
                    onPressed: _refresh,
                    child: const Text('Try Again'),
                  ),
                ],
              ),
            ),
          );
        }
        return HotelHomeTab(
          manager: widget.manager,
          overview: snapshot.data ?? const <String, dynamic>{},
          onRefresh: _refresh,
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Hotel Home Tab — الصفحة الرئيسية للفندق
// ─────────────────────────────────────────────────────────────
class HotelHomeTab extends StatelessWidget {
  final BusinessManager manager;
  final Map<String, dynamic> overview;
  final VoidCallback onRefresh;
  const HotelHomeTab({
    super.key,
    required this.manager,
    required this.overview,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      body: SafeArea(
        child: RefreshIndicator(
          color: Colors.deepOrangeAccent,
          onRefresh: () async => onRefresh(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Header ──────────────────────────────────────
                _buildHeader(context, l10n),
                const SizedBox(height: 24),

                // ── Quick Stats ──────────────────────────────────
                _buildQuickStats(context, l10n),
                const SizedBox(height: 24),

                // ── Today's Overview ─────────────────────────────
                _buildSectionTitle(context, l10n.todaysOverview),
                const SizedBox(height: 12),
                _buildTodayOverview(context, (overview['today_overview'] as Map?)?.cast<String, dynamic>() ?? {}, l10n),
                const SizedBox(height: 24),

                // ── Recent Bookings ───────────────────
                _buildRecentBookings(context, (overview['recent_bookings'] as List?) ?? [], l10n),
                const SizedBox(height: 24),

                // ── Room Availability ────────────────────────────
                _buildSectionTitle(context, l10n.roomAvailability),
                const SizedBox(height: 12),
                _buildRoomAvailability(context, (overview['room_availability'] as List?) ?? [], l10n),
                const SizedBox(height: 24),

                // ── Pending Actions ──────────────────────────────
                _buildSectionTitle(context, l10n.pendingActions),
                const SizedBox(height: 12),
                _buildPendingActions(context, l10n),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AppLocalizations l10n) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.goodMorning,
                style: const TextStyle(color: Colors.grey, fontSize: 14),
              ),
              Text(
                manager.name,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                manager.businessName,
                style: const TextStyle(
                  color: Colors.deepOrangeAccent,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const LanguageSetting()),
          ),
          icon: const Icon(Icons.language_outlined, size: 24),
        ),
        Stack(
          children: [
            IconButton(
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => BusinessNotificationsPage(manager: manager),
                  ),
                );
                onRefresh();
              },
              icon: const Icon(Icons.notifications_outlined, size: 26),
            ),
            Positioned(
              right: 8,
              top: 8,
              child: (overview['unread_notifications_count'] ?? 0) > 0
                  ? Container(
                      width: 16,
                      height: 16,
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '${overview['unread_notifications_count']}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  BusinessProfilePage(manager: manager, businessType: 'hotel'),
            ),
          ),
          child: CircleAvatar(
            radius: 22,
            backgroundColor: Colors.deepOrangeAccent.withOpacity(0.1),
            backgroundImage: manager.profileImageProvider,
            child: manager.businessImage.isEmpty || !manager.businessImage.startsWith('http')
                ? Text(
                    manager.name.isNotEmpty ? manager.name[0] : '?',
                    style: const TextStyle(
                      color: Colors.deepOrangeAccent,
                      fontWeight: FontWeight.bold,
                    ),
                  )
                : null,
          ),
        ),
      ],
    );
  }

  Widget _buildQuickStats(BuildContext context, AppLocalizations l10n) {
    final topCards =
        (overview['top_cards'] as Map?)?.cast<String, dynamic>() ?? const {};
    final stats = [
      {
        'label': l10n.occupancy,
        'value': '${topCards['occupancy'] ?? '0%'}',
        'icon': Icons.hotel,
        'color': Colors.blue,
        'trend': '+5%',
      },
      {
        'label': l10n.revenue,
        'value': '${topCards['revenue'] ?? '\$0'}',
        'icon': Icons.attach_money,
        'color': Colors.green,
        'trend': '+12%',
      },
      {
        'label': l10n.bookings,
        'value': '${topCards['bookings'] ?? 0}',
        'icon': Icons.book_online,
        'color': Colors.orange,
        'trend': '+3',
      },
      {
        'label': l10n.checkInsToday,
        'value': '${topCards['check_ins_today'] ?? 0}',
        'icon': Icons.login,
        'color': Colors.purple,
        'trend': l10n.today,
      },
    ];

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: stats.map((s) {
        final color = s['color'] as Color;
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(s['icon'] as IconData, color: color, size: 18),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      s['trend'] as String,
                      style: const TextStyle(
                        color: Colors.green,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s['value'] as String,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  Text(
                    s['label'] as String,
                    style: const TextStyle(color: Colors.grey, fontSize: 11),
                  ),
                ],
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTodayOverview(BuildContext context, Map<String, dynamic> today, AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1A1A2E), Color(0xFF0F3460)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            children: [
              _overviewItem(l10n.checkIns, '${today['check_ins'] ?? 0}', Icons.login_outlined),
              _vDivider(),
              _overviewItem(l10n.checkOuts, '${today['check_outs'] ?? 0}', Icons.logout_outlined),
              _vDivider(),
              _overviewItem(l10n.available, '${today['available'] ?? 0}', Icons.hotel_outlined),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: Colors.white12),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.star, color: Colors.amber, size: 16),
              const SizedBox(width: 6),
              Text(
                '${manager.rating} ${l10n.rating} · ${manager.totalReviews} ${l10n.reviews}',
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _overviewItem(String label, String value, IconData icon) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: Colors.white60, size: 20),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _vDivider() => Container(width: 1, height: 50, color: Colors.white12);

  Widget _buildRecentBookings(BuildContext context, List<dynamic> rawBookings, AppLocalizations l10n) {
    final List<Map<String, dynamic>> bookings = rawBookings.map((b) {
      if (b is Map) return b.cast<String, dynamic>();
      return <String, dynamic>{};
    }).toList();

    if (bookings.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(top: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.deepOrangeAccent.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.book_online,
              color: Colors.deepOrangeAccent,
              size: 18,
            ),
          ),
          title: Text(
            l10n.recentBookings,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
              color: Colors.black87,
            ),
          ),
          subtitle: Text(
            '${bookings.length} ${l10n.latestReservations}',
            style: const TextStyle(color: Colors.grey, fontSize: 11),
          ),
          iconColor: Colors.deepOrangeAccent,
          collapsedIconColor: Colors.grey,
          children: bookings.map((b) => _bookingCard(context, b, l10n)).toList(),
        ),
      ),
    );
  }

  Widget _bookingCard(BuildContext context, Map<String, dynamic> booking, AppLocalizations l10n) {
    final status = booking['status']?.toString().toLowerCase() ?? 'pending';
    final isPending = status == 'pending';
    final name = booking['customerName']?.toString() ?? booking['guest_name']?.toString() ?? booking['name']?.toString() ?? l10n.guest;
    final details = booking['details']?.toString() ?? booking['room']?.toString() ?? '';
    final date = booking['check_in']?.toString() ?? booking['date']?.toString() ?? '';
    final amount = booking['total_price']?.toString() ?? booking['amount']?.toString() ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: Colors.deepOrangeAccent.withOpacity(0.1),
            child: Text(
              name.isNotEmpty ? name[0] : 'G',
              style: const TextStyle(
                color: Colors.deepOrangeAccent,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                if (details.isNotEmpty)
                  Text(
                    details,
                    style: const TextStyle(color: Colors.grey, fontSize: 11),
                  ),
                if (date.isNotEmpty)
                  Text(
                    date,
                    style: const TextStyle(color: Colors.grey, fontSize: 11),
                  ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                amount,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.deepOrangeAccent,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isPending
                      ? Colors.orange.withOpacity(0.1)
                      : Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  isPending ? l10n.pending : l10n.confirmed,
                  style: TextStyle(
                    color: isPending ? Colors.orange : Colors.green,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRoomAvailability(BuildContext context, List<dynamic> rawRooms, AppLocalizations l10n) {
    final List<Map<String, dynamic>> rooms = rawRooms.map((r) {
      if (r is Map) return r.cast<String, dynamic>();
      return <String, dynamic>{};
    }).toList();

    if (rooms.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Center(child: Text(l10n.noRoomAvailabilityData)),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: rooms.map((r) {
          final type = r['room_type']?.toString() ?? 'Room';
          final availableCount = int.tryParse(r['available']?.toString() ?? '0') ?? 0;
          final total = int.tryParse(r['total']?.toString() ?? '1') ?? 1;
          final pct = total > 0 ? (availableCount / total) : 0.0;
          
          Color color = Colors.blue;
          if (type.toLowerCase().contains('deluxe')) color = Colors.purple;
          if (type.toLowerCase().contains('suite')) color = Colors.orange;
          if (type.toLowerCase().contains('family')) color = Colors.green;

          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      type,
                      style: const TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      '$availableCount / $total ${l10n.available.toLowerCase()}',
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: pct.clamp(0.0, 1.0),
                    minHeight: 6,
                    backgroundColor: color.withOpacity(0.1),
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildPendingActions(BuildContext context, AppLocalizations l10n) {
    final actions = (overview['pending_actions'] as Map?)?.cast<String, dynamic>() ?? const {};
    final unansweredReviews =
        (actions['unanswered_reviews_count'] as num?)?.toInt() ?? 0;
    final expiringPromotions =
        (actions['expiring_promotions_count'] as num?)?.toInt() ?? 0;
    return Column(
      children: [
        _actionCard(
          icon: Icons.pending_actions,
          color: Colors.orange,
          title: l10n.bookingRequests,
          subtitle: l10n.needApproval,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => BusinessBookingsPage(manager: manager),
            ),
          ),
        ),
        const SizedBox(height: 10),
        _actionCard(
          icon: Icons.rate_review_outlined,
          color: Colors.blue,
          title: l10n.newReviewsCount(unansweredReviews),
          subtitle: l10n.withoutResponse(unansweredReviews),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => BusinessReviewsPage(
                manager: manager,
                placeId: manager.placeId,
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        _actionCard(
          icon: Icons.campaign_outlined,
          color: Colors.purple,
          title: l10n.updatePromotions,
          subtitle: l10n.promotionsExpiringSoon(expiringPromotions),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => BusinessPromotionsPage(manager: manager),
            ),
          ),
        ),
        const SizedBox(height: 10),
        _actionCard(
          icon: Icons.meeting_room_outlined,
          color: Colors.teal,
          title: l10n.roomAvailability,
          subtitle: l10n.manageRoomsPricing,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => HotelRoomsPage(manager: manager),
            ),
          ),
        ),
      ],
    );
  }

  Widget _actionCard({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) => Text(
    title,
    style: const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.bold,
      color: Colors.black87,
    ),
  );
}
