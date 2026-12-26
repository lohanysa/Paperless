import 'package:ConejoLector/Domain/Entities/Book.dart';
import 'package:ConejoLector/Domain/Entities/EventoEscaneo.dart';

/// Contrato de acceso a datos de libros (capa DOMAIN).
///
/// La capa de presentación (BLoCs) solo conoce esta abstracción y la
/// entidad [Book]; la implementación concreta (Isar, escáner) vive en Data.
/// Así se puede testear con un fake y cambiar de base de datos sin tocar UI.
abstract class BookRepository {
  /// Cantidad de libros guardados.
  Future<int> contar();

  /// Todos los libros guardados.
  Future<List<Book>> obtenerTodos();

  /// Un libro por su id, o `null` si no existe.
  Future<Book?> obtenerPorId(int id);

  /// Guarda la posición de lectura de un libro.
  Future<void> actualizarProgreso(
    int id, {
    required int ultimaPagina,
    required int totalPaginas,
    required EstadoLectura estado,
  });

  /// Marca o desmarca un libro como favorito.
  Future<void> cambiarFavorito(int id, {required bool favorito});

  /// Quita de la biblioteca los libros que pertenecen a la carpeta
  /// [carpetaId] (cuando el usuario la deja de usar). Devuelve cuántos.
  Future<int> quitarLibrosDeCarpeta(String carpetaId);

  /// Escanea las carpetas [raices], extrae metadatos y los guarda por lotes
  /// conforme llegan resultados, emitiendo [EventoEscaneo] para que la UI
  /// se actualice de forma progresiva.
  Stream<EventoEscaneo> escanearYPersistir(List<String> raices);
}
