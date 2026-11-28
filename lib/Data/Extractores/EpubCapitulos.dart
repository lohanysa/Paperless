import 'dart:convert';
import 'dart:typed_data';

import 'package:epubx/epubx.dart' as epubx;
import 'package:ConejoLector/Domain/Entities/Capitulo.dart';

/// Extracción de capítulos de un EPUB en orden de lectura.
///
/// Es la ÚNICA fuente de verdad sobre qué cuenta como "capítulo": la usan
/// tanto [EpubExtractor] (para `total_paginas`) como el lector EPUB (para
/// navegar y guardar el progreso). Así el porcentaje de lectura es coherente
/// sin importar quién escribió `total_paginas` por última vez.
///
/// Se recorre el SPINE (la lista completa de archivos en orden de lectura)
/// y no el índice: muchos EPUB tienen un índice corto (p. ej. solo las
/// partes) o reparten un capítulo en varios archivos, y leer solo el índice
/// dejaba fuera la mayor parte del libro.
///
/// Es Dart puro (sin Flutter), por lo que puede ejecutarse dentro de un isolate.
List<Capitulo> extraerCapitulosEpub(epubx.EpubBook epub) =>
    _extraer(epub, cargarImagenes: true);

/// Cantidad de capítulos, sin copiar los bytes de las imágenes (más barato;
/// mismo criterio que [extraerCapitulosEpub]).
int contarCapitulosEpub(epubx.EpubBook epub) =>
    _extraer(epub, cargarImagenes: false).length;

/// Caracteres que caben en una página de un teléfono con la letra por
/// defecto del lector (calibrado en el dispositivo).
const caracteresPorPaginaEpub = 820;

/// Estimación del nº de páginas para mostrar al importar, antes de abrir el
/// libro. Al abrirlo, el lector lo reemplaza por el número real (que depende
/// de la pantalla y del tamaño de letra).
int estimarPaginasEpub(epubx.EpubBook epub) {
  var paginas = 0.0;
  for (final c in _extraer(epub, cargarImagenes: false)) {
    var caracteres = 0;
    for (final b in c.bloques) {
      if (b is BloqueTexto) {
        caracteres += b.texto.length;
      } else {
        paginas += 0.5; // Una imagen ocupa media página de media.
      }
    }
    // Cada capítulo empieza en página nueva.
    paginas += (caracteres / caracteresPorPaginaEpub).ceil();
  }
  return paginas.ceil();
}

