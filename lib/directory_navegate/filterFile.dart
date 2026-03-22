import 'dart:io';

/// Clase utilitaria para escanear y filtrar archivos por extensiones
class FileScanner {
  /// Lista archivos en un directorio basándose en una lista de extensiones permitidas
  /// 
  /// Parámetros:
  ///   - [directoryPath]: Ruta del directorio a escanear
  ///   - [extensions]: Lista de extensiones permitidas (ej: ['pdf', 'epub', 'txt'])
  /// 
  /// Devuelve: Lista de archivos que coinciden con las extensiones
  static Future<List<File>> listFilesByExtensions({
    required String directoryPath,
    required List<String> extensions,
  }) async {
    // Validaciones iniciales
    if (directoryPath.isEmpty) {
      throw ArgumentError('La ruta del directorio no puede estar vacía');
    }
    if (extensions.isEmpty) {
      throw ArgumentError('La lista de extensiones no puede estar vacía');
    }

    final dir = Directory(directoryPath);

    // Normalizar extensiones a minúsculas y sin punto
    final allowedExtensions = extensions
        .map((e) => e.toLowerCase().replaceFirst(RegExp(r'^\.'), ''))
        .toList();

    try {
      final List<FileSystemEntity> entities = await dir.list().toList();

      return entities.whereType<File>().where((file) {
        final fileName = file.path.split(Platform.pathSeparator).last;
        final extension = fileName.contains('.')
            ? fileName.split('.').last.toLowerCase()
            : '';
        return allowedExtensions.contains(extension);
      }).toList();
    } catch (e) {
      rethrow; // Relanzar la excepción para que el llamador la maneje
    }
  }
}