import 'dart:io';
import 'dart:typed_data';

import 'package:ConejoLector/Data/Extractores/AlmacenPortadas.dart';
import 'package:ConejoLector/Data/Extractores/PdfExtractor.dart';
import 'package:ConejoLector/Data/Services/SafCanal.dart';

/// Un archivo encontrado en una carpeta de la biblioteca.
class ArchivoFuente {
  /// Identificador permanente: ruta local o URI `content://`.
  final String id;
  final String nombre;
  final int tamano;
  final DateTime modificado;

  const ArchivoFuente({
    required this.id,
    required this.nombre,
    required this.tamano,
    required this.modificado,
  });
}

/// De dónde salen los archivos: oculta si una carpeta es una ruta normal
/// del sistema de archivos o una carpeta SAF (`content://`).
///
/// El extractor y el repositorio solo hablan con esta interfaz.
abstract class FuenteArchivos {
  /// Archivos con [extensiones] dentro de [raiz] (recursivo).
  Stream<ArchivoFuente> listar(
    String raiz,
    List<String> extensiones,
    bool Function() cancelado,
  );

  /// Ruta LOCAL legible con `dart:io` para [archivo]. Si hubo que copiarlo,
  /// la copia va dentro de [directorioTemporal].
  Future<String> materializar(ArchivoFuente archivo, String directorioTemporal);

  /// Borra la copia temporal creada por [materializar] (si la hubo).
  Future<void> liberar(ArchivoFuente archivo, String rutaLocal);

  /// `true` si el archivo [id] sigue existiendo.
  Future<bool> existe(String id);

  /// `true` si [id] pertenece a la carpeta [raiz].
  bool contiene(String raiz, String id);

  /// Miniatura JPEG de la primera página de un PDF.
  Future<Uint8List?> portadaPdf(String id);
}

/// Archivos normales del sistema de archivos (escritorio y tests).
class FuenteLocal implements FuenteArchivos {
  const FuenteLocal();

  @override
  Stream<ArchivoFuente> listar(
    String raiz,
    List<String> extensiones,
    bool Function() cancelado,
  ) async* {
    // En Android, sin "Acceso a todos los archivos" el sistema puede listar
    // la carpeta VACÍA sin dar error: eso haría borrar sus libros. Se trata
    // como carpeta sin acceso.
    if (Platform.isAndroid && !await const SafCanal().accesoTotal()) {
      throw FileSystemException('Sin acceso a todos los archivos', raiz);
    }
    yield* _recorrer(Directory(raiz), extensiones, cancelado, esRaiz: true);
  }

  Stream<ArchivoFuente> _recorrer(
    Directory dir,
    List<String> extensiones,
    bool Function() cancelado, {
    bool esRaiz = false,
  }) async* {
    if (cancelado()) return;

    // Omitir carpetas ocultas del sistema (ej: .trashed, .thumbnails).
    final nombre = dir.path.split(RegExp(r'[\\/]')).last;
    if (!esRaiz && nombre.startsWith('.')) return;

    List<FileSystemEntity> entidades;
    try {
      entidades = await dir.list(followLinks: false).toList();
    } catch (_) {
      // Si falla la RAÍZ (no existe o se revocó el permiso) se propaga, para
      // que el escaneo la marque "sin acceso" y NO borre sus libros.
      if (esRaiz) rethrow;
      return; // Sin permisos sobre una subcarpeta: continuar con las demás.
    }

    for (final entidad in entidades) {
      if (cancelado()) return;
      if (entidad is Directory) {
        yield* _recorrer(entidad, extensiones, cancelado);
      } else if (entidad is File) {
        final ext = entidad.path.split('.').last.toLowerCase();
        if (!extensiones.contains(ext)) continue;
        try {
          final stat = await entidad.stat();
          yield ArchivoFuente(
            id: entidad.path,
            nombre: entidad.path.split(RegExp(r'[\\/]')).last,
            tamano: stat.size,
            modificado: stat.modified,
          );
        } catch (_) {
          // El archivo pudo desaparecer entre list() y stat().
        }
      }
    }
  }

