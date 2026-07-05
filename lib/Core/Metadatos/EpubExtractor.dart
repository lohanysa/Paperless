import 'package:ConejoLector/Models/Metadata.dart';
import 'dart:io';
import 'package:epubx/epubx.dart' as epubx;
import 'package:image/image.dart' as img;
import 'package:isar/isar.dart';


class EpubExtractor {
  static Future<Metadata?> extraer(File archivo, DateTime modificado) async {
    try {
      final bytes = await archivo.readAsBytes();
      final epubx.EpubBook libro = await epubx.EpubReader.readBook(bytes);

      List<int>? portadaBytes;
      final portada = libro.CoverImage; // img.Image? del paquete `image`
      if (portada != null) {
        portadaBytes = img.encodeJpg(portada, quality: 80);
      }


      String? normalizeEpubDescription(dynamic description) {
        if (description is List) {
        return description
          .map((d) => d?.toString())
          .where((d) => d != null && d!.trim().isNotEmpty)
          .join('\n');
        }
      return description?.toString();
      }

      return Metadata()
        ..id = Isar.autoIncrement
        ..ruta_archivo = archivo.path
        ..nombre = (libro.Title?.trim().isNotEmpty ?? false)
            ? libro.Title
            : _nombreDesdeArchivo(archivo.path)
        ..autor = (libro.Author?.trim().isNotEmpty ?? false)
            ? libro.Author
            : 'Autor desconocido'
        ..tipo_archivo = 'epub'
        ..sinopsis = normalizeEpubDescription(
            libro.Schema?.Package?.Metadata?.Description,)
        ..total_paginas = libro.Chapters?.length ?? 0 // aproximado: nº de capítulos
        ..ultima_pagina = 0
        ..portada = portadaBytes
        ..creado = DateTime.now()
        ..ultima_visto = null
        ..modificado_archivo = modificado
        ..Status = 0
        ..coleccion = 'libros';
    } catch (e) {
      return null;
    }
  }

  static String _nombreDesdeArchivo(String ruta) {
    final base = ruta.split(Platform.pathSeparator).last;
    return base.replaceAll('.epub', '');
  }
}