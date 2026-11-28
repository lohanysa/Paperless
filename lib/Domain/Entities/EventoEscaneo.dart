import 'package:ConejoLector/Domain/Entities/Book.dart';

/// Eventos emitidos durante un escaneo de la biblioteca.
///
/// Permiten a la capa de presentación implementar renderizado progresivo
/// sin acoplarse a cómo se recorren o extraen los archivos.
sealed class EventoEscaneo {
  const EventoEscaneo();
}

/// Progreso del RECORRIDO de carpetas. Se emite varias veces: el recorrido
/// y la extracción van en paralelo, así que el total crece mientras se
/// buscan archivos.
class CandidatosEncontrados extends EventoEscaneo {
  /// Archivos nuevos/cambiados encontrados hasta ahora (a extraer).
  final int porProcesar;

  /// Archivos omitidos porque ya están guardados y no cambiaron.
  final int omitidos;

  /// `true` cuando ya se recorrieron todas las carpetas.
  final bool recorridoCompleto;

  const CandidatosEncontrados({
    required this.porProcesar,
    required this.omitidos,
    required this.recorridoCompleto,
  });
}

/// Un libro fue extraído correctamente (cuenta para el progreso).
class LibroProcesado extends EventoEscaneo {
  final Book libro;

  const LibroProcesado(this.libro);
}

/// Se generó la portada de un libro ya emitido (NO cuenta para el progreso;
/// solo actualiza la miniatura en pantalla).
class PortadaGenerada extends EventoEscaneo {
  final Book libro;

  const PortadaGenerada(this.libro);
}

/// Un archivo falló al extraerse. NO detiene el escaneo global.
class ArchivoFallido extends EventoEscaneo {
  final String ruta;
  final Object error;

  const ArchivoFallido(this.ruta, this.error);
}

/// Resumen final cuando todos los archivos fueron procesados.
class EscaneoFinalizado extends EventoEscaneo {
  final int procesados;
  final int omitidos;
  final int fallidos;

  /// Libros quitados de la biblioteca porque su archivo ya no existe.
  final int eliminados;

  /// Carpetas que no se pudieron leer (permiso revocado, SD quitada...).
  /// Sus libros NO se eliminan.
  final List<String> raicesSinAcceso;

  const EscaneoFinalizado({
    required this.procesados,
    required this.omitidos,
    required this.fallidos,
    this.eliminados = 0,
    this.raicesSinAcceso = const [],
  });
}
