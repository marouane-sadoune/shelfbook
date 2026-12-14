import 'package:flutter/material.dart';

/// Widget affichant la couverture d'un livre. Si l'URL est absente ou si
/// l'image ne charge pas, il affiche une icône intégrée en remplacement.
/// Il utilise uniquement Image.network et CircularProgressIndicator de Flutter.
class BookCover extends StatelessWidget {
  final String? url;
  final double width;
  final double height;
  final double borderRadius;

  const BookCover({
    super.key,
    required this.url,
    this.width = 60,
    this.height = 90,
    this.borderRadius = 8,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Container(
        width: width,
        height: height,
        color: const Color(0xFFDCDCEE),
        child: (url == null)
            ? _placeholderIcon()
            : Image.network(
                url!,
                width: width,
                height: height,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;
                  return const Center(
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) =>
                    _placeholderIcon(),
              ),
      ),
    );
  }

  Widget _placeholderIcon() {
    return const Center(
      child: Icon(Icons.menu_book, color: Color(0xFF272757), size: 28),
    );
  }
}
