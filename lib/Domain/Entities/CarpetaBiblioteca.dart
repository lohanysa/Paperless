import 'package:equatable/equatable.dart';

/// Carpeta que el usuario eligió para formar su biblioteca.
class CarpetaBiblioteca extends Equatable {
  /// Identificador opaco (URI de la carpeta o ruta local). Es lo que se
  /// pasa como raíz al escaneo.
  final String id;

  /// Nombre corto, p. ej. "Novelas".
  final String nombre;

  /// Ubicación legible, p. ej. "Memoria interna/Books/Novelas".
  final String descripcion;

  const CarpetaBiblioteca({
    required this.id,
    required this.nombre,
    required this.descripcion,
  });

  @override
  List<Object?> get props => [id, nombre, descripcion];
}

/// Carpeta habitual del sistema (Descargas, WhatsApp...) que el selector de
/// Android 11+ no deja elegir. Requiere "Acceso a todos los archivos".
class CarpetaSistema extends Equatable {
  final String nombre;

  /// Ruta absoluta, p. ej. `/storage/emulated/0/Download`.
  final String ruta;

  const CarpetaSistema({required this.nombre, required this.ruta});

  @override
  List<Object?> get props => [nombre, ruta];
}

/// Resultado de intentar agregar una carpeta.
sealed class ResultadoAgregarCarpeta {
  const ResultadoAgregarCarpeta();
}

/// El usuario cerró el selector sin elegir nada.
class CarpetaCancelada extends ResultadoAgregarCarpeta {
  const CarpetaCancelada();
}

/// Se agregó la carpeta. [reemplazadas]: carpetas que estaban DENTRO de la
/// nueva y se quitaron por quedar incluidas en ella.
class CarpetaAgregada extends ResultadoAgregarCarpeta {
  final CarpetaBiblioteca carpeta;
  final List<CarpetaBiblioteca> reemplazadas;

  const CarpetaAgregada(this.carpeta, {this.reemplazadas = const []});
}

/// El usuario no concedió "Acceso a todos los archivos".
class CarpetaSinAcceso extends ResultadoAgregarCarpeta {
  const CarpetaSinAcceso();
}

/// La carpeta no existe en este teléfono (p. ej. WhatsApp no instalado).
class CarpetaInexistente extends ResultadoAgregarCarpeta {
  const CarpetaInexistente();
}

/// La carpeta ya estaba incluida (es la misma o está dentro de [contenedora]).
class CarpetaYaIncluida extends ResultadoAgregarCarpeta {
  final CarpetaBiblioteca contenedora;

  const CarpetaYaIncluida(this.contenedora);
}
