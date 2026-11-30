import 'package:flutter/foundation.dart';

// ══════════════════════════════════════════════════════════════════════════════
//  analytics_provider.dart
//  Travel Guide App — Business Side
//  Usage: ChangeNotifierProvider<AnalyticsProvider>(create: (_) => AnalyticsProvider())
// ══════════════════════════════════════════════════════════════════════════════

// ── Data models ───────────────────────────────────────────────────────────────

class AnalyticsSummary {
  final int totalBookings;
  final int confirmedBookings;
  final int cancelledBookings;
  final double revenue;
  final double averageRating;
  final int totalReviews;
  final int profileViews;
  final int wishlistSaves;

  const AnalyticsSummary({
    required this.totalBookings,
    required this.confirmedBookings,
    required this.cancelledBookings,
    required this.revenue,
    required this.averageRating,
    required this.totalReviews,
    required this.profileViews,
    required this.wishlistSaves,
  });

  double get cancellationRate =>
      totalBookings == 0 ? 0 : cancelledBookings / totalBookings;

  double get confirmationRate =>
      totalBookings == 0 ? 0 : confirmedBookings / totalBookings;
}

class ChartDataPoint {
  final String label; // e.g. "Mon", "Jan", "Week 1"
  final double value;
  final DateTime? date;

  const ChartDataPoint({
    required this.label,
    required this.value,
    this.date,
  });
}

class RatingDistribution {
  final int fiveStar;
  final int fourStar;
  final int threeStar;
  final int twoStar;
  final int oneStar;

  const RatingDistribution({
    required this.fiveStar,
    required this.fourStar,
    required this.threeStar,
    required this.twoStar,
    required this.oneStar,
  });

  int get total => fiveStar + fourStar + threeStar + twoStar + oneStar;

  double percentOf(int star) {
    if (total == 0) return 0;
    switch (star) {
      case 5:
        return fiveStar / total;
      case 4:
        return fourStar / total;
      case 3:
        return threeStar / total;
      case 2:
        return twoStar / total;
      case 1:
        return oneStar / total;
      default:
        return 0;
    }
  }
}

class TopItem {
  final String name;
  final int count;
  final double revenue;

  const TopItem({
    required this.name,
    required this.count,
    required this.revenue,
  });
}

enum AnalyticsPeriod { week, month, quarter, year }

// ── Provider ──────────────────────────────────────────────────────────────────

class AnalyticsProvider extends ChangeNotifier {
  // ── State ──────────────────────────────────────────────────────────────────
  AnalyticsPeriod _period = AnalyticsPeriod.month;
  bool _isLoading = false;
  String? _error;

  AnalyticsSummary? _summary;
  List<ChartDataPoint> _bookingTrend = [];
  List<ChartDataPoint> _revenueTrend = [];
  List<ChartDataPoint> _viewsTrend = [];
  RatingDistribution? _ratingDistribution;
  List<TopItem> _topItems = [];

  // Compare period (previous period)
  AnalyticsSummary? _previousSummary;

  // ── Getters ────────────────────────────────────────────────────────────────
  AnalyticsPeriod get period => _period;
  bool get isLoading => _isLoading;
  String? get error => _error;
  AnalyticsSummary? get summary => _summary;
  AnalyticsSummary? get previousSummary => _previousSummary;
  List<ChartDataPoint> get bookingTrend => _bookingTrend;
  List<ChartDataPoint> get revenueTrend => _revenueTrend;
  List<ChartDataPoint> get viewsTrend => _viewsTrend;
  RatingDistribution? get ratingDistribution => _ratingDistribution;
  List<TopItem> get topItems => _topItems;

  // Delta helpers (vs previous period)
  double? get bookingsDelta => _delta(
      _summary?.totalBookings.toDouble(),
      _previousSummary?.totalBookings.toDouble());

  double? get revenueDelta =>
      _delta(_summary?.revenue, _previousSummary?.revenue);

  double? get ratingDelta =>
      _delta(_summary?.averageRating, _previousSummary?.averageRating);

  double? get viewsDelta => _delta(
      _summary?.profileViews.toDouble(),
      _previousSummary?.profileViews.toDouble());

  double? _delta(double? current, double? previous) {
    if (current == null || previous == null || previous == 0) return null;
    return ((current - previous) / previous) * 100;
  }

  String get periodLabel {
    switch (_period) {
      case AnalyticsPeriod.week:
        return 'This Week';
      case AnalyticsPeriod.month:
        return 'This Month';
      case AnalyticsPeriod.quarter:
        return 'This Quarter';
      case AnalyticsPeriod.year:
        return 'This Year';
    }
  }

  // ── Public actions ─────────────────────────────────────────────────────────

  Future<void> initialize() async {
    await loadAnalytics();
  }

  void setPeriod(AnalyticsPeriod period) {
    if (_period == period) return;
    _period = period;
    notifyListeners();
    loadAnalytics();
  }

