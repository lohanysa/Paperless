import 'package:equatable/equatable.dart';

/// Eventos del BLoC de libros (capa Presentation).
abstract class BooksEvent extends Equatable {
  const BooksEvent();

  @override
  List<Object?> get props => [];
}

/// Disparado al abrir la app: verifica si ya hay datos persistidos en Isar
/// (Escenario B: carga normal) o si hace falta un primer escaneo.
class CheckInitialStatus extends BooksEvent {
  const CheckInitialStatus();
}

/// Disparado por el usuario (botón "Escanear" o Pull-to-refresh):
/// escanea las carpetas elegidas por el usuario, extrae metadatos y persiste.
/// (Escenario A: primera ejecución o actualización manual)
class ScanBooks extends BooksEvent {
  const ScanBooks();
}
