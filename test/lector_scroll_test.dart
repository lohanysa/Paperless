import 'dart:convert';

import 'package:ConejoLector/Domain/Entities/Capitulo.dart';
import 'package:ConejoLector/Domain/Entities/PreferenciasLector.dart';
import 'package:ConejoLector/Feature/Reader/MapaScroll.dart';
import 'package:ConejoLector/Feature/Reader/PaginadorEpub.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'lector_apariencia_test.dart'
    show abrirLector, esperar, paginaDelPie, palabras;

final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk'
  '+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

/// Capítulos de distinto largo, con títulos intermedios e imágenes. Cada
/// palabra es única.
final _capitulos = [
  for (var c = 0; c < 6; c++)
    Capitulo(
      titulo: 'Capítulo $c',
      bloques: [
        BloqueTexto('Título $c', esTitulo: true),
        for (var i = 0; i < (c == 5 ? 1 : 12); i++) ...[
          if (i % 5 == 4) BloqueTexto('Parte $i', esTitulo: true),
          if (i % 7 == 6) BloqueImagen(_png),
          BloqueTexto(
            [
              for (var j = 0; j < 10 + i * 9; j++) 'palabra${c * 100 + i}x$j',
            ].join(' '),
          ),
        ],
      ],
    ),
];

ScrollController _scroll(WidgetTester tester) =>
    tester.widget<ListView>(find.byType(ListView)).controller!;

int _total(WidgetTester tester) => int.parse(
  tester
      .widgetList<Text>(find.byType(Text))
      .map((t) => RegExp(r'^\d+ / (\d+)$').firstMatch(t.data ?? ''))
      .nonNulls
      .single[1]!,
);

Future<void> _mostrarBarras(WidgetTester tester) async {
  await tester.tapAt(const Offset(380, 400));
  await esperar(tester);
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('las alturas calculadas coinciden con las dibujadas', (
    tester,
  ) async {
    final prefs = await abrirLector(tester, capitulos: _capitulos);
    prefs.cambiarModo(ModoLectura.scroll);
    for (final tamano in [17.0, 23.0]) {
      prefs.cambiarTamano(tamano);
      await esperar(tester);
      final s = _scroll(tester)..jumpTo(0);
      await tester.pump();
      var comparadas = 0;
      while (true) {
        for (final caja in find.byType(OverflowBox).evaluate()) {
          final dibujado = tester.getSize(
            find.descendant(
              of: find.byWidget(caja.widget),
              matching: find.byType(Column),
            ),
          );
          final hueco = caja.size!.height - dibujado.height;
          // Sin espacio, o el de separación de títulos y capítulos.
          expect(
            [0, 12, 56].any((e) => (hueco - e).abs() < 0.1),
            isTrue,
            reason: 'hueco de $hueco',
          );
          comparadas++;
        }
        if (s.offset >= s.position.maxScrollExtent) break;
        s.jumpTo((s.offset + 500).clamp(0, s.position.maxScrollExtent));
        await tester.pump();
      }
      expect(comparadas, greaterThan(20));
    }
  });

  testWidgets('cambiar de modo conserva el sitio en ambos sentidos', (
    tester,
  ) async {
    final prefs = await abrirLector(tester, capitulos: _capitulos);
    tester.widget<PageView>(find.byType(PageView)).controller!.jumpToPage(12);
    await esperar(tester);
    final primera = palabras(tester).first;

    prefs.cambiarModo(ModoLectura.scroll);
    await esperar(tester);
    expect(find.byType(PageView), findsNothing);
    expect(paginaDelPie(tester), 13);
    expect(palabras(tester), contains(primera));

    prefs.cambiarModo(ModoLectura.paginas);
    await esperar(tester);
    expect(paginaDelPie(tester), 13);
    expect(palabras(tester).first, primera);
  });

  testWidgets('arrastrar avanza de forma continua y cambiar la letra no '
      'mueve el sitio', (tester) async {
    final prefs = await abrirLector(tester, capitulos: _capitulos);
    prefs.cambiarModo(ModoLectura.scroll);
    await esperar(tester);
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await esperar(tester);
    expect(_scroll(tester).offset, inInclusiveRange(200, 320));

    _scroll(tester).jumpTo(5000);
    await esperar(tester);
    final antes = _scroll(tester).offset;
    for (final t in [26.0, 12.0, 21.0, 17.0]) {
      prefs.cambiarTamano(t);
      await esperar(tester);
    }
    expect(_scroll(tester).offset, closeTo(antes, 40));
  });

  testWidgets('al llegar al final cuenta la última página y se puede volver', (
    tester,
  ) async {
    final prefs = await abrirLector(tester, capitulos: _capitulos);
    prefs.cambiarModo(ModoLectura.scroll);
    await esperar(tester);
    final s = _scroll(tester);
    s.jumpTo(s.position.maxScrollExtent);
    await esperar(tester);
    expect(paginaDelPie(tester), _total(tester));

    await _mostrarBarras(tester);
    await tester.tap(find.byIcon(Icons.chevron_left));
    await esperar(tester);
    expect(s.offset, lessThan(s.position.maxScrollExtent - 1));
    expect(paginaDelPie(tester), lessThan(_total(tester)));
  });

  testWidgets('el índice salta al capítulo', (tester) async {
    final prefs = await abrirLector(tester, capitulos: _capitulos);
    prefs.cambiarModo(ModoLectura.scroll);
    await esperar(tester);
    await _mostrarBarras(tester);
    await tester.tap(find.byTooltip('Índice'));
    await esperar(tester);
    await tester.tap(find.text('Capítulo 3'));
    await esperar(tester);
    final titulo = tester.getTopLeft(find.text('Título 3'));
    expect(titulo.dy, closeTo(20, 1));
  });

  test('altura y posición son inversas', () async {
    const config = ConfigPaginado(
      area: Size(300, 500),
      estiloTexto: TextStyle(fontSize: 16, height: 1.6),
      estiloTitulo: TextStyle(fontSize: 20, height: 1.4),
    );
    final r = (await paginarEpub(_capitulos, config))!;
    final mapa = MapaScroll(r, config);
    for (var i = 0; i < r.paginas.length; i++) {
      expect(mapa.alturaDe(r.paginas[i].inicio), mapa.inicios[i]);
      expect(mapa.paginaEn(mapa.inicios[i]), i);
      expect(
        mapa.posicionEn(mapa.inicios[i]).compareTo(r.paginas[i].inicio),
        0,
      );
    }
    for (var y = 0.0; y < mapa.altoTotal; y += 37) {
      // Una imagen o un hueco entre capítulos vuelve a su comienzo.
      final vuelta = mapa.alturaDe(mapa.posicionEn(y));
      expect(vuelta, lessThanOrEqualTo(y + 13));
      expect(vuelta, greaterThan(y - 320));
    }
  });
}
