import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:travel_guide/Services/api_client.dart';
import 'package:travel_guide/Services/place_service.dart';
import 'package:travel_guide/l10n/generated/app_localizations.dart';
import 'package:travel_guide/models/place_model.dart';
import 'package:travel_guide/screens/FavoritesPage.dart';
import 'package:travel_guide/screens/NotificationBell.dart';
import 'package:travel_guide/screens/ProfilePage.dart';
import 'package:travel_guide/screens/PromotionsPage.dart';
import 'package:travel_guide/screens/FullMapPage.dart';
import 'package:travel_guide/screens/Profiles/LanguageSetting.dart';
import 'package:travel_guide/widgets/categories_list_widget.dart';
import 'package:travel_guide/widgets/popular_places_widget.dart';
import 'package:travel_guide/widgets/search_bar_widget.dart';

class Home extends StatefulWidget {
  final int initialIndex;

  const Home({super.key, this.initialIndex = 0});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  late int _selectedIndex;
  DateTime? _lastBackPressTime;

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
    _pages = [
      const HomeBodyWidget(),
      const FavoritesPage(),
      const PromotionsPage(),
      const ProfilePage(),
    ];
  }

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;

        if (_selectedIndex != 0) {
          setState(() => _selectedIndex = 0);
          return;
        }

        final now = DateTime.now();
        if (_lastBackPressTime == null ||
            now.difference(_lastBackPressTime!) > const Duration(seconds: 2)) {
          _lastBackPressTime = now;
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Press back again to exit'),
                duration: Duration(seconds: 2),
              ),
            );
          }
          return;
        }

        await SystemChannels.platform.invokeMethod('SystemNavigator.pop');
      },
      child: Scaffold(
        backgroundColor: Colors.grey[200],
        appBar: _buildAppBar(),
        body: IndexedStack(
          index: _selectedIndex,
          children: _pages,
        ),
        bottomNavigationBar: _buildBottomNav(),
      ),
    );
  }

  AppBar _buildAppBar() {
    final l10n = AppLocalizations.of(context);
    final titles = [
      l10n.discover,
      l10n.favorites,
      l10n.promotions,
      l10n.profile,
    ];

    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leading: _selectedIndex == 0
          ? null
          : IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.black),
              onPressed: () => setState(() => _selectedIndex = 0),
            ),
      title: Text(
        titles[_selectedIndex],
        style: TextStyle(
          color: Colors.black,
          fontSize: 26,
          fontWeight: FontWeight.bold,
        ),
      ),
      actions: [
        IconButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const LanguageSetting()),
          ),
          icon: const Icon(Icons.language_outlined, color: Colors.black),
        ),
        const NotificationBell(),
      ],
    );
  }

  BottomNavigationBar _buildBottomNav() {
    final l10n = AppLocalizations.of(context);

    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      currentIndex: _selectedIndex,
      selectedItemColor: Colors.blue,
      unselectedItemColor: Colors.grey,
      onTap: _onItemTapped,
      items: [
        BottomNavigationBarItem(icon: const Icon(Icons.home), label: l10n.home),
        BottomNavigationBarItem(
          icon: const Icon(Icons.favorite),
          label: l10n.favorites,
        ),
        BottomNavigationBarItem(
          icon: const Icon(Icons.card_travel),
          label: l10n.promotions,
        ),
        BottomNavigationBarItem(
          icon: const Icon(Icons.person),
          label: l10n.profile,
        ),
      ],
    );
  }
}

class HomeBodyWidget extends StatefulWidget {
  const HomeBodyWidget({super.key, PlaceService? placeService})
    : _placeService = placeService;

  final PlaceService? _placeService;

  @override
  State<HomeBodyWidget> createState() => _HomeBodyWidgetState();
}

class _HomeBodyWidgetState extends State<HomeBodyWidget> {
  late final PlaceService _placeService =
      widget._placeService ?? PlaceService();

