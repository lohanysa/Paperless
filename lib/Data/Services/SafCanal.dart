import 'package:flutter/services.dart';

/// Carpeta de la biblioteca: concedida a través del selector del sistema o,
/// para Descargas/WhatsApp, una ruta local (con "Acceso a todos los archivos").
class CarpetaSaf {
  /// URI del árbol (`content://.../tree/...`) o ruta local absoluta.
  final String id;

  /// Id del documento raíz, p. ej. `primary:Books/Novelas`.
  final String docId;

  final String nombre;
  final String descripcion;

  const CarpetaSaf({
    required this.id,
    required this.docId,
    required this.nombre,
    required this.descripcion,
  });

  factory CarpetaSaf.desdeMapa(Map<Object?, Object?> m) => CarpetaSaf(
    id: m['id']! as String,
    docId: m['docId']! as String,
    nombre: m['nombre']! as String,
    descripcion: m['descripcion']! as String,
  );

  /// `true` si esta carpeta está dentro de [otra] (o es la misma).
  bool estaDentroDe(CarpetaSaf otra) =>
      docId == otra.docId ||
      docId.startsWith('${otra.docId}/') ||
      // La raíz de un volumen ("primary:") contiene todo ese volumen.
      (otra.docId.endsWith(':') && docId.startsWith(otra.docId));
}

/// Documento encontrado al listar una carpeta SAF.
class DocumentoSaf {
  final String id;
  final String nombre;
  final int tamano;
  final DateTime modificado;

  const DocumentoSaf(this.id, this.nombre, this.tamano, this.modificado);
}

/// Puente con el código nativo de `MainActivity.kt` (Storage Access
/// Framework). Es el único que conoce los nombres del canal.
class SafCanal {
  static const _canal = MethodChannel('conejolector/saf');

  const SafCanal();

  /// Abre el selector del sistema. `null` si el usuario cancela.
  /// [sugerencia]: carpeta de la memoria interna donde abrirlo (ej. "Books").
  Future<CarpetaSaf?> elegirCarpeta({String? sugerencia}) async {
    final r = await _canal.invokeMapMethod<Object?, Object?>('elegirCarpeta', {
      'sugerencia': sugerencia,
    });
    return r == null ? null : CarpetaSaf.desdeMapa(r);
  }

  Future<List<CarpetaSaf>> carpetas() async {
    final r = await _canal.invokeListMethod<Map<Object?, Object?>>('carpetas');
    return [for (final m in r ?? const []) CarpetaSaf.desdeMapa(m)];
  }

  /// Quita una carpeta SAF (libera su permiso) o una carpeta local.
  Future<void> quitarCarpeta(String id) =>
      _canal.invokeMethod('quitarCarpeta', {'id': id});

  // ─── Carpetas del sistema (requieren "Acceso a todos los archivos") ──────

  /// `true` si la app tiene "Acceso a todos los archivos" (Android 11+) o
  /// permiso de lectura del almacenamiento (Android 10 o anterior).
  Future<bool> accesoTotal() async =>
      await _canal.invokeMethod<bool>('accesoTotal') ?? false;

  /// Abre los ajustes del sistema para conceder el acceso. Devuelve si
  /// quedó concedido al volver.
  Future<bool> pedirAccesoTotal() async =>
      await _canal.invokeMethod<bool>('pedirAccesoTotal') ?? false;

  /// Carpetas habituales (Descargas, WhatsApp, Telegram) como
  /// `(nombre, ruta)`.
  Future<List<(String, String)>> carpetasDelSistema() async {
    final r = await _canal.invokeListMethod<Map<Object?, Object?>>(
      'carpetasDelSistema',
    );
    return [
      for (final m in r ?? const [])
        (m['nombre']! as String, m['ruta']! as String),
    ];
  }

  // ─── Libros sueltos (selector de archivos, sin permisos especiales) ──────

  /// Raíz virtual que agrupa los archivos elegidos uno a uno.
  static const raizSueltos = 'sueltos://';

  /// Abre el selector de archivos (varios a la vez). Devuelve cuántos se
  /// agregaron (0 si el usuario canceló).
  Future<int> elegirArchivos() async =>
      await _canal.invokeMethod<int>('elegirArchivos') ?? 0;

  /// Cuántos archivos sueltos hay concedidos.
  Future<int> cantidadSueltos() async =>
      await _canal.invokeMethod<int>('cantidadSueltos') ?? 0;

  /// Libera el permiso de TODOS los archivos sueltos.
  Future<void> quitarSueltos() => _canal.invokeMethod('quitarSueltos');

  /// Archivos sueltos con [extensiones] que siguen existiendo.
  Future<List<DocumentoSaf>> archivosSueltos(List<String> extensiones) async {
    final r = await _canal.invokeListMethod<Map<Object?, Object?>>(
      'archivosSueltos',
      {'extensiones': extensiones},
    );
    return [for (final m in r ?? const []) _documento(m)];
  }

  static DocumentoSaf _documento(Map<Object?, Object?> m) => DocumentoSaf(
    m['id']! as String,
    m['nombre']! as String,
    (m['tamano']! as num).toInt(),
    DateTime.fromMillisecondsSinceEpoch((m['modificado']! as num).toInt()),
  );

  /// Guarda la carpeta local [ruta] como carpeta de la biblioteca.
  Future<CarpetaSaf> agregarCarpetaLocal(String ruta) async {
    final r = await _canal.invokeMapMethod<Object?, Object?>(
      'agregarCarpetaLocal',
      {'ruta': ruta},
    );
    return CarpetaSaf.desdeMapa(r!);
  }

  /// Todos los archivos con [extensiones] dentro del árbol (recursivo).
  Future<List<DocumentoSaf>> listar(String id, List<String> extensiones) async {
    final r = await _canal.invokeListMethod<Map<Object?, Object?>>('listar', {
      'id': id,
      'extensiones': extensiones,
    });
    return [
      for (final m in r ?? const [])
        DocumentoSaf(
          m['id']! as String,
          m['nombre']! as String,
          (m['tamano']! as num).toInt(),
          DateTime.fromMillisecondsSinceEpoch(
            (m['modificado']! as num).toInt(),
          ),
        ),
    ];
  }

  /// Copia el documento [id] al archivo local [destino].
  Future<void> copiar(String id, String destino) =>
      _canal.invokeMethod('copiar', {'id': id, 'destino': destino});

  Future<bool> existe(String id) async =>
      await _canal.invokeMethod<bool>('existe', {'id': id}) ?? false;

  /// Miniatura JPEG de la 1.ª página, renderizada en nativo sin copiar el PDF.
  Future<Uint8List?> portadaPdf(String id, {int ancho = 160}) =>
      _canal.invokeMethod<Uint8List>('portadaPdf', {'id': id, 'ancho': ancho});
}
