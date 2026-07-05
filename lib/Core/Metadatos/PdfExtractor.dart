import 'dart:io';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:isar/isar.dart';
import 'package:ConejoLector/Models/Metadata.dart';
import 'package:flutter/services.dart';
import 'package:pdfx/pdfx.dart' as pdfx;

class PdfExtractor {
  /// Extrae SOLO metadatos textuales (título, autor, nº de páginas).
  /// Esta parte es 100% segura de correr en un isolate.
  static Future<Metadata?> extraer(File archivo, DateTime modificado) async {
    try {
      final bytes = await archivo.readAsBytes();
      final PdfDocument doc = PdfDocument(inputBytes: bytes);

      final info = doc.documentInformation;
      final totalPaginas = doc.pages.count;
      final titulo = info.title.trim().isNotEmpty
          ? info.title
          : _nombreDesdeArchivo(archivo.path);
      final autor = info.author.trim().isNotEmpty
          ? info.author
          : 'Autor desconocido';
      final asunto = info.subject;

      doc.dispose();

      return Metadata()
        ..id = Isar.autoIncrement
        ..ruta_archivo = archivo.path
        ..nombre = titulo
        ..autor = autor
        ..tipo_archivo = 'pdf'
        ..sinopsis = asunto
        ..total_paginas = totalPaginas
        ..ultima_pagina = 0
        ..portada = null // se llena en un segundo paso, ver abajo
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
    return base.replaceAll('.pdf', '');
  }
}

Future<List<int>?> extraerPortadaPdf(String ruta, RootIsolateToken token) async {
  BackgroundIsolateBinaryMessenger.ensureInitialized(token);
  final doc = await pdfx.PdfDocument.openFile(ruta);
  final pagina = await doc.getPage(1);
  final imagen = await pagina.render(
    width: pagina.width * 2,
    height: pagina.height * 2,
    format: pdfx.PdfPageImageFormat.jpeg,
  );
  await pagina.close();
  await doc.close();
  return imagen?.bytes;
}