List<Capitulo> _extraer(epubx.EpubBook epub, {required bool cargarImagenes}) {
  final htmlPorRuta = <String, String>{};
  final ordenHtml = <String>[];
  for (final MapEntry(:key, :value)
      in (epub.Content?.Html ?? const {}).entries) {
    final ruta = _normalizar(_decodificar(value.FileName ?? key));
    htmlPorRuta[ruta] = value.Content ?? '';
    ordenHtml.add(ruta);
  }

  final imagenes = _Imagenes(epub, cargar: cargarImagenes);
  final titulos = _titulosDelIndice(epub);

  // Orden de lectura: spine → manifest. Si falta, el orden del manifest.
  final rutaPorId = <String, String>{
    for (final item
        in epub.Schema?.Package?.Manifest?.Items ??
            const <epubx.EpubManifestItem>[])
      if (item.Id != null && item.Href != null)
        item.Id!: _normalizar(_decodificar(item.Href!)),
  };
  // epubx solo mete en `Html` los archivos con media-type
  // `application/xhtml+xml` o `text/html`. Muchos EPUB declaran otros
  // (`application/xml`, `text/xhtml`, erratas...) y esos archivos del spine
  // se perdían enteros. Se recuperan desde `AllFiles`, que tiene todo.
  final todos = <String, epubx.EpubContentFile>{
    for (final MapEntry(:key, :value)
        in (epub.Content?.AllFiles ?? const {}).entries)
      _normalizar(_decodificar(value.FileName ?? key)): value,
  };
  final todosSinMayus = {for (final r in todos.keys) r.toLowerCase(): r};
  final htmlSinMayus = {for (final r in htmlPorRuta.keys) r.toLowerCase(): r};

  /// Ruta del contenido para un href del spine, o null si no existe.
  String? resolver(String ruta) {
    if (htmlPorRuta.containsKey(ruta)) return ruta;
    final porMayus = htmlSinMayus[ruta.toLowerCase()];
    if (porMayus != null) return porMayus;
    final real = todos.containsKey(ruta)
        ? ruta
        : todosSinMayus[ruta.toLowerCase()];
    final texto = switch (todos[real]) {
      epubx.EpubTextContentFile(:final Content) => Content,
      epubx.EpubByteContentFile(:final Content?) => utf8.decode(
        Content,
        allowMalformed: true,
      ),
      _ => null,
    };
    if (real == null || texto == null || !_pareceHtml(texto)) return null;
    htmlPorRuta[real] = texto;
    return real;
  }

  final spine = <String>[];
  for (final ref
      in epub.Schema?.Package?.Spine?.Items ??
          const <epubx.EpubSpineItemRef>[]) {
    final href = rutaPorId[ref.IdRef];
    if (href == null) continue;
    // Un href con fragmento (`cap.xhtml#inicio`) apunta al mismo archivo.
    final ruta = resolver(href) ?? resolver(href.split('#').first);
    if (ruta != null) spine.add(ruta);
  }
  final orden = spine.isNotEmpty ? spine : ordenHtml;

  final resultado = <Capitulo>[];
  final vistos = <String>{};
  String? tituloAnterior;

  for (final ruta in orden) {
    if (!vistos.add(ruta)) continue;
    final bloques = _bloquesDeHtml(htmlPorRuta[ruta]!, ruta, imagenes);
    if (bloques.isEmpty) continue;

    final primerEncabezado = bloques
        .whereType<BloqueTexto>()
        .where((b) => b.esTitulo)
        .firstOrNull
        ?.texto;
    final titulo =
        titulos[ruta] ??
        primerEncabezado ??
        (tituloAnterior != null ? '$tituloAnterior (cont.)' : null) ??
        'Sección ${resultado.length + 1}';
    tituloAnterior = titulos[ruta] ?? primerEncabezado ?? tituloAnterior;

    resultado.add(Capitulo(titulo: _acortar(titulo), bloques: bloques));
  }
  return resultado;
}

/// Título del índice (TOC) para cada archivo: el primero que lo apunta.
Map<String, String> _titulosDelIndice(epubx.EpubBook epub) {
  final titulos = <String, String>{};
  void visitar(List<epubx.EpubChapter>? caps) {
    for (final c in caps ?? const <epubx.EpubChapter>[]) {
      final archivo = c.ContentFileName;
      final titulo = c.Title?.trim();
      // Títulos sin letras ni números (p. ej. ".") no sirven como título.
      if (archivo != null &&
          titulo != null &&
          RegExp(r'[\p{L}\p{N}]', unicode: true).hasMatch(titulo)) {
        titulos.putIfAbsent(_normalizar(_decodificar(archivo)), () => titulo);
      }
      visitar(c.SubChapters);
    }
  }

  visitar(epub.Chapters);
  return titulos;
}

// ─── HTML → bloques ──────────────────────────────────────────────────────────

final _reBody = RegExp(
  r'<body\b[^>]*>(.*)</body\s*>',
  caseSensitive: false,
  dotAll: true,
);

/// Etiquetas autocerradas (`<script src="x"/>`, `<title/>`, `<h2/>`...).
/// Hay que quitarlas ANTES de buscar pares apertura/cierre: si no, la
/// búsqueda de `</script>` o `</h2>` se tragaba todo el texto intermedio.
final _reAutocerrada = RegExp(
  r'<(?:head|script|style|title|h[1-6])\b[^>]*/\s*>',
  caseSensitive: false,
);
final _reNoVisible = RegExp(
  r'<(head|script|style|title)\b[^>]*>.*?</\1>',
  caseSensitive: false,
  dotAll: true,
);
final _reComentario = RegExp(r'<!--.*?-->', dotAll: true);

