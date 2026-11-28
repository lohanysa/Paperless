import 'dart:typed_data';

import 'package:ConejoLector/Domain/Entities/Capitulo.dart';
import 'package:ConejoLector/Feature/Reader/PaginadorEpub.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

/// PNG mínimo con cabecera de 100x50.
Uint8List _png(int w, int h) {
  final b = Uint8List(32);
  b.setAll(0, [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]);
  ByteData.sublistView(b)
    ..setUint32(16, w)
    ..setUint32(20, h);
  return b;
}

String _parrafo(int n) =>
    List.generate(n, (i) => 'palabra$i').join(' ');

List<Capitulo> _libro() => [
  Capitulo(
    titulo: 'Uno',
    bloques: [
      const BloqueTexto('Capítulo uno', esTitulo: true),
      for (var i = 0; i < 30; i++) BloqueTexto(_parrafo(40 + i * 7)),
      BloqueImagen(_png(100, 50)),
      BloqueTexto(_parrafo(400)), // Más largo que una página.
    ],
  ),
  Capitulo(
    titulo: 'Dos',
    bloques: [
      const BloqueTexto('Capítulo dos', esTitulo: true),
      BloqueTexto(_parrafo(60)),
    ],
  ),
];

ConfigPaginado _config({double fuente = 14}) => ConfigPaginado(
  area: const Size(300, 400),
  estiloTexto: TextStyle(fontSize: fuente, height: 1.5),
  estiloTitulo: TextStyle(fontSize: fuente + 4, height: 1.4),
);

double _altoPagina(PaginaEpub p, ConfigPaginado c) {
  var y = 0.0;
  for (final f in p.fragmentos) {
    y += f.arriba + f.abajo;
    switch (f) {
      case FragmentoTexto(:final texto, :final esTitulo):
        final tp = TextPainter(
          text: TextSpan(
            text: texto,
            style: esTitulo ? c.estiloTitulo : c.estiloTexto,
          ),
          textDirection: TextDirection.ltr,
        )..layout(maxWidth: c.area.width);
        y += tp.height;
        tp.dispose();
      case FragmentoImagen(:final alto):
        y += alto;
    }
  }
  return y - (p.fragmentos.lastOrNull?.abajo ?? 0);
}

void main() {
  test('no pierde ni duplica texto y ninguna página se desborda', () async {
    final caps = _libro();
    final config = _config();
    final r = (await paginarEpub(caps, config))!;

    expect(r.paginas.length, greaterThan(5));
    expect(r.inicioCapitulo, hasLength(2));
    expect(r.paginas[r.inicioCapitulo[1]].capitulo, 1);

    for (final p in r.paginas) {
      expect(_altoPagina(p, config), lessThanOrEqualTo(config.area.height));
    }

    final esperado = caps
        .expand((c) => c.bloques)
        .whereType<BloqueTexto>()
        .map((b) => b.texto)
        .join(' ')
        .replaceAll(RegExp(r'\s+'), ' ');
    final obtenido = r.paginas
        .expand((p) => p.fragmentos)
        .whereType<FragmentoTexto>()
        .map((f) => f.texto)
        .join(' ')
        .replaceAll(RegExp(r'\s+'), ' ');
    expect(obtenido, esperado);

    expect(
      r.paginas.expand((p) => p.fragmentos).whereType<FragmentoImagen>(),
      hasLength(1),
    );
  });

  test('al re-paginar con otra letra se conserva la posición', () async {
    final caps = _libro();
    final chica = (await paginarEpub(caps, _config(fuente: 12)))!;
    final grande = (await paginarEpub(caps, _config(fuente: 20)))!;
    expect(grande.paginas.length, greaterThan(chica.paginas.length));

    final ancla = chica.paginas[chica.paginas.length ~/ 2].inicio;
    final destino = grande.paginas[grande.paginaDe(ancla)];
    expect(destino.inicio.compareTo(ancla), lessThanOrEqualTo(0));
    final siguiente = grande.paginaDe(ancla) + 1;
    if (siguiente < grande.paginas.length) {
      expect(grande.paginas[siguiente].inicio.compareTo(ancla), greaterThan(0));
    }
  });

  test('lee el tamaño de PNG y descarta formatos desconocidos', () {
    expect(tamanoImagen(_png(100, 50)), (100, 50));
    expect(tamanoImagen(Uint8List.fromList(List.filled(40, 7))), isNull);
  });
}
