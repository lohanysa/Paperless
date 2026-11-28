import 'package:ConejoLector/Domain/Entities/Book.dart';
import 'package:equatable/equatable.dart';

/// Estados del BLoC de libros (capa Presentation).
///
/// Jerarquía sellada: el compilador obliga a manejar todos los casos
/// en los `switch` de la UI, evitando estados no contemplados.
sealed class BooksState extends Equatable {
  const BooksState();

  @override
  List<Object?> get props => [];
}

/// Estado inicial antes de verificar la base de datos.
class BooksInitial extends BooksState {
  const BooksInitial();
}

/// Cargando datos desde Isar (Escenario B).
class BooksLoading extends BooksState {
  const BooksLoading();
}

/// No hay libros persistidos: se debe invitar al usuario a escanear.
class BooksEmpty extends BooksState {
  const BooksEmpty();
}

/// Se realizó un escaneo pero no se encontró ningún archivo compatible en el dispositivo.
class BooksNoFilesFound extends BooksState {
  const BooksNoFilesFound();
}

/// Escaneo en curso (Escenario A) con RENDERIZADO PROGRESIVO:
/// [books] contiene lo ya visible (persistido previo + nuevos procesados),
/// [procesados]/[totalPendientes] permiten mostrar una barra de progreso.
///
/// Recorrido y extracción van en paralelo: mientras [buscando] es `true`,
/// [totalPendientes] todavía puede crecer.
class BooksScanning extends BooksState {
  final List<Book> books;
  final int procesados;
  final int totalPendientes;
  final bool buscando;

  const BooksScanning({
    required this.books,
    this.procesados = 0,
    this.totalPendientes = 0,
    this.buscando = true,
  });

  /// Progreso (0.0 - 1.0). `null` = indeterminado (aún buscando archivos).
  double? get progreso {
    if (buscando) return null;
    return totalPendientes <= 0
        ? 1
        : (procesados / totalPendientes).clamp(0.0, 1.0);
  }

  @override
  List<Object?> get props => [books, procesados, totalPendientes, buscando];
}

/// Escaneo/carga terminada: lista final lista para mostrar.
///
/// [aviso] es un mensaje puntual para mostrar (SnackBar) sin perder la
/// lista, p. ej. si falla un re-escaneo o se quitaron libros borrados.
class BooksLoaded extends BooksState {
  final List<Book> books;
  final String? aviso;

  const BooksLoaded({required this.books, this.aviso});

  @override
  List<Object?> get props => [books, aviso];
}

/// Error recuperable (se puede reintentar el escaneo).
class BooksError extends BooksState {
  final String message;

  const BooksError(this.message);

  @override
  List<Object?> get props => [message];
}

/// Aún no hay carpetas elegidas: invitar al usuario a elegir dónde están
/// sus libros.
class BooksSinCarpetas extends BooksState {
  const BooksSinCarpetas();
}
