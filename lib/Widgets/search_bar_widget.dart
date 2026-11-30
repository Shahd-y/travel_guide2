import 'dart:async';

import 'package:flutter/material.dart';
import 'package:travel_guide/l10n/generated/app_localizations.dart';
import 'package:travel_guide/Services/api_client.dart';
import 'package:travel_guide/Services/place_service.dart';
import 'package:travel_guide/models/place_model.dart';
import 'package:travel_guide/screens/Details/attraction_details_page.dart';
import 'package:travel_guide/screens/Details/hotel_details_page.dart';
import 'package:travel_guide/screens/Details/restaurant_details_page.dart';
import 'package:travel_guide/screens/Details/tour_details_page.dart';

class SearchBarWidget extends StatefulWidget {
  const SearchBarWidget({
    super.key,
    PlaceService? placeService,
    this.debounceDuration = const Duration(milliseconds: 500),
  }) : _placeService = placeService;

  final PlaceService? _placeService;
  final Duration debounceDuration;

  @override
  State<SearchBarWidget> createState() => _SearchBarWidgetState();
}

class _SearchBarWidgetState extends State<SearchBarWidget> {
  late final PlaceService _placeService =
      widget._placeService ?? PlaceService();
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  Timer? _debounce;
  bool _isSearching = false;
  bool _isLoading = false;
  String _query = '';
  String? _errorMessage;
  List<PlaceModel> _results = const [];

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      if (mounted) {
        setState(() => _isSearching = _focusNode.hasFocus);
      }
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    _debounce?.cancel();
    setState(() {
      _query = query;
      _errorMessage = null;
    });

    final trimmedQuery = query.trim();
    if (trimmedQuery.isEmpty) {
      setState(() {
        _results = const [];
        _isLoading = false;
      });
      return;
    }

    setState(() => _isLoading = true);
    _debounce = Timer(widget.debounceDuration, () {
      _searchFromApi(trimmedQuery);
    });
  }

  Future<void> _searchFromApi(String query) async {
    try {
      final results = await _placeService.search(query);
      if (!mounted || query != _query.trim()) return;
      setState(() {
        _results = results;
        _errorMessage = null;
      });
    } catch (error) {
      if (!mounted || query != _query.trim()) return;
      setState(() {
        _results = const [];
        _errorMessage = _messageForError(error);
      });
    } finally {
      if (mounted && query == _query.trim()) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _clearSearch() {
    _debounce?.cancel();
    _searchController.clear();
    setState(() {
      _query = '';
      _results = const [];
      _errorMessage = null;
      _isLoading = false;
    });
    _focusNode.unfocus();
  }

  void _navigateToDetails(PlaceModel place) {
    _focusNode.unfocus();
    final Widget page = switch (place.type) {
      'restaurant' => RestaurantDetailsPage(place: place),
      'attraction' => AttractionDetailsPage(place: place),
      'tour' => TourDetailsPage(place: place),
      _ => HotelDetailsPage(place: place),
    };

    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  IconData _typeIcon(String type) {
    return switch (type) {
      'hotel' => Icons.hotel,
      'restaurant' => Icons.restaurant,
      'attraction' => Icons.place,
      'tour' => Icons.directions_walk,
      _ => Icons.location_on,
    };
  }

  Color _typeColor(String type) {
    return switch (type) {
      'hotel' => Colors.deepOrange,
      'restaurant' => Colors.deepOrange,
      'attraction' => Colors.deepOrange,
      'tour' => Colors.deepOrange,
      _ => Colors.deepOrange,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              boxShadow: _isSearching
                  ? [
                      const BoxShadow(
                        color: Colors.black12,
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ]
                  : [],
            ),
            child: Row(
              children: [
                const Icon(Icons.search, color: Colors.grey),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    focusNode: _focusNode,
                    onChanged: _onSearchChanged,
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: AppLocalizations.of(context).whereTo,
                    ),
                  ),
                ),
                if (_query.isNotEmpty)
                  GestureDetector(
                    onTap: _clearSearch,
                    child: const Icon(
                      Icons.close,
                      color: Colors.grey,
                      size: 20,
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (_isSearching && _query.isNotEmpty)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(15),
              ),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 8,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: _buildResultsContent(),
          ),
      ],
    );
  }

  Widget _buildResultsContent() {
    if (_isLoading) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }

    if (_errorMessage != null) {
      final l10n = AppLocalizations.of(context);
      return Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Icon(Icons.wifi_off_rounded, color: Colors.grey, size: 40),
            const SizedBox(height: 8),
            Text(_errorMessage!, style: const TextStyle(color: Colors.grey)),
            TextButton.icon(
              onPressed: () => _searchFromApi(_query.trim()),
              icon: const Icon(Icons.refresh),
              label: Text(l10n.tryAgain),
            ),
          ],
        ),
      );
    }

    if (_results.isEmpty) {
      final l10n = AppLocalizations.of(context);
      return Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Icon(Icons.search_off, color: Colors.grey, size: 40),
            const SizedBox(height: 8),
            Text(
              l10n.noResultsFor(_query),
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: EdgeInsets.zero,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _results.length > 6 ? 6 : _results.length,
      separatorBuilder: (_, _) => const Divider(height: 1, indent: 16),
      itemBuilder: (context, index) {
        final place = _results[index];
        return _buildResultItem(place);
      },
    );
  }

  Widget _buildResultItem(PlaceModel place) {
    return Material(
      color: Colors.transparent,
      child: ListTile(
        onTap: () => _navigateToDetails(place),
        leading: CircleAvatar(
          backgroundColor: _typeColor(place.type).withOpacity(0.15),
          child: Icon(
            _typeIcon(place.type),
            color: _typeColor(place.type),
            size: 20,
          ),
        ),
        title: Text(
          place.name,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        subtitle: Row(
          children: [
            const Icon(Icons.location_on, size: 12, color: Colors.grey),
            const SizedBox(width: 2),
            Flexible(
              child: Text(
                place.location,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: _typeColor(place.type).withOpacity(0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                _localizedTypeName(context, place.type),
                style: TextStyle(
                  fontSize: 10,
                  color: _typeColor(place.type),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.star, color: Colors.orange, size: 14),
            const SizedBox(width: 2),
            Text(
              place.rating.toString(),
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  String _localizedTypeName(BuildContext context, String type) {
    final l10n = AppLocalizations.of(context);
    switch (type.toLowerCase()) {
      case "hotel":
        return l10n.hotel;
      case "restaurant":
        return l10n.restaurant;
      case "tour":
        return l10n.tours;
      case "attraction":
        return l10n.attractions;
      default:
        return type;
    }
  }

  String _messageForError(Object error) {
    if (error is ApiException) {
      return error.message;
    }

    return 'Connection error. Please try again.';
  }
}