/// Imágenes (`<img>`, `<image>` de SVG) y encabezados `<h1>`..`<h6>`.
final _reEspecial = RegExp(
  r'<(?:img|image)\b[^>]*>|<h([1-6])\b[^>]*>(.*?)</h\1\s*>',
  caseSensitive: false,
  dotAll: true,
);
final _reSrc = RegExp(
  r'''(?:\bsrc|xlink:href|\bhref)\s*=\s*(?:"([^"]*)"|'([^']*)')''',
  caseSensitive: false,
);

List<BloqueCapitulo> _bloquesDeHtml(
  String html,
  String rutaHtml,
  _Imagenes imagenes,
) {
  var cuerpo = _reBody.firstMatch(html)?.group(1) ?? html;
  cuerpo = cuerpo
      .replaceAll(_reComentario, '')
      .replaceAll(_reAutocerrada, '')
      .replaceAll(_reNoVisible, '');

  final bloques = <BloqueCapitulo>[];
  var inicio = 0;

  void agregarTexto(String fragmento) {
    for (final linea in stripHtml(fragmento).split('\n')) {
      final t = linea.trim();
      if (t.isNotEmpty) bloques.add(BloqueTexto(t));
    }
  }

  for (final m in _reEspecial.allMatches(cuerpo)) {
    agregarTexto(cuerpo.substring(inicio, m.start));
    inicio = m.end;

    if (m.group(1) != null) {
      // Encabezado: puede contener a su vez una imagen.
      final interior = m.group(2)!;
      for (final img in RegExp(
        r'<(?:img|image)\b[^>]*>',
        caseSensitive: false,
      ).allMatches(interior)) {
        final b = _bloqueImagen(img.group(0)!, rutaHtml, imagenes);
        if (b != null) bloques.add(b);
      }
      final texto = stripHtml(interior).replaceAll(RegExp(r'\s+'), ' ').trim();
      if (texto.isNotEmpty) bloques.add(BloqueTexto(texto, esTitulo: true));
    } else {
      final b = _bloqueImagen(m.group(0)!, rutaHtml, imagenes);
      if (b != null) bloques.add(b);
    }
  }
  agregarTexto(cuerpo.substring(inicio));
  return bloques;
}

BloqueImagen? _bloqueImagen(String etiqueta, String rutaHtml, _Imagenes imgs) {
  final m = _reSrc.firstMatch(etiqueta);
  final src = m?.group(1) ?? m?.group(2);
  if (src == null || src.isEmpty) return null;
  final bytes = imgs.buscar(src, rutaHtml);
  return bytes == null ? null : BloqueImagen(bytes);
}

/// Índice de las imágenes del EPUB por ruta normalizada y por nombre.
class _Imagenes {
  final bool cargar;
  final _porRuta = <String, List<int>>{};
  final _porNombre = <String, List<int>>{};
  final _convertidas = <List<int>, Uint8List>{};
  static final _vacia = Uint8List(0);

  _Imagenes(epubx.EpubBook epub, {required this.cargar}) {
    void agregar(String key, epubx.EpubByteContentFile value) {
      final bytes = value.Content;
      if (bytes == null || bytes.isEmpty) return;
      final ruta = _normalizar(_decodificar(value.FileName ?? key));
      _porRuta.putIfAbsent(ruta, () => bytes);
      _porRuta.putIfAbsent(ruta.toLowerCase(), () => bytes);
      _porNombre.putIfAbsent(ruta.split('/').last.toLowerCase(), () => bytes);
    }

    for (final MapEntry(:key, :value)
        in (epub.Content?.Images ?? const {}).entries) {
      agregar(key, value);
    }
    // epubx solo reconoce image/jpeg|png|gif|svg+xml|bmp. Las declaradas como
    // `image/jpg`, `image/webp`, etc. solo están en AllFiles; sin esto las
    // páginas que son solo una imagen desaparecían del libro.
    for (final MapEntry(:key, :value)
        in (epub.Content?.AllFiles ?? const {}).entries) {
      if (value is! epubx.EpubByteContentFile) continue;
      final mime = value.ContentMimeType?.toLowerCase() ?? '';
      final nombre = (value.FileName ?? key).toLowerCase();
      if (mime.startsWith('image/') || _reExtImagen.hasMatch(nombre)) {
        agregar(key, value);
      }
    }
  }

