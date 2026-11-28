import 'dart:io';
import 'dart:typed_data';

import 'package:ConejoLector/Data/Extractores/AlmacenPortadas.dart';
import 'package:ConejoLector/Data/Extractores/EpubCapitulos.dart';
import 'package:ConejoLector/Data/Extractores/Extraccion.dart';
import 'package:ConejoLector/Domain/Entities/Book.dart';
import 'package:epubx/epubx.dart' as epubx;
import 'package:image/image.dart' as img;

/// Extrae metadatos de un EPUB. Dart puro: se ejecuta dentro de un isolate.
class EpubExtractor {
  /// Lanza [ExtraccionException] con un motivo entendible si el archivo no
  /// se puede leer.
  static Future<Book> extraer(
    ArchivoAExtraer archivo,
    AlmacenPortadas portadas,
  ) async {
    final Uint8List bytes;
    try {
      bytes = await File(archivo.rutaLocal).readAsBytes();
    } on FileSystemException catch (e) {
      throw ExtraccionException('No se pudo leer el archivo: ${e.message}');
    }

    final epubx.EpubBook libro;
    try {
      libro = await epubx.EpubReader.readBook(bytes);
    } catch (_) {
      // Un EPUB es un ZIP: si no abre, está dañado o no es un EPUB real.
      throw const ExtraccionException('EPUB dañado o con formato no válido');
    }

    // La portada es opcional: si falla, el libro se registra igual.
    String? rutaPortada;
    try {
      final portada = libro.CoverImage; // img.Image? del paquete `image`
      if (portada != null) {
        final miniatura = (portada.width > 200 || portada.height > 300)
            ? img.copyResize(portada, width: 160)
            : portada;
        // Se escribe a disco aquí mismo (dentro del isolate): a la BD solo
        // llega la ruta.
        rutaPortada = await portadas.guardar(
          archivo.id,
          Uint8List.fromList(img.encodeJpg(miniatura, quality: 75)),
        );
      }
    } catch (_) {}

    var totalPaginas = 0;
    try {
      // Estimación por cantidad de texto: el lector la reemplaza por el
      // número real de páginas (según pantalla y letra) al abrir el libro.
      totalPaginas = estimarPaginasEpub(libro);
    } catch (_) {}

    return Book(
      ruta: archivo.id,
      nombre: (libro.Title?.trim().isNotEmpty ?? false)
          ? libro.Title!.trim()
          : nombreSinExtension(archivo.nombreArchivo),
      autor: (libro.Author?.trim().isNotEmpty ?? false)
          ? libro.Author!.trim()
          : 'Autor desconocido',
      tipo: TipoArchivo.epub,
      sinopsis: _normalizarDescripcion(
        libro.Schema?.Package?.Metadata?.Description,
      ),
      totalPaginas: totalPaginas,
      rutaPortada: rutaPortada,
      creado: DateTime.now(),
      modificadoArchivo: archivo.modificado,
      coleccion: 'libros',
    );
  }

  static String? _normalizarDescripcion(dynamic descripcion) {
    final texto = descripcion is List
        ? descripcion
              .map((d) => d?.toString())
              .where((d) => d != null && d.trim().isNotEmpty)
              .join('\n')
        : descripcion?.toString();
    // Muchas descripciones vienen en HTML: limpiarlas para mostrarlas.
    final limpio = texto == null ? null : stripHtml(texto);
    return (limpio == null || limpio.isEmpty) ? null : limpio;
  }
}
