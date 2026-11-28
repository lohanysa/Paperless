import 'dart:collection';

import 'package:ConejoLector/Domain/Entities/Book.dart';
import 'package:ConejoLector/Domain/Entities/EventoEscaneo.dart';
import 'package:ConejoLector/Domain/Repositories/BookRepository.dart';
import 'package:ConejoLector/Domain/Services/CarpetasService.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'Books_event.dart';
import 'Books_state.dart';

/// BLoC de libros (capa Presentation).
///
/// Responsabilidad ÚNICA: orquestar estados de UI. Solo depende de
/// abstracciones de Domain ([BookRepository], [CarpetasService]), todas
/// inyectadas: en tests se sustituyen por fakes.
class BooksBloc extends Bloc<BooksEvent, BooksState> {
  final BookRepository repository;
  final CarpetasService carpetas;

  /// `true` desde que empieza un escaneo hasta que termina. Evita escaneos
  /// duplicados por toques repetidos, incluso antes de emitir
  /// [BooksScanning].
  bool _escaneando = false;

  BooksBloc({required this.repository, required this.carpetas})
    : super(const BooksInitial()) {
    on<CheckInitialStatus>(_onCheckInitialStatus);
    on<ScanBooks>(_onScanBooks);
  }

  /// Libros guardados; si la BD falla, los que hay en pantalla.
  Future<List<Book>> _librosGuardados() async {
    try {
      return await repository.obtenerTodos();
    } catch (_) {
      return switch (state) {
        BooksLoaded(:final books) || BooksScanning(:final books) => books,
        _ => const [],
      };
    }
  }

  /// Escenario B: carga normal desde la BD, sin escanear directorios.
  Future<void> _onCheckInitialStatus(
    CheckInitialStatus event,
    Emitter<BooksState> emit,
  ) async {
    // Durante un escaneo no se interrumpe: al finalizar, el escaneo recarga
    // la lista desde la BD y ya incluirá cualquier progreso nuevo.
    if (_escaneando) return;

    // Si ya hay una lista en pantalla (p. ej. al volver del lector), se
    // recarga en silencio: sin spinner a pantalla completa ni perder scroll.
    if (state is! BooksLoaded) emit(const BooksLoading());
    try {
      final total = await repository.contar();

      if (total == 0) {
        emit(const BooksEmpty());
      } else {
        emit(BooksLoaded(books: await repository.obtenerTodos()));
      }
    } catch (e) {
      debugPrint('BooksBloc.checkInitialStatus error: $e');
      emit(BooksError('No se pudieron cargar los libros: $e'));
    }
  }

  /// Escenario A: primera ejecución o pull-to-refresh.
  ///
  /// Si ya hay libros en pantalla, NO se muestra un spinner a pantalla
  /// completa: se emite [BooksScanning] y la lista se va actualizando
  /// de forma progresiva conforme llegan resultados.
  Future<void> _onScanBooks(ScanBooks event, Emitter<BooksState> emit) async {
    if (_escaneando) return;
    _escaneando = true;

    // Base visible, indexada por ruta: actualizar un libro es O(1) y el
    // orden de inserción se mantiene.
    // Se parte de la BD y no del estado en pantalla: si el usuario acaba de
    // quitar una carpeta, la lista visible aún mostraría sus libros.
    final visibles = LinkedHashMap<String, Book>.fromIterable(
      await _librosGuardados(),
      key: (b) => (b as Book).ruta,
    );

    /// Si ya hay libros en pantalla, un fallo no debe taparlos: se muestran
    /// igual y el problema va como aviso.
    void fallar(BooksState pantallaSinLibros, String aviso) {
      emit(
        visibles.isEmpty
            ? pantallaSinLibros
            : BooksLoaded(
                books: List.unmodifiable(visibles.values),
                aviso: aviso,
              ),
      );
    }

    try {
      // 1. Carpetas elegidas por el usuario (selector del sistema).
      if (!carpetas.disponible) {
        const mensaje =
            'El escaneo de carpetas solo está disponible en Android.';
        fallar(const BooksError(mensaje), mensaje);
        return;
      }
      final raices = [for (final c in await carpetas.obtenerCarpetas()) c.id];
      if (raices.isEmpty) {
        fallar(
          const BooksSinCarpetas(),
          'Elige al menos una carpeta para buscar libros.',
        );
        return;
      }

      // 2. Escaneo + persistencia progresiva vía el repositorio.
      var totalPendientes = 0;
      var procesados = 0;
      var buscando = true;
      EscaneoFinalizado? resumen;

      void emitirProgreso() => emit(
        BooksScanning(
          books: List.unmodifiable(visibles.values),
          procesados: procesados,
          totalPendientes: totalPendientes,
          buscando: buscando,
        ),
      );

      emitirProgreso();

      // emit.onEach cancela la suscripción si el BLoC se cierra, lo que
      // a su vez detiene el escaneo en el repositorio y el extractor.
      await emit.onEach<EventoEscaneo>(
        repository.escanearYPersistir(raices),
        onData: (evento) {
          switch (evento) {
            case CandidatosEncontrados(
              :final porProcesar,
              :final recorridoCompleto,
            ):
              totalPendientes = porProcesar;
              buscando = !recorridoCompleto;
              emitirProgreso();

            case LibroProcesado(:final libro):
              visibles[libro.ruta] = libro;
              procesados++;
              emitirProgreso();

            case PortadaGenerada(:final libro):
              // Solo cambia la miniatura: no cuenta para el progreso.
              if (visibles.containsKey(libro.ruta)) {
                visibles[libro.ruta] = libro;
                emitirProgreso();
              }

            case ArchivoFallido(:final ruta, :final error):
              procesados++; // Intentado y fallido también avanza el progreso.
              debugPrint('Fallo extrayendo "$ruta": $error');
              emitirProgreso();

            case EscaneoFinalizado():
              resumen = evento;
          }
        },
      );

      // 3. Recargar desde la BD (fuente de verdad): incluye los datos de
      // usuario fusionados, los libros eliminados y cualquier progreso
      // guardado durante el escaneo, que `visibles` no conoce.
      if (isClosed) return;
      final finales = await repository.obtenerTodos();
      if (finales.isEmpty) {
        emit(const BooksNoFilesFound());
      } else {
        emit(BooksLoaded(books: finales, aviso: _resumenParaUsuario(resumen)));
      }
    } catch (e) {
      debugPrint('BooksBloc.scanBooks error: $e');
      fallar(BooksError('Error al escanear: $e'), 'Error al escanear: $e');
    } finally {
      _escaneando = false;
    }
  }

  /// Mensaje breve con lo que el usuario debe saber del escaneo, o `null`
  /// si todo fue bien.
  static String? _resumenParaUsuario(EscaneoFinalizado? r) {
    if (r == null) return null;
    final partes = [
      if (r.raicesSinAcceso.isNotEmpty)
        'No se pudo acceder a ${r.raicesSinAcceso.length} carpeta(s): '
            'vuelve a elegirla(s) en "Carpetas".',
      if (r.fallidos > 0) '${r.fallidos} archivo(s) no se pudieron leer.',
      if (r.eliminados > 0)
        'Se quitaron ${r.eliminados} libro(s) que ya no están en tus carpetas.',
    ];
    return partes.isEmpty ? null : partes.join(' ');
  }
}
