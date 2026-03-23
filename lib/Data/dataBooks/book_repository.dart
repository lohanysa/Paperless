// lib/data/dataBooks/book_repository.dart
//
// Esta clase NO conoce el BLoC. Su única responsabilidad es coordinar
// cuál extractor usar según el tipo de archivo.
// El BLoC es quien decide si llamar al repositorio o usar su cache.

import '../../core/metadata/metadata_extractor.dart';
import '../../core/metadata/pdf_metadata_extractor.dart';
import '../../core/metadata/epub_metadata_extractor.dart';
import '../../Models/booksModels/books.dart';

class BookRepository {
  // Lista de extractores registrados. Para añadir un nuevo formato
  // (ej: MOBI) solo agrega una clase que implemente MetadataExtractor
  // y agrégala aquí. El resto del código no cambia.
  final List<MetadataExtractor> _extractors = [
    PdfMetadataExtractor(),
    EpubMetadataExtractor(),
  ];

  /// Extrae metadatos del archivo en [filePath].
  /// Lanza [UnsupportedFormatException] si ningún extractor soporta la extensión.
  Future<Book> extractMetadata(String filePath) async {
    final extension = filePath.split('.').last.toLowerCase();

    final extractor = _extractors.firstWhere(
      (e) => e.supports(extension),
      orElse: () => throw UnsupportedFormatException(extension),
    );

    return await extractor.extract(filePath);
  }

  /// Extrae metadatos de múltiples archivos en paralelo.
  /// Retorna una lista donde los errores son silenciados (el archivo se omite).
  /// Útil para la carga inicial del directorio de descargas.
  Future<List<Book>> extractAll(List<String> filePaths) async {
    final results = await Future.wait(
      filePaths.map((path) async {
        try {
          return await extractMetadata(path);
        } on MetadataExtractionException {
          return null; // Archivo corrupto → se ignora, no detiene la carga
        }
      }),
    );
    return results.whereType<Book>().toList();
  }
}

class UnsupportedFormatException implements Exception {
  final String extension;
  const UnsupportedFormatException(this.extension);

  @override
  String toString() => 'Formato no soportado: .$extension';
}