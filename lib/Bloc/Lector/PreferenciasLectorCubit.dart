import 'package:ConejoLector/Domain/Entities/PreferenciasLector.dart';
import 'package:ConejoLector/Domain/Repositories/PreferenciasLectorRepository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Apariencia del lector: aplica cada cambio al momento y lo guarda.
class PreferenciasLectorCubit extends Cubit<PreferenciasLector> {
  final PreferenciasLectorRepository repository;

  /// Cola de escrituras, para que la última elección sea la que quede.
  Future<void> _guardadoPendiente = Future.value();

  PreferenciasLectorCubit({
    required this.repository,
    PreferenciasLector inicial = const PreferenciasLector(),
  }) : super(inicial);

  void cambiarTamano(double tamano) => _aplicar(
    state.copyWith(
      tamano: tamano.roundToDouble().clamp(
        PreferenciasLector.tamanoMinimo,
        PreferenciasLector.tamanoMaximo,
      ),
    ),
  );

  void cambiarFuente(FuenteLectura fuente) =>
      _aplicar(state.copyWith(fuente: fuente));

  void cambiarTema(TemaLectura tema) => _aplicar(state.copyWith(tema: tema));

  void cambiarModo(ModoLectura modo) => _aplicar(state.copyWith(modo: modo));

  void restablecer() => _aplicar(const PreferenciasLector());

  void _aplicar(PreferenciasLector nuevas) {
    if (nuevas == state) return;
    emit(nuevas);
    _guardadoPendiente = _guardadoPendiente
        .then((_) => repository.guardar(nuevas))
        .onError((e, _) => debugPrint('Error guardando preferencias: $e'));
  }

  @override
  Future<void> close() async {
    await _guardadoPendiente;
    return super.close();
  }
}
