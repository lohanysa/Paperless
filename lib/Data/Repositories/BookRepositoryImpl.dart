import 'dart:async';
import 'dart:io';

import 'package:ConejoLector/Data/Extractores/AlmacenPortadas.dart';
import 'package:ConejoLector/Data/Extractores/GlobalExtractor.dart';
import 'package:ConejoLector/Data/Mappers/BookMapper.dart';
import 'package:ConejoLector/Data/Models/Metadata.dart';
import 'package:ConejoLector/Domain/Entities/Book.dart';
import 'package:ConejoLector/Domain/Entities/EventoEscaneo.dart';
import 'package:ConejoLector/Domain/Repositories/BookRepository.dart';
import 'package:flutter/foundation.dart';
import 'package:isar_community/isar.dart';

/// Implementación concreta de [BookRepository] sobre Isar (capa DATA).
///
/// Hacia fuera solo expone [Book]; el modelo [Metadata] de Isar no sale de
/// esta capa.
///
/// Decisiones de rendimiento:
///  - Las portadas se guardan como ARCHIVOS ([AlmacenPortadas]); en la BD
///    solo va la ruta, así cargar la biblioteca no mete imágenes en RAM.
///  - Escrituras POR LOTES: una transacción cada [_tamanoLote] libros.
///  - Huella digital: los re-escaneos omiten archivos sin cambios.
///  - Las portadas de PDF (que necesitan el hilo de plataforma) se generan
///    en una cola APARTE, sin frenar la extracción de metadatos.
///  - Un re-escaneo conserva el `id` y los datos de usuario (progreso...).
class BookRepositoryImpl implements BookRepository {
  final Isar isar;
  final GlobalExtractor extractor;
  final AlmacenPortadas portadas;

  /// Carpeta para las copias temporales de archivos SAF durante el escaneo.
  final String directorioTemporal;

  /// Tamaño del lote de persistencia antes de hacer flush a Isar.
  static const int _tamanoLote = 10;

  BookRepositoryImpl({
    required this.isar,
    required this.portadas,
    required this.directorioTemporal,
    this.extractor = const GlobalExtractor(),
  });

  // ─── Consultas ───────────────────────────────────────────────────────────────

  @override
  Future<int> contar() => isar.metadatas.count();

  @override
  Future<List<Book>> obtenerTodos() async {
    final modelos = await isar.metadatas.where().findAll();
    return [for (final m in modelos) m.aEntidad()];
  }

  @override
  Future<Book?> obtenerPorId(int id) async =>
      (await isar.metadatas.get(id))?.aEntidad();

  @override
  Future<void> actualizarProgreso(
    int id, {
    required int ultimaPagina,
    required int totalPaginas,
    required EstadoLectura estado,
  }) async {
    await isar.writeTxn(() async {
      final existente = await isar.metadatas.get(id);
      if (existente == null) return;

      existente
        ..ultima_pagina = ultimaPagina
        ..total_paginas = totalPaginas
        ..ultima_visto = DateTime.now()
        ..Status = estado.index;

      await isar.metadatas.put(existente);
    });
  }

  @override
  Future<void> cambiarFavorito(int id, {required bool favorito}) async {
    await isar.writeTxn(() async {
      final existente = await isar.metadatas.get(id);
      if (existente == null) return;
      await isar.metadatas.put(existente..favorito = favorito);
    });
  }

  // ─── Migración ───────────────────────────────────────────────────────────────

  /// Pasa las portadas antiguas (bytes dentro de Isar) a archivos.
  ///
  /// Idempotente y barata cuando ya no queda nada que migrar: solo consulta
  /// los registros que aún tienen bytes. Llamar una vez al arrancar.
  Future<void> migrarPortadasAntiguas() async {
    try {
      final antiguos = await isar.metadatas
          .filter()
          .portadaIsNotEmpty()
          .findAll();
      if (antiguos.isEmpty) return;

      for (final m in antiguos) {
        final ruta = m.ruta_archivo;
        if (ruta != null && m.ruta_portada == null) {
          m.ruta_portada = await portadas.guardar(
            ruta,
            Uint8List.fromList(m.portada!),
          );
        }
        m.portada = null; // Liberar el blob de la BD en cualquier caso.
      }
      await isar.writeTxn(() => isar.metadatas.putAll(antiguos));
      debugPrint('Portadas migradas a archivos: ${antiguos.length}');
    } catch (e) {
      debugPrint('No se pudieron migrar las portadas antiguas: $e');
    }
  }