  static final _reExtImagen = RegExp(r'\.(jpe?g|png|gif|webp|bmp|svg)$');

  Uint8List? buscar(String src, String rutaHtml) {
    if (src.startsWith('data:') || src.contains('://')) return null;
    final limpio = _decodificar(src.split('#').first.split('?').first);
    final dir = rutaHtml.contains('/')
        ? rutaHtml.substring(0, rutaHtml.lastIndexOf('/') + 1)
        : '';
    final bytes =
        _porRuta[_normalizar('$dir$limpio')] ??
        _porRuta[_normalizar(limpio)] ??
        _porRuta[_normalizar('$dir$limpio').toLowerCase()] ??
        _porNombre[limpio.split('/').last.toLowerCase()];
    if (bytes == null) return null;
    if (!cargar) return _vacia;
    return _convertidas.putIfAbsent(
      bytes,
      () => bytes is Uint8List ? bytes : Uint8List.fromList(bytes),
    );
  }
}

// ─── Utilidades ──────────────────────────────────────────────────────────────

bool _pareceHtml(String s) =>
    RegExp(r'<(html|body|p|div)\b', caseSensitive: false).hasMatch(s);

String _decodificar(String s) {
  try {
    return Uri.decodeFull(s);
  } catch (_) {
    return s;
  }
}

/// Resuelve `.` y `..` y quita la barra inicial: `Text/../Images/a.jpg` →
/// `Images/a.jpg`.
String _normalizar(String ruta) {
  final partes = <String>[];
  for (final p in ruta.replaceAll('\\', '/').split('/')) {
    if (p.isEmpty || p == '.') continue;
    if (p == '..') {
      if (partes.isNotEmpty) partes.removeLast();
    } else {
      partes.add(p);
    }
  }
  return partes.join('/');
}

String _acortar(String t) {
  final limpio = t.replaceAll(RegExp(r'\s+'), ' ').trim();
  return limpio.length > 120 ? '${limpio.substring(0, 117)}…' : limpio;
}

final _reEntidadNum = RegExp(r'&#(x[0-9a-fA-F]+|\d+);');
const _entidades = {
  '&amp;': '&',
  '&lt;': '<',
  '&gt;': '>',
  '&quot;': '"',
  '&apos;': "'",
  '&nbsp;': ' ',
  '&mdash;': '—',
  '&ndash;': '–',
  '&hellip;': '…',
  '&laquo;': '«',
  '&raquo;': '»',
  '&ldquo;': '“',
  '&rdquo;': '”',
  '&lsquo;': '‘',
  '&rsquo;': '’',
  '&iexcl;': '¡',
  '&iquest;': '¿',
  '&shy;': '',
};

/// Elimina etiquetas HTML y decodifica entidades.
String stripHtml(String html) {
  var texto = html
      .replaceAll(RegExp(r'\s*\n\s*'), ' ') // Saltos del código fuente.
      .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
      .replaceAll(
        RegExp(
          r'</?(p|div|li|tr|blockquote|section|h[1-6])\b[^>]*>',
          caseSensitive: false,
        ),
        '\n',
      )
      .replaceAll(RegExp(r'<[^>]+>'), '');

  texto = texto.replaceAllMapped(_reEntidadNum, (m) {
    final v = m.group(1)!;
    final codigo = v.startsWith('x')
        ? int.tryParse(v.substring(1), radix: 16)
        : int.tryParse(v);
    if (codigo == null || codigo > 0x10FFFF) return m.group(0)!;
    return codigo == 160 ? ' ' : String.fromCharCode(codigo);
  });
  for (final MapEntry(:key, :value) in _entidades.entries) {
    texto = texto.replaceAll(key, value);
  }

  texto = texto.replaceAll(RegExp(r'[ \t]{2,}'), ' ');
  texto = texto.replaceAll(RegExp(r'\n{3,}'), '\n\n');
  return texto.trim();
}
