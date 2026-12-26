import 'dart:io';

import 'package:ConejoLector/Bloc/Books/Books_bloc.dart';
import 'package:ConejoLector/Bloc/Books/Books_event.dart';
import 'package:ConejoLector/Bloc/Lector/PreferenciasLectorCubit.dart';
import 'package:ConejoLector/Data/Extractores/AlmacenPortadas.dart';
import 'package:ConejoLector/Data/Models/Metadata.dart';
import 'package:ConejoLector/Data/Repositories/BookRepositoryImpl.dart';
import 'package:ConejoLector/Data/Repositories/ContenidoRepositoryImpl.dart';
import 'package:ConejoLector/Data/Repositories/PreferenciasLectorRepositoryImpl.dart';
import 'package:ConejoLector/Data/Services/CarpetasServiceImpl.dart';
import 'package:ConejoLector/Domain/Entities/PreferenciasLector.dart';
import 'package:ConejoLector/Domain/Repositories/BookRepository.dart';
import 'package:ConejoLector/Domain/Repositories/ContenidoRepository.dart';
import 'package:ConejoLector/Domain/Repositories/PreferenciasLectorRepository.dart';
import 'package:ConejoLector/Domain/Services/CarpetasService.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:isar_community/isar.dart';
import 'package:path_provider/path_provider.dart';

import 'Feature/Home.dart';
import 'Feature/Tema/TemaApp.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final documentos = await getApplicationDocumentsDirectory();

  final isar =
      Isar.getInstance() ??
      await Isar.open([MetadataSchema], directory: documentos.path);

  final sep = Platform.pathSeparator;
  // Las miniaturas viven como archivos en el almacenamiento privado de la
  // app (no se exponen en la galería ni se borran al limpiar la caché).
  final soporte = await getApplicationSupportDirectory();
  // Copias de trabajo de los libros de carpetas SAF: el sistema puede
  // vaciar la caché cuando quiera, y está bien.
  final cache = await getTemporaryDirectory();

  final repository = BookRepositoryImpl(
    isar: isar,
    portadas: AlmacenPortadas('${soporte.path}${sep}portadas'),
    directorioTemporal: '${cache.path}${sep}escaneo',
  );
  // Una sola vez: pasa las portadas antiguas (bytes en Isar) a archivos.
  await repository.migrarPortadasAntiguas();

  // Se cargan antes de abrir ningún libro: así se pagina una sola vez, con
  // la letra elegida.
  const preferencias = PreferenciasLectorRepositoryImpl();
  final preferenciasIniciales = await preferencias.cargar();

  LicenseRegistry.addLicense(() async* {
    for (final f in ['Literata', 'Merriweather', 'AtkinsonHyperlegible']) {
      yield LicenseEntryWithLineBreaks([
        f,
      ], await rootBundle.loadString('lib/Assets/fuentes/OFL-$f.txt'));
    }
  });

  runApp(
    MyApp(
      repository: repository,
      preferencias: preferencias,
      preferenciasIniciales: preferenciasIniciales,
      contenido: ContenidoRepositoryImpl(
        directorioCache: '${cache.path}${sep}lectura',
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  final BookRepository repository;
  final ContenidoRepository contenido;

  final PreferenciasLectorRepository preferencias;
  final PreferenciasLector preferenciasIniciales;

  const MyApp({
    super.key,
    required this.repository,
    required this.contenido,
    required this.preferencias,
    required this.preferenciasIniciales,
  });

  @override
  Widget build(BuildContext context) {
    // Composition root: el ÚNICO lugar que conoce las implementaciones
    // concretas (Isar, canal SAF...). El resto de la app solo ve las
    // abstracciones de Domain.
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<BookRepository>.value(value: repository),
        RepositoryProvider<ContenidoRepository>.value(value: contenido),
        RepositoryProvider<CarpetasService>(
          create: (_) => const CarpetasServiceImpl(),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) => BooksBloc(
              repository: context.read<BookRepository>(),
              carpetas: context.read<CarpetasService>(),
            )..add(const CheckInitialStatus()),
          ),
          BlocProvider(
            create: (_) => PreferenciasLectorCubit(
              repository: preferencias,
              inicial: preferenciasIniciales,
            ),
          ),
        ],
        child: MaterialApp(
          theme: TemaApp.oscuro,
          home: const Home(),
        ),
      ),
    );
  }
}
