// lib/data/dataBooks/book_repository.dart
//
// Esta clase NO conoce el BLoC. Su única responsabilidad es coordinar
// cuál extractor usar según el tipo de archivo.
// El BLoC es quien decide si llamar al repositorio o usar su cache.
import 'package:flutter/foundation.dart';
import '../../core/metadata/metadata_extractor.dart';
import '../../core/metadata/pdf_metadata_extractor.dart';
import '../../core/metadata/epub_metadata_extractor.dart';
import '../../models/booksModels/books.dart';

class BookRepository{
  /// Extrae metadatos de un solo archivo usando un hilo separado.
  Future<Book> extractMetadata(String filePath) async {
    // 'compute' envía la tarea al hilo secundario
    return await compute(_extractTask, filePath);
  }
  
  Future<List<Book>> extractAll(List<String> filePaths) async {
    final List<Book> books = [];
    
    print('Iniciando extracción de ${filePaths.length} archivos en segundo plano...');

    for (final path in filePaths) {
      try {
        // Ejecutamos cada extracción en el Isolate
        final book = await extractMetadata(path);
        books.add(book);
        print('Cargado con éxito: ${book.title}');
      } catch (e) {
        // Si un archivo falla o no es soportado, lo ignoramos y seguimos
        print('Error omitido en $path: $e');
      }
    }

    print('Extracción finalizada. Total: ${books.length} libros.');
    return books;
  }
}

class UnsupportedFormatException implements Exception {
  final String extension;
  const UnsupportedFormatException(this.extension);

  @override
  String toString() => 'Formato no soportado: .$extension';
}


//ISOLATE
//evitar compartir memoria y que consuma mucho recursos
//trabaja de manera separada, con su propio nucleo
Future<Book> _extractTask(String filePath) async {
  final List<MetadataExtractor> extractors = [
    PdfMetadataExtractor(),
    EpubMetadataExtractor(),
  ];

  final extension = filePath.split('.').last.toLowerCase();

  final extractor = extractors.firstWhere(
    (e) => e.supports(extension),
    orElse: () => throw UnsupportedFormatException(extension),
  );

  return await extractor.extract(filePath);
}