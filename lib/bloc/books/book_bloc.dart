// lib/bloc/books/books_bloc.dart
//
// DEPENDENCIA: flutter_bloc
//   flutter pub add flutter_bloc
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:paperless3/core/metadata/metadata_extractor.dart';
import '../../Data/dataBooks/book_repository.dart';
import '../../models/booksModels/books.dart';
import 'books_event.dart';
import 'books_state.dart';
import 'package:flutter/foundation.dart';




class BooksBloc extends Bloc<BooksEvent, BooksState> {
  final BookRepository _repository;
  final Map<String, Book> _cache = {};

  BooksBloc({required BookRepository repository})
      : _repository = repository,
        super(BooksInitial()) {
    on<LoadBookMetadata>(_onLoadBookMetadata);
    on<LoadAllBooks>(_onLoadAllBooks);
    on<UpdateReadingProgress>(_onUpdateReadingProgress);
    on<ClearBooksCache>(_onClearCache);
  }

  Future<void> _onLoadBookMetadata(
    LoadBookMetadata event,
    Emitter<BooksState> emit,
  ) async {
    if (_cache.containsKey(event.filePath)) {
      emit(BooksLoaded(Map.from(_cache)));
      return;
    }

    emit(BooksLoading());
    try {
      final book = await _repository.extractMetadata(event.filePath);
      _cache[event.filePath] = book;
      emit(BooksLoaded(Map.from(_cache)));
    } on MetadataExtractionException catch (e) {
      emit(BookLoadError(event.filePath, e.message));
    } catch (e) {
      emit(BookLoadError(event.filePath, e.toString()));
    }
  }

  Future<void> _onLoadAllBooks(
    LoadAllBooks event,
    Emitter<BooksState> emit,
  ) async {
    emit(BooksLoading());

    final toExtract = event.filePaths
        .where((path) => !_cache.containsKey(path))
        .toList();

    if (toExtract.isNotEmpty) {
      // extractAll ahora devuelve ExtractionResult con errores explícitos
      final result = await _repository.extractAll(toExtract);

      for (final book in result.books) {
        _cache[book.path] = book;
      }

      // Los errores quedan disponibles para logging o UI futura.
      // Con Drift, aquí también persistirías result.books en la BD.
      if (result.hasErrors) {
        for (final entry in result.errors.entries) {
          debugPrint('Error extrayendo ${entry.key}: ${entry.value}');
        }
      }
    }

    // Siempre emitimos BooksLoaded — incluso si algunos archivos fallaron,
    // los que sí se extrajeron deben aparecer en la UI.
    emit(BooksLoaded(Map.from(_cache)));
  }

  Future<void> _onUpdateReadingProgress(
    UpdateReadingProgress event,
    Emitter<BooksState> emit,
  ) async {
    final existing = _cache[event.filePath];
    if (existing == null) return;

    _cache[event.filePath] = existing.copyWith(
      lastPageRead: event.currentPage,
      lastReadAt: DateTime.now(),
    );
    emit(BooksLoaded(Map.from(_cache)));
  }

  Future<void> _onClearCache(
    ClearBooksCache event,
    Emitter<BooksState> emit,
  ) async {
    _cache.clear();
    emit(BooksInitial());
  }
}
/*class BooksBloc extends Bloc<BooksEvent, BooksState> {
  final BookRepository _repository;

  // Cache en memoria: Map<filePath, Book>
  // Se preserva durante toda la sesión mientras el BLoC esté vivo.
  final Map<String, Book> _cache = {};

  BooksBloc({required BookRepository repository})
      : _repository = repository,
        super(BooksInitial()) {

    on<LoadBookMetadata>(_onLoadBookMetadata);
    on<LoadAllBooks>(_onLoadAllBooks);
    on<UpdateReadingProgress>(_onUpdateReadingProgress);
    on<ClearBooksCache>(_onClearCache);
  }

  /// Carga UN libro: primero revisa el cache, luego extrae si no existe.
  Future<void> _onLoadBookMetadata(
   
    LoadBookMetadata event,
    Emitter<BooksState> emit,
  ) async {
     print('entro en el bloc, estas en onloadbookmetadata');
    // ① ¿Ya está en cache? Emite directamente sin tocar el disco.
    if (_cache.containsKey(event.filePath)) {
      emit(BooksLoaded(Map.from(_cache)));
      return;
    }

    // ② No está en cache → extraer del archivo
    emit(BooksLoading());
    try {
      print ('inicio estrar el archivo ');
      final book = await _repository.extractMetadata(event.filePath);
      print ('guarda_ el cahe para la sesion ');
      _cache[event.filePath] = book; // ③ Guardar en cache para la sesión
      emit(BooksLoaded(Map.from(_cache)));
    } on MetadataExtractionException catch (e) {
      emit(BookLoadError(event.filePath, e.message));
    } catch (e) {
      emit(BookLoadError(event.filePath, e.toString()));
    }
  }

  /// Carga TODOS los archivos de una lista en paralelo.
  /// Los archivos que ya están en cache se usan directamente.
  Future<void> _onLoadAllBooks(
    LoadAllBooks event,
    Emitter<BooksState> emit,
  ) async {
    emit(BooksLoading());
    print('INICIO onLoadAllBooks (BLOC)');
    // Separar los que ya están en cache de los que hay que extraer
    print ('Separar los que ya están en cache de los que hay que extraer (  BLOC)');
    final cached   = <String>[];
    final toExtract = <String>[];

    for (final path in event.filePaths) {
      if (_cache.containsKey(path)) {
        cached.add(path);
      } else {
        toExtract.add(path);  
      }
    }

    // Extraer solo los que faltan
        print('EXTRAER SOLO LO QUE FALTA_ onLoadAllBooks_(BLOC)');
    if (toExtract.isNotEmpty) {
      print('onLoadAllBooks (BLOC) LLAMA A EXTRACTALL');
      final extracted = await _repository.extractAll(toExtract);
      print('entra al for de  onLoadAllBooks (bloc)');
      for (final book in extracted) {
        _cache[book.path] = book;
      }
    }
    print('mit(BooksLoaded(Map.from(_cache))); de  onLoadAllBooks (bloc)');
    emit(BooksLoaded(Map.from(_cache)));
  }

  /// Actualiza el progreso de lectura solo en memoria — operación O(1).
  Future<void> _onUpdateReadingProgress(
    UpdateReadingProgress event,
    Emitter<BooksState> emit,
  ) async {
        print('INICIO onUpdateReadingProgress (BLOC)');
    final existing = _cache[event.filePath];
    if (existing == null) return; // Libro no cargado aún

    _cache[event.filePath] = existing.copyWith(
      lastPageRead: event.currentPage,
      lastReadAt: DateTime.now(),
    );
    emit(BooksLoaded(Map.from(_cache)));
  }

  Future<void> _onClearCache(
    ClearBooksCache event,
    Emitter<BooksState> emit,
  ) async {
    _cache.clear();
    emit(BooksInitial());
  }
}*/