import 'dart:async';
import 'dart:collection';
import 'dart:isolate';
import 'dart:math' as math;

import 'package:ConejoLector/Data/Extractores/AlmacenPortadas.dart';
import 'package:ConejoLector/Data/Extractores/EpubExtractor.dart';
import 'package:ConejoLector/Data/Extractores/Extraccion.dart';
import 'package:ConejoLector/Data/Extractores/FuenteArchivos.dart';
import 'package:ConejoLector/Data/Extractores/PdfExtractor.dart';
import 'package:ConejoLector/Domain/Entities/Book.dart';
import 'package:ConejoLector/Domain/Entities/EventoEscaneo.dart';

/// Orquesta el descubrimiento de archivos y la extracción concurrente de
/// metadatos usando un pool de [maxConcurrencia] isolates.
///
/// Diseño en PIPELINE (recorrido y extracción a la vez):
///  - Un recorredor lista las carpetas (vía [FuenteArchivos]: rutas
///    normales o carpetas SAF) y va metiendo candidatos en una cola,
///    descartando lo que ya está guardado sin cambios (huella
///    `id + fechaModificado`).
///  - N trabajadores consumen la cola: obtienen una copia local legible
///    (si hace falta), extraen en un isolate vía `Isolate.run` y liberan
///    la copia.
///  - [presupuestoMemoria] limita cuántos bytes de archivos se cargan en RAM
///    a la vez (los extractores leen el archivo completo). Los archivos
///    mayores que [tamanoMaximoExtraccion] no se abren: se registran solo
///    con el nombre del archivo.
///  - Si el consumidor cancela la suscripción, recorrido y trabajadores se
///    detienen en cuanto terminan el archivo en curso.
class GlobalExtractor {
  final List<String> extensiones;
  final int maxConcurrencia;
  final int presupuestoMemoria;
  final int tamanoMaximoExtraccion;
  final FuenteArchivos fuente;

  const GlobalExtractor({
    this.extensiones = const ['pdf', 'epub'],
    this.maxConcurrencia = 4,
    this.presupuestoMemoria = 96 * 1024 * 1024,
    this.tamanoMaximoExtraccion = 150 * 1024 * 1024,
    this.fuente = const FuenteCompuesta(),
  });

  /// Cada cuántos archivos encontrados se informa el avance del recorrido.
  static const int _avisoCada = 25;

  /// Escanea las [raices] emitiendo [EventoEscaneo] conforme avanza.
  ///
  /// [existentes]: mapa `id -> modificado` ya guardado; los archivos cuya
  /// fecha coincide se omiten. [directorioPortadas]: dónde se escriben las
  /// miniaturas generadas dentro del isolate (EPUB). [directorioTemporal]:
  /// dónde se copian los archivos que no son legibles directamente (SAF).
  Stream<EventoEscaneo> escanear(
    List<String> raices, {
    Map<String, DateTime> existentes = const {},
    required String directorioPortadas,
    required String directorioTemporal,
  }) {
    late final StreamController<EventoEscaneo> controller;
    var cancelado = false;

    Future<void> ejecutar() async {
      var encontrados = 0;
      var procesados = 0;
      var omitidos = 0;
      var fallidos = 0;
      final raicesSinAcceso = <String>[];

      final cola = _ColaAsync<ArchivoFuente>();
      final memoria = _PresupuestoMemoria(presupuestoMemoria);

      void emitir(EventoEscaneo evento) {
        if (!cancelado) controller.add(evento);
      }

      void informarRecorrido({required bool completo}) => emitir(
        CandidatosEncontrados(
          porProcesar: encontrados,
          omitidos: omitidos,
          recorridoCompleto: completo,
        ),
      );

      // ── Productor: recorre carpetas y llena la cola ──────────────────────
      Future<void> recorrer() async {
        try {
          final vistos = <String>{};
          var ultimoAviso = 0;

          for (final raiz in raices) {
            try {
              final archivos = fuente.listar(
                raiz,
                extensiones,
                () => cancelado,
              );
              await for (final archivo in archivos) {
                if (cancelado) return;
                // Ya visto (symlink o carpetas solapadas).
                if (!vistos.add(archivo.id)) continue;

                final previo = existentes[archivo.id];
                // Tolerancia de 1 s: Isar trunca los microsegundos.
                final sinCambios =
                    previo != null &&
                    archivo.modificado.difference(previo).inSeconds.abs() <= 1;
                if (sinCambios) {
                  omitidos++;
                } else {
                  cola.agregar(archivo);
                  encontrados++;
                }

                if (encontrados + omitidos - ultimoAviso >= _avisoCada) {
                  ultimoAviso = encontrados + omitidos;
                  informarRecorrido(completo: false);
                }
              }
            } catch (_) {
              // Carpeta inaccesible (p. ej. se revocó el permiso o se quitó
              // la tarjeta SD): seguir con las demás y avisar al final.
              raicesSinAcceso.add(raiz);
            }
          }
        } finally {
          cola.cerrar();
          informarRecorrido(completo: true);
        }
      }

      // ── Consumidores: extraen metadatos en isolates ─────────────────────
      Future<void> trabajador() async {
        while (!cancelado) {
          final archivo = await cola.siguiente();
          if (archivo == null) return; // Cola cerrada y vacía.

          try {
            final Book libro;
            if (archivo.tamano > tamanoMaximoExtraccion) {
              // Demasiado grande para cargarlo entero en RAM.
              libro = _libroSinAbrir(archivo);
            } else {
              // Un archivo mayor que el presupuesto se procesa en solitario.
              final reserva = math.min(archivo.tamano, presupuestoMemoria);
              await memoria.reservar(reserva);
              try {
                libro = await _extraer(
                  archivo,
                  directorioTemporal,
                  directorioPortadas,
                );
              } finally {
                memoria.liberar(reserva);
              }
            }
            procesados++;
            emitir(LibroProcesado(libro));
          } catch (e) {
            fallidos++;
            emitir(ArchivoFallido(archivo.id, motivoDeError(e)));
          }
        }
      }

      try {
        await Future.wait([
          recorrer(),
          for (var i = 0; i < maxConcurrencia; i++) trabajador(),
        ]);
      } finally {
        emitir(
          EscaneoFinalizado(
            procesados: procesados,
            omitidos: omitidos,
            fallidos: fallidos,
            raicesSinAcceso: raicesSinAcceso,
          ),
        );
        // Sin await: tras una cancelación el "done" puede no completarse.
        unawaited(controller.close());
      }
    }

    // La ejecución arranca con el primer listener y se detiene al cancelar.
    controller = StreamController<EventoEscaneo>(
      onListen: ejecutar,
      onCancel: () => cancelado = true,
    );
    return controller.stream;
  }

