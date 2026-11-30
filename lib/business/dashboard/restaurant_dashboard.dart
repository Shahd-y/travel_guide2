import 'package:flutter/material.dart';
import 'package:travel_guide/l10n/generated/app_localizations.dart';
import '../../Services/business_service.dart';
import '../../Services/api_client.dart';

import 'business_main.dart';
import '../screens/business_reservations_page.dart';
import '../screens/business_reviews_page.dart';
import '../screens/business_statistics_page.dart';
import '../screens/business_profile_page.dart';
import '../screens/business_notifications_page.dart';
import '../screens/restaurant_tables_page.dart';
import '../../screens/Profiles/LanguageSetting.dart';

class RestaurantDashboard extends StatefulWidget {
  final BusinessManager manager;
  const RestaurantDashboard({super.key, required this.manager});

  @override
  State<RestaurantDashboard> createState() => _RestaurantDashboardState();
}

class _RestaurantDashboardState extends State<RestaurantDashboard> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    
    final List<Widget> pages = [
      FutureBuilder<Map<String, dynamic>>(
        future: BusinessService().getDashboardOverview(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text(apiErrorMessage(snapshot.error!)));
          }
          return RestaurantHomeTab(
            manager: widget.manager,
            overview: snapshot.data ?? const {},
          );
        },
      ),
      RestaurantTablesPage(manager: widget.manager),
      BusinessStatisticsPage(
        manager: widget.manager,
        businessType: 'restaurant',
      ),
      BusinessReviewsPage(
        manager: widget.manager,
        placeId: widget.manager.placeId,
      ),
      BusinessProfilePage(manager: widget.manager, businessType: 'restaurant'),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      body: pages[_selectedIndex],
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
              _navItem(
                1,
                Icons.table_restaurant_outlined,
                Icons.table_restaurant,
                l10n.tables,
              ),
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

// ─────────────────────────────────────────────────────────────
// Restaurant Home Tab
// ─────────────────────────────────────────────────────────────
class RestaurantHomeTab extends StatefulWidget {
  final BusinessManager manager;
  final Map<String, dynamic> overview;
  const RestaurantHomeTab({
    super.key,
    required this.manager,
    required this.overview,
  });

  @override
  State<RestaurantHomeTab> createState() => _RestaurantHomeTabState();
}

class _RestaurantHomeTabState extends State<RestaurantHomeTab> {
  bool _reservationsExpanded = false;
  final BusinessService _businessService = BusinessService();

  final List<Map<String, dynamic>> _menuItems = [];

  @override
  void initState() {
    super.initState();
    _loadMenu();
  }

