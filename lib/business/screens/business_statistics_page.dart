import 'package:flutter/material.dart';
import 'package:travel_guide/business/dashboard/business_main.dart';
import 'package:travel_guide/l10n/generated/app_localizations.dart';
import '../../Services/business_service.dart';
import '../../Services/api_client.dart';

// ============================================================
// BusinessStatisticsPage — صفحة الإحصائيات للجهة التجارية
// تعرض: الإيرادات، الحجوزات، التقييمات، الزوار
// API_STATS: GET /api/business/me/statistics?period={period}
// ============================================================

class BusinessStatisticsPage extends StatefulWidget {
  final String businessType; // 'hotel' | 'restaurant'
  final BusinessManager manager; // 'hotel' | 'restaurant'
  const BusinessStatisticsPage({
    super.key,
    required this.manager,
    required this.businessType,
  });

  @override
  State<BusinessStatisticsPage> createState() => _BusinessStatisticsPageState();
}

class _BusinessStatisticsPageState extends State<BusinessStatisticsPage> {
  String? _selectedPeriod;
  bool _isLoading = true;
  String? _errorMessage;
  final BusinessService _businessService = BusinessService();

  // ── Stats Data ──────────────────────────
  Map<String, dynamic> _stats = {};
  List<Map<String, dynamic>> _recentActivity = [];

