import 'package:flutter/material.dart';
import '../Services/api_client.dart';

import '../models/place_model.dart';
import '../Services/reviews_service.dart';

class ReviewsProvider extends ChangeNotifier {
  ReviewsProvider({ReviewsService? reviewsService})
    : _reviewsService = reviewsService ?? ReviewsService();

  final ReviewsService _reviewsService;
  final Map<String, List<Map<String, dynamic>>> _reviewsByPlace = {};
  List<Map<String, dynamic>> _businessReviews = [];
  final Set<String> _loadedPlaceIds = {};
  final Set<String> _loadingPlaceIds = {};
  final Map<String, String> _errorsByPlace = {};
  String? _loadedBusinessProfileId;
  bool _isLoadingBusinessReviews = false;
  String? _businessReviewError;

  List<Map<String, dynamic>> getReviews(String placeId) {
    return List.unmodifiable(_reviewsByPlace[placeId] ?? const []);
  }

  List<Map<String, dynamic>> get businessReviews {
    return List.unmodifiable(_businessReviews);
  }

  bool get isLoadingBusinessReviews => _isLoadingBusinessReviews;
  String? get businessReviewError => _businessReviewError;

  bool isLoadingReviews(String placeId) {
    return _loadingPlaceIds.contains(placeId);
  }

  String? reviewError(String placeId) {
    return _errorsByPlace[placeId];
  }

  int reviewCount(String placeId) {
    return _reviewsByPlace[placeId]?.length ?? 0;
  }

  Future<void> ensureReviewsLoaded(
    String placeId, {
    required String placeType,
  }) async {
    if (_loadedPlaceIds.contains(placeId) ||
        _loadingPlaceIds.contains(placeId)) {
      return;
    }

    await fetchReviews(placeId: placeId, placeType: placeType);
  }

  Future<void> prefetchReviews(
    Iterable<PlaceModel> places, {
    required String fallbackPlaceType,
  }) async {
    for (final place in places) {
      await ensureReviewsLoaded(
        place.id,
        placeType: place.type.isEmpty ? fallbackPlaceType : place.type,
      );
    }
  }

  Future<void> fetchReviews({
    required String placeId,
    required String placeType,
    bool force = false,
  }) async {
    if (!force &&
        (_loadedPlaceIds.contains(placeId) ||
            _loadingPlaceIds.contains(placeId))) {
      return;
    }

    _loadingPlaceIds.add(placeId);
    _errorsByPlace.remove(placeId);
    notifyListeners();

    try {
      final reviews = await _reviewsService.getReviews(
        placeId: placeId,
        placeType: placeType,
      );
      _reviewsByPlace[placeId] = reviews
          .map((review) => review.toProviderMap())
          .toList();
      _loadedPlaceIds.add(placeId);
    } catch (error) {
      debugPrint('ReviewsProvider.fetchReviews error: $error');
      _loadedPlaceIds.remove(placeId);
      _errorsByPlace[placeId] = apiErrorMessage(error);
    } finally {
      _loadingPlaceIds.remove(placeId);
      notifyListeners();
    }
  }

  Future<bool> addReview({
    required String placeId,
    required String placeType,
    required String guestName,
    required int rating,
    required String comment,
  }) async {
    final previousReviews = List<Map<String, dynamic>>.from(
      _reviewsByPlace[placeId] ?? const [],
    );
    final optimisticReview = {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'guestName': guestName,
      'rating': rating,
      'date': 'Just now',
      'comment': comment,
      'reply': null,
      'replyDate': null,
    };

    _reviewsByPlace.putIfAbsent(placeId, () => []);
    _reviewsByPlace[placeId]!.insert(0, optimisticReview);
    _errorsByPlace.remove(placeId);
    notifyListeners();

    try {
      final createdReview = await _reviewsService.createReview(
        placeId: placeId,
        placeType: placeType,
        guestName: guestName,
        rating: rating,
        comment: comment,
      );
      _reviewsByPlace[placeId] = [
        createdReview.toProviderMap(),
        ...previousReviews,
      ];
      _loadedPlaceIds.add(placeId);
      notifyListeners();
      return true;
    } catch (error) {
      debugPrint('ReviewsProvider.addReview error: $error');
      _reviewsByPlace[placeId] = previousReviews;
      _errorsByPlace[placeId] = apiErrorMessage(error);
      notifyListeners();
      return false;
    }
  }

