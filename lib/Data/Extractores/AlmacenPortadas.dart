import 'dart:io';
import 'dart:typed_data';

/// Guarda las miniaturas de portada como archivos JPEG en una carpeta de la
/// app, en lugar de bytes dentro de la base de datos.
///
/// Así `obtenerTodos()` no carga cientos de imágenes en RAM y Flutter puede
/// decodificarlas bajo demanda (y cachearlas) con `Image.file`.
///
/// Dart puro (solo `dart:io`): se puede usar dentro de un isolate.
class AlmacenPortadas {
  /// Carpeta donde viven las miniaturas.
  final String directorio;

  const AlmacenPortadas(this.directorio);

  /// Ruta determinista de la miniatura de un libro: el mismo libro siempre
  /// usa el mismo archivo, así un re-escaneo lo sobrescribe y no deja basura.
  String rutaPara(String rutaLibro) =>
      '$directorio${Platform.pathSeparator}${hashEstable(rutaLibro)}.jpg';

  /// Escribe la miniatura y devuelve su ruta, o `null` si falló.
  Future<String?> guardar(String rutaLibro, Uint8List bytes) async {
    if (bytes.isEmpty) return null;
    try {
      final archivo = File(rutaPara(rutaLibro));
      await archivo.parent.create(recursive: true);
      await archivo.writeAsBytes(bytes, flush: true);
      return archivo.path;
    } catch (_) {
      return null;
    }
  }

  /// Borra una miniatura (si existe). Nunca lanza.
  Future<void> borrar(String? rutaPortada) async {
    if (rutaPortada == null) return;
    try {
      final archivo = File(rutaPortada);
      if (await archivo.exists()) await archivo.delete();
    } catch (_) {}
  }

  /// Identificador estable (entre ejecuciones, a diferencia de
  /// `String.hashCode`) y sin dependencias externas: combina FNV-1a y djb2,
  /// ambos de 32 bits, para un id de 64 bits con colisiones despreciables.
  static String hashEstable(String texto) {
    var fnv = 0x811c9dc5;
    var djb = 5381;
    for (final unidad in texto.codeUnits) {
      fnv = ((fnv ^ unidad) * 0x01000193) & 0xffffffff;
      djb = ((djb * 33) + unidad) & 0xffffffff;
    }
    return fnv.toRadixString(16).padLeft(8, '0') +
        djb.toRadixString(16).padLeft(8, '0');
  }
}
