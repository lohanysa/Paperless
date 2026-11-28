import 'dart:io';

import 'package:ConejoLector/Data/Extractores/Extraccion.dart';
import 'package:ConejoLector/Domain/Entities/Book.dart';
import 'package:flutter/foundation.dart';
import 'package:pdfx/pdfx.dart' as pdfx;
import 'package:syncfusion_flutter_pdf/pdf.dart';

class PdfExtractor {
  /// Extrae SOLO metadatos textuales (título, autor, nº de páginas).
  /// Dart puro: se ejecuta dentro de un isolate.
  ///
  /// Lanza [ExtraccionException] con un motivo entendible si el archivo no
  /// se puede leer (en lugar de devolver `null` y perder el porqué).
  static Future<Book> extraer(ArchivoAExtraer archivo) async {
    final Uint8List bytes;
    try {
      bytes = await File(archivo.rutaLocal).readAsBytes();
    } on FileSystemException catch (e) {
      throw ExtraccionException('No se pudo leer el archivo: ${e.message}');
    }

    PdfDocument? doc;
    try {
      doc = PdfDocument(inputBytes: bytes);
    } catch (e) {
      final texto = e.toString().toLowerCase();
      if (texto.contains('password') || texto.contains('encrypt')) {
        throw const ExtraccionException('PDF protegido con contraseña');
      }
      throw const ExtraccionException('PDF dañado o con formato no válido');
    }

    try {
      var titulo = nombreSinExtension(archivo.nombreArchivo);
      var autor = 'Autor desconocido';
      String? asunto;
      var totalPaginas = 0;

      try {
        final info = doc.documentInformation;
        if (info.title.trim().isNotEmpty) titulo = info.title.trim();
        if (info.author.trim().isNotEmpty) autor = info.author.trim();
        final s = info.subject.trim();
        if (s.isNotEmpty) asunto = s;
      } catch (_) {
        // Metadatos mal formados: se conservan los valores por defecto.
      }

      try {
        totalPaginas = doc.pages.count;
      } catch (_) {
        totalPaginas = 0;
      }

      return Book(
        ruta: archivo.id,
        nombre: titulo,
        autor: autor,
        tipo: TipoArchivo.pdf,
        sinopsis: asunto,
        totalPaginas: totalPaginas,
        // La portada se genera en un segundo paso, fuera del isolate,
        // porque necesita el hilo de plataforma.
        creado: DateTime.now(),
        modificadoArchivo: archivo.modificado,
        coleccion: 'libros',
      );
    } finally {
      // Siempre, aunque falle la lectura de metadatos: libera la memoria
      // del documento.
      doc.dispose();
    }
  }

  /// Renderiza la primera página de un PDF LOCAL como miniatura JPEG
  /// (~15-25 KB). Para URIs `content://` se usa el renderizador nativo.
  static Future<Uint8List?> extraerPortada(String ruta) async {
    pdfx.PdfDocument? doc;
    pdfx.PdfPage? pagina;
    try {
      doc = await pdfx.PdfDocument.openFile(ruta);
      pagina = await doc.getPage(1);

      // Miniatura retina para el card de 80x120 (ancho de 160 px).
      const anchoObjetivo = 160.0;
      final proporcion = pagina.height / (pagina.width > 0 ? pagina.width : 1);

      final imagen = await pagina.render(
        width: anchoObjetivo,
        height: anchoObjetivo * proporcion,
        format: pdfx.PdfPageImageFormat.jpeg,
        quality: 75,
      );
      return imagen?.bytes;
    } catch (e) {
      debugPrint('No se pudo generar la portada de "$ruta": $e');
      return null;
    } finally {
      await pagina?.close();
      await doc?.close();
    }
  }
}