  Future<void> fetchBusinessReviews({
    required String businessProfileId,
    bool force = false,
  }) async {
    if (!force &&
        _loadedBusinessProfileId == businessProfileId &&
        _businessReviews.isNotEmpty) {
      return;
    }
    if (_isLoadingBusinessReviews) {
      return;
    }

    _isLoadingBusinessReviews = true;
    _businessReviewError = null;
    notifyListeners();

    try {
      final reviews = await _reviewsService.getBusinessReviews(
        businessProfileId: businessProfileId,
      );
      _businessReviews = reviews
          .map((review) => review.toProviderMap())
          .toList();
      _loadedBusinessProfileId = businessProfileId;
      _mergeReviewsIntoPlaceCaches(reviews);
    } catch (error) {
      debugPrint('ReviewsProvider.fetchBusinessReviews error: $error');
      _businessReviewError =
          'Failed to load business reviews. Please try again.';
    } finally {
      _isLoadingBusinessReviews = false;
      notifyListeners();
    }
  }

  Future<bool> replyToBusinessReview({
    required String businessProfileId,
    required String reviewId,
    required String reply,
    String? fallbackPlaceId,
    String? fallbackPlaceType,
  }) async {
    try {
      final response = await _reviewsService.replyToBusinessReview(
        reviewId,
        reply: reply,
      );
      final review = response.review;
      final reviewMap = review.toProviderMap();
      final placeId = review.placeId ?? fallbackPlaceId;
      final placeType = review.placeType ?? fallbackPlaceType;

      _upsertBusinessReview(reviewMap);
      if (placeId != null && placeId.isNotEmpty) {
        _updateReply(placeId: placeId, reviewId: reviewId, reply: reply);
        if (placeType != null && placeType.isNotEmpty) {
          await fetchReviews(
            placeId: placeId,
            placeType: placeType,
            force: true,
          );
        }
      }

      await fetchBusinessReviews(
        businessProfileId: businessProfileId,
        force: true,
      );
      _businessReviewError = null;
      notifyListeners();
      return true;
    } catch (error) {
      debugPrint('ReviewsProvider.replyToBusinessReview error: $error');
      _businessReviewError = 'Failed to save reply. Please try again.';
      notifyListeners();
      return false;
    }
  }

  void addReply({
    required String placeId,
    required String reviewId,
    required String reply,
  }) {
    _updateReply(placeId: placeId, reviewId: reviewId, reply: reply);
  }

  void editReply({
    required String placeId,
    required String reviewId,
    required String reply,
  }) {
    _updateReply(placeId: placeId, reviewId: reviewId, reply: reply);
  }

  void _updateReply({
    required String placeId,
    required String reviewId,
    required String reply,
  }) {
    final reviews = _reviewsByPlace[placeId];
    if (reviews == null) {
      return;
    }

    final index = reviews.indexWhere((review) => review['id'] == reviewId);
    if (index == -1) {
      return;
    }

    reviews[index] = {
      ...reviews[index],
      'reply': reply,
      'replyDate': 'Just now',
    };
    notifyListeners();
  }

  void _mergeReviewsIntoPlaceCaches(List<ReviewModel> reviews) {
    for (final review in reviews) {
      final placeId = review.placeId;
      if (placeId == null || placeId.isEmpty) {
        continue;
      }

      _upsertPlaceReview(placeId, review.toProviderMap());
      _loadedPlaceIds.add(placeId);
    }
  }

  void _upsertBusinessReview(Map<String, dynamic> review) {
    final index = _businessReviews.indexWhere(
      (item) => item['id'] == review['id'],
    );
    if (index == -1) {
      _businessReviews.insert(0, review);
      return;
    }

    _businessReviews[index] = {..._businessReviews[index], ...review};
  }

  void _upsertPlaceReview(String placeId, Map<String, dynamic> review) {
    final reviews = _reviewsByPlace.putIfAbsent(placeId, () => []);
    final index = reviews.indexWhere((item) => item['id'] == review['id']);
    if (index == -1) {
      reviews.insert(0, review);
      return;
    }

    reviews[index] = {...reviews[index], ...review};
  }
}