  /// Copia local (si hace falta) → extracción en isolate → liberar copia.
  Future<Book> _extraer(
    ArchivoFuente archivo,
    String directorioTemporal,
    String directorioPortadas,
  ) async {
    final String rutaLocal;
    try {
      rutaLocal = await fuente.materializar(archivo, directorioTemporal);
    } catch (e) {
      throw ExtraccionException('No se pudo leer el archivo ($e)');
    }
    try {
      return await _extraerEnIsolate(
        ArchivoAExtraer(
          rutaLocal: rutaLocal,
          id: archivo.id,
          nombreArchivo: archivo.nombre,
          modificado: archivo.modificado,
        ),
        directorioPortadas,
      );
    } finally {
      await fuente.liberar(archivo, rutaLocal);
    }
  }

  /// Libro registrado solo con datos del sistema de archivos.
  static Book _libroSinAbrir(ArchivoFuente a) => Book(
    ruta: a.id,
    nombre: nombreSinExtension(a.nombre),
    tipo: TipoArchivo.desde(extensionDe(a.nombre)),
    creado: DateTime.now(),
    modificadoArchivo: a.modificado,
    coleccion: 'libros',
  );
}

/// Texto entendible para el usuario a partir de cualquier error.
String motivoDeError(Object e) => switch (e) {
  ExtraccionException(:final mensaje) => mensaje,
  _ => 'Error inesperado al leer el archivo ($e)',
};

/// Lanza la extracción en un isolate. Debe ser TOP-LEVEL: si fuera un
/// closure anidado en un scope que capture un objeto no-serializable
/// (p. ej. un StreamController), Isolate.run fallaría con
/// "object is unsendable".
Future<Book> _extraerEnIsolate(ArchivoAExtraer archivo, String portadas) =>
    Isolate.run(() => _extraerSegunTipo(archivo, portadas));

/// Corre DENTRO del isolate. Las [ExtraccionException] llegan al llamador
/// con su mensaje intacto.
Future<Book> _extraerSegunTipo(ArchivoAExtraer archivo, String portadas) {
  return switch (extensionDe(archivo.nombreArchivo)) {
    'pdf' => PdfExtractor.extraer(archivo),
    'epub' => EpubExtractor.extraer(archivo, AlmacenPortadas(portadas)),
    final ext => throw ExtraccionException('Formato no soportado (.$ext)'),
  };
}

/// Cola FIFO asíncrona: `siguiente()` espera hasta que haya un elemento o
/// la cola se cierre (entonces devuelve `null`).
class _ColaAsync<T> {
  final _elementos = Queue<T>();
  final _esperando = Queue<Completer<T?>>();
  bool _cerrada = false;

  void agregar(T elemento) {
    if (_esperando.isNotEmpty) {
      _esperando.removeFirst().complete(elemento);
    } else {
      _elementos.add(elemento);
    }
  }

  void cerrar() {
    _cerrada = true;
    while (_esperando.isNotEmpty) {
      _esperando.removeFirst().complete(null);
    }
  }

  Future<T?> siguiente() {
    if (_elementos.isNotEmpty) return Future.value(_elementos.removeFirst());
    if (_cerrada) return Future.value(null);
    final c = Completer<T?>();
    _esperando.add(c);
    return c.future;
  }
}

/// Semáforo por BYTES: limita la memoria total reservada por los
/// trabajadores. Orden FIFO; si no hay nada en uso, cualquier reserva pasa
/// (así un archivo mayor que la capacidad no bloquea para siempre).
class _PresupuestoMemoria {
  final int capacidad;
  int _enUso = 0;
  final _esperando = Queue<(int, Completer<void>)>();

  _PresupuestoMemoria(this.capacidad);

  bool _cabe(int bytes) => _enUso == 0 || _enUso + bytes <= capacidad;

  Future<void> reservar(int bytes) {
    if (_esperando.isEmpty && _cabe(bytes)) {
      _enUso += bytes;
      return Future.value();
    }
    final c = Completer<void>();
    _esperando.add((bytes, c));
    return c.future;
  }

  void liberar(int bytes) {
    _enUso -= bytes;
    while (_esperando.isNotEmpty && _cabe(_esperando.first.$1)) {
      final (b, c) = _esperando.removeFirst();
      _enUso += b;
      c.complete();
    }
  }
}
