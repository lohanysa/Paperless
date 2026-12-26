import 'dart:math' as math;
import 'dart:typed_data';

import 'package:ConejoLector/Domain/Entities/Capitulo.dart';
import 'package:flutter/painting.dart';

/// Posición estable dentro del libro, independiente del tamaño de letra:
/// capítulo, bloque dentro del capítulo y carácter dentro del bloque.
///
/// Sirve para no perder el sitio al re-paginar (cambio de letra, giro).
class PosicionEpub implements Comparable<PosicionEpub> {
  final int capitulo;
  final int bloque;
  final int caracter;

  const PosicionEpub(this.capitulo, this.bloque, [this.caracter = 0]);

  @override
  int compareTo(PosicionEpub o) {
    if (capitulo != o.capitulo) return capitulo.compareTo(o.capitulo);
    if (bloque != o.bloque) return bloque.compareTo(o.bloque);
    return caracter.compareTo(o.caracter);
  }

  @override
  String toString() => 'Pos($capitulo, $bloque, $caracter)';
}

/// Un trozo de contenido ya colocado en una página.
sealed class FragmentoPagina {
  /// Espacio antes y después del fragmento (ya decidido por el paginador:
  /// p. ej. el primer fragmento de una página no lleva espacio arriba).
  final double arriba;
  final double abajo;

  /// Alto con el que se dibuja, sin contar [arriba] ni [abajo].
  final double alto;

  /// Dónde empieza dentro del libro.
  final PosicionEpub inicio;

  const FragmentoPagina({
    required this.arriba,
    required this.abajo,
    required this.alto,
    required this.inicio,
  });
}

class FragmentoTexto extends FragmentoPagina {
  final String texto;
  final bool esTitulo;

  const FragmentoTexto(
    this.texto, {
    required this.esTitulo,
    required super.arriba,
    required super.abajo,
    required super.alto,
    required super.inicio,
  });
}

class FragmentoImagen extends FragmentoPagina {
  /// Se dibuja con el ancho de la página y `BoxFit.contain`.
  final Uint8List bytes;

  const FragmentoImagen(
    this.bytes, {
    required super.arriba,
    required super.abajo,
    required super.alto,
    required super.inicio,
  });
}

class PaginaEpub {
  final int capitulo;

  /// Primer contenido de la página.
  final PosicionEpub inicio;
  final List<FragmentoPagina> fragmentos;

  const PaginaEpub(this.capitulo, this.inicio, this.fragmentos);

  /// Alto del contenido (puede ser menor que el de la pantalla).
  double get alto =>
      fragmentos.fold(0, (s, f) => s + f.arriba + f.alto + f.abajo);
}

/// Todo lo que determina dónde se corta cada página. Si cambia algo de esto,
/// hay que volver a paginar.
class ConfigPaginado {
  /// Área útil de la página (sin márgenes).
  final Size area;
  final TextStyle estiloTexto;
  final TextStyle estiloTitulo;
  final TextScaler escala;
  final TextAlign alineacion;
  final double espacioParrafo;
  final double espacioTituloArriba;
  final double espacioTituloAbajo;
  final double espacioImagen;

  const ConfigPaginado({
    required this.area,
    required this.estiloTexto,
    required this.estiloTitulo,
    this.escala = TextScaler.noScaling,
    this.alineacion = TextAlign.start,
    this.espacioParrafo = 12,
    this.espacioTituloArriba = 12,
    this.espacioTituloAbajo = 16,
    this.espacioImagen = 12,
  });

  bool mismaQue(ConfigPaginado o) =>
      (area.width - o.area.width).abs() < 1 &&
      (area.height - o.area.height).abs() < 1 &&
      estiloTexto == o.estiloTexto &&
      estiloTitulo == o.estiloTitulo &&
      escala == o.escala &&
      alineacion == o.alineacion;
}

class ResultadoPaginado {
  final List<PaginaEpub> paginas;

  /// Página donde empieza cada capítulo (mismo índice que los capítulos).
  final List<int> inicioCapitulo;

  const ResultadoPaginado(this.paginas, this.inicioCapitulo);

  /// Página que contiene [pos].
  int paginaDe(PosicionEpub pos) {
    var lo = 0, hi = paginas.length - 1, r = 0;
    while (lo <= hi) {
      final mid = (lo + hi) >> 1;
      if (paginas[mid].inicio.compareTo(pos) <= 0) {
        r = mid;
        lo = mid + 1;
      } else {
        hi = mid - 1;
      }
    }
    return r;
  }

  /// Capítulo al que pertenece la página [pagina].
  int capituloDe(int pagina) => paginas.isEmpty
      ? 0
      : paginas[pagina.clamp(0, paginas.length - 1)].capitulo;
}

