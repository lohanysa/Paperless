import 'package:ConejoLector/Domain/Entities/Book.dart';

/// Secciones de la biblioteca que ofrece el menú lateral.
///
/// Unas muestran una lista de libros ([filtrar]); las que tienen [agrupada]
/// en `true` muestran primero grupos (autores, colecciones, formatos).
enum SeccionBiblioteca {
  continuarLeyendo('Continuar leyendo'),
  finalizados('Finalizados'),
  autores('Autores', agrupada: true),
  colecciones('Colecciones', agrupada: true),
  favoritos('Favoritos'),
  formato('Formato', agrupada: true);

  final String titulo;
  final bool agrupada;

  const SeccionBiblioteca(this.titulo, {this.agrupada = false});

  /// Libros de la sección. Los empezados y terminados van del leído más
  /// recientemente al más antiguo; el resto, por título.
  List<Book> filtrar(List<Book> libros) => switch (this) {
    continuarLeyendo => _porEstado(libros, EstadoLectura.leyendo),
    finalizados => _porEstado(libros, EstadoLectura.completado),
    favoritos => _porTitulo(libros.where((b) => b.favorito)),
    autores || colecciones || formato => _porTitulo(libros),
  };

  /// Libros por grupo, con los grupos en orden alfabético. No distingue
  /// mayúsculas ni espacios sobrantes ("Ana Ruiz" y "ana ruiz " van juntos).
  Map<String, List<Book>> agrupar(List<Book> libros) {
    final grupos = <String, (String, List<Book>)>{};
    for (final libro in filtrar(libros)) {
      final nombre = _grupoDe(libro);
      grupos
          .putIfAbsent(nombre.toLowerCase(), () => (nombre, <Book>[]))
          .$2
          .add(libro);
    }
    final claves = grupos.keys.toList()..sort();
    return {for (final c in claves) grupos[c]!.$1: grupos[c]!.$2};
  }

  String _grupoDe(Book libro) => switch (this) {
    autores => _texto(libro.autor, 'Autor desconocido'),
    colecciones => _texto(libro.coleccion, 'Sin colección'),
    formato =>
      libro.tipo == TipoArchivo.desconocido
          ? 'Otros'
          : libro.tipo.name.toUpperCase(),
    continuarLeyendo || finalizados || favoritos => titulo,
  };

  static String _texto(String? valor, String siVacio) {
    final limpio = valor?.trim() ?? '';
    return limpio.isEmpty ? siVacio : limpio;
  }

  static List<Book> _porTitulo(Iterable<Book> libros) => libros.toList()
    ..sort((a, b) => a.nombre.toLowerCase().compareTo(b.nombre.toLowerCase()));

  static List<Book> _porEstado(List<Book> libros, EstadoLectura estado) {
    final nunca = DateTime.fromMillisecondsSinceEpoch(0);
    return libros.where((b) => b.estado == estado).toList()..sort(
      (a, b) => (b.ultimaVisto ?? nunca).compareTo(a.ultimaVisto ?? nunca),
    );
  }
}
