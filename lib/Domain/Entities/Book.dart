import 'package:equatable/equatable.dart';

/// Formatos de archivo soportados.
enum TipoArchivo {
  pdf,
  epub,
  desconocido;

  /// Convierte el texto persistido ('pdf', 'epub'...) al enum.
  static TipoArchivo desde(String? valor) => switch (valor?.toLowerCase()) {
    'pdf' => TipoArchivo.pdf,
    'epub' => TipoArchivo.epub,
    _ => TipoArchivo.desconocido,
  };
}

/// Estado de lectura de un libro.
enum EstadoLectura {
  noLeido,
  leyendo,
  completado;

  /// Regla de negocio ÚNICA para calcular el estado a partir de la posición.
  ///
  /// - PDF: [posicion] es la página, empezando en 1.
  /// - EPUB: [posicion] es el índice de página, empezando en 0.
  static EstadoLectura calcular({
    required TipoArchivo tipo,
    required int posicion,
    required int total,
  }) {
    final baseCero = tipo == TipoArchivo.epub;
    final ultima = baseCero ? total - 1 : total;
    final inicio = baseCero ? 0 : 1;

    if (total > 0 && posicion >= ultima) return EstadoLectura.completado;
    if (posicion > inicio) return EstadoLectura.leyendo;
    return EstadoLectura.noLeido;
  }
}

/// Entidad de dominio de un libro.
///
/// Inmutable y sin dependencias de Flutter ni de Isar: la UI y los BLoCs
/// trabajan solo con esta clase. Es Dart puro, así que también se puede
/// enviar entre isolates.
class Book extends Equatable {
  /// Id de persistencia. `null` = aún no guardado.
  final int? id;
  final String ruta;
  final String nombre;
  final String autor;
  final TipoArchivo tipo;
  final String? sinopsis;
  final int totalPaginas;

  /// PDF: última página vista (base 1). EPUB: última página (base 0) según
  /// la paginación por pantalla; [totalPaginas] es el total con esa misma
  /// paginación (o una estimación si el libro aún no se abrió).
  final int ultimaPagina;

  /// Ruta del archivo JPEG de la miniatura (no los bytes: ver AlmacenPortadas).
  final String? rutaPortada;
  final DateTime? creado;
  final DateTime? ultimaVisto;
  final DateTime? modificadoArchivo;
  final EstadoLectura estado;
  final String? coleccion;
  final bool favorito;

  const Book({
    this.id,
    required this.ruta,
    required this.nombre,
    this.autor = 'Autor desconocido',
    required this.tipo,
    this.sinopsis,
    this.totalPaginas = 0,
    this.ultimaPagina = 0,
    this.rutaPortada,
    this.creado,
    this.ultimaVisto,
    this.modificadoArchivo,
    this.estado = EstadoLectura.noLeido,
    this.coleccion,
    this.favorito = false,
  });

  bool get tienePortada => rutaPortada != null && rutaPortada!.isNotEmpty;

  /// Progreso de lectura entre 0.0 y 1.0.
  double get progreso =>
      totalPaginas <= 0 ? 0 : (ultimaPagina / totalPaginas).clamp(0.0, 1.0);

  Book copyWith({
    int? id,
    String? nombre,
    String? autor,
    String? sinopsis,
    int? totalPaginas,
    int? ultimaPagina,
    String? rutaPortada,
    DateTime? creado,
    DateTime? ultimaVisto,
    DateTime? modificadoArchivo,
    EstadoLectura? estado,
    String? coleccion,
    bool? favorito,
  }) {
    return Book(
      id: id ?? this.id,
      ruta: ruta,
      nombre: nombre ?? this.nombre,
      autor: autor ?? this.autor,
      tipo: tipo,
      sinopsis: sinopsis ?? this.sinopsis,
      totalPaginas: totalPaginas ?? this.totalPaginas,
      ultimaPagina: ultimaPagina ?? this.ultimaPagina,
      rutaPortada: rutaPortada ?? this.rutaPortada,
      creado: creado ?? this.creado,
      ultimaVisto: ultimaVisto ?? this.ultimaVisto,
      modificadoArchivo: modificadoArchivo ?? this.modificadoArchivo,
      estado: estado ?? this.estado,
      coleccion: coleccion ?? this.coleccion,
      favorito: favorito ?? this.favorito,
    );
  }

  @override
  List<Object?> get props => [
    id,
    ruta,
    nombre,
    autor,
    tipo,
    sinopsis,
    totalPaginas,
    ultimaPagina,
    rutaPortada,
    creado,
    ultimaVisto,
    modificadoArchivo,
    estado,
    coleccion,
    favorito,
  ];
}