  bool _isDiscoverLoading = true;
  bool _isMapLoading = true;
  String? _discoverError;
  String? _mapError;
  List<PlaceCategoryModel> _categories = const [];
  List<PlaceModel> _popularPlaces = const [];
  List<MapPlaceModel> _mapPlaces = const [];

  @override
  void initState() {
    super.initState();
    _loadHomeData();
  }

  Future<void> _loadHomeData() async {
    await Future.wait([_loadDiscover(), _loadMapPlaces()]);
  }

  Future<void> _loadDiscover() async {
    setState(() {
      _isDiscoverLoading = true;
      _discoverError = null;
    });

    try {
      final discover = await _placeService.discover();
      if (!mounted) return;
      setState(() {
        _categories = discover.categories;
        _popularPlaces = discover.popularPlaces;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _discoverError = _messageForError(error));
    } finally {
      if (mounted) setState(() => _isDiscoverLoading = false);
    }
  }

  Future<void> _loadMapPlaces() async {
    setState(() {
      _isMapLoading = true;
      _mapError = null;
    });

    try {
      final places = await _placeService.getAllMapPlaces();
      if (!mounted) return;
      setState(() => _mapPlaces = places);
    } catch (error) {
      if (!mounted) return;
      setState(() => _mapError = _messageForError(error));
    } finally {
      if (mounted) setState(() => _isMapLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _loadHomeData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            const SearchBarWidget(),
            const SizedBox(height: 25),
            CategoriesListWidget(
              categories: _categories,
              isLoading: _isDiscoverLoading,
            ),
            const SizedBox(height: 25),
            _MapPreview(
              places: _mapPlaces,
              isLoading: _isMapLoading,
              errorMessage: _mapError,
              onRetry: _loadMapPlaces,
            ),
            const SizedBox(height: 25),
            PopularPlacesWidget(
              places: _popularPlaces,
              isLoading: _isDiscoverLoading,
              errorMessage: _discoverError,
              onRetry: _loadDiscover,
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  String _messageForError(Object error) {
    if (error is ApiException) {
      return error.message;
    }

    return 'Connection error. Please try again.';
  }
}

class _MapPreview extends StatelessWidget {
  const _MapPreview({
    required this.places,
    required this.isLoading,
    required this.errorMessage,
    required this.onRetry,
  });

  final List<MapPlaceModel> places;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GestureDetector(
        onTap: places.isEmpty
            ? null
            : () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => FullMapPage(places: places),
                  ),
                );
              },
        child: SizedBox(
          height: 200,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Stack(
              children: [
                _buildContent(context),
                if (places.isNotEmpty && !isLoading && errorMessage == null)
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.fullscreen,
                        color: Colors.deepOrangeAccent,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    if (isLoading) {
      return Container(
        color: Colors.grey[300],
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    if (errorMessage != null) {
      return Container(
        color: Colors.grey[300],
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.map_outlined, color: Colors.grey),
              const SizedBox(height: 8),
              Text(errorMessage!, style: const TextStyle(color: Colors.grey)),
              TextButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: Text(AppLocalizations.of(context).tryAgain),
              ),
            ],
          ),
        ),
      );
    }

    final visiblePlaces = places
        .where((place) => place.latitude != null && place.longitude != null)
        .toList(growable: false);

    if (visiblePlaces.isEmpty) {
      return Container(
        color: Colors.grey[300],
        child: Center(
          child: Text(
            AppLocalizations.of(context).mapWillAppearHere,
            style: const TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    final center = LatLng(
      visiblePlaces.first.latitude!,
      visiblePlaces.first.longitude!,
    );

    return FlutterMap(
      options: MapOptions(
        initialCenter: center,
        initialZoom: 12,
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.none, // Disable interaction in mini map
        ),
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.travelguide.app',
        ),
        MarkerLayer(
          markers: visiblePlaces.map((place) {
            return Marker(
              point: LatLng(place.latitude!, place.longitude!),
              width: 30,
              height: 30,
              child: const Icon(
                Icons.location_pin,
                color: Colors.deepOrangeAccent,
                size: 24,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
