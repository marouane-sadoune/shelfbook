import 'package:flutter/material.dart';
import '../model/book_model.dart';

/// Carte de livre utilisée pour les tendances, les résultats de recherche
/// et la liste de lecture. La couverture occupe toute la largeur avec
/// un rapport hauteur/largeur fixe. Le texte et les actions utilisent
/// eux aussi des hauteurs fixes afin d'éviter tout débordement dans GridView.
class BookCard extends StatelessWidget {
  // Ces constantes doivent correspondre au calcul de hauteur dans book_view.dart.
  // Elles sont centralisées ici pour servir de source unique.
  static const double coverAspectRatio = 0.72;
  static const double textBlockHeight = 64;
  static const double actionHeight = 46;

  final Book book;
  final VoidCallback onTap;
  final Widget? action;
  final bool showReadBadge;

  const BookCard({
    super.key,
    required this.book,
    required this.onTap,
    this.action,
    this.showReadBadge = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ---- Couverture proportionnelle à la largeur, sans débordement ----
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: coverAspectRatio,
                  child: Container(
                    width: double.infinity,
                    color: const Color(0xFFDCDCEE),
                    child: book.coverUrl == null
                        ? const Center(
                            child: Icon(
                              Icons.menu_book,
                              color: Color(0xFF272757),
                              size: 32,
                            ),
                          )
                        : Image.network(
                            book.coverUrl!,
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, progress) {
                              if (progress == null) return child;
                              return const Center(
                                child: SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                              );
                            },
                            errorBuilder: (context, error, stackTrace) =>
                                const Center(
                                  child: Icon(
                                    Icons.menu_book,
                                    color: Color(0xFF272757),
                                    size: 32,
                                  ),
                                ),
                          ),
                  ),
                ),
                if (showReadBadge && book.isRead)
                  Positioned(
                    top: 6,
                    left: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF272757),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        "Lu",
                        style: TextStyle(color: Colors.white, fontSize: 10),
                      ),
                    ),
                  ),
              ],
            ),

            // ---- Zone de texte à hauteur fixe, avec ellipse en cas de dépassement ----
            SizedBox(
              height: textBlockHeight,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF272757),
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      book.author,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ),

            // ---- Zone d'action à hauteur fixe, lorsqu'elle est présente ----
            if (action != null)
              SizedBox(
                height: actionHeight,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(6, 0, 6, 6),
                  child: action!,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
