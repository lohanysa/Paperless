import 'package:ConejoLector/Feature/Reader/PaginadorEpub.dart';

/// Coloca las páginas una debajo de otra para leer con scroll continuo, y
/// convierte entre alturas y posiciones del libro.
///
/// Un párrafo cortado entre dos páginas se ve seguido: el corte cae siempre
/// al final de una línea y no lleva espacio.
class MapaScroll {
  static const _entreCapitulos = 56.0;

  final ResultadoPaginado paginado;

  /// Altura a la que empieza cada página, y al final la altura total.
  final List<double> inicios;

  const MapaScroll._(this.paginado, this.inicios);

  factory MapaScroll(ResultadoPaginado paginado, ConfigPaginado config) {
    final paginas = paginado.paginas;
    final inicios = <double>[0];
    for (var i = 0; i < paginas.length; i++) {
      var alto = paginas[i].alto;
      if (i + 1 < paginas.length) {
        final siguiente = paginas[i + 1];
        if (siguiente.capitulo != paginas[i].capitulo) {
          alto += _entreCapitulos;
        } else if (siguiente.fragmentos.first case FragmentoTexto(
          esTitulo: true,
        )) {
          // El paginador lo omite al principio de una página.
          alto += config.espacioTituloArriba;
        }
      }
      inicios.add(inicios.last + alto);
    }
    return MapaScroll._(paginado, inicios);
  }

  double get altoTotal => inicios.last;

  double altoDe(int pagina) => inicios[pagina + 1] - inicios[pagina];

  /// Página que hay a la altura [y].
  int paginaEn(double y) {
    var lo = 0, hi = paginado.paginas.length - 1, r = 0;
    while (lo <= hi) {
      final mid = (lo + hi) >> 1;
      // Tolerancia para los redondeos al saltar al inicio de una página.
      if (inicios[mid] <= y + 0.01) {
        r = mid;
        lo = mid + 1;
      } else {
        hi = mid - 1;
      }
    }
    return r;
  }

  /// Posición del libro a la altura [y]. Dentro de un párrafo se estima en
  /// proporción (error de una línea, aproximadamente).
  PosicionEpub posicionEn(double y) {
    final i = paginaEn(y);
    final pagina = paginado.paginas[i];
    var resto = y - inicios[i];
    for (final f in pagina.fragmentos) {
      final ocupa = f.arriba + f.alto + f.abajo;
      if (resto < ocupa || identical(f, pagina.fragmentos.last)) {
        if (f is! FragmentoTexto || f.alto <= 0) return f.inicio;
        final avance = ((resto - f.arriba) / f.alto).clamp(0.0, 1.0);
        return PosicionEpub(
          f.inicio.capitulo,
          f.inicio.bloque,
          f.inicio.caracter + (avance * (f.texto.length - 1)).floor(),
        );
      }
      resto -= ocupa;
    }
    return pagina.inicio;
  }

  /// Altura a la que está [pos] (inversa de [posicionEn]).
  double alturaDe(PosicionEpub pos) {
    final i = paginado.paginaDe(pos);
    var y = inicios[i];
    var resultado = y;
    for (final f in paginado.paginas[i].fragmentos) {
      if (f.inicio.compareTo(pos) > 0) break;
      resultado = y;
      if (f is FragmentoTexto &&
          f.inicio.capitulo == pos.capitulo &&
          f.inicio.bloque == pos.bloque &&
          pos.caracter > f.inicio.caracter) {
        final avance = (pos.caracter - f.inicio.caracter) / f.texto.length;
        resultado += f.arriba + avance.clamp(0.0, 1.0) * f.alto;
      }
      y += f.arriba + f.alto + f.abajo;
    }
    return resultado;
  }
}