/// Reparte los capítulos en páginas del tamaño de la pantalla, midiendo el
/// texto con [TextPainter] con el mismo estilo con el que se dibuja.
///
/// Cada capítulo empieza en página nueva. Los párrafos que no caben se
/// cortan al final de la última línea que entra; los títulos y las imágenes
/// no se cortan (pasan enteros a la página siguiente).
///
/// Es asíncrono y cede el control cada cierto número de párrafos para no
/// congelar la UI en libros largos. [cancelado] permite abortarlo si la
/// configuración cambió mientras tanto (devuelve `null`).
Future<ResultadoPaginado?> paginarEpub(
  List<Capitulo> capitulos,
  ConfigPaginado config, {
  bool Function()? cancelado,
  void Function(double avance)? alAvanzar,
}) async {
  final ancho = config.area.width;
  // Margen de seguridad para redondeos entre la medición y el dibujo.
  final alto = config.area.height - 2;

  final painter = TextPainter(
    textDirection: TextDirection.ltr,
    textAlign: config.alineacion,
    textScaler: config.escala,
  );

  final paginas = <PaginaEpub>[];
  final inicioCapitulo = <int>[];
  var trabajo = 0;

  try {
    for (var c = 0; c < capitulos.length; c++) {
      final bloques = capitulos[c].bloques;
      var actual = <FragmentoPagina>[];
      var inicio = PosicionEpub(c, 0);
      var y = 0.0;

      void nuevaPagina(PosicionEpub siguiente) {
        if (actual.isNotEmpty) paginas.add(PaginaEpub(c, inicio, actual));
        actual = [];
        inicio = siguiente;
        y = 0;
      }

      inicioCapitulo.add(paginas.length);

      for (var i = 0; i < bloques.length; i++) {
        if (++trabajo % 150 == 0) {
          alAvanzar?.call(c / capitulos.length);
          await Future<void>.delayed(Duration.zero);
          if (cancelado?.call() ?? false) return null;
        }

        switch (bloques[i]) {
          case BloqueImagen(:final bytes):
            final tam = tamanoImagen(bytes);
            if (tam == null) continue; // Formato que no se puede dibujar.
            final (iw, ih) = tam;
            var w = math.min(iw.toDouble(), ancho);
            var h = w * ih / iw;
            final maxH = alto - 2 * config.espacioImagen;
            if (h > maxH) h = maxH;
            final arriba = y == 0 ? 0.0 : config.espacioImagen;
            if (y > 0 && y + arriba + h > alto) {
              nuevaPagina(PosicionEpub(c, i));
            }
            final a = y == 0 ? 0.0 : config.espacioImagen;
            actual.add(
              FragmentoImagen(
                bytes,
                alto: h,
                inicio: PosicionEpub(c, i),
                arriba: a,
                abajo: config.espacioImagen,
              ),
            );
            y += a + h + config.espacioImagen;

          case BloqueTexto(:final texto, :final esTitulo):
            final estilo = esTitulo ? config.estiloTitulo : config.estiloTexto;
            final abajo = esTitulo
                ? config.espacioTituloAbajo
                : config.espacioParrafo;
            var desde = 0;

            while (desde < texto.length) {
              final arriba = (esTitulo && y > 0)
                  ? config.espacioTituloArriba
                  : 0.0;
              final resto = texto.substring(desde);
              painter.text = TextSpan(text: resto, style: estilo);
              painter.layout(maxWidth: ancho);
              final disponible = alto - y - arriba;

              if (painter.height <= disponible) {
                actual.add(
                  FragmentoTexto(
                    resto,
                    esTitulo: esTitulo,
                    arriba: arriba,
                    abajo: abajo,
                    alto: painter.height,
                    inicio: PosicionEpub(c, i, desde),
                  ),
                );
                y += arriba + painter.height + abajo;
                break;
              }

              // No cabe entero: ¿cuántas líneas entran?
              final lineas = painter.computeLineMetrics();
              var entran = 0;
              for (final l in lineas) {
                if (l.baseline + l.descent <= disponible) {
                  entran++;
                } else {
                  break;
                }
              }

              final paginaVacia = y == 0;
              if (esTitulo && !paginaVacia) {
                // Los títulos no se parten: pasan enteros a otra página.
                nuevaPagina(PosicionEpub(c, i, desde));
                continue;
              }
              if (entran == 0 || (esTitulo && entran < lineas.length)) {
                if (!paginaVacia) {
                  nuevaPagina(PosicionEpub(c, i, desde));
                  continue;
                }
                // Página vacía y aun así no cabe ni una línea (letra
                // enorme) o es un título gigante: se fuerza al menos una.
                entran = math.max(entran, 1);
                if (esTitulo) entran = lineas.length;
              }
              if (entran >= lineas.length) {
                // Cabe todo menos el espacio final: se coloca igual.
                actual.add(
                  FragmentoTexto(
                    resto,
                    esTitulo: esTitulo,
                    arriba: arriba,
                    abajo: abajo,
                    alto: painter.height,
                    inicio: PosicionEpub(c, i, desde),
                  ),
                );
                y += arriba + painter.height + abajo;
                break;
              }

              final ultima = lineas[entran - 1];
              final pos = painter.getPositionForOffset(
                Offset(0, ultima.baseline - ultima.ascent / 2),
              );
              var fin = painter.getLineBoundary(pos).end;
              if (fin <= 0) fin = 1; // Siempre avanzar.

              actual.add(
                FragmentoTexto(
                  resto.substring(0, fin).trimRight(),
                  esTitulo: esTitulo,
                  arriba: arriba,
                  abajo: 0,
                  alto: ultima.baseline + ultima.descent,
                  inicio: PosicionEpub(c, i, desde),
                ),
              );
              desde += fin;
              while (desde < texto.length && texto[desde].trim().isEmpty) {
                desde++;
              }
              nuevaPagina(PosicionEpub(c, i, desde));
            }
        }
      }
      nuevaPagina(PosicionEpub(c + 1, 0));
      // Capítulo sin nada dibujable: apunta a la página siguiente.
      if (inicioCapitulo.last >= paginas.length && paginas.isNotEmpty) {
        inicioCapitulo[inicioCapitulo.length - 1] = paginas.length - 1;
      }
    }
  } finally {
    painter.dispose();
  }
  if (paginas.isEmpty) {
    paginas.add(PaginaEpub(0, const PosicionEpub(0, 0), const []));
  }
  for (var i = 0; i < inicioCapitulo.length; i++) {
    inicioCapitulo[i] = inicioCapitulo[i].clamp(0, paginas.length - 1);
  }
  alAvanzar?.call(1);
  return ResultadoPaginado(paginas, inicioCapitulo);
}

