import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/place_model.dart';
import '../../providers/favorites_provider.dart';

void scheduleFavoritesLoad(BuildContext context) {
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!context.mounted) {
      return;
    }

    unawaited(context.read<FavoritesProvider>().ensureFavoritesLoaded());
  });
}

Future<void> toggleFavoriteWithFeedback(
  BuildContext context,
  PlaceModel place,
) async {
  final favoritesProvider = context.read<FavoritesProvider>();
  final success = await favoritesProvider.toggleFavorite(place);

  if (!context.mounted || success) {
    return;
  }

  final message =
      favoritesProvider.errorMessage ??
      'Failed to update favorites. Please try again.';
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
  );
}
