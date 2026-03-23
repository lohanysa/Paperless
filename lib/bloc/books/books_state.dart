// lib/bloc/books/books_state.dart
import '../../Models/booksModels/books.dart';

/// Estado base del BooksBloc.
abstract class BooksState {}

/// Estado inicial — no se ha cargado nada aún.
class BooksInitial extends BooksState {}

/// Cargando metadatos de uno o más libros.
class BooksLoading extends BooksState {}

/// Cache con todos los libros cargados.
/// [books] es un para el mapa de los libros lookup.
class BooksLoaded extends BooksState {
  final Map<String, Book> books;
   BooksLoaded(this.books);

  /// Helper para obtener la lista ordenada por última lectura.
  List<Book> get recentlyRead {
    final list = books.values.where((b) => b.lastReadAt != null).toList();
    list.sort((a, b) => b.lastReadAt!.compareTo(a.lastReadAt!));
    return list;
  }
}

/// Error al cargar un libro específico. Los demás libros siguen disponibles.
class BookLoadError extends BooksState {
  final String filePath;
  final String message;
   BookLoadError(this.filePath, this.message);
}