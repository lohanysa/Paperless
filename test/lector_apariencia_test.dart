import 'package:ConejoLector/Bloc/Lector/PreferenciasLectorCubit.dart';
import 'package:ConejoLector/Bloc/Lector/ProgresoLecturaCubit.dart';
import 'package:ConejoLector/Data/Repositories/PreferenciasLectorRepositoryImpl.dart';
import 'package:ConejoLector/Domain/Entities/Book.dart';
import 'package:ConejoLector/Domain/Entities/Capitulo.dart';
import 'package:ConejoLector/Domain/Entities/PreferenciasLector.dart';
import 'package:ConejoLector/Domain/Repositories/ContenidoRepository.dart';
import 'package:ConejoLector/Feature/Reader/EpubReader.dart';
import 'package:ConejoLector/Feature/Reader/PanelApariencia.dart';
import 'package:ConejoLector/Feature/Tema/TemaApp.dart';
import 'package:ConejoLector/Feature/Tema/TemaLector.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'books_bloc_test.dart' show FakeBookRepository;

class _Contenido implements ContenidoRepository {
  final List<Capitulo>? capitulos;

  const _Contenido(this.capitulos);

  @override
  Future<String> archivoParaLeer(Book libro) async => libro.ruta;

  @override
  Future<List<Capitulo>> capitulosEpub(Book libro) async =>
      capitulos ??
      [
        Capitulo(
          titulo: 'Uno',
          bloques: [
            for (var i = 0; i < 300; i++)
              BloqueTexto(
                [for (var j = 0; j < 40; j++) 'palabra${i}x$j'].join(' '),
              ),
          ],
        ),
      ];
}

const _libro = Book(
  id: 1,
  ruta: '/libros/1',
  nombre: 'Libro',
  tipo: TipoArchivo.epub,
);

