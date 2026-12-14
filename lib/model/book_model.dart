class Book {
  final String key;
  final String title;
  final String author;
  final String firstPublishYear;
  final String? coverId;
  final List<String> isbn;
  final List<String> language;
  bool isRead;

  Book({
    required this.key,
    required this.title,
    required this.author,
    required this.firstPublishYear,
    this.coverId,
    this.isbn = const [],
    this.language = const [],
    this.isRead = false,
  });

  /// Image de couverture moyenne utilisée dans les listes et les cartes.
  /// Retourne null si coverId est absent ; l'interface affiche alors un espace réservé.
  String? get coverUrl => (coverId != null && coverId!.isNotEmpty)
      ? 'https://covers.openlibrary.org/b/id/$coverId-M.jpg'
      : null;

  /// Image de couverture haute résolution utilisée sur la page de détail.
  String? get coverUrlLarge => (coverId != null && coverId!.isNotEmpty)
      ? 'https://covers.openlibrary.org/b/id/$coverId-L.jpg'
      : null;

  factory Book.fromJson(Map<String, dynamic> json) {
    // Convertit les noms des auteurs en une liste List<String> de façon sécurisée
    List<String> authors = [];
    if (json['author_name'] != null && json['author_name'] is List) {
      authors = (json['author_name'] as List).map((e) => e.toString()).toList();
    } else if (json['authors'] is List) {
      authors = (json['authors'] as List)
          .map((author) {
            if (author is Map) {
              return author['name']?.toString() ?? '';
            }
            return author.toString();
          })
          .where((name) => name.isNotEmpty)
          .toList();
    }

    return Book(
      key: json['key']?.toString() ?? '',
      title: json['title']?.toString() ?? 'Titre inconnu',
      author: authors.isNotEmpty ? authors.join(', ') : 'Auteur inconnu',
      firstPublishYear:
          json['first_publish_year']?.toString() ?? 'Non renseigné',
      coverId: (json['cover_i'] ?? json['cover_id'])?.toString(),
      isbn:
          (json['isbn'] as List<dynamic>?)?.map((e) => e.toString()).toList() ??
          [],
      language:
          (json['language'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      isRead: json['isRead'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
    'key': key,
    'title': title,
    'author_name': [author],
    'first_publish_year': firstPublishYear,
    'cover_i': coverId,
    'isbn': isbn,
    'language': language,
    'isRead': isRead,
  };
}