  // ─── Escaneo ─────────────────────────────────────────────────────────────────

  /// Huella digital `ruta -> fechaModificado` de lo ya guardado, usada para
  /// omitir archivos sin cambios en re-escaneos.
  Future<Map<String, DateTime>> _obtenerHuellaExistente() async {
    final todos = await isar.metadatas.where().findAll();
    return {
      for (final m in todos)
        // Solo omitir si ya está guardado Y tiene portada (si le falta,
        // se re-extrae para completarla).
        if (m.ruta_archivo != null &&
            m.modificado_archivo != null &&
            m.ruta_portada != null)
          m.ruta_archivo!: m.modificado_archivo!,
    };
  }

  @override
  Stream<EventoEscaneo> escanearYPersistir(List<String> raices) {
    late final StreamController<EventoEscaneo> salida;
    var cancelado = false;

    void emitir(EventoEscaneo evento) {
      if (!cancelado) salida.add(evento);
    }

    Future<void> ejecutar() async {
      // Buffer de escritura diferida (flush por lotes).
      final buffer = <Book>[];
      // Portadas PDF ya generadas cuyo libro quizá aún está en el buffer.
      final portadasGeneradas = <String, String>{};

      // ── Cola de portadas PDF: corre en paralelo a la extracción ─────────
      final colaPortadas = StreamController<Book>();
      Future<void> procesarPortadas() async {
        await for (final libro in colaPortadas.stream) {
          if (cancelado) continue; // Vaciar la cola sin trabajar.
          final ruta = await _generarPortadaPdf(libro.ruta);
          if (ruta == null) continue;
          portadasGeneradas[libro.ruta] = ruta;
          await _guardarRutaPortada(libro.ruta, ruta);
          emitir(PortadaGenerada(libro.copyWith(rutaPortada: ruta)));
        }
      }

      final trabajoPortadas = procesarPortadas();
      EscaneoFinalizado? resumen;

      try {
        await _limpiarTemporales();
        final huella = await _obtenerHuellaExistente();
        // Libros guardados que no pertenecen a ninguna carpeta actual (ruta
        // antigua de la versión con "acceso a todos los archivos", o de una
        // carpeta reemplazada por otra que la contiene). Se intentan ADOPTAR
        // por nombre de archivo + fecha para no perder su progreso.
        final huerfanos = await _librosHuerfanos(raices);
        final porClave = <String, Metadata>{
          for (final m in huerfanos.reversed)
            _claveLegado(
              _nombreArchivoDe(m.ruta_archivo!),
              m.modificado_archivo,
            ): m,
        };
        final adoptados = <int>{};

        final eventos = extractor.escanear(
          raices,
          existentes: huella,
          directorioPortadas: portadas.directorio,
          directorioTemporal: directorioTemporal,
        );

        // Al salir del bucle (break) se cancela la suscripción y el
        // extractor detiene recorrido y trabajadores.
        await for (final evento in eventos) {
          if (cancelado) break;

          switch (evento) {
            case LibroProcesado(:final libro):
              // Fusionar YA con lo guardado para que la UI no muestre el
              // progreso en 0 mientras el lote espera su flush. (_flush
              // vuelve a fusionar dentro de la transacción.)
              var procesado = libro;
              final existente = await isar.metadatas.getByRuta_archivo(
                libro.ruta,
              );
              final previo =
                  existente ??
                  porClave.remove(
                    _claveLegado(
                      _nombreArchivoDe(libro.ruta),
                      libro.modificadoArchivo,
                    ),
                  );
              if (existente == null && previo != null) adoptados.add(previo.id);
              if (previo != null) {
                procesado = _conservarDatosDeUsuario(
                  nuevo: libro,
                  existente: previo.aEntidad(),
                );
              }

              buffer.add(procesado);
              if (buffer.length >= _tamanoLote) {
                await _flush(buffer, portadasGeneradas);
              }
              emitir(LibroProcesado(procesado));

              // El PDF se re-extrajo (nuevo, cambiado o sin portada):
              // generar su portada sin bloquear este bucle.
              if (libro.tipo == TipoArchivo.pdf && !libro.tienePortada) {
                colaPortadas.add(procesado);
              }

            case EscaneoFinalizado():
              resumen = evento; // Se reemite al final, con los eliminados.

            default:
              emitir(evento);
          }
        }

        await colaPortadas.close();
        await trabajoPortadas;
        await _flush(buffer, portadasGeneradas); // Que nada quede sin guardar.

        // Limpiar la biblioteca solo si el escaneo terminó completo.
        final fin = resumen;
        if (!cancelado && fin != null) {
          final accesibles = [
            for (final r in raices)
              if (!fin.raicesSinAcceso.contains(r)) r,
          ];
          var eliminados = await _eliminarAusentes(accesibles);
          // Los huérfanos no adoptados ya no están en ninguna carpeta de la
          // biblioteca: se quitan, salvo que alguna carpeta haya fallado.
          if (fin.raicesSinAcceso.isEmpty) {
            eliminados += await _eliminar([
              for (final m in huerfanos)
                if (!adoptados.contains(m.id)) m,
            ]);
          }
          emitir(
            EscaneoFinalizado(
              procesados: fin.procesados,
              omitidos: fin.omitidos,
              fallidos: fin.fallidos,
              eliminados: eliminados,
              raicesSinAcceso: fin.raicesSinAcceso,
            ),
          );
        }
      } catch (e, st) {
        if (!cancelado) salida.addError(e, st);
      } finally {
        if (!colaPortadas.isClosed) unawaited(colaPortadas.close());
        // Lo ya extraído se guarda aunque se haya cancelado.
        if (buffer.isNotEmpty) {
          try {
            await _flush(buffer, portadasGeneradas);
          } catch (_) {}
        }
        unawaited(salida.close());
      }
    }

    salida = StreamController<EventoEscaneo>(
      onListen: ejecutar,
      onCancel: () => cancelado = true,
    );
    return salida.stream;
  }

