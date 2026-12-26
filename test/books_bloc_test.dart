import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:ConejoLector/Bloc/Books/Books_bloc.dart';
import 'package:ConejoLector/Bloc/Books/Books_event.dart';
import 'package:ConejoLector/Bloc/Books/Books_state.dart';
import 'package:ConejoLector/Bloc/Carpetas/CarpetasCubit.dart';
import 'package:ConejoLector/Bloc/Lector/ProgresoLecturaCubit.dart';
import 'package:ConejoLector/Data/Extractores/AlmacenPortadas.dart';
import 'package:ConejoLector/Data/Extractores/FuenteArchivos.dart';
import 'package:ConejoLector/Data/Extractores/GlobalExtractor.dart';
import 'package:ConejoLector/Data/Services/SafCanal.dart';
import 'package:ConejoLector/Domain/Entities/Book.dart';
import 'package:ConejoLector/Domain/Entities/CarpetaBiblioteca.dart';
import 'package:ConejoLector/Domain/Entities/EventoEscaneo.dart';
import 'package:ConejoLector/Domain/Repositories/BookRepository.dart';
import 'package:ConejoLector/Domain/Services/CarpetasService.dart';
import 'package:flutter_test/flutter_test.dart';

// ─── Fakes: sin Isar, sin plataforma, sin archivos ───────────────────────────

class FakeBookRepository implements BookRepository {
  final List<Book> libros;
  final List<EventoEscaneo> eventosEscaneo;
  final progresos = <(int, int, int, EstadoLectura)>[];
  final carpetasQuitadas = <String>[];
  final favoritos = <(int, bool)>[];

  /// Raíces recibidas en cada escaneo.
  final escaneos = <List<String>>[];

  FakeBookRepository({this.libros = const [], this.eventosEscaneo = const []});

  @override
  Future<int> contar() async => libros.length;

  @override
  Future<List<Book>> obtenerTodos() async => libros;

  @override
  Future<Book?> obtenerPorId(int id) async =>
      libros.where((b) => b.id == id).firstOrNull;

  @override
  Future<void> actualizarProgreso(
    int id, {
    required int ultimaPagina,
    required int totalPaginas,
    required EstadoLectura estado,
  }) async {
    progresos.add((id, ultimaPagina, totalPaginas, estado));
  }

  @override
  Future<void> cambiarFavorito(int id, {required bool favorito}) async {
    favoritos.add((id, favorito));
  }

  @override
  Future<int> quitarLibrosDeCarpeta(String carpetaId) async {
    carpetasQuitadas.add(carpetaId);
    return 2;
  }

  @override
  Stream<EventoEscaneo> escanearYPersistir(List<String> raices) {
    escaneos.add(raices);
    return Stream.fromIterable(eventosEscaneo);
  }
}

class FakeCarpetasService implements CarpetasService {
  @override
  final bool disponible;
  final List<CarpetaBiblioteca> carpetas;
  ResultadoAgregarCarpeta resultadoAgregar;
  var llamadasObtener = 0;

  /// Si no es null, `obtenerCarpetas` espera a que se complete.
  Completer<void>? bloqueo;

  FakeCarpetasService({
    this.disponible = true,
    List<CarpetaBiblioteca>? carpetas,
    this.resultadoAgregar = const CarpetaCancelada(),
  }) : carpetas = carpetas ?? [carpetaLibros];

  @override
  Future<List<CarpetaBiblioteca>> obtenerCarpetas() async {
    llamadasObtener++;
    await bloqueo?.future;
    return List.of(carpetas);
  }

  @override
  Future<ResultadoAgregarCarpeta> agregarCarpeta({String? sugerencia}) async {
    final r = resultadoAgregar;
    if (r is CarpetaAgregada) carpetas.add(r.carpeta);
    return r;
  }

  @override
  Future<List<CarpetaSistema>> carpetasDelSistema() async => const [];

  @override
  Future<ResultadoAgregarCarpeta> agregarCarpetaDelSistema(
    CarpetaSistema carpeta,
  ) => agregarCarpeta();

  @override
  Future<ResultadoAgregarCarpeta> agregarArchivos() => agregarCarpeta();

