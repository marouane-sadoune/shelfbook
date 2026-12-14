import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../controller/book_controller.dart';
import 'book_cover.dart';
import '../model/book_model.dart';

class BookDetailScreen extends StatefulWidget {
  final Book book;

  const BookDetailScreen({super.key, required this.book});

  @override
  State<BookDetailScreen> createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends State<BookDetailScreen> {
  final BookController controller = Get.find();

  bool isLoadingExtra = true;
  String? description;
  List<String> subjects = [];

  @override
  void initState() {
    super.initState();
    _fetchExtraDetails();
  }

  // Récupère la description et les thèmes via /works/{id}.json d'Open Library.
  // Ces informations ne sont pas fournies par les recherches ou les tendances.
  Future<void> _fetchExtraDetails() async {
    final key = widget.book.key;
    if (key.isEmpty) {
      setState(() => isLoadingExtra = false);
      return;
    }
    try {
      final url = Uri.parse('https://openlibrary.org$key.json');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);

        String? desc;
        final rawDesc = data['description'];
        if (rawDesc is String) {
          desc = rawDesc;
        } else if (rawDesc is Map && rawDesc['value'] != null) {
          desc = rawDesc['value'].toString();
        }

        List<String> subs = [];
        if (data['subjects'] is List) {
          subs = (data['subjects'] as List)
              .map((e) => e.toString())
              .take(6)
              .toList();
        }

        if (!mounted) return;
        setState(() {
          description = desc;
          subjects = subs;
        });
      }
    } catch (e) {
      // Ignore l'erreur : la page reste utilisable sans description.
    } finally {
      if (mounted) setState(() => isLoadingExtra = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final book = widget.book;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5FA),
      body: CustomScrollView(
        slivers: [
          // En-tête clair avec la même teinte lavande que l'écran d'accueil
          SliverAppBar(
            expandedHeight: 320,
            pinned: true,
            backgroundColor: const Color(0xFFE2E2F0),
            foregroundColor: const Color(0xFF272757),
            elevation: 0,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                color: const Color(0xFFE2E2F0),
                padding: const EdgeInsets.only(top: 60, bottom: 16),
                child: Center(
                  child: BookCover(
                    url: book.coverUrlLarge ?? book.coverUrl,
                    width: 150,
                    height: 210,
                    borderRadius: 12,
                  ),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    book.title,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF272757),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    book.author,
                    style: const TextStyle(fontSize: 15, color: Colors.grey),
                  ),

                  const SizedBox(height: 20),

                  // Badges d'information : année, langue et ISBN
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      _infoChip(Icons.calendar_today, book.firstPublishYear),
                      if (book.language.isNotEmpty)
                        _infoChip(
                          Icons.language,
                          book.language.take(3).join(', ').toUpperCase(),
                        ),
                      if (book.isbn.isNotEmpty)
                        _infoChip(Icons.qr_code, "ISBN ${book.isbn.first}"),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Bouton réactif : change selon la présence du livre dans la liste
                  Obx(() {
                    final inList = controller.isInReadingList(book);
                    return SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: inList
                              ? Colors.redAccent
                              : const Color(0xFF272757),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: Icon(
                          inList
                              ? Icons.remove_circle_outline
                              : Icons.add_circle_outline,
                          color: Colors.white,
                        ),
                        label: Text(
                          inList ? "Retirer de ma liste" : "Ajouter à ma liste",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                          ),
                        ),
                        onPressed: () => controller.toggleBookInList(book),
                      ),
                    );
                  }),

                  const SizedBox(height: 28),

                  // Section de description
                  const Text(
                    "À propos du livre",
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF272757),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: isLoadingExtra
                        ? const Center(
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 20),
                              child: CircularProgressIndicator(),
                            ),
                          )
                        : Text(
                            (description == null || description!.trim().isEmpty)
                                ? "Aucune description n’est disponible pour ce livre."
                                : description!,
                            style: const TextStyle(
                              fontSize: 14,
                              height: 1.5,
                              color: Color(0xFF444466),
                            ),
                          ),
                  ),

                  if (subjects.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    const Text(
                      "Thèmes",
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF272757),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: subjects
                          .map(
                            (s) => Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE2E2F0),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                s,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF272757),
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ],

                  const SizedBox(height: 28),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF272757),
                        side: const BorderSide(color: Color(0xFF272757)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () => Get.back(),
                      child: const Text("Retour"),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: const Color(0xFF272757)),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: Color(0xFF272757)),
          ),
        ],
      ),
    );
  }
}
