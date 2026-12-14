import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../model/book_model.dart';

class BookController extends GetxController {
  // Liste de lecture (chargée depuis le stockage local)
  var readingList = <Book>[].obs;

  // Résultats de recherche
  var searchResults = <Book>[].obs;

  // À la une : livres tendance du mois
  var trendingBooks = <Book>[].obs;

  var isLoading = false.obs;
  var isLoadingTrending = false.obs;

  // true -> affiche les "Résultats de recherche" sur l'écran principal
  // false -> affiche "À la une" et "Ma liste de lecture"
  var isSearching = false.obs;

  Timer? _debounce;
  int _searchGeneration = 0;

  @override
  void onInit() {
    super.onInit();
    loadFromPrefs();
    fetchTrendingBooks();
  }

  @override
  void onClose() {
    _debounce?.cancel();
    super.onClose();
  }

  // ---------------- RECHERCHE RÉSEAU ----------------
  Future<void> searchBooks(String query) async {
    _debounce?.cancel();

    if (query.trim().isEmpty) {
      clearSearch();
      return;
    }

    final generation = ++_searchGeneration;
    isLoading.value = true;
    isSearching.value = true;
    searchResults.clear();

    try {
      final url = Uri.https('openlibrary.org', '/search.json', {
        'q': '${query.trim()} language:fre',
        'limit': '30',
      });

      final response = await http.get(url);

      if (generation != _searchGeneration) return;

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        final List docs = data['docs'] ?? [];

        searchResults.value = docs.map((json) => Book.fromJson(json)).toList();

        if (searchResults.isEmpty) {
          Get.snackbar("Attention", "Aucun résultat trouvé !");
        }
      } else {
        Get.snackbar(
          "Erreur",
          "Impossible de récupérer les données (code ${response.statusCode}).",
        );
      }
    } catch (e) {
      if (generation != _searchGeneration) return;
      Get.snackbar(
        "Erreur de connexion",
        "Impossible de charger les livres : $e",
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      if (generation == _searchGeneration) {
        isLoading.value = false;
      }
    }
  }

  /// Appelé à chaque saisie dans le champ de recherche.
  /// Un délai de 500 ms évite les appels API inutiles.
  void onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();

    if (query.trim().isEmpty) {
      clearSearch();
      return;
    }

    _debounce = Timer(const Duration(milliseconds: 500), () {
      searchBooks(query);
    });
  }

  void clearSearch() {
    _debounce?.cancel();
    _searchGeneration++;
    isSearching.value = false;
    isLoading.value = false;
    searchResults.clear();
  }

  // ---------------- RÉSEAU : LIVRES TENDANCE ----------------
  Future<void> fetchTrendingBooks() async {
    isLoadingTrending.value = true;
    try {
      final url = Uri.parse(
        'https://openlibrary.org/trending/monthly.json?limit=20',
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        final List works = data['works'] ?? [];

        final frenchWorks = works.where((json) {
          if (json is! Map) return false;
          final languages = json['language'];
          if (languages is! List) return true;
          return languages.map((value) => value.toString()).contains('fre');
        }).toList();

        trendingBooks.value = frenchWorks
            .map((json) => Book.fromJson(json))
            .toList();
      }
    } catch (e) {
      // Si les tendances ne se chargent pas, l'application reste utilisable.
      // On affiche simplement l'erreur dans les journaux de débogage.
      debugPrint("Trend kitaplar alınamadı: $e");
    } finally {
      isLoadingTrending.value = false;
    }
  }

  // ---------------- GESTION DE LA LISTE ----------------
  bool isInReadingList(Book book) {
    return readingList.any((b) => b.key == book.key);
  }

  // Ajouter
  void addToReadingList(Book book) {
    if (!isInReadingList(book)) {
      readingList.add(book);
      saveToPrefs();
    }
  }

  // Supprimer
  void removeFromReadingList(Book book) {
    readingList.removeWhere((b) => b.key == book.key);
    saveToPrefs();
  }

  void toggleBookInList(Book book) {
    if (isInReadingList(book)) {
      removeFromReadingList(book);
    } else {
      addToReadingList(book);
    }
  }

  // Modifier
  void toggleReadStatus(Book book) {
    final index = readingList.indexWhere((b) => b.key == book.key);
    if (index != -1) {
      readingList[index].isRead = !readingList[index].isRead;
      readingList.refresh(); // Déclenche la mise à jour des widgets Obx
      saveToPrefs();
    }
  }

  // ---------------- STOCKAGE LOCAL ----------------
  Future<void> saveToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final data = jsonEncode(readingList.map((e) => e.toJson()).toList());
    await prefs.setString('reading_list', data);
  }

  // Lire
  Future<void> loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString('reading_list');
    if (data != null && data.isNotEmpty) {
      final List decoded = jsonDecode(data);
      readingList.value = decoded.map((e) => Book.fromJson(e)).toList();
    }
  }
}
