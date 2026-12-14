import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'book_card.dart';
import '../controller/auth_controller.dart';
import '../controller/book_controller.dart';
import 'book_detail_screen.dart';

const double _kOuterPadding = 20; // Remplissage horizontal du Scaffold
const double _kGridSpacing = 14;

class BookView extends StatelessWidget {
  BookView({super.key});

  final BookController controller = Get.put(BookController());
  final TextEditingController searchInput = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5FA),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: _kOuterPadding,
            vertical: 10.0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Text(
                      "Ma bibliothèque",
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF272757),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Se déconnecter',
                    onPressed: () async {
                      try {
                        await Get.find<AuthController>().signOut();
                      } on Exception catch (error) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Impossible de fermer la session : $error',
                              ),
                            ),
                          );
                        }
                      }
                    },
                    icon: const Icon(Icons.logout, color: Color(0xFF272757)),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Barre de recherche
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: TextField(
                  controller: searchInput,
                  textInputAction: TextInputAction.search,
                  // Recherche instantanée lors de la saisie, avec temporisation -> search.json
                  onChanged: (value) => controller.onSearchChanged(value),
                  onSubmitted: (value) => controller.searchBooks(value),
                  decoration: InputDecoration(
                    hintText: "Rechercher un livre ou un auteur...",
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 15,
                    ),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.search, color: Color(0xFF272757)),
                      onPressed: () => controller.searchBooks(searchInput.text),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Titre affiché selon l'état : "À la une" ou "Résultats de recherche"
              Obx(() {
                final showingSearch = controller.isSearching.value;
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      showingSearch ? "Résultats de recherche" : "À la une",
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF272757),
                      ),
                    ),
                    if (showingSearch)
                      TextButton.icon(
                        onPressed: () {
                          searchInput.clear();
                          controller.clearSearch();
                        },
                        icon: const Icon(Icons.arrow_back, size: 18),
                        label: const Text("Retour à ma liste"),
                      ),
                  ],
                );
              }),

              const SizedBox(height: 10),

              // Zone de contenu réactive (Obx)
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final availableWidth = constraints.maxWidth;

                    return Obx(() {
                      final bool showingSearch = controller.isSearching.value;

                      if (showingSearch) {
                        return _buildSearchResults(controller, availableWidth);
                      }
                      return _buildHomeContent(controller, availableWidth);
                    });
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  int _crossAxisCountFor(double availableWidth) {
    // Sur les grands écrans (tablette, etc.), afficher trois colonnes
    return availableWidth > 600 ? 3 : 2;
  }

  double _cardWidthFor(double availableWidth, int crossAxisCount) {
    return (availableWidth - _kGridSpacing * (crossAxisCount - 1)) /
        crossAxisCount;
  }

  // Utilisation des mêmes constantes que BookCard pour calculer
  // la hauteur totale exacte du carton. GridView reçoit ainsi une
  // hauteur fixe en pixels (mainAxisExtent), sans débordement.
  double _cardHeightFor(double cardWidth, {required bool hasAction}) {
    final imageHeight = cardWidth / BookCard.coverAspectRatio;
    return imageHeight +
        BookCard.textBlockHeight +
        (hasAction ? BookCard.actionHeight : 0);
  }

  // -------- Affichage des résultats de recherche (grille de cartes) --------
  Widget _buildSearchResults(BookController controller, double availableWidth) {
    if (controller.isLoading.value) {
      return const Center(child: CircularProgressIndicator());
    }

    final items = controller.searchResults;

    if (items.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            "Aucun résultat trouvé.",
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    final crossAxisCount = _crossAxisCountFor(availableWidth);
    final cardWidth = _cardWidthFor(availableWidth, crossAxisCount);
    final cardHeight = _cardHeightFor(cardWidth, hasAction: true);

    return GridView.builder(
      itemCount: items.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        mainAxisSpacing: _kGridSpacing,
        crossAxisSpacing: _kGridSpacing,
        mainAxisExtent: cardHeight,
      ),
      itemBuilder: (context, index) {
        final book = items[index];
        return BookCard(
          book: book,
          onTap: () => Get.to(() => BookDetailScreen(book: book)),
          action: SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF272757),
                side: const BorderSide(color: Color(0xFF272757)),
                padding: const EdgeInsets.symmetric(vertical: 6),
              ),
              icon: const Icon(Icons.add, size: 16),
              label: const Text("Ajouter", style: TextStyle(fontSize: 12)),
              onPressed: () {
                controller.addToReadingList(book);
                Get.snackbar(
                  "Succès",
                  "${book.title} a été ajouté à votre liste.",
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: Colors.white,
                );
              },
            ),
          ),
        );
      },
    );
  }

  // -------- Accueil : tendances + ma liste de lecture (cartes) --------
  Widget _buildHomeContent(BookController controller, double availableWidth) {
    // Les cartes horizontales des tendances occupent environ 38 % de l'écran
    final trendingCardWidth = availableWidth * 0.38;
    final trendingCardHeight = _cardHeightFor(
      trendingCardWidth,
      hasAction: false,
    );

    final crossAxisCount = _crossAxisCountFor(availableWidth);
    final gridCardWidth = _cardWidthFor(availableWidth, crossAxisCount);
    final gridCardHeight = _cardHeightFor(gridCardWidth, hasAction: true);

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Tendances du mois",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF272757),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            // On conserve une petite marge pour éviter que l'ombre soit coupée
            height: trendingCardHeight + 6,
            child: Obx(() {
              if (controller.isLoadingTrending.value) {
                return const Center(child: CircularProgressIndicator());
              }
              final trending = controller.trendingBooks;
              if (trending.isEmpty) {
                return const Center(
                  child: Text(
                    "Les tendances ne sont pas disponibles pour le moment.",
                    style: TextStyle(color: Colors.grey),
                  ),
                );
              }
              return ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: trending.length,
                separatorBuilder: (context, index) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final book = trending[index];
                  return SizedBox(
                    width: trendingCardWidth,
                    child: BookCard(
                      book: book,
                      onTap: () => Get.to(() => BookDetailScreen(book: book)),
                    ),
                  );
                },
              );
            }),
          ),

          const SizedBox(height: 26),

          const Text(
            "Ma liste de lecture",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Color(0xFF272757),
            ),
          ),
          const SizedBox(height: 15),

          Obx(() {
            final items = controller.readingList;

            if (items.isEmpty) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 30),
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24),
                    child: Text(
                      "Vous n’avez encore ajouté aucun livre à votre liste.",
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                ),
              );
            }

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: items.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                mainAxisSpacing: _kGridSpacing,
                crossAxisSpacing: _kGridSpacing,
                mainAxisExtent: gridCardHeight,
              ),
              itemBuilder: (context, index) {
                final book = items[index];
                return BookCard(
                  book: book,
                  showReadBadge: true,
                  onTap: () => Get.to(() => BookDetailScreen(book: book)),
                  action: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Checkbox(
                            visualDensity: VisualDensity.compact,
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                            activeColor: const Color(0xFF272757),
                            value: book.isRead,
                            onChanged: (_) => controller.toggleReadStatus(book),
                          ),
                          const Text("Lu", style: TextStyle(fontSize: 11)),
                        ],
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.redAccent,
                          size: 20,
                        ),
                        onPressed: () => controller.removeFromReadingList(book),
                      ),
                    ],
                  ),
                );
              },
            );
          }),

          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
