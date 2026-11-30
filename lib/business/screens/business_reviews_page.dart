// ============================================================
// business_reviews_page.dart — صفحة المراجعات والردود (معدّلة)
// الآن تقرأ من ReviewsProvider المشترك فتظهر تعليقات المستخدمين فوراً
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:travel_guide/l10n/generated/app_localizations.dart';

import '../../providers/reviews_provider.dart';
import '../dashboard/business_main.dart';

class BusinessReviewsPage extends StatefulWidget {
  final BusinessManager manager;

  // ✅ placeId: معرّف الفندق أو المطعم الذي يريد المالك رؤية تعليقاته
  final String placeId;

  const BusinessReviewsPage({
    super.key,
    required this.manager,
    required this.placeId,
  });

  @override
  State<BusinessReviewsPage> createState() => _BusinessReviewsPageState();
}

class _BusinessReviewsPageState extends State<BusinessReviewsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ReviewsProvider>().fetchBusinessReviews(
        businessProfileId: widget.manager.profileId.isNotEmpty 
            ? widget.manager.profileId 
            : widget.manager.id,
      );
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // ── Reply Dialog ──────────────────────────────────────────

  void _showReplyDialog(Map<String, dynamic> review) {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 20,
          right: 20,
          top: 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              l10n.replyTo(review['guestName']),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            // Original review preview
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F6FA),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Row(
                    children: List.generate(
                      5,
                      (i) => Icon(
                        i < (review['rating'] as int)
                            ? Icons.star
                            : Icons.star_border,
                        color: Colors.amber,
                        size: 14,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      review['comment'],
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              maxLines: 4,
              autofocus: true,
              decoration: InputDecoration(
                hintText: l10n.writeProfessionalReply,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: Colors.deepOrangeAccent,
                    width: 1.5,
                  ),
                ),
                filled: true,
                fillColor: const Color(0xFFF5F6FA),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  if (controller.text.trim().isEmpty) return;

                  // ✅ الرد يُحفظ في ReviewsProvider → يظهر للمستخدم في صفحة التفاصيل
                  final success = await context
                      .read<ReviewsProvider>()
                      .replyToBusinessReview(
                        businessProfileId: widget.manager.profileId.isNotEmpty
                            ? widget.manager.profileId
                            : widget.manager.id,
                        reviewId: review['id'].toString(),
                        reply: controller.text.trim(),
                        fallbackPlaceId:
                            review['placeId']?.toString() ?? widget.placeId,
                        fallbackPlaceType:
                            review['placeType']?.toString() ??
                            widget.manager.businessType,
                      );

                  if (!mounted) return;
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        success
                            ? l10n.replyPostedSuccessfully
                            : context
                                      .read<ReviewsProvider>()
                                      .businessReviewError ??
                                  l10n.tryAgain,
                      ),
                      backgroundColor: success
                          ? Colors.green
                          : Colors.redAccent,
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepOrangeAccent,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  l10n.postReply,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // ── Edit Reply Dialog ─────────────────────────────────────

  void _editReply(Map<String, dynamic> review) {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController(text: review['reply'] as String?);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 20,
          right: 20,
          top: 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              l10n.updateReply,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              maxLines: 4,
              autofocus: true,
              decoration: InputDecoration(
                hintText: l10n.writeProfessionalReply,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: Colors.deepOrangeAccent,
                    width: 1.5,
                  ),
                ),
                filled: true,
                fillColor: const Color(0xFFF5F6FA),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  if (controller.text.trim().isEmpty) return;

                  // ✅ تعديل الرد عبر ReviewsProvider
                  final success = await context
                      .read<ReviewsProvider>()
                      .replyToBusinessReview(
                        businessProfileId: widget.manager.profileId.isNotEmpty
                            ? widget.manager.profileId
                            : widget.manager.id,
                        reviewId: review['id'].toString(),
                        reply: controller.text.trim(),
                        fallbackPlaceId:
                            review['placeId']?.toString() ?? widget.placeId,
                        fallbackPlaceType:
                            review['placeType']?.toString() ??
                            widget.manager.businessType,
                      );

                  if (!mounted) return;
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        success
                            ? l10n.replyUpdatedSuccessfully
                            : context
                                      .read<ReviewsProvider>()
                                      .businessReviewError ??
                                  l10n.tryAgain,
                      ),
                      backgroundColor: success
                          ? Colors.green
                          : Colors.redAccent,
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepOrangeAccent,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  l10n.updateReply,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // ── Build ─────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // ✅ Consumer يستمع لأي تغيير في ReviewsProvider تلقائياً
    return Consumer<ReviewsProvider>(
      builder: (context, reviewsProvider, _) {
        final allReviews = reviewsProvider.businessReviews;
        final isLoading = reviewsProvider.isLoadingBusinessReviews;
        final error = reviewsProvider.businessReviewError;
        final unreplied = allReviews.where((r) {
          final reply = r['reply']?.toString() ?? '';
          return reply.isEmpty;
        }).toList();
        final replied = allReviews.where((r) {
          final reply = r['reply']?.toString() ?? '';
          return reply.isNotEmpty;
        }).toList();

        return Scaffold(
          backgroundColor: const Color(0xFFF5F6FA),
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0.5,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.black87),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              l10n.reviewsAndReplies,
              style: const TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            actions: [
              // مؤشر وجود تعليقات غير مردود عليها
              if (unreplied.isNotEmpty)
                Container(
                  margin: const EdgeInsets.symmetric(
                    vertical: 14,
                    horizontal: 8,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.redAccent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    l10n.newReviewsBadge(unreplied.length),
                    style: const TextStyle(color: Colors.white, fontSize: 11),
                  ),
                ),
            ],
            bottom: TabBar(
              controller: _tabController,
              labelColor: Colors.deepOrangeAccent,
              unselectedLabelColor: Colors.grey,
              indicatorColor: Colors.deepOrangeAccent,
              indicatorWeight: 3,
              tabs: [
                Tab(text: l10n.needsReply(unreplied.length)),
                Tab(text: l10n.repliedCount(replied.length)),
              ],
            ),
          ),
          body: isLoading && allReviews.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : error != null && allReviews.isEmpty
              ? _buildErrorState(reviewsProvider, error)
              : RefreshIndicator(
                  onRefresh: () => reviewsProvider.fetchBusinessReviews(
                    businessProfileId: widget.manager.id,
                    force: true,
                  ),
                  child: Column(
                    children: [
                      _buildRatingSummary(allReviews, l10n),
                      Expanded(
                        child: TabBarView(
                          controller: _tabController,
                          children: [
                            _buildReviewsList(unreplied, l10n, needsReply: true),
                            _buildReviewsList(replied, l10n, needsReply: false),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
        );
      },
    );
  }

  // ── Rating Summary ────────────────────────────────────────

  Widget _buildErrorState(ReviewsProvider reviewsProvider, String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.wifi_off_rounded, size: 56, color: Colors.grey),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => reviewsProvider.fetchBusinessReviews(
              businessProfileId: widget.manager.id,
              force: true,
            ),
            icon: const Icon(Icons.refresh),
            label: const Text('Try Again'),
          ),
        ],
      ),
    );
  }

  Widget _buildRatingSummary(List<Map<String, dynamic>> reviews, AppLocalizations l10n) {
    final avg = reviews.isEmpty
        ? 0.0
        : reviews.map((r) => r['rating'] as int).reduce((a, b) => a + b) /
              reviews.length;

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Column(
            children: [
              Text(
                avg.toStringAsFixed(1),
                style: const TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                  color: Colors.deepOrangeAccent,
                ),
              ),
              Row(
                children: List.generate(
                  5,
                  (i) => Icon(
                    i < avg.floor() ? Icons.star : Icons.star_border,
                    color: Colors.amber,
                    size: 16,
                  ),
                ),
              ),
              Text(
                '${reviews.length} ${l10n.reviews.toLowerCase()}',
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              children: [5, 4, 3, 2, 1].map((star) {
                final count = reviews.where((r) => r['rating'] == star).length;
                final pct = reviews.isEmpty ? 0.0 : count / reviews.length;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: [
                      Text(
                        '$star',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.star, color: Colors.amber, size: 11),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: pct,
                            minHeight: 6,
                            backgroundColor: Colors.grey.withOpacity(0.15),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              Colors.amber,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 20,
                        child: Text(
                          '$count',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  // ── Reviews List ──────────────────────────────────────────

  Widget _buildReviewsList(
    List<Map<String, dynamic>> reviews,
    AppLocalizations l10n, {
    required bool needsReply,
  }) {
    if (reviews.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              needsReply
                  ? Icons.mark_chat_read_outlined
                  : Icons.rate_review_outlined,
              size: 60,
              color: Colors.grey[300],
            ),
            const SizedBox(height: 12),
            Text(
              needsReply
                  ? l10n.allReviewsReplied
                  : l10n.noRepliedReviews,
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: reviews.length,
      itemBuilder: (_, i) => _reviewCard(reviews[i], needsReply, l10n),
    );
  }

  // ── Review Card ───────────────────────────────────────────

  Widget _reviewCard(Map<String, dynamic> review, bool needsReply, AppLocalizations l10n) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Guest info
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: Colors.deepOrangeAccent.withOpacity(0.1),
                  child: Text(
                    (review['guestName'] as String)[0].toUpperCase(),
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
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            review['guestName'],
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            review['date'],
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: List.generate(
                          5,
                          (i) => Icon(
                            i < (review['rating'] as int)
                                ? Icons.star
                                : Icons.star_border,
                            color: Colors.amber,
                            size: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Comment
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Text(
              review['comment'],
              style: const TextStyle(
                color: Colors.black87,
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ),

          // Existing Reply
          if (review['reply'] != null) ...[
            const SizedBox(height: 12),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 14),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.deepOrangeAccent.withOpacity(0.05),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: Colors.deepOrangeAccent.withOpacity(0.2),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.business,
                            size: 13,
                            color: Colors.deepOrangeAccent,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            l10n.managementResponse,
                            style: const TextStyle(
                              color: Colors.deepOrangeAccent,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      GestureDetector(
                        onTap: () => _editReply(review),
                        child: Text(
                          l10n.edit,
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    review['reply'],
                    style: const TextStyle(
                      color: Colors.black87,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],

          // Reply Button
          if (needsReply)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.reply, color: Colors.white, size: 16),
                  label: Text(
                    l10n.writeReview, // Fallback to "Write a Review" if no "Reply to this" key
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                  ),
                  onPressed: () => _showReplyDialog(review),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepOrangeAccent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    elevation: 0,
                  ),
                ),
              ),
            )
          else
            const SizedBox(height: 10),
        ],
      ),
    );
  }
}
