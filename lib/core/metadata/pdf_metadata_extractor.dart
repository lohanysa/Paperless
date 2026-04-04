// lib/core/metadata/pdf_metadata_extractor.dart
//
// DEPENDENCIAS necesarias en pubspec.yaml:
//   syncfusion_flutter_pdf: ^latest   ← para leer metadatos y página count
//   pdfx: ^latest                     ← alternativa más ligera (sin licencia comercial)
//
// Este ejemplo usa pdfx por ser open source.
// Si usas syncfusion, cambia PdfDocument por el equivalente de ese SDK.

import 'dart:io';
import 'dart:typed_data';
import 'package:pdfx/pdfx.dart';  // flutter pub add pdfx


import '../../models/booksModels/books.dart';
import 'metadata_extractor.dart';

class PdfMetadataExtractor implements MetadataExtractor {

  @override
  bool supports(String extension) => extension.toLowerCase() == 'pdf';

  @override
  Future<Book> extract(String filePath) async {
    final file = File(filePath);
    if (!await file.exists()) {
      throw MetadataExtractionException('Archivo no encontrado', filePath);
    }

    PdfDocument? document;
    try {
      document = await PdfDocument.openFile(filePath);
      final pageCount = document.pagesCount;

      // Extraer portada: renderiza la primera página como imagen pequeña
      final Uint8List? coverBytes = await _extractCover(document);

      // pdfx no expone metadatos XMP directamente.
      // Para título/autor, usamos el nombre del archivo como fallback.
      // Con syncfusion_flutter_pdf usarías: doc.documentInformation.title
      final fileName = filePath.split('/').last.replaceAll('.pdf', '');

      return Book(
        path: filePath,
        title: fileName,          // Reemplazar con doc.documentInformation.title si usas syncfusion
        author: 'Desconocido',    // Reemplazar con doc.documentInformation.author
        type: 'pdf',
        totalPages: pageCount,
        downloadedAt: await file.lastModified(),
        coverImage: coverBytes,
      );
    } catch (e) {
      throw MetadataExtractionException(e.toString(), filePath);
    } finally {
      await document?.close(); // Liberar recursos SIEMPRE
    }
  }

  /// Renderiza la página 1 a 150x200 px para usar como miniatura.
  Future<Uint8List?> _extractCover(PdfDocument document) async {
    try {
      final page = await document.getPage(1);
      final pageImage = await page.render(
        width: 150,
        height: 200,
        format: PdfPageImageFormat.jpeg,
        backgroundColor: '#ffffff',
      );
      await page.close();
      return pageImage?.bytes;
    } catch (_) {
      return null; // La portada es opcional — no bloquear la carga
    }
  }
}