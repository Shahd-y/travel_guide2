import 'package:flutter/material.dart';
import '../Services/api_client.dart';
import '../models/place_model.dart';
import '../Services/favorites_service.dart';

enum FavoritesStatus { idle, loading, success, error }

class FavoritesProvider extends ChangeNotifier {
  FavoritesProvider({FavoritesService? favoritesService})
    : _favoritesService = favoritesService ?? FavoritesService();

  final FavoritesService _favoritesService;
  final List<PlaceModel> _favorites = [];
  FavoritesStatus _status = FavoritesStatus.idle;
  String? _errorMessage;
  bool _hasLoadedFavorites = false;

  List<PlaceModel> get favorites => List.unmodifiable(_favorites);
  FavoritesStatus get status => _status;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _status == FavoritesStatus.loading;
  bool get hasLoadedFavorites => _hasLoadedFavorites;

  bool isFavorite(String id) {
    return _favorites.any((place) => place.id == id);
  }

  Future<bool> toggleFavorite(PlaceModel place) async {
    final previousFavorites = List<PlaceModel>.from(_favorites);
    final shouldFavorite = !isFavorite(place.id);

    _errorMessage = null;
    _applyFavoriteState(place, shouldFavorite);
    notifyListeners();

    try {
      final response = await _favoritesService.toggleFavorite(place);
      _applyFavoriteState(place, response.isFavorite);
      _setStatus(FavoritesStatus.success);
      return true;
    } catch (error) {
      debugPrint('FavoritesProvider.toggleFavorite error: $error');
      _favorites
        ..clear()
        ..addAll(previousFavorites);
      _setError(apiErrorMessage(error, fallback: 'Failed to update favorites. Please try again.'));
      return false;
    }
  }

  Future<void> ensureFavoritesLoaded() async {
    if (_hasLoadedFavorites || _status == FavoritesStatus.loading) {
      return;
    }

    await fetchFavoritesFromAPI();
  }

  Future<void> fetchFavoritesFromAPI() async {
    _setStatus(FavoritesStatus.loading);

    try {
      final favorites = await _favoritesService.getFavorites();
      _favorites
        ..clear()
        ..addAll(favorites);
      _hasLoadedFavorites = true;
      _setStatus(FavoritesStatus.success);
    } catch (error) {
      debugPrint('FavoritesProvider.fetchFavoritesFromAPI error: $error');
      _hasLoadedFavorites = false;
      _setError(apiErrorMessage(error));
    }
  }

  void _applyFavoriteState(PlaceModel place, bool isFavorite) {
    _favorites.removeWhere((p) => p.id == place.id);
    if (isFavorite) {
      _favorites.add(place);
    }
  }

  void _setStatus(FavoritesStatus s) {
    _status = s;
    _errorMessage = null;
    notifyListeners();
  }

  void _setError(String msg) {
    _status = FavoritesStatus.error;
    _errorMessage = msg;
    notifyListeners();
  }
}