/// Ancho y alto en píxeles leyendo solo la cabecera (PNG, JPEG, GIF, WebP,
/// BMP). `null` si el formato no se reconoce (p. ej. SVG, que no se dibuja).
(int, int)? tamanoImagen(Uint8List b) {
  int u16be(int i) => (b[i] << 8) | b[i + 1];
  int u16le(int i) => b[i] | (b[i + 1] << 8);
  int u24le(int i) => b[i] | (b[i + 1] << 8) | (b[i + 2] << 16);
  int u32be(int i) =>
      (b[i] << 24) | (b[i + 1] << 16) | (b[i + 2] << 8) | b[i + 3];
  int i32le(int i) =>
      ByteData.sublistView(b, i, i + 4).getInt32(0, Endian.little);

  (int, int)? valido(int w, int h) => (w > 0 && h > 0) ? (w, h) : null;

  try {
    if (b.length < 26) return null;
    // PNG
    if (b[0] == 0x89 && b[1] == 0x50 && b[2] == 0x4E && b[3] == 0x47) {
      return valido(u32be(16), u32be(20));
    }
    // GIF
    if (b[0] == 0x47 && b[1] == 0x49 && b[2] == 0x46) {
      return valido(u16le(6), u16le(8));
    }
    // BMP
    if (b[0] == 0x42 && b[1] == 0x4D) {
      return valido(i32le(18), i32le(22).abs());
    }
    // WebP
    if (b[0] == 0x52 && b[1] == 0x49 && b[8] == 0x57 && b[9] == 0x45) {
      final tipo = String.fromCharCodes(b.sublist(12, 16));
      if (tipo == 'VP8 ' && b.length >= 30) {
        return valido(u16le(26) & 0x3FFF, u16le(28) & 0x3FFF);
      }
      if (tipo == 'VP8L') {
        final v = b[21] | (b[22] << 8) | (b[23] << 16) | (b[24] << 24);
        return valido((v & 0x3FFF) + 1, ((v >> 14) & 0x3FFF) + 1);
      }
      if (tipo == 'VP8X') return valido(u24le(24) + 1, u24le(27) + 1);
      return null;
    }
    // JPEG: buscar el marcador SOFn.
    if (b[0] == 0xFF && b[1] == 0xD8) {
      var i = 2;
      while (i + 9 < b.length) {
        if (b[i] != 0xFF) {
          i++;
          continue;
        }
        final m = b[i + 1];
        if (m == 0xFF) {
          i++;
          continue;
        }
        if (m == 0xD8 || m == 0x01 || (m >= 0xD0 && m <= 0xD7)) {
          i += 2;
          continue;
        }
        final largo = u16be(i + 2);
        final esSof =
            m >= 0xC0 && m <= 0xCF && m != 0xC4 && m != 0xC8 && m != 0xCC;
        if (esSof) return valido(u16be(i + 7), u16be(i + 5));
        i += 2 + largo;
      }
    }
  } catch (_) {}
  return null;
}