  @override
  Future<String> materializar(ArchivoFuente archivo, String _) async =>
      archivo.id; // Ya es local.

  @override
  Future<void> liberar(ArchivoFuente archivo, String rutaLocal) async {}

  @override
  Future<bool> existe(String id) => File(id).exists();

  @override
  bool contiene(String raiz, String id) {
    final sep = Platform.pathSeparator;
    return id.startsWith(raiz.endsWith(sep) ? raiz : '$raiz$sep');
  }

  @override
  Future<Uint8List?> portadaPdf(String id) => PdfExtractor.extraerPortada(id);
}

/// Carpetas elegidas con el selector del sistema (Android, sin permisos
/// especiales). Los archivos se COPIAN a una carpeta temporal para leerlos
/// con `dart:io` y se borran al terminar.
class FuenteSaf implements FuenteArchivos {
  final SafCanal canal;

  const FuenteSaf([this.canal = const SafCanal()]);

  @override
  Stream<ArchivoFuente> listar(
    String raiz,
    List<String> extensiones,
    bool Function() cancelado,
  ) async* {
    // El recorrido completo se hace en nativo (en segundo plano).
    final documentos = raiz == SafCanal.raizSueltos
        ? await canal.archivosSueltos(extensiones)
        : await canal.listar(raiz, extensiones);
    for (final d in documentos) {
      if (cancelado()) return;
      yield ArchivoFuente(
        id: d.id,
        nombre: d.nombre,
        tamano: d.tamano,
        modificado: d.modificado,
      );
    }
  }

  @override
  Future<String> materializar(
    ArchivoFuente archivo,
    String directorioTemporal,
  ) async {
    final ext = archivo.nombre.split('.').last.toLowerCase();
    final destino =
        '$directorioTemporal${Platform.pathSeparator}'
        '${AlmacenPortadas.hashEstable(archivo.id)}.$ext';
    await canal.copiar(archivo.id, destino);
    return destino;
  }

  @override
  Future<void> liberar(ArchivoFuente archivo, String rutaLocal) async {
    try {
      await File(rutaLocal).delete();
    } catch (_) {}
  }

  @override
  Future<bool> existe(String id) => canal.existe(id);

  /// Un documento de un árbol SAF tiene la forma `<arbol>/document/<id>`.
  /// Los archivos sueltos son URIs `content://` que NO vienen de un árbol.
  @override
  bool contiene(String raiz, String id) => raiz == SafCanal.raizSueltos
      ? id.startsWith('content://') && !id.contains('/tree/')
      : id.startsWith('$raiz/document/');

  @override
  Future<Uint8List?> portadaPdf(String id) => canal.portadaPdf(id);
}

/// Elige la fuente según la forma del identificador: `content://` → SAF,
/// cualquier otra cosa → sistema de archivos local.
class FuenteCompuesta implements FuenteArchivos {
  final FuenteArchivos saf;
  final FuenteArchivos local;

  const FuenteCompuesta({
    this.saf = const FuenteSaf(),
    this.local = const FuenteLocal(),
  });

  FuenteArchivos _para(String id) =>
      id.startsWith('content://') || id == SafCanal.raizSueltos ? saf : local;

  @override
  Stream<ArchivoFuente> listar(
    String raiz,
    List<String> extensiones,
    bool Function() cancelado,
  ) => _para(raiz).listar(raiz, extensiones, cancelado);

  @override
  Future<String> materializar(ArchivoFuente a, String dir) =>
      _para(a.id).materializar(a, dir);

  @override
  Future<void> liberar(ArchivoFuente a, String rutaLocal) =>
      _para(a.id).liberar(a, rutaLocal);

  @override
  Future<bool> existe(String id) => _para(id).existe(id);

  @override
  bool contiene(String raiz, String id) => _para(raiz).contiene(raiz, id);

  @override
  Future<Uint8List?> portadaPdf(String id) => _para(id).portadaPdf(id);
}
