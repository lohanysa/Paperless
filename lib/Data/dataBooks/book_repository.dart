// lib/data/dataBooks/book_repository.dart
//
// Esta clase NO conoce el BLoC. Su única responsabilidad es coordinar
// cuál extractor usar según el tipo de archivo.
// El BLoC es quien decide si llamar al repositorio o usar su cache.

import '../../core/metadata/metadata_extractor.dart';
import '../../core/metadata/pdf_metadata_extractor.dart';
import '../../core/metadata/epub_metadata_extractor.dart';
import '../../models/booksModels/books.dart';

// lib/data/dataBooks/book_repository.dart


/// Repositorio de libros.
/// Responsabilidad única: elegir el extractor correcto y devolver Book.
/// 
/// Compatibilidad con Drift (futura integración):
/// Cuando Drift esté listo, este repositorio recibirá también un
/// [LocalBookDataSource] como dependencia. El flujo será:
///   1. Consultar Drift → si existe y está actualizado, devolver de BD.
///   2. Si no existe → extraer del archivo → guardar en Drift → devolver.
/// El BLoC NO cambia — solo cambia este repositorio.
class BookRepository {
  // Lista de extractores registrados.
  // Para agregar soporte a .mobi o .cbz, solo añadir aquí.
  final List<MetadataExtractor> _extractors = [
    PdfMetadataExtractor(),
    EpubMetadataExtractor(),
  ];

  /// Extrae metadatos de UN archivo. Corre en el hilo principal.
  /// pdfx requiere el hilo principal para inicializar su motor de rendering.
  Future<Book> extractMetadata(String filePath) async {
    final extension = filePath.split('.').last.toLowerCase();

    final extractor = _extractors.firstWhere(
      (e) => e.supports(extension),
      orElse: () => throw UnsupportedFormatException(extension),
    );

    return await extractor.extract(filePath);
  }

  /// Extrae todos los archivos secuencialmente.
  /// Los errores individuales NO detienen el proceso — se registran y continúan.
  /// Devuelve tanto los libros exitosos como los errores, para que el BLoC
  /// pueda informar a la UI sin silenciar fallos.
  Future<ExtractionResult> extractAll(List<String> filePaths) async {
    final List<Book> books = [];
    final Map<String, String> errors = {}; // path → mensaje de error

    for (final path in filePaths) {
      try {
        final book = await extractMetadata(path);
        books.add(book);
      } on MetadataExtractionException catch (e) {
        errors[path] = e.message;
      } on UnsupportedFormatException catch (e) {
        errors[path] = e.toString();
      } catch (e) {
        errors[path] = e.toString();
      }
    }

    return ExtractionResult(books: books, errors: errors);
  }
}

/// Resultado de una extracción en lote.
/// Permite al BLoC saber qué libros se cargaron y cuáles fallaron,
/// en lugar de silenciar errores con print().
class ExtractionResult {
  final List<Book> books;
  final Map<String, String> errors; // path → descripción del error

  const ExtractionResult({required this.books, required this.errors});

  bool get hasErrors => errors.isNotEmpty;
  bool get hasBooks => books.isNotEmpty;
}

class UnsupportedFormatException implements Exception {
  final String extension;
  const UnsupportedFormatException(this.extension);

  @override
  String toString() => 'Formato no soportado: .$extension';
}

/*class BookRepository{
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
}*/