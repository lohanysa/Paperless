import 'dart:async';
import 'dart:io';

import 'dart:isolate';
import 'package:ConejoLector/Models/Metadata.dart';
import 'package:ConejoLector/Core/Metadatos/EpubExtractor.dart';
import 'package:ConejoLector/Core/Metadatos/PdfExtractor.dart';




class GlobalExtractor {
  final List<String> extensiones;
  final int maxConcurrencia;

  GlobalExtractor({
    this.extensiones = const ['pdf', 'epub'],
    this.maxConcurrencia = 4,
  });

  /// Escanea [raiz] y va emitiendo Metadata a medida que cada
  /// archivo termina de procesarse (no en orden de aparición).
  Stream<Metadata> escanear(Directory raiz) async* {
    final controller = StreamController<Metadata>();
    var activos = 0;
    var terminadoScan = false;
    final pendientes = <Future<void>>[];

    void lanzar(String ruta, DateTime modificado) {
      activos++;
      final fut = Isolate.run(
        () => _extraerEnIsolate(_ExtraccionArgs(ruta, modificado)),
      ).then((metadata) {
        if (metadata != null) controller.add(metadata);
      }).catchError((e) {
        // log si quieres
      }).whenComplete(() {
        activos--;
      });
      pendientes.add(fut);
    }

    () async {
      await for (final entrada in _recorrer(raiz)) {
        // si ya hay 4 corriendo, espera a que alguno libere cupo
        while (activos >= maxConcurrencia) {
          await Future.delayed(const Duration(milliseconds: 30));
        }
        lanzar(entrada.path, (await entrada.stat()).modified);
      }
      terminadoScan = true;
      await Future.wait(pendientes);
      await controller.close();
    }();

    yield* controller.stream;
  }

  /// Solo recorre directorios y emite archivos válidos, SIN extraer nada.
  Stream<File> _recorrer(Directory dir) async* {
    if (dir.path.split(Platform.pathSeparator).last == 'Android') return;

    List<FileSystemEntity> entidades;
    try {
      entidades = await dir.list(recursive: false, followLinks: false).toList();
    } catch (e) {
      return;
    }

    for (final entidad in entidades) {
      if (entidad is Directory) {
        yield* _recorrer(entidad);
      } else if (entidad is File) {
        final ext = entidad.path.split('.').last.toLowerCase();
        if (!extensiones.contains(ext)) continue;
        yield entidad;
      }
    }
  }
}


// _extraer_dispatch.dart (o al final del mismo archivo, pero FUERA de la clase)


/// Argumentos que se envían al isolate (deben ser serializables).
class _ExtraccionArgs {
  final String ruta;
  final DateTime modificado;
  const _ExtraccionArgs(this.ruta, this.modificado);
}

/// Esta función corre DENTRO del isolate. Debe ser top-level o static.
Future<Metadata?> _extraerEnIsolate(_ExtraccionArgs args) async {
  final ext = args.ruta.split('.').last.toLowerCase();
  final archivo = File(args.ruta);

  try {
    switch (ext) {
      case 'pdf':
        return await PdfExtractor.extraer(archivo, args.modificado);
      case 'epub':
        return await EpubExtractor.extraer(archivo, args.modificado);
      default:
        return null;
    }
  } catch (e) {
    // opcional: podrías devolver un Metadata con error marcado
    return null;
  }
}