  Future<void> _loadMenu() async {
    try {
      final meals = await _businessService.getMeals();
      if (!mounted) return;
      setState(() {
        _menuItems
          ..clear()
          ..addAll(meals);
      });
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(apiErrorMessage(error)),
        backgroundColor: Colors.red,
      ));
    }
  }

  Future<void> _saveMenu(List<Map<String, dynamic>> updatedItems) async {
    final l10n = AppLocalizations.of(context);
    try {
      final formattedItems = updatedItems.map((item) => {
        if (item['id'] != null) 'id': item['id'],
        'category': item['category'],
        'name': item['name'],
        'price': double.tryParse(item['price'].toString()) ?? 0,
      }).toList();

      await _businessService.syncMeals(formattedItems);

      await _loadMenu();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(l10n.menuUpdated),
        backgroundColor: Colors.green,
      ));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(apiErrorMessage(error)),
        backgroundColor: Colors.red,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context, l10n),
              const SizedBox(height: 24),
              _buildQuickStats(l10n),
              const SizedBox(height: 24),
              _buildSectionTitle(l10n.todaysSchedule),
              const SizedBox(height: 12),
              _buildTodaySchedule((widget.overview['today_schedule'] as List?) ?? [], l10n),
              const SizedBox(height: 24),
              _buildSectionTitle(l10n.recentReservations),
              const SizedBox(height: 12),
              _buildRecentReservations(context, (widget.overview['recent_bookings'] as List?) ?? [], l10n),
              const SizedBox(height: 24),
              _buildSectionTitle(l10n.tableStatus),
              const SizedBox(height: 12),
              _buildTableStatus((widget.overview['tables_status'] as List?) ?? [], l10n),
              const SizedBox(height: 24),
              _buildSectionTitle(l10n.pendingActions),
              const SizedBox(height: 12),
              _buildPendingActions(context, (widget.overview['pending_actions'] as Map?)?.cast<String, dynamic>() ?? {}, l10n),
            ],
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
                widget.manager.name,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                widget.manager.businessName,
                style: const TextStyle(
                  color: Colors.deepOrangeAccent,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        // Language Selection Button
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
                    builder: (_) =>
                        BusinessNotificationsPage(manager: widget.manager),
                  ),
                );
                if (mounted) setState(() {});
              },
              icon: const Icon(Icons.notifications_outlined, size: 26),
            ),
            Positioned(
              right: 8,
              top: 8,
              child: (widget.overview['unread_notifications_count'] ?? 0) > 0
                  ? Container(
                      width: 16,
                      height: 16,
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '${widget.overview['unread_notifications_count']}',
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
              builder: (_) => BusinessProfilePage(
                manager: widget.manager,
                businessType: 'restaurant',
              ),
            ),
          ),
          child: Stack(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: Colors.deepOrangeAccent.withOpacity(0.1),
                backgroundImage: widget.manager.profileImageProvider,
                child: widget.manager.businessImage.isEmpty || !widget.manager.businessImage.startsWith('http')
                    ? Text(
                        widget.manager.name.isNotEmpty ? widget.manager.name[0] : '?',
                        style: const TextStyle(
                          color: Colors.deepOrangeAccent,
                          fontWeight: FontWeight.bold,
                        ),
                      )
                    : null,
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  width: 14,
                  height: 14,
                  decoration: const BoxDecoration(
                    color: Colors.deepOrangeAccent,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.edit, color: Colors.white, size: 8),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildQuickStats(AppLocalizations l10n) {
    final topCards =
        (widget.overview['top_cards'] as Map?)?.cast<String, dynamic>() ??
        const {};
    final stats = [
      {
        'label': l10n.reservations,
        'value': '${topCards['reservations'] ?? 0}',
        'icon': Icons.table_restaurant,
        'color': Colors.orange,
        'trend': '+6',
      },
      {
        'label': l10n.todaysRevenue,
        'value': '${topCards['today_rev'] ?? '\$0'}',
        'icon': Icons.attach_money,
        'color': Colors.green,
        'trend': '+8%',
      },
      {
        'label': l10n.covers,
        'value': '${topCards['covers'] ?? 0}',
        'icon': Icons.people,
        'color': Colors.blue,
        'trend': l10n.today,
      },
      {
        'label': l10n.averageRating,
        'value': '${topCards['avg_rating'] ?? 0}',
        'icon': Icons.star,
        'color': Colors.amber,
        'trend': '★★★★★',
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
                      horizontal: 6,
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

  Widget _buildTodaySchedule(List<dynamic> schedule, AppLocalizations l10n) {
    if (schedule.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFF6B35), Color(0xFFFF8C42)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            children: schedule.map((s) {
              final Map<String, dynamic> item = s is Map ? s.cast<String, dynamic>() : {};
              
              IconData icon = Icons.wb_sunny_outlined;
              if (item['service']?.toString().toLowerCase().contains('dinner') == true) icon = Icons.nightlight_outlined;
              if (item['service']?.toString().toLowerCase().contains('request') == true) icon = Icons.pending_outlined;

              return Expanded(
                child: Row(
                  children: [
                    _scheduleItem(
                      l10n.serviceLabel(item['service']?.toString() ?? ''),
                      item['time_range']?.toString() ?? item['reservations_count']?.toString() ?? '0',
                      icon,
                    ),
                    if (schedule.indexOf(s) != schedule.length - 1) _vDivider(),
                  ],
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          const Divider(color: Colors.white24),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.people_outline, color: Colors.white70, size: 16),
              const SizedBox(width: 8),
              Text(
                l10n.estimatesNote,
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _scheduleItem(String label, String value, IconData icon) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: Colors.white70, size: 18),
          const SizedBox(height: 6),
          Text(
            value,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
              height: 1.2,
            ),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 10,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _vDivider() => Container(width: 1, height: 50, color: Colors.white24);

  Widget _buildRecentReservations(BuildContext context, List<dynamic> rawReservations, AppLocalizations l10n) {
    final List<Map<String, dynamic>> reservations = rawReservations.map((r) {
      if (r is Map) return r.cast<String, dynamic>();
      return <String, dynamic>{};
    }).toList();

    if (reservations.isEmpty) return const SizedBox.shrink();

    const int collapsedCount = 2;
    final displayList = _reservationsExpanded
        ? reservations
        : reservations.take(collapsedCount).toList();

    return Container(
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
        children: [
          ...displayList.map((r) {
            final isPending = r['status']?.toString().toLowerCase() == 'pending';
            final name = r['guest_name']?.toString() ?? l10n.guest;
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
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
                            Text(
                              r['details']?.toString() ?? '',
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 11,
                              ),
                            ),
                            Text(
                              r['booking_time']?.toString() ?? '',
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '#${r['id']}',
                            style: const TextStyle(
                              color: Colors.deepOrangeAccent,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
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
                ),
                if (displayList.last != r)
                  const Divider(height: 1, indent: 14, endIndent: 14),
              ],
            );
          }),

          if (reservations.length > collapsedCount)
            InkWell(
              onTap: () => setState(
                () => _reservationsExpanded = !_reservationsExpanded,
              ),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.deepOrangeAccent.withOpacity(0.05),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(16),
                    bottomRight: Radius.circular(16),
                  ),
                  border: const Border(
                    top: BorderSide(color: Color(0xFFEEEEEE)),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _reservationsExpanded
                          ? l10n.showLess
                          : l10n.showAllCount(reservations.length),
                      style: const TextStyle(
                        color: Colors.deepOrangeAccent,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 4),
                    AnimatedRotation(
                      turns: _reservationsExpanded ? 0.5 : 0,
                      duration: const Duration(milliseconds: 200),
                      child: const Icon(
                        Icons.keyboard_arrow_down,
                        color: Colors.deepOrangeAccent,
                        size: 18,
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

  Widget _buildTableStatus(List<dynamic> rawTables, AppLocalizations l10n) {
    final List<Map<String, dynamic>> tables = rawTables.map((t) {
      if (t is Map) return t.cast<String, dynamic>();
      return <String, dynamic>{};
    }).toList();

    if (tables.isEmpty) return const SizedBox.shrink();

    Color statusColor(String? s) {
      switch (s?.toLowerCase()) {
        case 'available':
          return Colors.green;
        case 'reserved':
          return Colors.orange;
        case 'occupied':
          return Colors.red;
        default:
          return Colors.grey;
      }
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
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _legend(Colors.green, l10n.available),
                const SizedBox(width: 16),
                _legend(Colors.orange, l10n.reserved),
                const SizedBox(width: 16),
                _legend(Colors.red, l10n.occupied),
                const SizedBox(width: 16),
                _legend(Colors.grey, l10n.na),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 4,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1,
            children: tables.map((t) {
              final color = statusColor(t['status']?.toString());
              return Container(
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: color.withOpacity(0.3)),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.table_restaurant, color: color, size: 20),
                    Text(
                      t['table_name']?.toString() ?? 'T',
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                    Text(
                      t['capacity']?.toString() ?? '',
                      style: TextStyle(
                        color: color.withOpacity(0.7),
                        fontSize: 9,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _legend(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 11)),
      ],
    );
  }

  Widget _buildPendingActions(BuildContext context, Map<String, dynamic> actions, AppLocalizations l10n) {
    return Column(
      children: [
        _actionCard(
          icon: Icons.pending_actions,
          color: Colors.orange,
          title: l10n.reservationRequests,
          subtitle: l10n.needApproval,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => BusinessReservationsPage(manager: widget.manager),
            ),
          ),
        ),
        const SizedBox(height: 10),
        _actionCard(
          icon: Icons.rate_review_outlined,
          color: Colors.blue,
          title: l10n.newReviewsCount(actions['unanswered_reviews_count'] ?? 0),
          subtitle: l10n.checkCustomerFeedback,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => BusinessReviewsPage(
                manager: widget.manager,
                placeId: widget.manager.placeId,
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        _actionCard(
          icon: Icons.menu_book_outlined,
          color: Colors.green,
          title: l10n.updateMenu,
          subtitle: actions['menu_update_required'] == true ? l10n.updateSuggested : l10n.lastUpdatedRecently,
          onTap: () => _showUpdateMenuDialog(context),
        ),
      ],
    );
  }

  void _showUpdateMenuDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _UpdateMenuSheet(
        menuItems: _menuItems,
        onSave: (items) => _saveMenu(items),
      ),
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

  Widget _buildSectionTitle(String title) => Text(
    title,
    style: const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.bold,
      color: Colors.black87,
    ),
  );
}

// ─────────────────────────────────────────────────────────────
// Update Menu Bottom Sheet Widget
// ─────────────────────────────────────────────────────────────
class _UpdateMenuSheet extends StatefulWidget {
  final List<Map<String, dynamic>> menuItems;
  final Future<void> Function(List<Map<String, dynamic>> updatedItems) onSave;

  const _UpdateMenuSheet({required this.menuItems, required this.onSave});

  @override
  State<_UpdateMenuSheet> createState() => _UpdateMenuSheetState();
}

class _UpdateMenuSheetState extends State<_UpdateMenuSheet> {
  late List<Map<String, dynamic>> _items;
  bool _isSaving = false;

  late List<TextEditingController> _nameControllers;
  late List<TextEditingController> _priceControllers;

  @override
  void initState() {
    super.initState();
    _items = widget.menuItems.map((e) {
      final map = Map<String, dynamic>.from(e);
      // Normalize category to Capitalized for dropdown matching
      if (map['category'] != null) {
        String cat = map['category'].toString();
        if (cat.isNotEmpty) {
          map['category'] = cat[0].toUpperCase() + cat.substring(1).toLowerCase();
        }
      }
      return map;
    }).toList();

    _nameControllers = _items
        .map((e) => TextEditingController(text: e['name'] as String? ?? ''))
        .toList();
    _priceControllers = _items
        .map((e) => TextEditingController(text: e['price']?.toString() ?? ''))
        .toList();
  }

  @override
  void dispose() {
    for (final c in _nameControllers) {
      c.dispose();
    }
    for (final c in _priceControllers) {
      c.dispose();
    }
    super.dispose();
  }
  void _openAddItemDialog() {
    final l10n = AppLocalizations.of(context);

    final Map<String, String> categoryLabels = {
      'Starter': l10n.starter,
      'Main': l10n.main,
      'Dessert': l10n.dessert,
      'Drink': l10n.drink,
      'Special': l10n.special,
    };

    final categories = categoryLabels.keys.toList();

    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();

    String selectedCategory = 'Main';
    String? dialogError;

    showDialog<Map<String, String>>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (builderContext, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              contentPadding: EdgeInsets.zero,
              content: Container(
                width: MediaQuery.of(builderContext).size.width * 0.9,
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.green.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.add_circle_outline,
                            color: Colors.green,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          l10n.addNewItem,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    Text(
                      l10n.category,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade600,
                      ),
                    ),

                    const SizedBox(height: 8),

                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: categories.map((cat) {
                          final isSelected = selectedCategory == cat;

                          return GestureDetector(
                            onTap: () {
                              setDialogState(() {
                                selectedCategory = cat;
                              });
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              margin: const EdgeInsets.only(right: 8),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? Colors.deepOrangeAccent
                                    : Colors.deepOrangeAccent.withOpacity(0.08),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                categoryLabels[cat] ?? cat,
                                style: TextStyle(
                                  color: isSelected
                                      ? Colors.white
                                      : Colors.deepOrangeAccent,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),

                    const SizedBox(height: 16),

                    Text(
                      l10n.itemName,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade600,
                      ),
                    ),

                    const SizedBox(height: 8),

                    TextField(
                      controller: nameCtrl,
                      autofocus: true,
                      style: const TextStyle(fontSize: 13),
                      onChanged: (_) {
                        if (dialogError != null) {
                          setDialogState(() {
                            dialogError = null;
                          });
                        }
                      },
                      decoration: InputDecoration(
                        hintText: 'e.g. Grilled Salmon',
                        errorText: dialogError,
                        hintStyle: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        filled: true,
                        fillColor: const Color(0xFFF5F6FA),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(
                            color: Colors.grey.shade200,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(
                            color: Colors.grey.shade200,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                            color: Colors.deepOrangeAccent,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 14),

                    Text(
                      l10n.price,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade600,
                      ),
                    ),

                    const SizedBox(height: 8),

                    TextField(
                      controller: priceCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      style: const TextStyle(fontSize: 13),
                      decoration: InputDecoration(
                        hintText: '0.00',
                        hintStyle: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                        prefixText: '\$ ',
                        prefixStyle: const TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        filled: true,
                        fillColor: const Color(0xFFF5F6FA),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(
                            color: Colors.grey.shade200,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(
                            color: Colors.grey.shade200,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                            color: Colors.green,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              Navigator.of(dialogContext).pop();
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.grey,
                              side: BorderSide(
                                color: Colors.grey.shade300,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              padding: const EdgeInsets.symmetric(
                                vertical: 12,
                              ),
                            ),
                            child: Text(
                              l10n.cancel,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(width: 10),

                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              final name = nameCtrl.text.trim();
                              final price = priceCtrl.text.trim();

                              if (name.isEmpty) {
                                setDialogState(() {
                                  dialogError =
                                      l10n.fullNameRequired;
                                });
                                return;
                              }

                              final newItem = <String, String>{
                                'name': name,
                                'price': price.isEmpty
                                    ? '0.00'
                                    : price,
                                'category': selectedCategory,
                              };

                              // فقط نغلق الـ Dialog ونرجع الـ item.
                              // تحديث الصفحة سيتم بعد إغلاق الـ Dialog بالكامل.
                              Navigator.of(dialogContext).pop(newItem);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              padding: const EdgeInsets.symmetric(
                                vertical: 12,
                              ),
                            ),
                            child: Text(
                              l10n.addItem,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    ).then((result) {
      // نتأكد أن الـ Dialog انتهى قبل تحديث الصفحة الرئيسية.
      nameCtrl.dispose();
      priceCtrl.dispose();

      if (result == null || !mounted) {
        return;
      }

      setState(() {
        _items.add(result);

        _nameControllers.add(
          TextEditingController(
            text: result['name'] ?? '',
          ),
        );

        _priceControllers.add(
          TextEditingController(
            text: result['price'] ?? '0.00',
          ),
        );
      });
    });
  }

  void _removeItem(int index) {
    _nameControllers[index].dispose();
    _priceControllers[index].dispose();

    setState(() {
      _items.removeAt(index);
      _nameControllers.removeAt(index);
      _priceControllers.removeAt(index);
    });
  }


  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final categoryLabels = {
      'Starter': l10n.starter,
      'Main': l10n.main,
      'Dessert': l10n.dessert,
      'Drink': l10n.drink,
      'Special': l10n.special,
    };

    return Container(
      height: MediaQuery.of(context).size.height * 0.88,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.menu_book_outlined,
                    color: Colors.green,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.updateMenu,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                        ),
                      ),
                      Text(
                        l10n.itemsCount(_items.length),
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton.icon(
                  onPressed: _openAddItemDialog,
                  icon: const Icon(
                    Icons.add_circle_outline,
                    size: 18,
                    color: Colors.green,
                  ),
                  label: Text(
                    l10n.newLabel,
                    style: const TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.green.withOpacity(0.08),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.separated(
              padding: EdgeInsets.fromLTRB(16, 12, 16, bottomInset + 16),
              itemCount: _items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final item = _items[index];
                // Use a unique key if available (id), otherwise use index
                final key = item['id'] != null ? ValueKey('meal_${item['id']}') : UniqueKey();
                return _MenuItemCard(
                  key: key,
                  item: item,
                  categoryLabels: categoryLabels,
                  nameController: _nameControllers[index],
                  priceController: _priceControllers[index],
                  onRemove: () => _removeItem(index),
                  onChanged: (updated) {
                    setState(() => _items[index] = updated);
                  },
                );
              },
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 16 + bottomInset),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isSaving
                    ? null
                    : () async {
                        setState(() => _isSaving = true);
                        try {
                          await widget.onSave(_items);
                          if (mounted) Navigator.pop(context);
                        } finally {
                          if (mounted) setState(() => _isSaving = false);
                        }
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: _isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        l10n.saveMenu,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Single editable menu item card
// ─────────────────────────────────────────────────────────────
class _MenuItemCard extends StatelessWidget {
  final Map<String, dynamic> item;
  final Map<String, String> categoryLabels;
  final TextEditingController nameController;
  final TextEditingController priceController;
  final VoidCallback onRemove;
  final void Function(Map<String, dynamic> updated) onChanged;

  const _MenuItemCard({
    super.key,
    required this.item,
    required this.categoryLabels,
    required this.nameController,
    required this.priceController,
    required this.onRemove,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final categories = categoryLabels.keys.toList();
    
    // Safety check for category value to prevent DropdownButton crash
    String currentCategory = item['category']?.toString() ?? 'Main';
    if (!categoryLabels.containsKey(currentCategory)) {
      // Try capitalization normalization if not found
      if (currentCategory.isNotEmpty) {
        currentCategory = currentCategory[0].toUpperCase() + currentCategory.substring(1).toLowerCase();
      }
      if (!categoryLabels.containsKey(currentCategory)) {
        currentCategory = 'Main';
      }
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF9F9F9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.deepOrangeAccent.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: currentCategory,
                    isDense: true,
                    style: const TextStyle(
                      color: Colors.deepOrangeAccent,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                    items: categories
                        .map(
                          (c) => DropdownMenuItem(
                            value: c,
                            child: Text(
                              categoryLabels[c] ?? c,
                              style: const TextStyle(
                                color: Colors.deepOrangeAccent,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        onChanged({...item, 'category': val});
                      }
                    },
                  ),
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: onRemove,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(
                    Icons.delete_outline,
                    color: Colors.red,
                    size: 16,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: TextField(
                  controller: nameController,
                  style: const TextStyle(fontSize: 13),
                  decoration: InputDecoration(
                    hintText: AppLocalizations.of(context).itemName,
                    hintStyle: const TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: Colors.grey.shade200),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: Colors.grey.shade200),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(
                        color: Colors.deepOrangeAccent,
                        width: 1.5,
                      ),
                    ),
                  ),
                  onChanged: (val) => onChanged({...item, 'name': val}),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 1,
                child: TextField(
                  controller: priceController,
                  style: const TextStyle(fontSize: 13),
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    hintText: '0.00',
                    hintStyle: const TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                    prefixText: '\$ ',
                    prefixStyle: const TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 8,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: Colors.grey.shade200),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: Colors.grey.shade200),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(
                        color: Colors.green,
                        width: 1.5,
                      ),
                    ),
                  ),
                  onChanged: (val) => onChanged({...item, 'price': val}),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
