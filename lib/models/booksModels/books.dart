// lib/models/booksModels/book.dart
import 'dart:typed_data';

/// Modelo principal del libro con todos los metadatos posibles.
/// Los campos nullable permiten que la extracción sea parcial:
/// si el PDF no tiene autor, el campo queda null en lugar de fallar.
class Book {
  final String path;           // Ruta absoluta al archivo (clave de cache en BLoC)
  final String title;
  final String author;
  final String description;
  final Uint8List? coverImage; // Bytes de portada para Image.memory()
  final String type;           // 'pdf' | 'epub'

  // Metadatos extendidos
  final int totalPages;
  final int lastPageRead;      // Progreso guardado en sesión
  final DateTime? downloadedAt;
  final DateTime? lastReadAt;
  final String? publisher;
  final String? language;
  final String? isbn;

  const Book({
    required this.path,
    required this.title,
    required this.author,
    required this.type,
    this.description = '',
    this.coverImage,
    this.totalPages = 0,
    this.lastPageRead = 1,
    this.downloadedAt,
    this.lastReadAt,
    this.publisher,
    this.language,
    this.isbn,
  });

  /// Crea una copia del libro con campos actualizados.
  /// Útil en el BLoC cuando se actualiza solo el progreso de lectura.
  Book copyWith({
    int? lastPageRead,
    DateTime? lastReadAt,
    Uint8List? coverImage,
  }) {
    return Book(
      path: path,
      title: title,
      author: author,
      type: type,
      description: description,
      coverImage: coverImage ?? this.coverImage,
      totalPages: totalPages,
      lastPageRead: lastPageRead ?? this.lastPageRead,
      downloadedAt: downloadedAt,
      lastReadAt: lastReadAt ?? this.lastReadAt,
      publisher: publisher,
      language: language,
      isbn: isbn,
    );
  }
}