  @override
  Future<void> quitarCarpeta(String id) async =>
      carpetas.removeWhere((c) => c.id == id);
}

const carpetaLibros = CarpetaBiblioteca(
  id: 'content://ext/tree/primary%3ABooks',
  nombre: 'Books',
  descripcion: 'Memoria interna/Books',
);

const libroPdf = Book(
  id: 1,
  ruta: '/libros/a.pdf',
  nombre: 'A',
  tipo: TipoArchivo.pdf,
  totalPaginas: 10,
);

BooksBloc crearBloc({
  FakeBookRepository? repo,
  FakeCarpetasService? carpetas,
}) => BooksBloc(
  repository: repo ?? FakeBookRepository(),
  carpetas: carpetas ?? FakeCarpetasService(),
);

/// Despacha [evento] y devuelve los estados emitidos hasta que el bloc
/// queda inactivo.
Future<List<BooksState>> estadosTras(BooksBloc bloc, BooksEvent evento) async {
  final estados = <BooksState>[];
  final sub = bloc.stream.listen(estados.add);
  bloc.add(evento);
  await Future<void>.delayed(const Duration(milliseconds: 50));
  await sub.cancel();
  return estados;
}

void main() {
  group('BooksBloc', () {
    test('sin libros guardados emite Loading y Empty', () async {
      final bloc = crearBloc();
      final estados = await estadosTras(bloc, const CheckInitialStatus());
      expect(estados, [const BooksLoading(), const BooksEmpty()]);
      await bloc.close();
    });

    test('con libros guardados emite Loaded', () async {
      final bloc = crearBloc(repo: FakeBookRepository(libros: [libroPdf]));
      final estados = await estadosTras(bloc, const CheckInitialStatus());
      expect(estados.last, const BooksLoaded(books: [libroPdf]));
      await bloc.close();
    });

    test(
      'escaneo progresivo termina recargando desde el repositorio',
      () async {
        final repo = FakeBookRepository(
          libros: [libroPdf],
          eventosEscaneo: const [
            CandidatosEncontrados(
              porProcesar: 1,
              omitidos: 0,
              recorridoCompleto: true,
            ),
            LibroProcesado(libroPdf),
            EscaneoFinalizado(procesados: 1, omitidos: 0, fallidos: 0),
          ],
        );
        final bloc = crearBloc(repo: repo);
        final estados = await estadosTras(bloc, const ScanBooks());

        expect(estados.whereType<BooksScanning>(), isNotEmpty);
        expect(estados.last, const BooksLoaded(books: [libroPdf]));
        await bloc.close();
      },
    );
  });

  group('BooksBloc con carpetas (punto 19)', () {
    test('escanea SOLO las carpetas elegidas por el usuario', () async {
      final repo = FakeBookRepository(
        eventosEscaneo: const [
          EscaneoFinalizado(procesados: 0, omitidos: 0, fallidos: 0),
        ],
      );
      final bloc = crearBloc(repo: repo);
      await estadosTras(bloc, const ScanBooks());

      expect(repo.escaneos, [
        [carpetaLibros.id],
      ]);
      await bloc.close();
    });

    test('sin carpetas elegidas emite SinCarpetas y no escanea', () async {
      final repo = FakeBookRepository();
      final bloc = crearBloc(
        repo: repo,
        carpetas: FakeCarpetasService(carpetas: []),
      );
      final estados = await estadosTras(bloc, const ScanBooks());

      expect(estados, [const BooksSinCarpetas()]);
      expect(repo.escaneos, isEmpty);
      await bloc.close();
    });

    test(
      'sin carpetas pero con libros: conserva la lista con un aviso',
      () async {
        final bloc = crearBloc(
          repo: FakeBookRepository(libros: [libroPdf]),
          carpetas: FakeCarpetasService(carpetas: []),
        );
        final estados = await estadosTras(bloc, const ScanBooks());

        final ultimo = estados.last as BooksLoaded;
        expect(ultimo.books, [libroPdf]);
        expect(ultimo.aviso, isNotNull);
        await bloc.close();
      },
    );

    test('avisa de carpetas inaccesibles y archivos ilegibles', () async {
      final bloc = crearBloc(
        repo: FakeBookRepository(
          libros: [libroPdf],
          eventosEscaneo: [
            EscaneoFinalizado(
              procesados: 1,
              omitidos: 0,
              fallidos: 2,
              raicesSinAcceso: [carpetaLibros.id],
            ),
          ],
        ),
      );
      final estados = await estadosTras(bloc, const ScanBooks());

      final aviso = (estados.last as BooksLoaded).aviso!;
      expect(aviso, contains('No se pudo acceder a 1 carpeta'));
      expect(aviso, contains('2 archivo(s) no se pudieron leer'));
      await bloc.close();
    });

    test(
      'ignora un segundo ScanBooks mientras el primero sigue en curso',
      () async {
        final carpetas = FakeCarpetasService()..bloqueo = Completer<void>();
        final repo = FakeBookRepository(
          eventosEscaneo: const [
            EscaneoFinalizado(procesados: 0, omitidos: 0, fallidos: 0),
          ],
        );
        final bloc = crearBloc(repo: repo, carpetas: carpetas);

        bloc
          ..add(const ScanBooks())
          ..add(const ScanBooks());
        await Future<void>.delayed(const Duration(milliseconds: 10));
        carpetas.bloqueo!.complete();
        await Future<void>.delayed(const Duration(milliseconds: 20));

        expect(carpetas.llamadasObtener, 1);
        expect(repo.escaneos, hasLength(1));
        await bloc.close();
      },
    );

    test('las portadas generadas no cuentan como libros procesados', () async {
      final conPortada = libroPdf.copyWith(rutaPortada: '/p/a.jpg');
      final repo = FakeBookRepository(
        libros: [conPortada],
        eventosEscaneo: [
          const CandidatosEncontrados(
            porProcesar: 1,
            omitidos: 0,
            recorridoCompleto: true,
          ),
          const LibroProcesado(libroPdf),
          PortadaGenerada(conPortada),
          const EscaneoFinalizado(procesados: 1, omitidos: 0, fallidos: 0),
        ],
      );
      final bloc = crearBloc(repo: repo);
      final estados = await estadosTras(bloc, const ScanBooks());

      final escaneos = estados.whereType<BooksScanning>().toList();
      expect(escaneos.last.procesados, 1);
      expect(escaneos.last.books.single.rutaPortada, '/p/a.jpg');
      await bloc.close();
    });
  });

  group('CarpetasCubit (punto 19)', () {
    test(
      'agregar una carpeta la lista y marca que hay que re-escanear',
      () async {
        const nueva = CarpetaBiblioteca(
          id: 'content://ext/tree/primary%3ADocuments',
          nombre: 'Documents',
          descripcion: 'Memoria interna/Documents',
        );
        final cubit = CarpetasCubit(
          carpetas: FakeCarpetasService(
            resultadoAgregar: const CarpetaAgregada(nueva),
          ),
          repository: FakeBookRepository(),
        );
        await cubit.cargar();
        await cubit.agregar(sugerencia: 'Documents');

        expect(cubit.state.carpetas, [carpetaLibros, nueva]);
        expect(cubit.state.cambiaron, isTrue);
        expect(cubit.state.mensaje, contains('Documents'));
        await cubit.close();
      },
    );

    test('cancelar el selector no cambia nada', () async {
      final cubit = CarpetasCubit(
        carpetas: FakeCarpetasService(),
        repository: FakeBookRepository(),
      );
      await cubit.cargar();
      await cubit.agregar();

      expect(cubit.state.cambiaron, isFalse);
      expect(cubit.state.carpetas, [carpetaLibros]);
      await cubit.close();
    });

    test('una carpeta ya incluida en otra avisa y no se agrega', () async {
      final cubit = CarpetasCubit(
        carpetas: FakeCarpetasService(
          resultadoAgregar: const CarpetaYaIncluida(carpetaLibros),
        ),
        repository: FakeBookRepository(),
      );
      await cubit.cargar();
      await cubit.agregar();

      expect(cubit.state.cambiaron, isFalse);
      expect(cubit.state.mensaje, contains('ya está incluida'));
      await cubit.close();
    });

    test('quitar una carpeta también quita sus libros', () async {
      final repo = FakeBookRepository();
      final cubit = CarpetasCubit(
        carpetas: FakeCarpetasService(),
        repository: repo,
      );
      await cubit.cargar();
      await cubit.quitar(carpetaLibros);

      expect(cubit.state.carpetas, isEmpty);
      expect(repo.carpetasQuitadas, [carpetaLibros.id]);
      expect(cubit.state.mensaje, contains('2 libro(s)'));
      await cubit.close();
    });
  });

  group('CarpetaSaf.estaDentroDe', () {
    CarpetaSaf c(String docId) =>
        CarpetaSaf(id: docId, docId: docId, nombre: '', descripcion: '');

    test('detecta subcarpetas y la raíz del volumen', () {
      expect(
        c('primary:Books/Novelas').estaDentroDe(c('primary:Books')),
        isTrue,
      );
      expect(c('primary:Books').estaDentroDe(c('primary:Books')), isTrue);
      expect(c('primary:Books').estaDentroDe(c('primary:')), isTrue);
      expect(
        c('primary:BooksViejos').estaDentroDe(c('primary:Books')),
        isFalse,
      );
      expect(c('1234-5678:Books').estaDentroDe(c('primary:')), isFalse);
    });
  });

  group('FuenteSaf.contiene', () {
    test('un documento pertenece al árbol de su URI', () {
      const fuente = FuenteSaf();
      const arbol = 'content://ext/tree/primary%3ABooks';
      expect(
        fuente.contiene(arbol, '$arbol/document/primary%3ABooks%2Fa.pdf'),
        isTrue,
      );
      expect(
        fuente.contiene(
          arbol,
          'content://ext/tree/primary%3ABooksViejos/document/x.pdf',
        ),
        isFalse,
      );
    });
  });

  group('GlobalExtractor (puntos 12, 15 y 18)', () {
    late Directory tmp;
    setUp(() => tmp = Directory.systemTemp.createTempSync('conejo_test'));
    tearDown(() => tmp.deleteSync(recursive: true));

    Stream<EventoEscaneo> escanear(GlobalExtractor extractor) =>
        extractor.escanear(
          [tmp.path],
          directorioPortadas: '${tmp.path}/portadas',
          directorioTemporal: '${tmp.path}/temporal',
        );

    test(
      'un PDF dañado falla con un motivo claro sin detener el escaneo',
      () async {
        File('${tmp.path}/roto.pdf').writeAsStringSync('no es un pdf');
        File('${tmp.path}/nota.txt').writeAsStringSync('ignorar');

        final eventos = await escanear(const GlobalExtractor()).toList();

        final fallo = eventos.whereType<ArchivoFallido>().single;
        expect(fallo.error, 'PDF dañado o con formato no válido');
        final fin = eventos.last as EscaneoFinalizado;
        expect(fin.fallidos, 1);
        expect(fin.raicesSinAcceso, isEmpty);
      },
    );

    test('un EPUB dañado falla con un motivo claro', () async {
      File('${tmp.path}/roto.epub').writeAsStringSync('no es un zip');

      final eventos = await escanear(const GlobalExtractor()).toList();

      expect(
        eventos.whereType<ArchivoFallido>().single.error,
        'EPUB dañado o con formato no válido',
      );
    });

    test('una carpeta inaccesible se informa y no detiene el resto', () async {
      final eventos = await const GlobalExtractor()
          .escanear(
            ['${tmp.path}/no_existe'],
            directorioPortadas: '${tmp.path}/portadas',
            directorioTemporal: '${tmp.path}/temporal',
          )
          .toList();
      // FuenteLocal ignora carpetas sin permiso; una fuente que lanza
      // (como SAF con el permiso revocado) se marca como sin acceso.
      expect(eventos.last, isA<EscaneoFinalizado>());

      final conError = await GlobalExtractor(fuente: _FuenteQueFalla())
          .escanear(
            ['content://revocada'],
            directorioPortadas: '${tmp.path}/portadas',
            directorioTemporal: '${tmp.path}/temporal',
          )
          .toList();
      expect((conError.last as EscaneoFinalizado).raicesSinAcceso, [
        'content://revocada',
      ]);
    });

    test('un archivo enorme se registra sin abrirlo', () async {
      File('${tmp.path}/Gigante.PDF').writeAsBytesSync(List.filled(2048, 0));

      final eventos = await escanear(
        const GlobalExtractor(tamanoMaximoExtraccion: 1024),
      ).toList();

      final libro = eventos.whereType<LibroProcesado>().single.libro;
      expect(libro.nombre, 'Gigante');
      expect(libro.tipo, TipoArchivo.pdf);
    });

    test('cancelar la suscripción detiene el escaneo', () async {
      for (var i = 0; i < 30; i++) {
        File('${tmp.path}/libro$i.pdf').writeAsStringSync('x');
      }
      final recibidos = <EventoEscaneo>[];
      final sub = escanear(
        const GlobalExtractor(maxConcurrencia: 1),
      ).listen(recibidos.add);

      // Cancelar en cuanto llega el primer resultado.
      while (!recibidos.any((e) => e is ArchivoFallido)) {
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
      await sub.cancel();
      await Future<void>.delayed(const Duration(milliseconds: 300));

      expect(recibidos.whereType<ArchivoFallido>().length, lessThan(30));
      expect(recibidos.whereType<EscaneoFinalizado>(), isEmpty);
    });
  });

  group('AlmacenPortadas (punto 11)', () {
    test('ruta estable por libro, guardar y borrar', () async {
      final tmp = Directory.systemTemp.createTempSync('conejo_portadas');
      final almacen = AlmacenPortadas(tmp.path);

      expect(
        almacen.rutaPara('/a/libro.pdf'),
        almacen.rutaPara('/a/libro.pdf'),
      );
      expect(
        almacen.rutaPara('/a/libro.pdf'),
        isNot(almacen.rutaPara('/a/otro.pdf')),
      );

      final ruta = await almacen.guardar(
        '/a/libro.pdf',
        Uint8List.fromList([1, 2, 3]),
      );
      expect(ruta, isNotNull);
      expect(File(ruta!).readAsBytesSync(), [1, 2, 3]);

      await almacen.borrar(ruta);
      expect(File(ruta).existsSync(), isFalse);
      tmp.deleteSync(recursive: true);
    });
  });

  group('ProgresoLecturaCubit', () {
    test('guarda posición y calcula el estado', () async {
      final repo = FakeBookRepository();
      final cubit = ProgresoLecturaCubit(repository: repo, libro: libroPdf);

      cubit.actualizar(posicion: 5, total: 10);
      cubit.actualizar(posicion: 10, total: 10);
      await cubit.esperarGuardado();

      expect(repo.progresos, [
        (1, 5, 10, EstadoLectura.leyendo),
        (1, 10, 10, EstadoLectura.completado),
      ]);
      expect(cubit.state.estado, EstadoLectura.completado);
      await cubit.close();
    });
  });

  group('EstadoLectura.calcular', () {
    test('EPUB usa índice base 0', () {
      expect(
        EstadoLectura.calcular(tipo: TipoArchivo.epub, posicion: 0, total: 5),
        EstadoLectura.noLeido,
      );
      expect(
        EstadoLectura.calcular(tipo: TipoArchivo.epub, posicion: 4, total: 5),
        EstadoLectura.completado,
      );
    });

    test('PDF usa página base 1', () {
      expect(
        EstadoLectura.calcular(tipo: TipoArchivo.pdf, posicion: 1, total: 5),
        EstadoLectura.noLeido,
      );
      expect(
        EstadoLectura.calcular(tipo: TipoArchivo.pdf, posicion: 3, total: 5),
        EstadoLectura.leyendo,
      );
    });
  });
}

/// Fuente que simula una carpeta SAF con el permiso revocado.
class _FuenteQueFalla extends FuenteLocal {
  @override
  Stream<ArchivoFuente> listar(
    String raiz,
    List<String> extensiones,
    bool Function() cancelado,
  ) => Stream.error(const FileSystemException('SIN_ACCESO'));
}
