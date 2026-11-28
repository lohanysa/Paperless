import 'dart:io';

import 'package:ConejoLector/Bloc/Books/Books_bloc.dart';
import 'package:ConejoLector/Bloc/Books/Books_event.dart';
import 'package:ConejoLector/Data/Extractores/AlmacenPortadas.dart';
import 'package:ConejoLector/Data/Models/Metadata.dart';
import 'package:ConejoLector/Data/Repositories/BookRepositoryImpl.dart';
import 'package:ConejoLector/Data/Repositories/ContenidoRepositoryImpl.dart';
import 'package:ConejoLector/Data/Services/CarpetasServiceImpl.dart';
import 'package:ConejoLector/Domain/Repositories/BookRepository.dart';
import 'package:ConejoLector/Domain/Repositories/ContenidoRepository.dart';
import 'package:ConejoLector/Domain/Services/CarpetasService.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';

import 'Feature/Home.dart';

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

  runApp(
    MyApp(
      repository: repository,
      contenido: ContenidoRepositoryImpl(
        directorioCache: '${cache.path}${sep}lectura',
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  final BookRepository repository;
  final ContenidoRepository contenido;

  const MyApp({super.key, required this.repository, required this.contenido});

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
      child: BlocProvider(
        create: (context) => BooksBloc(
          repository: context.read<BookRepository>(),
          carpetas: context.read<CarpetasService>(),
        )..add(const CheckInitialStatus()),
        child: MaterialApp(
          theme: ThemeData(primaryColor: const Color.fromARGB(255, 43, 78, 2)),
          home: const Home(),
        ),
      ),
    );
  }
}
