//estados delos libros
//1. estado inicial, sin datos
//2. estado de carga, mientras se escanean los documentos o se cargan los datos
//3. estado de datos cargados, cuando se han cargado los metadatos de los libros desde la base de datos local (isar)
//4. estado de error


import 'package:ConejoLector/Models/Metadata.dart';

abstract class BooksState {}

//verificar si hay datos, estado inicial
class BooksInitial extends BooksState {

  //estado inicial este acto se activa 
  //la primera vez que se abre el app

}

//no hay datos, estado vacio
class BooksEmpy extends BooksState {}

//hay datos , estado cargado
class BooksLoaded extends BooksState {

  final List<Metadata> books;
  BooksLoaded({required this.books});
  
}

//estado de error
class BooksError extends BooksState {
  final String message;

  BooksError(this.message);
}
class BooksLoading extends BooksState {}

//permiso denegado, necesitamos decirle algo al usuario
class BooksPermissionDenied extends BooksState {}
