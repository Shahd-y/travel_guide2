// ══════════════════════════════════════════════════════════════════════════════
//  business_stat_card.dart
//  Travel Guide App — Business Side › Widgets
//
//  A reusable summary card displayed in the dashboard header row.
//  Shows one KPI (e.g. "Today's Bookings", "Revenue", "Pending").
//
//  Usage:
//    BusinessStatCard(
//      label: 'Revenue',
//      value: 'AED 4,820',
//      icon: Icons.attach_money_rounded,
//      accent: Color(0xFF6DD5A0),
//      change: '+12.4%',          // optional — shows trend badge
//      changeIsPositive: true,    // controls badge colour
//    )
// ══════════════════════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';

// ── BusinessStatCard ──────────────────────────────────────────────────────────

class BusinessStatCard extends StatelessWidget {
  /// Short label below the value, e.g. "Today's Bookings".
  final String label;

  /// Primary value displayed large, e.g. "48" or "AED 4,820".
  final String value;

  /// Leading icon rendered in [accent] colour.
  final IconData icon;

  /// Tint applied to the icon and the optional trend badge.
  final Color accent;

  /// Optional trend string, e.g. "+12.4%" or "−3 vs yesterday".
  /// When null the badge row is omitted.
  final String? change;

  /// Controls whether the change badge uses green (true) or red (false).
  /// Ignored when [change] is null.
  final bool changeIsPositive;

  /// When true the card uses a slightly elevated opaque style (light bg).
  /// When false (default) it uses a semi-transparent dark style for
  /// placement on the deep-navy header.
  final bool lightMode;

  const BusinessStatCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.accent,
    this.change,
    this.changeIsPositive = true,
    this.lightMode = false,
  });

  // ── colours ────────────────────────────────────────────────────────────────

  Color get _cardBg =>
      lightMode ? Colors.white : Colors.white.withOpacity(0.08);

  Color get _borderColor => lightMode
      ? const Color(0xFFEBE9E3)
      : Colors.white.withOpacity(0.12);

  Color get _valueColor => lightMode ? const Color(0xFF1A2340) : Colors.white;

  Color get _labelColor => lightMode
      ? const Color(0xFF8A8F9E)
      : Colors.white.withOpacity(0.55);

  Color get _changeBg => changeIsPositive
      ? (lightMode
            ? const Color(0xFFEAF5EE)
            : Colors.white.withOpacity(0.12))
      : (lightMode
            ? const Color(0xFFFFEDED)
            : Colors.white.withOpacity(0.12));

  Color get _changeFg => changeIsPositive
      ? (lightMode ? const Color(0xFF1E7D45) : const Color(0xFF6DD5A0))
      : (lightMode ? const Color(0xFFB02020) : const Color(0xFFFF8A80));

  // ── build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _borderColor),
        boxShadow: lightMode
            ? [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Icon ────────────────────────────────────────────────────────
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: accent.withOpacity(lightMode ? 0.12 : 0.18),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, color: accent, size: 17),
          ),

          const SizedBox(height: 10),

          // ── Value ────────────────────────────────────────────────────────
          Text(
            value,
            style: TextStyle(
              color: _valueColor,
              fontSize: 20,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
              height: 1,
            ),
          ),

          const SizedBox(height: 4),

          // ── Label ────────────────────────────────────────────────────────
          Text(
            label,
            style: TextStyle(
              color: _labelColor,
              fontSize: 10.5,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.1,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),

          // ── Change badge (optional) ───────────────────────────────────────
          if (change != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                color: _changeBg,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    changeIsPositive
                        ? Icons.arrow_upward_rounded
                        : Icons.arrow_downward_rounded,
                    color: _changeFg,
                    size: 10,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    change!,
                    style: TextStyle(
                      color: _changeFg,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.2,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ── BusinessStatCardRow ───────────────────────────────────────────────────────
//
// Convenience widget that renders a horizontal row of [BusinessStatCard]s
// with equal widths and a fixed gap.
//
// Usage:
//   BusinessStatCardRow(
//     cards: [
//       BusinessStatCardData(...),
//       BusinessStatCardData(...),
//       BusinessStatCardData(...),
//     ],
//   )

class BusinessStatCardData {
  final String label;
  final String value;
  final IconData icon;
  final Color accent;
  final String? change;
  final bool changeIsPositive;

  const BusinessStatCardData({
    required this.label,
    required this.value,
    required this.icon,
    required this.accent,
    this.change,
    this.changeIsPositive = true,
  });
}

class BusinessStatCardRow extends StatelessWidget {
  final List<BusinessStatCardData> cards;
  final bool lightMode;
  final double gap;

  const BusinessStatCardRow({
    super.key,
    required this.cards,
    this.lightMode = false,
    this.gap = 10,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (int i = 0; i < cards.length; i++) ...[
          Expanded(
            child: BusinessStatCard(
              label: cards[i].label,
              value: cards[i].value,
              icon: cards[i].icon,
              accent: cards[i].accent,
              change: cards[i].change,
              changeIsPositive: cards[i].changeIsPositive,
              lightMode: lightMode,
            ),
          ),
          if (i < cards.length - 1) SizedBox(width: gap),
        ],
      ],
    );
  }
}
