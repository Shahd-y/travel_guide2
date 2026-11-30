import 'package:flutter/material.dart';
import 'package:travel_guide/l10n/generated/app_localizations.dart';
import 'package:travel_guide/core/category_mapping.dart';
import 'package:travel_guide/Services/place_service.dart';
import 'package:travel_guide/screens/AttractionsPage.dart';
import 'package:travel_guide/screens/HotelsPage.dart';
import 'package:travel_guide/screens/RestaurantsPage.dart';
import 'package:travel_guide/screens/ToursPage.dart';

import 'category_item.dart';

class CategoriesListWidget extends StatefulWidget {
  const CategoriesListWidget({
    super.key,
    required this.categories,
    required this.isLoading,
  });

  final List<PlaceCategoryModel> categories;
  final bool isLoading;

  @override
  State<CategoriesListWidget> createState() => _CategoriesListWidgetState();
}

class _CategoriesListWidgetState extends State<CategoriesListWidget> {
  int selectedIndex = -1;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final categories = widget.categories.isEmpty
        ? _fallbackCategories(l10n)
        : widget.categories;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            l10n.categories,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 15),
        SizedBox(
          height: 100,
          child: widget.isLoading
              ? const Center(child: CircularProgressIndicator())
              : ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    final category = categories[index];
                    return GestureDetector(
                      onTap: () {
                        final categoryId = backendCategoryIdFor(
                          id: category.id,
                          name: category.name,
                        );
                        setState(() => selectedIndex = index);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                _pageForCategory(category, categoryId),
                            settings: RouteSettings(
                              arguments: {
                                'category_id': categoryId,
                                'category_name': category.name,
                              },
                            ),
                          ),
                        );
                      },
                      child: CategoryItem(
                        icon: _iconForCategory(category.name),
                        title: _localizedCategoryName(context, category.name),
                        color: selectedIndex == index
                            ? Colors.orange
                            : Colors.black,
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  String _localizedCategoryName(BuildContext context, String name) {
    final l10n = AppLocalizations.of(context);
    final lower = name.toLowerCase();
    if (lower.contains('hotel')) return l10n.hotels;
    if (lower.contains('restaurant')) return l10n.restaurants;
    if (lower.contains('attraction')) return l10n.attractions;
    if (lower.contains('tour')) return l10n.tours;
    return name;
  }

  Widget _pageForCategory(PlaceCategoryModel category, String categoryId) {
    final name = category.name.toLowerCase();
    if (name.contains('restaurant')) {
      return RestaurantsPage(
        categoryId: categoryId,
        categoryName: category.name,
      );
    }
    if (name.contains('attraction')) {
      return AttractionsPage(
        categoryId: categoryId,
        categoryName: category.name,
      );
    }
    if (name.contains('tour')) {
      return ToursPage(categoryId: categoryId, categoryName: category.name);
    }
    return HotelsPage(categoryId: categoryId, categoryName: category.name);
  }

  IconData _iconForCategory(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('restaurant')) {
      return Icons.restaurant;
    }
    if (lower.contains('attraction')) {
      return Icons.place;
    }
    if (lower.contains('tour')) {
      return Icons.directions_walk;
    }
    return Icons.hotel;
  }
}

List<PlaceCategoryModel> _fallbackCategories(AppLocalizations l10n) => [
      PlaceCategoryModel(id: '1', name: l10n.hotels, icon: 'hotel'),
      PlaceCategoryModel(id: '2', name: l10n.restaurants, icon: 'restaurant'),
      PlaceCategoryModel(id: '3', name: l10n.attractions, icon: 'place'),
      PlaceCategoryModel(id: '4', name: l10n.tours, icon: 'directions_walk'),
    ];
