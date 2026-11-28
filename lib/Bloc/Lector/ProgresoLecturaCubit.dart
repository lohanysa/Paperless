import 'package:ConejoLector/Domain/Entities/Book.dart';
import 'package:ConejoLector/Domain/Repositories/BookRepository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Gestiona el progreso de lectura de UN libro mientras está abierto.
///
/// Los lectores (PDF/EPUB) solo informan la posición con [actualizar]; la
/// regla de negocio del estado ([EstadoLectura.calcular]) y la persistencia
/// (vía [BookRepository]) viven aquí, no en los widgets.
class ProgresoLecturaCubit extends Cubit<Book> {
  final BookRepository repository;

  /// Cola de escrituras: se aplican en orden y se puede esperar a la última.
  Future<void> _guardadoPendiente = Future.value();

  ProgresoLecturaCubit({required this.repository, required Book libro})
    : super(libro);

  /// Registra la posición actual y la guarda en segundo plano.
  ///
  /// PDF: [posicion] = página (base 1). EPUB: índice de página (base 0).
  void actualizar({required int posicion, required int total}) {
    final id = state.id;
    if (id == null || total <= 0 || isClosed) return;

    final estado = EstadoLectura.calcular(
      tipo: state.tipo,
      posicion: posicion,
      total: total,
    );

    // Evitar escrituras si nada cambió (p. ej. callbacks repetidos).
    if (posicion == state.ultimaPagina &&
        total == state.totalPaginas &&
        estado == state.estado &&
        state.ultimaVisto != null) {
      return;
    }

    emit(
      state.copyWith(
        ultimaPagina: posicion,
        totalPaginas: total,
        estado: estado,
        ultimaVisto: DateTime.now(),
      ),
    );

    _guardadoPendiente = _guardadoPendiente
        .then(
          (_) => repository.actualizarProgreso(
            id,
            ultimaPagina: posicion,
            totalPaginas: total,
            estado: estado,
          ),
        )
        .onError((e, _) => debugPrint('Error guardando progreso: $e'));
  }

  /// Se completa cuando todos los guardados encolados terminaron.
  Future<void> esperarGuardado() => _guardadoPendiente;

  @override
  Future<void> close() async {
    await _guardadoPendiente;
    return super.close();
  }
}