Future<void> esperar(WidgetTester tester) async {
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<PreferenciasLectorCubit> abrirLector(
  WidgetTester tester, {
  List<Capitulo>? capitulos,
}) async {
  tester.view.physicalSize = const Size(400, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final prefs = PreferenciasLectorCubit(
    repository: const PreferenciasLectorRepositoryImpl(),
  );
  // Sin esperarlo: el reloj simulado ya no avanza al terminar la prueba.
  addTearDown(() {
    prefs.close();
  });
  await tester.pumpWidget(
    RepositoryProvider<ContenidoRepository>.value(
      value: _Contenido(capitulos),
      child: MultiBlocProvider(
        providers: [
          BlocProvider.value(value: prefs),
          BlocProvider(
            create: (_) => ProgresoLecturaCubit(
              repository: FakeBookRepository(libros: const [_libro]),
              libro: _libro,
            ),
          ),
        ],
        child: MaterialApp(
          theme: TemaApp.oscuro,
          home: const EpubReader(libro: _libro),
        ),
      ),
    ),
  );
  await esperar(tester);
  return prefs;
}

PageController _controlador(WidgetTester tester) =>
    tester.widget<PageView>(find.byType(PageView)).controller!;

/// Palabras del libro que se ven en la página, en orden.
List<String> palabras(WidgetTester tester) => [
  for (final t in tester.widgetList<Text>(find.byType(Text)))
    ...RegExp(r'palabra\d+x\d+').allMatches(t.data ?? '').map((m) => m[0]!),
];

int paginaDelPie(WidgetTester tester) => tester
    .widgetList<Text>(find.byType(Text))
    .map((t) => RegExp(r'^(\d+) / \d+$').firstMatch(t.data ?? ''))
    .nonNulls
    .map((m) => int.parse(m.group(1)!))
    .single;

double _contraste(Color a, Color b) {
  final (x, y) = (a.computeLuminance(), b.computeLuminance());
  return ((x > y ? x : y) + 0.05) / ((x > y ? y : x) + 0.05);
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('preferencias', () {
    const repo = PreferenciasLectorRepositoryImpl();

    test('sin nada guardado usa los valores por defecto', () async {
      expect(await repo.cargar(), const PreferenciasLector());
    });

    test('se conservan al volver a abrir', () async {
      final cubit = PreferenciasLectorCubit(repository: repo)
        ..cambiarTamano(21)
        ..cambiarFuente(FuenteLectura.literata)
        ..cambiarTema(TemaLectura.sepia)
        ..cambiarModo(ModoLectura.scroll);
      await cubit.close();
      expect(
        await repo.cargar(),
        const PreferenciasLector(
          tamano: 21,
          fuente: FuenteLectura.literata,
          tema: TemaLectura.sepia,
          modo: ModoLectura.scroll,
        ),
      );
    });

    test('ignora valores guardados que no son válidos', () async {
      SharedPreferences.setMockInitialValues({
        'lector.tamano': 500.0,
        'lector.fuente': 'borrada',
        'lector.tema': 'otro',
      });
      expect(
        await repo.cargar(),
        const PreferenciasLector(tamano: PreferenciasLector.tamanoMaximo),
      );
    });
  });

  test('todos los temas tienen contraste suficiente', () {
    for (final t in TemaLectura.values.map(TemaLector.de)) {
      for (final fondo in [t.fondo, t.superficie]) {
        expect(_contraste(t.texto, fondo), greaterThan(7), reason: t.nombre);
        expect(
          _contraste(t.controles.colorScheme.primary, fondo),
          greaterThan(4.5),
          reason: t.nombre,
        );
        expect(
          _contraste(t.secundario, fondo),
          greaterThan(4.5),
          reason: t.nombre,
        );
      }
    }
  });

  testWidgets('cambiar letra o tipografía no pierde el sitio', (tester) async {
    final prefs = await abrirLector(tester);
    _controlador(tester).jumpToPage(40);
    await esperar(tester);
    final primera = palabras(tester).first;

    Future<void> comprobar() async {
      await esperar(tester);
      expect(_controlador(tester).page!.round() + 1, paginaDelPie(tester));
      expect(palabras(tester), contains(primera));
    }

    for (final tamano in [18.0, 22.0, 26.0, 12.0, 19.0, 25.0, 14.0]) {
      prefs.cambiarTamano(tamano);
      await comprobar();
    }
    prefs.cambiarFuente(FuenteLectura.merriweather);
    await comprobar();

    // De vuelta a la apariencia inicial, la página es exactamente la misma.
    prefs.restablecer();
    await esperar(tester);
    expect(paginaDelPie(tester), 41);
  });

  testWidgets('cambiar de tema no vuelve a paginar', (tester) async {
    final prefs = await abrirLector(tester);
    final antes = _controlador(tester);
    for (final t in TemaLectura.values) {
      prefs.cambiarTema(t);
      await esperar(tester);
      expect(_controlador(tester), same(antes));
      expect(
        tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
        TemaLector.de(t).fondo,
      );
    }
  });

  testWidgets('el panel cambia de colores con el tema', (tester) async {
    final prefs = await abrirLector(tester);
    await tester.tapAt(tester.getCenter(find.byType(PageView)));
    await esperar(tester);
    await tester.tap(find.byTooltip('Apariencia'));
    await esperar(tester);

    for (final (nombre, tema) in [
      ('Claro', TemaLectura.claro),
      ('Sepia', TemaLectura.sepia),
      ('Noche', TemaLectura.noche),
    ]) {
      await tester.tap(find.text(nombre));
      await esperar(tester);
      expect(prefs.state.tema, tema);
      final panel = tester.widget<Material>(
        find
            .descendant(
              of: find.byType(PanelApariencia),
              matching: find.byType(Material),
            )
            .first,
      );
      expect(panel.color, TemaLector.de(tema).superficie);
    }

    await tester.tap(find.byTooltip('Aumentar letra'));
    await tester.tap(find.text('Literata'));
    await esperar(tester);
    expect(prefs.state.tamano, 18);
    expect(prefs.state.fuente, FuenteLectura.literata);

    await tester.tap(find.text('Scroll'));
    await esperar(tester);
    expect(prefs.state.modo, ModoLectura.scroll);

    await tester.tap(find.text('Restablecer'));
    await esperar(tester);
    expect(prefs.state, const PreferenciasLector());
  });

  testWidgets('el panel cabe en pantalla baja con letra grande del sistema', (
    tester,
  ) async {
    final prefs = await abrirLector(tester);
    tester.view.physicalSize = const Size(640, 320);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await esperar(tester);
    mostrarPanelApariencia(tester.element(find.byType(PageView)));
    await esperar(tester);
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text('Atkinson'));
    await esperar(tester);
    await tester.tap(find.text('Atkinson'));
    await esperar(tester);
    expect(prefs.state.fuente, FuenteLectura.atkinson);
  });

  test('las tipografías están incluidas en la app', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final manifiesto = await rootBundle.loadString('FontManifest.json');
    for (final f in FuenteLectura.values) {
      if (f.familia case final familia?) {
        expect(manifiesto, contains('"$familia"'));
        for (final peso in ['Regular', 'Bold']) {
          await rootBundle.load('lib/Assets/fuentes/$familia-$peso.ttf');
        }
        await rootBundle.loadString('lib/Assets/fuentes/OFL-$familia.txt');
      }
    }
  });
}
