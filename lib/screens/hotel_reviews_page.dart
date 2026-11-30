import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:travel_guide/providers/notification_provider.dart';

import '../providers/reviews_provider.dart';
import '../providers/auth_provider.dart';

class HotelReviewsPage extends StatefulWidget {
  final String placeId;
  final String placeName;

  const HotelReviewsPage({
    super.key,
    required this.placeId,
    required this.placeName,
  });

  @override
  State<HotelReviewsPage> createState() => _HotelReviewsPageState();
}

class _HotelReviewsPageState extends State<HotelReviewsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ReviewsProvider>().ensureReviewsLoaded(
        widget.placeId,
        placeType: 'hotel',
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.deepOrangeAccent,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Reviews', style: TextStyle(fontSize: 16)),
            Text(
              widget.placeName,
              style: const TextStyle(fontSize: 12, color: Colors.white70),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
      body: Consumer<ReviewsProvider>(
        builder: (context, reviewsProvider, _) {
          final reviews = reviewsProvider.getReviews(widget.placeId);
          final isLoading = reviewsProvider.isLoadingReviews(widget.placeId);
          final error = reviewsProvider.reviewError(widget.placeId);

          return Column(
            children: [
              _buildSummaryHeader(reviews),
              Expanded(
                child: isLoading && reviews.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : error != null && reviews.isEmpty
                    ? _buildErrorState(context, error)
                    : reviews.isEmpty
                    ? _buildEmptyState()
                    : RefreshIndicator(
                        onRefresh: () => reviewsProvider.fetchReviews(
                          placeId: widget.placeId,
                          placeType: 'hotel',
                          force: true,
                        ),
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: reviews.length,
                          itemBuilder: (context, index) {
                            return _buildReviewCard(reviews[index]);
                          },
                        ),
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.deepOrangeAccent,
        icon: const Icon(Icons.rate_review_outlined, color: Colors.white),
        label: const Text(
          'Write a review',
          style: TextStyle(color: Colors.white),
        ),
        onPressed: () => _showAddReviewSheet(context),
      ),
    );
  }

  //  Summary header (avg rating + count)
  Widget _buildSummaryHeader(List<Map<String, dynamic>> reviews) {
    final count = reviews.length;
    final avg = count == 0
        ? 0.0
        : reviews.map((r) => (r['rating'] as int)).reduce((a, b) => a + b) /
              count;

    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      child: Row(
        children: [
          Text(
            avg.toStringAsFixed(1),
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Colors.deepOrangeAccent,
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: List.generate(5, (i) {
                  return Icon(
                    i < avg.round() ? Icons.star : Icons.star_border,
                    color: Colors.orange,
                    size: 18,
                  );
                }),
              ),
              const SizedBox(height: 4),
              Text(
                '$count ${count == 1 ? 'review' : 'reviews'}',
                style: const TextStyle(color: Colors.grey, fontSize: 13),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.rate_review_outlined, size: 60, color: Colors.grey[300]),
          const SizedBox(height: 12),
          Text(
            'No reviews yet',
            style: TextStyle(color: Colors.grey[500], fontSize: 15),
          ),
          const SizedBox(height: 4),
          Text(
            'Be the first to share your experience',
            style: TextStyle(color: Colors.grey[400], fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String message) {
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
            onPressed: () => context.read<ReviewsProvider>().fetchReviews(
              placeId: widget.placeId,
              placeType: 'hotel',
              force: true,
            ),
            icon: const Icon(Icons.refresh),
            label: const Text('Try Again'),
          ),
        ],
      ),
    );
  }

  //  Review card
  Widget _buildReviewCard(Map<String, dynamic> review) {
    final int rating = review['rating'] as int;
    final String? reply = review['reply'] as String?;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: Colors.deepOrangeAccent.withOpacity(0.15),
                child: Text(
                  (review['guestName'] as String).isNotEmpty
                      ? (review['guestName'] as String)[0].toUpperCase()
                      : '?',
                  style: const TextStyle(
                    color: Colors.deepOrangeAccent,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review['guestName'] as String,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      review['date'] as String,
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
              ),
              Row(
                children: List.generate(5, (i) {
                  return Icon(
                    i < rating ? Icons.star : Icons.star_border,
                    color: Colors.orange,
                    size: 15,
                  );
                }),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            review['comment'] as String,
            style: const TextStyle(height: 1.4),
          ),
          if (reply != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.storefront_outlined,
                        size: 14,
                        color: Colors.deepOrangeAccent,
                      ),
                      const SizedBox(width: 6),
                      const Text(
                        'Owner response',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                          color: Colors.deepOrangeAccent,
                        ),
                      ),
                      if (review['replyDate'] != null) ...[
                        const SizedBox(width: 6),
                        Text(
                          review['replyDate'] as String,
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(reply, style: const TextStyle(fontSize: 13)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  //  Add review bottom sheet
  void _showAddReviewSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      useRootNavigator:
          true, //  يمنع مشكلة انفصال الـ controller عن الـ context
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _AddReviewSheet(placeId: widget.placeId),
    );
  }
}

// Sheet منفصل كـ StatefulWidget مستقل حتى ما تنحذف الـ controllers
// قبل ما ينتهي المستخدم من الكتابة

class _AddReviewSheet extends StatefulWidget {
  final String placeId;
  const _AddReviewSheet({required this.placeId});

  @override
  State<_AddReviewSheet> createState() => _AddReviewSheetState();
}

class _AddReviewSheetState extends State<_AddReviewSheet> {
  final _nameController = TextEditingController();
  final _commentController = TextEditingController();
  int _rating = 5;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    // Pre-fill name from AuthProvider
    final authUser = context.read<AuthProvider>().user;
    if (authUser != null) {
      // Use name if available, fallback to a guest label if name looks like email
      final name = authUser['name']?.toString() ?? '';
      if (name.isNotEmpty) {
        _nameController.text = name;
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_nameController.text.trim().isEmpty ||
        _commentController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in your name and comment'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    final success = await context.read<ReviewsProvider>().addReview(
      placeId: widget.placeId,
      placeType: 'hotel',
      guestName: _nameController.text.trim(),
      rating: _rating,
      comment: _commentController.text.trim(),
    );

    if (!mounted) return;

    if (!success) {
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.read<ReviewsProvider>().reviewError(widget.placeId) ??
                'Failed to submit review. Please try again.',
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
      context.read<NotificationProvider>().refresh();
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const Text(
            'Write a review',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),

          // Star rating selector
          Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (i) {
                final starValue = i + 1;
                return IconButton(
                  onPressed: () => setState(() => _rating = starValue),
                  icon: Icon(
                    starValue <= _rating ? Icons.star : Icons.star_border,
                    color: Colors.orange,
                    size: 32,
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _nameController,
            decoration: InputDecoration(
              labelText: 'Your name',
              prefixIcon: const Icon(Icons.person_outline),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _commentController,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: 'Your comment',
              alignLabelWithHint: true,
              prefixIcon: const Icon(Icons.comment_outlined),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isSubmitting ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepOrangeAccent,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: _isSubmitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text(
                      'Submit Review',
                      style: TextStyle(color: Colors.white, fontSize: 15),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
