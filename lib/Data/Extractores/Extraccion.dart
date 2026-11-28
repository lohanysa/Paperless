/// Tipos compartidos por los extractores de metadatos.
///
/// Todo es Dart puro y enviable entre isolates.
library;

/// Un archivo listo para extraer: ya existe en una ruta LOCAL legible con
/// `dart:io` (si venía de una carpeta SAF, es una copia temporal).
class ArchivoAExtraer {
  /// Ruta local que se lee (puede ser una copia temporal).
  final String rutaLocal;

  /// Identificador permanente del libro: ruta real o URI `content://`.
  /// Es lo que se guarda como `Book.ruta`.
  final String id;

  /// Nombre visible del archivo, con extensión.
  final String nombreArchivo;

  final DateTime modificado;

  const ArchivoAExtraer({
    required this.rutaLocal,
    required this.id,
    required this.nombreArchivo,
    required this.modificado,
  });
}

/// Error de extracción con un mensaje entendible por el usuario.
///
/// Solo lleva un `String`, así que cruza isolates sin convertirse en un
/// `RemoteError` genérico.
class ExtraccionException implements Exception {
  final String mensaje;

  const ExtraccionException(this.mensaje);

  @override
  String toString() => mensaje;
}

/// Nombre del archivo sin carpeta ni extensión (sin importar mayúsculas).
String nombreSinExtension(String rutaONombre) {
  final base = rutaONombre.split(RegExp(r'[\\/]')).last;
  final punto = base.lastIndexOf('.');
  return punto > 0 ? base.substring(0, punto) : base;
}

/// Extensión en minúsculas, sin el punto ('' si no tiene).
String extensionDe(String nombre) {
  final punto = nombre.lastIndexOf('.');
  return punto > 0 ? nombre.substring(punto + 1).toLowerCase() : '';
}
