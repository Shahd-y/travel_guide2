// ══════════════════════════════════════════════════════════════════════════════
//  analytics_model.dart
//  Travel Guide App — Business Side
// ══════════════════════════════════════════════════════════════════════════════

// ── Enums ─────────────────────────────────────────────────────────────────────

enum AnalyticsPeriod { week, month, quarter, year }

enum TrendDirection { up, down, stable }

// ── Chart / Series ─────────────────────────────────────────────────────────────

class ChartPoint {
  final String label;
  final double value;
  final DateTime? date;

  const ChartPoint({
    required this.label,
    required this.value,
    this.date,
  });

  @override
  String toString() => 'ChartPoint($label: $value)';
}

class ChartSeries {
  final String name;
  final List<ChartPoint> points;
  final String? colorHex;

  const ChartSeries({
    required this.name,
    required this.points,
    this.colorHex,
  });

  double get maxValue =>
      points.isEmpty ? 0 : points.map((p) => p.value).reduce((a, b) => a > b ? a : b);

  double get total => points.fold(0, (sum, p) => sum + p.value);
  double get average => points.isEmpty ? 0 : total / points.length;
}

// ── Rating distribution ────────────────────────────────────────────────────────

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
      case 5: return fiveStar / total;
      case 4: return fourStar / total;
      case 3: return threeStar / total;
      case 2: return twoStar / total;
      case 1: return oneStar / total;
      default: return 0;
    }
  }

  int countOf(int star) {
    switch (star) {
      case 5: return fiveStar;
      case 4: return fourStar;
      case 3: return threeStar;
      case 2: return twoStar;
      case 1: return oneStar;
      default: return 0;
    }
  }

  factory RatingDistribution.fromJson(Map<String, dynamic> json) {
    return RatingDistribution(
      fiveStar: json['five_star'] as int? ?? 0,
      fourStar: json['four_star'] as int? ?? 0,
      threeStar: json['three_star'] as int? ?? 0,
      twoStar: json['two_star'] as int? ?? 0,
      oneStar: json['one_star'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'five_star': fiveStar,
    'four_star': fourStar,
    'three_star': threeStar,
    'two_star': twoStar,
    'one_star': oneStar,
  };
}

// ── Top performing item ────────────────────────────────────────────────────────

class TopPerformer {
  final String id;
  final String name;
  final String? category;
  final int bookingCount;
  final double revenue;
  final double rating;

  const TopPerformer({
    required this.id,
    required this.name,
    this.category,
    required this.bookingCount,
    required this.revenue,
    required this.rating,
  });

  factory TopPerformer.fromJson(Map<String, dynamic> json) {
    return TopPerformer(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String?,
      bookingCount: json['booking_count'] as int? ?? 0,
      revenue: (json['revenue'] as num?)?.toDouble() ?? 0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'category': category,
    'booking_count': bookingCount,
    'revenue': revenue,
    'rating': rating,
  };
}

// ── Metric card ────────────────────────────────────────────────────────────────

class MetricCard {
  final String key;
  final String label;
  final double value;
  final double? previousValue;
  final String unit; // '', '%', 'AED', '★'
  final String iconName;
  final String colorHex;

  const MetricCard({
    required this.key,
    required this.label,
    required this.value,
    this.previousValue,
    required this.unit,
    required this.iconName,
    required this.colorHex,
  });

  double? get deltaPercent {
    if (previousValue == null || previousValue == 0) return null;
    return ((value - previousValue!) / previousValue!) * 100;
  }

  TrendDirection get trend {
    final d = deltaPercent;
    if (d == null) return TrendDirection.stable;
    if (d > 0.5) return TrendDirection.up;
    if (d < -0.5) return TrendDirection.down;
    return TrendDirection.stable;
  }

  String get formattedValue {
    if (unit == 'AED') {
      if (value >= 1000000) return 'AED ${(value / 1000000).toStringAsFixed(1)}M';
      if (value >= 1000) return 'AED ${(value / 1000).toStringAsFixed(1)}K';
      return 'AED ${value.toStringAsFixed(0)}';
    }
    if (unit == '%') return '${value.toStringAsFixed(1)}%';
    if (unit == '★') return value.toStringAsFixed(1);
    return value.toStringAsFixed(0);
  }
}

// ── Analytics summary ──────────────────────────────────────────────────────────

class AnalyticsSummary {
  final String businessId;
  final AnalyticsPeriod period;
  final DateTime generatedAt;

  // Core metrics
  final int totalBookings;
  final int confirmedBookings;
  final int cancelledBookings;
  final int completedBookings;
  final double revenue;
  final double averageRating;
  final int totalReviews;
  final int profileViews;
  final int wishlistSaves;
  final int newCustomers;
  final int returningCustomers;

  // Previous period (for delta calculation)
  final int? prevTotalBookings;
  final double? prevRevenue;
  final double? prevAverageRating;
  final int? prevProfileViews;

  // Series
  final ChartSeries bookingTrend;
  final ChartSeries revenueTrend;
  final ChartSeries viewsTrend;
  final RatingDistribution ratingDistribution;
  final List<TopPerformer> topPerformers;

  const AnalyticsSummary({
    required this.businessId,
    required this.period,
    required this.generatedAt,
    required this.totalBookings,
    required this.confirmedBookings,
    required this.cancelledBookings,
    required this.completedBookings,
    required this.revenue,
    required this.averageRating,
    required this.totalReviews,
    required this.profileViews,
    required this.wishlistSaves,
    required this.newCustomers,
    required this.returningCustomers,
    this.prevTotalBookings,
    this.prevRevenue,
    this.prevAverageRating,
    this.prevProfileViews,
    required this.bookingTrend,
    required this.revenueTrend,
    required this.viewsTrend,
    required this.ratingDistribution,
    required this.topPerformers,
  });

  double get cancellationRate =>
      totalBookings == 0 ? 0 : cancelledBookings / totalBookings;

  double get occupancyRate =>
      totalBookings == 0 ? 0 : confirmedBookings / totalBookings;

  double? get bookingsDelta => _delta(
      totalBookings.toDouble(), prevTotalBookings?.toDouble());

  double? get revenueDelta => _delta(revenue, prevRevenue);
  double? get ratingDelta => _delta(averageRating, prevAverageRating);
  double? get viewsDelta => _delta(profileViews.toDouble(), prevProfileViews?.toDouble());

  double? _delta(double current, double? previous) {
    if (previous == null || previous == 0) return null;
    return ((current - previous) / previous) * 100;
  }

  List<MetricCard> get metricCards => [
    MetricCard(
      key: 'bookings',
      label: 'Total Bookings',
      value: totalBookings.toDouble(),
      previousValue: prevTotalBookings?.toDouble(),
      unit: '',
      iconName: 'calendar_today_rounded',
      colorHex: '#4A9EFF',
    ),
    MetricCard(
      key: 'revenue',
      label: 'Revenue',
      value: revenue,
      previousValue: prevRevenue,
      unit: 'AED',
      iconName: 'payments_rounded',
      colorHex: '#E8A020',
    ),
    MetricCard(
      key: 'rating',
      label: 'Avg Rating',
      value: averageRating,
      previousValue: prevAverageRating,
      unit: '★',
      iconName: 'star_rounded',
      colorHex: '#FFD166',
    ),
    MetricCard(
      key: 'views',
      label: 'Profile Views',
      value: profileViews.toDouble(),
      previousValue: prevProfileViews?.toDouble(),
      unit: '',
      iconName: 'visibility_rounded',
      colorHex: '#06D6A0',
    ),
  ];

  factory AnalyticsSummary.fromJson(Map<String, dynamic> json) {
    return AnalyticsSummary(
      businessId: json['business_id'] as String,
      period: AnalyticsPeriod.values.firstWhere(
          (e) => e.name == json['period'], orElse: () => AnalyticsPeriod.month),
      generatedAt: DateTime.parse(json['generated_at'] as String),
      totalBookings: json['total_bookings'] as int? ?? 0,
      confirmedBookings: json['confirmed_bookings'] as int? ?? 0,
      cancelledBookings: json['cancelled_bookings'] as int? ?? 0,
      completedBookings: json['completed_bookings'] as int? ?? 0,
      revenue: (json['revenue'] as num?)?.toDouble() ?? 0,
      averageRating: (json['average_rating'] as num?)?.toDouble() ?? 0,
      totalReviews: json['total_reviews'] as int? ?? 0,
      profileViews: json['profile_views'] as int? ?? 0,
      wishlistSaves: json['wishlist_saves'] as int? ?? 0,
      newCustomers: json['new_customers'] as int? ?? 0,
      returningCustomers: json['returning_customers'] as int? ?? 0,
      prevTotalBookings: json['prev_total_bookings'] as int?,
      prevRevenue: (json['prev_revenue'] as num?)?.toDouble(),
      prevAverageRating: (json['prev_average_rating'] as num?)?.toDouble(),
      prevProfileViews: json['prev_profile_views'] as int?,
      bookingTrend: ChartSeries(
        name: 'Bookings',
        points: (json['booking_trend'] as List<dynamic>? ?? [])
            .map((e) => ChartPoint(
                  label: e['label'] as String,
                  value: (e['value'] as num).toDouble(),
                ))
            .toList(),
      ),
      revenueTrend: ChartSeries(
        name: 'Revenue',
        points: (json['revenue_trend'] as List<dynamic>? ?? [])
            .map((e) => ChartPoint(
                  label: e['label'] as String,
                  value: (e['value'] as num).toDouble(),
                ))
            .toList(),
      ),
      viewsTrend: ChartSeries(
        name: 'Views',
        points: (json['views_trend'] as List<dynamic>? ?? [])
            .map((e) => ChartPoint(
                  label: e['label'] as String,
                  value: (e['value'] as num).toDouble(),
                ))
            .toList(),
      ),
      ratingDistribution: RatingDistribution.fromJson(
          json['rating_distribution'] as Map<String, dynamic>? ?? {}),
      topPerformers: (json['top_performers'] as List<dynamic>? ?? [])
          .map((e) => TopPerformer.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}