  @override
  Future<int> quitarLibrosDeCarpeta(String carpetaId) async {
    final todos = await isar.metadatas.where().findAll();
    return _eliminar([
      for (final m in todos)
        if (m.ruta_archivo != null &&
            extractor.fuente.contiene(carpetaId, m.ruta_archivo!))
          m,
    ]);
  }

  /// Borra copias temporales que pudieron quedar de un escaneo interrumpido.
  Future<void> _limpiarTemporales() async {
    try {
      final dir = Directory(directorioTemporal);
      if (await dir.exists()) await dir.delete(recursive: true);
    } catch (_) {}
  }

  /// Miniatura de la 1.ª página del PDF guardada como archivo.
  Future<String?> _generarPortadaPdf(String id) async {
    final bytes = await extractor.fuente.portadaPdf(id);
    if (bytes == null || bytes.isEmpty) return null;
    return portadas.guardar(id, bytes);
  }

  /// Apunta el registro (si ya está guardado) a su nueva portada.
  Future<void> _guardarRutaPortada(String rutaLibro, String rutaPortada) {
    return isar.writeTxn(() async {
      final m = await isar.metadatas.getByRuta_archivo(rutaLibro);
      if (m == null) return; // Aún en el buffer: _flush la aplicará.
      m
        ..ruta_portada = rutaPortada
        ..portada = null;
      await isar.metadatas.put(m);
    });
  }

  /// Quita los libros cuyo archivo ya no existe.
  ///
  /// Solo considera libros dentro de las [raices] que se pudieron leer: si
  /// una tarjeta SD no está montada o se revocó un permiso, esos libros NO
  /// se borran. Y antes de borrar se comprueba que el archivo realmente no
  /// existe.
  Future<int> _eliminarAusentes(List<String> raices) async {
    if (raices.isEmpty) return 0;
    final fuente = extractor.fuente;

    final todos = await isar.metadatas.where().findAll();
    final ausentes = <Metadata>[];
    for (final m in todos) {
      final ruta = m.ruta_archivo;
      if (ruta == null) continue;
      if (!raices.any((r) => fuente.contiene(r, ruta))) continue;
      if (!await fuente.existe(ruta)) ausentes.add(m);
    }
    return _eliminar(ausentes);
  }

  /// Borra registros y sus portadas. Devuelve cuántos.
  Future<int> _eliminar(List<Metadata> modelos) async {
    if (modelos.isEmpty) return 0;
    await isar.writeTxn(
      () => isar.metadatas.deleteAll([for (final m in modelos) m.id]),
    );
    for (final m in modelos) {
      await portadas.borrar(m.ruta_portada);
    }
    return modelos.length;
  }

