import 'package:flutter/material.dart';

class GalleryItem extends StatelessWidget {
  final String imageUrl;

  const GalleryItem({super.key, required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Image.network(
        imageUrl,
        width: 170,
        height: 135,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            width: 170,
            height: 135,
            color: const Color(0xFF393343),
            child: const Icon(Icons.image_not_supported, color: Colors.white),
          );
        },
      ),
    );
  }
}
