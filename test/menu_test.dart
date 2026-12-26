import 'package:ConejoLector/Bloc/Books/Books_bloc.dart';
import 'package:ConejoLector/Bloc/Books/Books_event.dart';
import 'package:ConejoLector/Data/Mappers/BookMapper.dart';
import 'package:ConejoLector/Domain/Entities/Book.dart';
import 'package:ConejoLector/Domain/Entities/SeccionBiblioteca.dart';
import 'package:ConejoLector/Domain/Repositories/BookRepository.dart';
import 'package:ConejoLector/Feature/Home.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'books_bloc_test.dart' show FakeBookRepository, crearBloc;

Book libro(
  int id,
  String nombre, {
  String autor = 'Ana Ruiz',
  TipoArchivo tipo = TipoArchivo.pdf,
  EstadoLectura estado = EstadoLectura.noLeido,
  DateTime? visto,
  bool favorito = false,
  String? coleccion,
}) => Book(
  id: id,
  ruta: '/libros/$id',
  nombre: nombre,
  autor: autor,
  tipo: tipo,
  estado: estado,
  ultimaVisto: visto,
  favorito: favorito,
  coleccion: coleccion,
);

final libros = [
  libro(
    1,
    'Zorro',
    estado: EstadoLectura.leyendo,
    visto: DateTime(2026, 1, 1),
    coleccion: 'Cuentos',
  ),
  libro(
    2,
    'Alba',
    autor: 'ana ruiz ',
    tipo: TipoArchivo.epub,
    estado: EstadoLectura.leyendo,
    visto: DateTime(2026, 2, 1),
  ),
  libro(3, 'Mar', autor: 'Beto', estado: EstadoLectura.completado),
  libro(4, 'Luna', autor: '', favorito: true),
];

List<String> nombres(List<Book> l) => [for (final b in l) b.nombre];

Future<FakeBookRepository> abrirApp(WidgetTester tester) async {
  final repo = FakeBookRepository(libros: libros);
  final bloc = crearBloc(repo: repo)..add(const CheckInitialStatus());
  addTearDown(bloc.close);
  await tester.pumpWidget(
    RepositoryProvider<BookRepository>.value(
      value: repo,
      child: BlocProvider<BooksBloc>.value(
        value: bloc,
        child: const MaterialApp(home: Home()),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return repo;
}

Future<void> abrirOpcion(WidgetTester tester, String titulo) async {
  tester.state<ScaffoldState>(find.byType(Scaffold).first).openDrawer();
  await tester.pumpAndSettle();
  final opcion = find.widgetWithText(ListTile, titulo);
  await tester.ensureVisible(opcion);
  await tester.tap(opcion);
  await tester.pumpAndSettle();
}

void main() {
  group('SeccionBiblioteca', () {
    test('continuar leyendo: solo empezados, el más reciente primero', () {
      expect(nombres(SeccionBiblioteca.continuarLeyendo.filtrar(libros)), [
        'Alba',
        'Zorro',
      ]);
    });

    test('finalizados y favoritos', () {
      expect(nombres(SeccionBiblioteca.finalizados.filtrar(libros)), ['Mar']);
      expect(nombres(SeccionBiblioteca.favoritos.filtrar(libros)), ['Luna']);
    });

    test('autores une variantes de mayúsculas y espacios', () {
      final grupos = SeccionBiblioteca.autores.agrupar(libros);
      expect(grupos.keys, ['ana ruiz', 'Autor desconocido', 'Beto']);
      expect(nombres(grupos['ana ruiz']!), ['Alba', 'Zorro']);
    });

    test('colecciones y formato', () {
      final colecciones = SeccionBiblioteca.colecciones.agrupar(libros);
      expect(colecciones.keys, ['Cuentos', 'Sin colección']);
      final formatos = SeccionBiblioteca.formato.agrupar(libros);
      expect(formatos.keys, ['EPUB', 'PDF']);
      expect(formatos['PDF'], hasLength(3));
    });
  });

  test('el favorito se conserva al pasar por el modelo de la BD', () {
    expect(libros[3].aModelo().aEntidad().favorito, isTrue);
    expect((libros[0].aModelo()..favorito = null).aEntidad().favorito, isFalse);
  });

  testWidgets('el menú muestra las opciones en orden y Ajustes tras la línea', (
    tester,
  ) async {
    await abrirApp(tester);
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();

    final titulos = tester
        .widgetList<ListTile>(
          find.descendant(
            of: find.byType(Drawer),
            matching: find.byType(ListTile),
          ),
        )
        .map((t) => (t.title! as Text).data);
    expect(titulos, [
      'Continuar leyendo',
      'Finalizados',
      'Autores',
      'Colecciones',
      'Favoritos',
      'Formato',
      'Ajustes',
    ]);

    // Una sola línea, entre Formato y Ajustes (el encabezado no usa Divider).
    final linea = tester.getCenter(find.byType(Divider)).dy;
    expect(linea, greaterThan(tester.getCenter(find.text('Formato')).dy));
    expect(linea, lessThan(tester.getCenter(find.text('Ajustes')).dy));
  });

  testWidgets('Autores abre el grupo y sus libros', (tester) async {
    await abrirApp(tester);
    await abrirOpcion(tester, 'Autores');
    expect(find.text('2 libros'), findsOneWidget);

    await tester.tap(find.text('Beto'));
    await tester.pumpAndSettle();
    expect(find.text('Mar'), findsOneWidget);
    expect(find.text('Zorro'), findsNothing);
  });

  testWidgets('el corazón del detalle guarda el favorito', (tester) async {
    final repo = await abrirApp(tester);
    await abrirOpcion(tester, 'Finalizados');
    await tester.tap(find.text('Mar'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Agregar a favoritos'));
    await tester.pumpAndSettle();
    expect(repo.favoritos, [(3, true)]);
    expect(find.byTooltip('Quitar de favoritos'), findsOneWidget);
  });

  testWidgets('Ajustes da acceso a las carpetas', (tester) async {
    await abrirApp(tester);
    await abrirOpcion(tester, 'Ajustes');
    expect(find.text('Carpetas de la biblioteca'), findsOneWidget);
  });
}
