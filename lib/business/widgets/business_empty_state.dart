// ══════════════════════════════════════════════════════════════════════════════
//  business_empty_state.dart
//  Travel Guide App — Business Side › Widgets
//
//  Generic empty-state widget used across all business dashboard pages
//  (bookings list empty, no promotions, no reviews, etc.).
//
//  Usage:
//    BusinessEmptyState(
//      icon: Icons.bookmark_outline_rounded,
//      title: 'No Bookings Yet',
//      subtitle: 'When guests book your venue, they will appear here.',
//      actionLabel: 'Create Manual Booking',   // optional
//      onAction: () { ... },                   // optional
//    )
// ══════════════════════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';

// ── Preset contexts ───────────────────────────────────────────────────────────

enum EmptyStateContext {
  bookings,
  promotions,
  reviews,
  search,
  error,
  noInternet,
  generic,
}

// ── BusinessEmptyState ────────────────────────────────────────────────────────

class BusinessEmptyState extends StatelessWidget {
  // ── Custom mode ─────────────────────────────────────────────────────────────
  final IconData? icon;
  final String? title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  // ── Preset mode — supply [context] to use built-in copy & icons ────────────
  final EmptyStateContext? preset;

  // ── Layout ──────────────────────────────────────────────────────────────────
  /// When true the widget expands to fill its parent (for use inside
  /// Expanded / SliverFillRemaining). When false it is intrinsic-sized.
  final bool expand;

  const BusinessEmptyState({
    super.key,
    this.icon,
    this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
    this.preset,
    this.expand = true,
  }) : assert(
         icon != null || preset != null,
         'Provide either [icon] + [title] or a [preset].',
       );

  // ── Resolve content ────────────────────────────────────────────────────────

  _EmptyContent get _content {
    if (preset != null && icon == null) {
      return _EmptyContent.fromPreset(preset!);
    }
    return _EmptyContent(
      icon: icon!,
      title: title ?? 'Nothing here',
      subtitle: subtitle ?? '',
      accentColor: const Color(0xFF1A2340),
    );
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final content = _content;
    final body = _Body(
      content: content,
      actionLabel: actionLabel,
      onAction: onAction,
    );

    return expand ? Center(child: body) : body;
  }
}

// ── Internal body ─────────────────────────────────────────────────────────────

class _Body extends StatelessWidget {
  final _EmptyContent content;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _Body({required this.content, this.actionLabel, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Illustration container ─────────────────────────────────────
          _IllustrationBox(icon: content.icon, accent: content.accentColor),

          const SizedBox(height: 20),

          // ── Title ──────────────────────────────────────────────────────
          Text(
            content.title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF1A2340),
              fontSize: 17,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.1,
            ),
          ),

          const SizedBox(height: 8),

          // ── Subtitle ───────────────────────────────────────────────────
          if (content.subtitle.isNotEmpty)
            Text(
              content.subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF8A8F9E),
                fontSize: 13.5,
                height: 1.5,
              ),
            ),

          // ── Action button ──────────────────────────────────────────────
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 24),
            _ActionButton(label: actionLabel!, onTap: onAction!),
          ],
        ],
      ),
    );
  }
}

// ── Illustration box ──────────────────────────────────────────────────────────

class _IllustrationBox extends StatelessWidget {
  final IconData icon;
  final Color accent;

  const _IllustrationBox({required this.icon, required this.accent});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Outer soft ring
        Container(
          width: 96,
          height: 96,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: accent.withOpacity(0.06),
          ),
        ),
        // Inner filled circle
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: accent.withOpacity(0.10),
          ),
          child: Icon(icon, size: 34, color: accent.withOpacity(0.7)),
        ),
      ],
    );
  }
}

// ── Action button ─────────────────────────────────────────────────────────────

class _ActionButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _ActionButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 13),
        decoration: BoxDecoration(
          color: const Color(0xFF1A2340),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1A2340).withOpacity(0.25),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.2,
          ),
        ),
      ),
    );
  }
}

// ── Preset content registry ───────────────────────────────────────────────────

class _EmptyContent {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color accentColor;

  const _EmptyContent({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accentColor,
  });

  factory _EmptyContent.fromPreset(EmptyStateContext preset) {
    switch (preset) {
      case EmptyStateContext.bookings:
        return const _EmptyContent(
          icon: Icons.bookmark_outline_rounded,
          title: 'No Bookings Yet',
          subtitle:
              'When guests book your venue,\ntheir reservations will appear here.',
          accentColor: Color(0xFF1A2340),
        );

      case EmptyStateContext.promotions:
        return const _EmptyContent(
          icon: Icons.local_offer_outlined,
          title: 'No Promotions',
          subtitle:
              'Create your first deal or special offer\nto attract more guests.',
          accentColor: Color(0xFFD4A853),
        );

      case EmptyStateContext.reviews:
        return const _EmptyContent(
          icon: Icons.star_border_rounded,
          title: 'No Reviews Yet',
          subtitle:
              'Reviews from your guests will show up here\nonce they complete a visit.',
          accentColor: Color(0xFFFFB020),
        );

      case EmptyStateContext.search:
        return const _EmptyContent(
          icon: Icons.search_off_rounded,
          title: 'No Results Found',
          subtitle:
              'Try adjusting your search term\nor changing the active filter.',
          accentColor: Color(0xFF8A8F9E),
        );

      case EmptyStateContext.error:
        return const _EmptyContent(
          icon: Icons.cloud_off_rounded,
          title: 'Something Went Wrong',
          subtitle: 'We could not load your data.\nPlease try again.',
          accentColor: Color(0xFFB02020),
        );

      case EmptyStateContext.noInternet:
        return const _EmptyContent(
          icon: Icons.wifi_off_rounded,
          title: 'No Internet Connection',
          subtitle: 'Check your network settings\nand try again.',
          accentColor: Color(0xFF5A5A5A),
        );

      case EmptyStateContext.generic:
        return const _EmptyContent(
          icon: Icons.inbox_outlined,
          title: 'Nothing Here Yet',
          subtitle: 'Content will appear here once available.',
          accentColor: Color(0xFF1A2340),
        );
    }
  }
}
