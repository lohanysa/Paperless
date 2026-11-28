import 'dart:convert';

import 'package:ConejoLector/Data/Extractores/EpubCapitulos.dart';
import 'package:ConejoLector/Domain/Entities/Capitulo.dart';
import 'package:epubx/epubx.dart';
import 'package:flutter_test/flutter_test.dart';

EpubTextContentFile _html(String nombre, String cuerpo) => EpubTextContentFile()
  ..FileName = nombre
  ..Content = '<html><head><title>x</title></head><body>$cuerpo</body></html>';

EpubManifestItem _item(String id, String href) => EpubManifestItem()
  ..Id = id
  ..Href = href;

/// Libro con 3 archivos en el spine pero solo 1 entrada en el índice (el
/// caso que antes dejaba fuera casi todo el libro).
EpubBook _libro() {
  final html = {
    'Text/cap1.xhtml': _html(
      'Text/cap1.xhtml',
      '<h1>Capítulo 1</h1><p>Hola &amp; adiós.</p>'
          '<p><img src="../Images/foto.jpg" alt=""/></p>',
    ),
    'Text/cap1b.xhtml': _html('Text/cap1b.xhtml', '<p>Sigue el capítulo.</p>'),
    'Text/cap2.xhtml': _html(
      'Text/cap2.xhtml',
      '<h2>Dos</h2><p>Fin&#160;.</p>',
    ),
    'Text/vacio.xhtml': _html('Text/vacio.xhtml', '   '),
  };
  final epub = EpubBook()
    ..Content = (EpubContent()
      ..Html = html
      ..Images = {
        'Images/foto.jpg': EpubByteContentFile()
          ..FileName = 'Images/foto.jpg'
          ..Content = [1, 2, 3],
      })
    ..Chapters = [
      EpubChapter()
        ..Title = 'Primero'
        ..ContentFileName = 'Text/cap1.xhtml',
    ]
    ..Schema = (EpubSchema()
      ..Package = (EpubPackage()
        ..Manifest = (EpubManifest()
          ..Items = [
            _item('c2', 'Text/cap2.xhtml'),
            _item('c1', 'Text/cap1.xhtml'),
            _item('c1b', 'Text/cap1b.xhtml'),
            _item('v', 'Text/vacio.xhtml'),
          ])
        ..Spine = (EpubSpine()
          ..Items = [
            EpubSpineItemRef()..IdRef = 'c1',
            EpubSpineItemRef()..IdRef = 'c1b',
            EpubSpineItemRef()..IdRef = 'v',
            EpubSpineItemRef()..IdRef = 'c2',
          ])));
  return epub;
}

void main() {
  testsCasosRaros();
  test('sigue el spine completo, no solo el índice', () {
    final caps = extraerCapitulosEpub(_libro());
    expect(caps.map((c) => c.titulo), ['Primero', 'Primero (cont.)', 'Dos']);
    expect(contarCapitulosEpub(_libro()), 3);
  });

  test('incluye imágenes resolviendo rutas relativas', () {
    final cap = extraerCapitulosEpub(_libro()).first;
    final imagenes = cap.bloques.whereType<BloqueImagen>().toList();
    expect(imagenes, hasLength(1));
    expect(imagenes.single.bytes, [1, 2, 3]);
    expect(cap.contenido, contains('Hola & adiós.'));
    expect(
      cap.bloques.first,
      isA<BloqueTexto>().having((b) => b.esTitulo, 'esTitulo', true),
    );
  });
}

EpubBook _libroRaro() {
  const xhtml =
      '<html><head><title/><script src="a.js"/></head><body>'
      '<p>Antes.</p><h2/><p>Medio.</p><style type="text/css"/>'
      '<p>Después.</p><p><img src="../IMG/Foto.JPG"/></p></body></html>';
  final raro = EpubTextContentFile()
    ..FileName = 'Text/raro.xhtml'
    ..ContentMimeType = 'application/xml'
    ..Content = xhtml;
  final soloImagen = EpubByteContentFile()
    ..FileName = 'Text/img.xhtml'
    ..ContentMimeType = 'text/xhtml'
    ..Content = utf8.encode(
      '<html><body><img src="../img/foto.jpg"/></body></html>',
    );
  final foto = EpubByteContentFile()
    ..FileName = 'img/foto.jpg'
    ..ContentMimeType = 'image/jpg'
    ..Content = [9, 9];
  return EpubBook()
    ..Content = (EpubContent()
      ..Html = {}
      ..Images = {}
      ..AllFiles = {
        'Text/raro.xhtml': raro,
        'Text/img.xhtml': soloImagen,
        'img/foto.jpg': foto,
      })
    ..Chapters = []
    ..Schema = (EpubSchema()
      ..Package = (EpubPackage()
        ..Manifest = (EpubManifest()
          ..Items = [
            _item('r', 'Text/raro.xhtml'),
            _item('i', 'Text/img.xhtml#top'),
            _item('f', 'img/foto.jpg'),
          ])
        ..Spine = (EpubSpine()
          ..Items = [
            EpubSpineItemRef()..IdRef = 'r',
            EpubSpineItemRef()..IdRef = 'i',
          ])));
}

void testsCasosRaros() {
  test('no pierde texto por etiquetas autocerradas ni media-types raros', () {
    final caps = extraerCapitulosEpub(_libroRaro());
    expect(caps, hasLength(2));
    expect(
      caps[0].contenido,
      allOf(contains('Antes.'), contains('Medio.'), contains('Después.')),
    );
    expect(caps[0].bloques.whereType<BloqueImagen>().single.bytes, [9, 9]);
    expect(caps[1].bloques.whereType<BloqueImagen>().single.bytes, [9, 9]);
  });
}
