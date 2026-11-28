import 'dart:io';
import 'dart:isolate';

import 'package:ConejoLector/Data/Extractores/AlmacenPortadas.dart';
import 'package:ConejoLector/Data/Extractores/EpubCapitulos.dart';
import 'package:ConejoLector/Data/Services/SafCanal.dart';
import 'package:ConejoLector/Domain/Entities/Book.dart';
import 'package:ConejoLector/Domain/Entities/Capitulo.dart';
import 'package:ConejoLector/Domain/Repositories/ContenidoRepository.dart';
import 'package:epubx/epubx.dart' as epubx;

/// Lee el contenido de los archivos para los lectores.
class ContenidoRepositoryImpl implements ContenidoRepository {
  /// Carpeta de caché donde se copian los libros SAF para leerlos.
  final String directorioCache;
  final SafCanal canal;

  /// Cuántas copias de libros se conservan en caché como máximo.
  final int maxEnCache;

  const ContenidoRepositoryImpl({
    required this.directorioCache,
    this.canal = const SafCanal(),
    this.maxEnCache = 3,
  });

  @override
  Future<String> archivoParaLeer(Book libro) async {
    if (!libro.ruta.startsWith('content://')) return libro.ruta; // Ya local.

    // El nombre incluye la fecha de modificación: si el archivo cambia, se
    // vuelve a copiar en lugar de abrir una versión vieja.
    final sello =
        (libro.modificadoArchivo?.millisecondsSinceEpoch ?? 0) ~/ 1000;
    final destino = File(
      '$directorioCache${Platform.pathSeparator}'
      '${AlmacenPortadas.hashEstable(libro.ruta)}_$sello.${libro.tipo.name}',
    );

    if (await destino.exists() && await destino.length() > 0) {
      // Marcar como usado recientemente (para la limpieza de la caché).
      await destino.setLastModified(DateTime.now());
      return destino.path;
    }

    await canal.copiar(libro.ruta, destino.path);
    await _recortarCache(conservar: destino.path);
    return destino.path;
  }

  @override
  Future<List<Capitulo>> capitulosEpub(Book libro) async {
    final ruta = await archivoParaLeer(libro);
    // Parsear el EPUB y limpiar el HTML es costoso: se hace en un isolate
    // para no congelar la UI mientras se abre el libro.
    return Isolate.run(() => _leerCapitulos(ruta));
  }

  /// Deja solo las [maxEnCache] copias usadas más recientemente.
  Future<void> _recortarCache({required String conservar}) async {
    try {
      final archivos = await Directory(
        directorioCache,
      ).list().where((e) => e is File).cast<File>().toList();
      if (archivos.length <= maxEnCache) return;

      final conFecha = [for (final f in archivos) (f, await f.lastModified())]
        ..sort((a, b) => b.$2.compareTo(a.$2));
      for (final (archivo, _) in conFecha.skip(maxEnCache)) {
        if (archivo.path != conservar) await archivo.delete();
      }
    } catch (_) {
      // La caché es un detalle: un fallo al limpiarla no debe impedir leer.
    }
  }
}

/// Top-level para que el closure de Isolate.run no capture nada más.
Future<List<Capitulo>> _leerCapitulos(String ruta) async {
  final bytes = await File(ruta).readAsBytes();
  final epub = await epubx.EpubReader.readBook(bytes);
  return extraerCapitulosEpub(epub);
}