  Future<void> loadAnalytics() async {
    _setLoading(true);
    _error = null;
    try {
      // Simulate network delay — replace with real API call
      await Future.delayed(const Duration(milliseconds: 800));
      _loadMockData();
    } catch (e) {
      _error = 'Failed to load analytics. Please try again.';
      debugPrint('[AnalyticsProvider] Error: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> refresh() => loadAnalytics();

  // ── Mock data (replace with API layer) ────────────────────────────────────
  void _loadMockData() {
    switch (_period) {
      case AnalyticsPeriod.week:
        _summary = const AnalyticsSummary(
          totalBookings: 28,
          confirmedBookings: 24,
          cancelledBookings: 4,
          revenue: 3240.0,
          averageRating: 4.7,
          totalReviews: 9,
          profileViews: 412,
          wishlistSaves: 34,
        );
        _previousSummary = const AnalyticsSummary(
          totalBookings: 22,
          confirmedBookings: 19,
          cancelledBookings: 3,
          revenue: 2680.0,
          averageRating: 4.6,
          totalReviews: 7,
          profileViews: 360,
          wishlistSaves: 28,
        );
        _bookingTrend = _weeklyPoints(
            [2, 5, 3, 6, 4, 5, 3], ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']);
        _revenueTrend = _weeklyPoints(
            [210, 680, 390, 760, 520, 440, 240],
            ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']);
        _viewsTrend = _weeklyPoints(
            [48, 72, 55, 81, 66, 58, 32],
            ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']);
        break;

      case AnalyticsPeriod.month:
        _summary = const AnalyticsSummary(
          totalBookings: 124,
          confirmedBookings: 108,
          cancelledBookings: 16,
          revenue: 14820.0,
          averageRating: 4.6,
          totalReviews: 41,
          profileViews: 1920,
          wishlistSaves: 156,
        );
        _previousSummary = const AnalyticsSummary(
          totalBookings: 103,
          confirmedBookings: 88,
          cancelledBookings: 15,
          revenue: 11900.0,
          averageRating: 4.5,
          totalReviews: 33,
          profileViews: 1540,
          wishlistSaves: 121,
        );
        _bookingTrend = _weeklyPoints(
            [28, 34, 30, 32],
            ['Week 1', 'Week 2', 'Week 3', 'Week 4']);
        _revenueTrend = _weeklyPoints(
            [3200, 4100, 3600, 3920],
            ['Week 1', 'Week 2', 'Week 3', 'Week 4']);
        _viewsTrend = _weeklyPoints(
            [420, 520, 460, 520],
            ['Week 1', 'Week 2', 'Week 3', 'Week 4']);
        break;

      case AnalyticsPeriod.quarter:
        _summary = const AnalyticsSummary(
          totalBookings: 360,
          confirmedBookings: 318,
          cancelledBookings: 42,
          revenue: 43200.0,
          averageRating: 4.65,
          totalReviews: 118,
          profileViews: 5800,
          wishlistSaves: 480,
        );
        _previousSummary = const AnalyticsSummary(
          totalBookings: 310,
          confirmedBookings: 270,
          cancelledBookings: 40,
          revenue: 37500.0,
          averageRating: 4.5,
          totalReviews: 98,
          profileViews: 4800,
          wishlistSaves: 390,
        );
        _bookingTrend = _weeklyPoints(
            [110, 130, 120],
            ['Month 1', 'Month 2', 'Month 3']);
        _revenueTrend = _weeklyPoints(
            [13200, 15800, 14200],
            ['Month 1', 'Month 2', 'Month 3']);
        _viewsTrend = _weeklyPoints(
            [1800, 2100, 1900],
            ['Month 1', 'Month 2', 'Month 3']);
        break;

      case AnalyticsPeriod.year:
        _summary = const AnalyticsSummary(
          totalBookings: 1420,
          confirmedBookings: 1250,
          cancelledBookings: 170,
          revenue: 176000.0,
          averageRating: 4.62,
          totalReviews: 460,
          profileViews: 23500,
          wishlistSaves: 1920,
        );
        _previousSummary = const AnalyticsSummary(
          totalBookings: 1180,
          confirmedBookings: 1010,
          cancelledBookings: 170,
          revenue: 142000.0,
          averageRating: 4.48,
          totalReviews: 380,
          profileViews: 18000,
          wishlistSaves: 1420,
        );
        _bookingTrend = _weeklyPoints(
            [95, 102, 88, 130, 148, 140, 125, 110, 118, 126, 118, 120],
            ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
             'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec']);
        _revenueTrend = _weeklyPoints(
            [11800, 12600, 10900, 16200, 18400, 17500,
             15600, 13700, 14700, 15700, 14700, 14200],
            ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
             'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec']);
        _viewsTrend = _weeklyPoints(
            [1600, 1750, 1500, 2200, 2500, 2380,
             2100, 1900, 2000, 2100, 2000, 1950],
            ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
             'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec']);
        break;
    }

    _ratingDistribution = const RatingDistribution(
      fiveStar: 62,
      fourStar: 24,
      threeStar: 8,
      twoStar: 4,
      oneStar: 2,
    );

    _topItems = [
      const TopItem(name: 'Chef\'s Tasting Menu', count: 48, revenue: 5760),
      const TopItem(name: 'Deluxe Suite (2 nights)', count: 32, revenue: 9600),
      const TopItem(name: 'Sunset Terrace Table', count: 27, revenue: 2700),
      const TopItem(name: 'Business Lunch Set', count: 22, revenue: 1540),
      const TopItem(name: 'Family Room Package', count: 19, revenue: 4560),
    ];

    notifyListeners();
  }

  List<ChartDataPoint> _weeklyPoints(List<double> values, List<String> labels) {
    assert(values.length == labels.length);
    return List.generate(
      values.length,
      (i) => ChartDataPoint(label: labels[i], value: values[i]),
    );
  }

  // ── Internal helpers ───────────────────────────────────────────────────────
  void _setLoading(bool v) {
    _isLoading = v;
    notifyListeners();
  }
}