  /// Libros guardados que no pertenecen a ninguna de las [raices] actuales.
  Future<List<Metadata>> _librosHuerfanos(List<String> raices) async {
    final fuente = extractor.fuente;
    final todos = await isar.metadatas.where().findAll();
    return [
      for (final m in todos)
        if (m.ruta_archivo != null &&
            !raices.any((r) => fuente.contiene(r, m.ruta_archivo!)))
          m,
    ];
  }

  static String _claveLegado(String nombre, DateTime? modificado) =>
      '${nombre.toLowerCase()}|${(modificado?.millisecondsSinceEpoch ?? 0) ~/ 1000}';

  /// Nombre del archivo a partir de una ruta o de un URI de documento SAF
  /// (`.../document/primary%3ABooks%2Flibro.pdf`).
  static String _nombreArchivoDe(String id) {
    final decodificado = id.startsWith('content://')
        ? Uri.decodeComponent(id.split('/').last)
        : id;
    return decodificado.split(RegExp(r'[\\/:]')).last;
  }

  /// Guarda el lote en UNA transacción, fusionando con lo ya guardado.
  ///
  /// La lectura del registro existente se hace DENTRO de la transacción,
  /// así un progreso escrito por el lector mientras corría el escaneo no
  /// se pierde.
  Future<void> _flush(
    List<Book> lote,
    Map<String, String> portadasGeneradas,
  ) async {
    if (lote.isEmpty) return;

    await isar.writeTxn(() async {
      final modelos = <Metadata>[];
      for (final libro in lote) {
        final existente = await isar.metadatas.getByRuta_archivo(libro.ruta);
        var fusionado = existente == null
            ? libro
            : _conservarDatosDeUsuario(
                nuevo: libro,
                existente: existente.aEntidad(),
              );
        final portada = portadasGeneradas[libro.ruta];
        if (portada != null) {
          fusionado = fusionado.copyWith(rutaPortada: portada);
        }
        modelos.add(fusionado.aModelo());
      }
      await isar.metadatas.putAll(modelos);
    });

    lote.clear();
  }

  /// Un re-escaneo solo debe refrescar lo que se lee DEL ARCHIVO (título,
  /// autor, nº de páginas, portada...). Lo que genera el USUARIO (progreso,
  /// estado, colección, favorito, fecha de alta) se conserva del registro existente.
  ///
  /// También se conserva el `id`, para que las referencias por Id sigan
  /// siendo válidas.
  static Book _conservarDatosDeUsuario({
    required Book nuevo,
    required Book existente,
  }) {
    var ultimaPagina = existente.ultimaPagina;
    // EPUB: el total al importar es una estimación; el real lo calcula el
    // lector al abrirlo. Si ya se abrió, conservar el real (si no, la
    // posición guardada dejaría de corresponder con el total).
    final totalPaginas =
        (nuevo.tipo == TipoArchivo.epub &&
            existente.ultimaVisto != null &&
            existente.totalPaginas > 0 &&
            nuevo.modificadoArchivo == existente.modificadoArchivo)
        ? existente.totalPaginas
        : nuevo.totalPaginas;
    // Si el progreso guardado quedó fuera de rango (el archivo cambió y
    // ahora tiene menos páginas/capítulos), se ajusta al nuevo total.
    if (totalPaginas > 0 && ultimaPagina > totalPaginas) {
      ultimaPagina = totalPaginas;
    }

    return Book(
      id: existente.id,
      ruta: nuevo.ruta,
      nombre: nuevo.nombre,
      autor: nuevo.autor,
      tipo: nuevo.tipo,
      sinopsis: nuevo.sinopsis,
      totalPaginas: totalPaginas,
      ultimaPagina: ultimaPagina,
      // Si esta vez no se pudo generar portada, no perder la que ya había.
      rutaPortada: nuevo.tienePortada
          ? nuevo.rutaPortada
          : existente.rutaPortada,
      creado: existente.creado ?? nuevo.creado,
      ultimaVisto: existente.ultimaVisto,
      modificadoArchivo: nuevo.modificadoArchivo,
      estado: existente.estado,
      coleccion: existente.coleccion ?? nuevo.coleccion,
      favorito: existente.favorito,
    );
  }
}