  @override
  void initState() {
    super.initState();
    _fetchStatistics();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_selectedPeriod == null) {
      _selectedPeriod = AppLocalizations.of(context).thisMonth;
    }
  }

  Future<void> _fetchStatistics() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final results = await Future.wait([
        _businessService.getAnalytics(),
        _businessService.getAdvancedStats(period: _periodKey),
        _businessService.getDashboardOverview(),
      ]);
      final analytics = results[0];
      final stats =
          (analytics['stats'] as Map?)?.cast<String, dynamic>() ?? analytics;
      final advanced = results[1];
      final advancedCards =
          (advanced['cards'] as Map?)?.cast<String, dynamic>() ?? const {};
      final overview = results[2];
      final topCards =
          (overview['top_cards'] as Map?)?.cast<String, dynamic>() ?? const {};
      final activity = advanced['recent_activity'];
      if (!mounted) return;

      final l10n = AppLocalizations.of(context);

      setState(() {
        _stats = {
          'revenue':
              topCards['revenue']?.toString() ??
              topCards['today_rev']?.toString() ??
              advancedCards['revenue']?.toString() ??
              '\$${stats['total_earnings'] ?? advanced['total_revenue'] ?? 0}',
          'revenue_change': advanced['revenue_change']?.toString() ?? '0%',
          'bookings':
              topCards['bookings'] ??
              advancedCards['bookings'] ??
              advancedCards['reservations'] ??
              stats['active_bookings_count'] ??
              advanced['total_bookings'] ??
              0,
          'bookings_change': advanced['bookings_change']?.toString() ?? '0%',
          'reservations':
              topCards['reservations'] ??
              advancedCards['reservations'] ??
              stats['active_bookings_count'] ??
              advanced['total_bookings'] ??
              0,
          'reservations_change':
              advanced['bookings_change']?.toString() ?? '0%',
          'avg_rating':
              topCards['avg_rating']?.toString() ??
              advanced['average_rating']?.toString() ??
              widget.manager.rating.toStringAsFixed(1),
          'rating_change': advanced['rating_change']?.toString() ?? '0',
          'occupancy':
              topCards['occupancy']?.toString() ??
              advanced['occupancy_rate']?.toString() ??
              '0%',
          'occupancy_change': advanced['occupancy_change']?.toString() ?? '0%',
          'table_turnover': advanced['table_turnover']?.toString() ?? '0x',
          'turnover_change': advanced['turnover_change']?.toString() ?? '0x',
          'new_guests': advanced['new_guests'] ?? 0,
          'cancellations': stats['canceled_bookings_count'] ?? 0,
          'avg_stay': l10n.nightsCount(
            advanced['average_stay']?.toString() ?? '0',
          ),
          'top_room': advanced['top_room']?.toString() ?? 'N/A',
          'avg_party': l10n.guests(
            advanced['average_party']?.toString() ?? '0',
          ),
          'top_dish': advanced['top_dish']?.toString() ?? 'N/A',
        };
        _recentActivity = activity is List
            ? activity.whereType<Map>().map((raw) {
                final item = raw.cast<String, dynamic>();
                final type = item['type']?.toString() ?? 'booking';
                return {
                  ...item,
                  'title': item['title']?.toString() ?? l10n.activity,
                  'subtitle':
                      item['subtitle']?.toString() ??
                      item['description']?.toString() ??
                      '',
                  'time':
                      item['time']?.toString() ??
                      item['created_at']?.toString() ??
                      '',
                  'icon': type == 'review'
                      ? Icons.star_outline
                      : Icons.calendar_today_outlined,
                  'color': type == 'review' ? Colors.orange : Colors.blue,
                };
              }).toList()
            : const [];
      });
    } catch (error) {
      if (mounted) setState(() => _errorMessage = apiErrorMessage(error));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String get _periodKey {
    final l10n = AppLocalizations.of(context);
    if (_selectedPeriod == l10n.today) return 'today';
    if (_selectedPeriod == l10n.thisWeek) return 'week';
    if (_selectedPeriod == l10n.thisYear) return 'year';
    return 'month';
  }

  bool get isHotel => widget.businessType == 'hotel';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        title: Text(
          l10n.stats,
          style: const TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.black87),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_outlined),
            onPressed: _fetchStatistics,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Colors.deepOrangeAccent),
            )
          : RefreshIndicator(
              color: Colors.deepOrangeAccent,
              onRefresh: _fetchStatistics,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildPeriodSelector(l10n),
                    const SizedBox(height: 20),
                    _buildMetricCards(l10n),
                    const SizedBox(height: 20),
                    _buildPerformanceSection(l10n),
                    const SizedBox(height: 20),
                    _buildRecentActivity(l10n),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
    );
  }

  // ── Period Selector ────────────────────────────────────────
  Widget _buildPeriodSelector(AppLocalizations l10n) {
    final periods = [l10n.today, l10n.thisWeek, l10n.thisMonth, l10n.thisYear];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: periods.map((p) {
          final isSelected = _selectedPeriod == p;
          return GestureDetector(
            onTap: () {
              setState(() => _selectedPeriod = p);
              _fetchStatistics();
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 10),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
              decoration: BoxDecoration(
                color: isSelected ? Colors.deepOrangeAccent : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected
                      ? Colors.deepOrangeAccent
                      : Colors.grey[300]!,
                ),
              ),
              child: Text(
                p,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.black87,
                  fontWeight: FontWeight.w500,
                  fontSize: 13,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ── Metric Cards Grid ─────────────────────────────────────
  Widget _buildMetricCards(AppLocalizations l10n) {
    final cards = isHotel
        ? [
            _MetricData(
              l10n.revenue,
              _stats['revenue']?.toString() ?? '',
              _stats['revenue_change']?.toString() ?? '',
              Icons.attach_money,
              Colors.green,
            ),
            _MetricData(
              l10n.bookings,
              '${_stats['bookings'] ?? 0}',
              _stats['bookings_change']?.toString() ?? '',
              Icons.hotel_outlined,
              Colors.blue,
            ),
            _MetricData(
              l10n.averageRating,
              _stats['avg_rating']?.toString() ?? '',
              _stats['rating_change']?.toString() ?? '',
              Icons.star_outline,
              Colors.orange,
            ),
            _MetricData(
              l10n.occupancy,
              _stats['occupancy']?.toString() ?? '',
              _stats['occupancy_change']?.toString() ?? '',
              Icons.bed_outlined,
              Colors.purple,
            ),
          ]
        : [
            _MetricData(
              l10n.revenue,
              _stats['revenue']?.toString() ?? '',
              _stats['revenue_change']?.toString() ?? '',
              Icons.attach_money,
              Colors.green,
            ),
            _MetricData(
              l10n.reservations,
              '${_stats['reservations'] ?? 0}',
              _stats['reservations_change']?.toString() ?? '',
              Icons.restaurant_outlined,
              Colors.blue,
            ),
            _MetricData(
              l10n.averageRating,
              _stats['avg_rating']?.toString() ?? '',
              _stats['rating_change']?.toString() ?? '',
              Icons.star_outline,
              Colors.orange,
            ),
            _MetricData(
              l10n.tableTurnover,
              _stats['table_turnover']?.toString() ?? '',
              _stats['turnover_change']?.toString() ?? '',
              Icons.loop_outlined,
              Colors.purple,
            ),
          ];

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.4,
      children: cards.map((d) => _buildMetricCard(d)).toList(),
    );
  }

  Widget _buildMetricCard(_MetricData data) {
    final isPositive = data.change.startsWith('+');
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 6),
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
                  color: data.color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(data.icon, color: data.color, size: 18),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: isPositive
                      ? Colors.green.withOpacity(0.1)
                      : Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  data.change,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isPositive ? Colors.green[700] : Colors.red[700],
                  ),
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                data.value,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                data.label,
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Performance Section ───────────────────────────────────
  Widget _buildPerformanceSection(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 6),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.performanceDetails,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 16),
          _buildDetailRow(
            Icons.people_outline,
            l10n.newGuests,
            '${_stats['new_guests'] ?? 0}',
            Colors.blue,
          ),
          const Divider(height: 20),
          _buildDetailRow(
            Icons.cancel_outlined,
            l10n.cancellations,
            '${_stats['cancellations'] ?? 0}',
            Colors.red,
          ),
          const Divider(height: 20),
          _buildDetailRow(
            isHotel ? Icons.nights_stay_outlined : Icons.group_outlined,
            isHotel ? l10n.avgStayDuration : l10n.avgPartySize,
            '${isHotel ? _stats['avg_stay'] : _stats['avg_party']}',
            Colors.purple,
          ),
          const Divider(height: 20),
          _buildDetailRow(
            isHotel ? Icons.king_bed_outlined : Icons.restaurant_menu_outlined,
            isHotel ? l10n.topRoomType : l10n.topItemOrdered,
            '${isHotel ? _stats['top_room'] : _stats['top_dish']}',
            Colors.deepOrangeAccent,
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(
    IconData icon,
    String label,
    String value,
    Color color,
  ) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 14, color: Colors.black87),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  // ── Recent Activity ───────────────────────────────────────
  Widget _buildRecentActivity(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.recentActivity,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 6),
            ],
          ),
          child: Column(
            children: _recentActivity.asMap().entries.map((e) {
              final item = e.value;
              final isLast = e.key == _recentActivity.length - 1;
              return Column(
                children: [
                  ListTile(
                    leading: CircleAvatar(
                      backgroundColor: (item['color'] as Color).withOpacity(
                        0.1,
                      ),
                      child: Icon(
                        item['icon'] as IconData,
                        color: item['color'] as Color,
                        size: 18,
                      ),
                    ),
                    title: Text(
                      item['title']?.toString() ?? '',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    subtitle: Text(
                      item['subtitle']?.toString() ?? '',
                      style: const TextStyle(fontSize: 12),
                    ),
                    trailing: Text(
                      item['time']?.toString() ?? '',
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                  ),
                  if (!isLast)
                    Divider(height: 0, indent: 70, color: Colors.grey[100]),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _MetricData {
  final String label, value, change;
  final IconData icon;
  final Color color;
  const _MetricData(this.label, this.value, this.change, this.icon, this.color);
}
