import 'package:ConejoLector/Domain/Entities/CarpetaBiblioteca.dart';
import 'package:ConejoLector/Domain/Repositories/BookRepository.dart';
import 'package:ConejoLector/Domain/Services/CarpetasService.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CarpetasState extends Equatable {
  final List<CarpetaBiblioteca> carpetas;

  /// Carpetas del sistema que se pueden agregar con un toque (Descargas,
  /// WhatsApp...).
  final List<CarpetaSistema> sistema;
  final bool cargando;

  /// Mensaje puntual para un SnackBar. [idMensaje] cambia en cada mensaje
  /// para que dos mensajes iguales seguidos también se muestren.
  final String? mensaje;
  final int idMensaje;

  /// `true` si se agregó o quitó alguna carpeta (hay que re-escanear).
  final bool cambiaron;

  const CarpetasState({
    this.carpetas = const [],
    this.sistema = const [],
    this.cargando = true,
    this.mensaje,
    this.idMensaje = 0,
    this.cambiaron = false,
  });

  CarpetasState copyWith({
    List<CarpetaBiblioteca>? carpetas,
    List<CarpetaSistema>? sistema,
    bool? cargando,
    String? mensaje,
    bool? cambiaron,
  }) {
    return CarpetasState(
      carpetas: carpetas ?? this.carpetas,
      sistema: sistema ?? this.sistema,
      cargando: cargando ?? this.cargando,
      mensaje: mensaje,
      idMensaje: mensaje == null ? idMensaje : idMensaje + 1,
      cambiaron: cambiaron ?? this.cambiaron,
    );
  }

  @override
  List<Object?> get props => [
    carpetas,
    sistema,
    cargando,
    mensaje,
    idMensaje,
    cambiaron,
  ];
}

/// Gestiona la lista de carpetas de la biblioteca.
class CarpetasCubit extends Cubit<CarpetasState> {
  final CarpetasService carpetas;
  final BookRepository repository;

  CarpetasCubit({required this.carpetas, required this.repository})
    : super(const CarpetasState());

  bool get disponible => carpetas.disponible;

  Future<void> cargar() async {
    try {
      final lista = await carpetas.obtenerCarpetas();
      final sistema = await carpetas.carpetasDelSistema();
      if (!isClosed) {
        emit(
          state.copyWith(carpetas: lista, sistema: sistema, cargando: false),
        );
      }
    } catch (e) {
      debugPrint('CarpetasCubit.cargar: $e');
      if (!isClosed) {
        emit(
          state.copyWith(
            cargando: false,
            mensaje: 'No se pudieron leer las carpetas guardadas.',
          ),
        );
      }
    }
  }

  /// Abre el selector del sistema (opcionalmente en [sugerencia]).
  Future<void> agregar({String? sugerencia}) async {
    final ResultadoAgregarCarpeta resultado;
    try {
      resultado = await carpetas.agregarCarpeta(sugerencia: sugerencia);
    } catch (e) {
      debugPrint('CarpetasCubit.agregar: $e');
      emit(
        state.copyWith(mensaje: 'No se pudo abrir el selector de carpetas.'),
      );
      return;
    }
    await _procesar(resultado);
  }

  /// Agrega Descargas, WhatsApp... (pide "Acceso a todos los archivos").
  Future<void> agregarDelSistema(CarpetaSistema carpeta) async {
    final ResultadoAgregarCarpeta resultado;
    try {
      resultado = await carpetas.agregarCarpetaDelSistema(carpeta);
    } catch (e) {
      debugPrint('CarpetasCubit.agregarDelSistema: $e');
      emit(
        state.copyWith(mensaje: 'No se pudo agregar "${carpeta.nombre}".'),
      );
      return;
    }
    await _procesar(resultado, nombre: carpeta.nombre);
  }

  /// Abre el selector de archivos para agregar libros uno a uno.
  Future<void> agregarArchivos() async {
    try {
      final resultado = await carpetas.agregarArchivos();
      if (resultado is! CarpetaAgregada) return; // Canceló.
      final lista = await carpetas.obtenerCarpetas();
      emit(
        state.copyWith(
          carpetas: lista,
          cambiaron: true,
          mensaje: 'Libros agregados (${resultado.carpeta.descripcion} en total).',
        ),
      );
    } catch (e) {
      debugPrint('CarpetasCubit.agregarArchivos: $e');
      emit(state.copyWith(mensaje: 'No se pudo abrir el selector de archivos.'));
    }
  }

  Future<void> _procesar(
    ResultadoAgregarCarpeta resultado, {
    String? nombre,
  }) async {
    switch (resultado) {
      case CarpetaCancelada():
        return;

      case CarpetaSinAcceso():
        emit(
          state.copyWith(
            mensaje:
                'Sin "Acceso a todos los archivos" no se puede leer '
                '${nombre ?? 'esa carpeta'}.',
          ),
        );

      case CarpetaInexistente():
        emit(
          state.copyWith(
            mensaje: 'No se encontró la carpeta de ${nombre ?? 'archivos'} '
                'en este teléfono.',
          ),
        );

      case CarpetaYaIncluida(:final contenedora):
        emit(
          state.copyWith(
            mensaje: 'Esa carpeta ya está incluida en "${contenedora.nombre}".',
          ),
        );

      case CarpetaAgregada(:final carpeta, :final reemplazadas):
        final lista = await carpetas.obtenerCarpetas();
        // Con el acceso concedido, las rutas sugeridas pueden haber cambiado.
        final sistema = await carpetas.carpetasDelSistema();
        final extra = reemplazadas.isEmpty
            ? ''
            : ' (incluye ${reemplazadas.length} carpeta(s) que ya tenías)';
        emit(
          state.copyWith(
            carpetas: lista,
            sistema: sistema,
            cambiaron: true,
            mensaje: 'Carpeta "${carpeta.nombre}" agregada$extra.',
          ),
        );
    }
  }

  /// Deja de usar la carpeta y quita sus libros de la biblioteca.
  Future<void> quitar(CarpetaBiblioteca carpeta) async {
    try {
      await carpetas.quitarCarpeta(carpeta.id);
      final quitados = await repository.quitarLibrosDeCarpeta(carpeta.id);
      final lista = await carpetas.obtenerCarpetas();
      emit(
        state.copyWith(
          carpetas: lista,
          cambiaron: true,
          mensaje: quitados > 0
              ? 'Se quitó "${carpeta.nombre}" y sus $quitados libro(s).'
              : 'Se quitó "${carpeta.nombre}".',
        ),
      );
    } catch (e) {
      debugPrint('CarpetasCubit.quitar: $e');
      emit(state.copyWith(mensaje: 'No se pudo quitar la carpeta.'));
    }
  }
}
