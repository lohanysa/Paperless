//gatillo que activa


abstract class BooksEvent {}

//cheque permisos
class CheckInitialStatus extends BooksEvent{}

//trigger en casi de estar vacio
class ScanBooks extends BooksEvent {}


//cargar libros en UI
class LoadBooks extends BooksEvent {}


//dispara buscar info de 1 libro
class ShowBookDetails extends BooksEvent {
  final int bookId;

  ShowBookDetails(this.bookId);
}

//evento error
class ErrorEvent extends BooksEvent {
  final String message;

  ErrorEvent(this.message);
}