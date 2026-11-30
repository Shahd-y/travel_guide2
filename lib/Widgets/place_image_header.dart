import 'package:flutter/material.dart';

class PlaceImageHeader extends StatelessWidget {
  final String imageUrl;
  final bool isFavorite;
  final VoidCallback onBack;
  final VoidCallback onFavoriteToggle;

  const PlaceImageHeader({
    super.key,
    required this.imageUrl,
    required this.isFavorite,
    required this.onBack,
    required this.onFavoriteToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Image.network(
          imageUrl,
          height: 250,
          width: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => Container(
            height: 250,
            color: Colors.grey[300],
            child: const Icon(Icons.broken_image, size: 60, color: Colors.grey),
          ),
        ),
        Positioned(
          top: 10,
          left: 10,
          child: CircleAvatar(
            backgroundColor: Colors.white,
            child: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: onBack,
            ),
          ),
        ),
        Positioned(
          top: 10,
          right: 10,
          child: CircleAvatar(
            backgroundColor: Colors.white,
            child: IconButton(
              icon: Icon(
                isFavorite ? Icons.favorite : Icons.favorite_border,
                color: Colors.deepOrangeAccent,
              ),
              onPressed: onFavoriteToggle,
            ),
          ),
        ),
      ],
    );
  }
}
