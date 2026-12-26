import 'package:ConejoLector/Bloc/Books/Books_bloc.dart';
import 'package:ConejoLector/Bloc/Books/Books_event.dart';
import 'package:ConejoLector/Bloc/Carpetas/CarpetasCubit.dart';
import 'package:ConejoLector/Domain/Repositories/BookRepository.dart';
import 'package:ConejoLector/Domain/Services/CarpetasService.dart';
import 'package:ConejoLector/Feature/Carpetas/CarpetasPage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Abre la pantalla de carpetas. Al volver, re-escanea si cambiaron (o si
/// [escanearSiHayCarpetas] y ya hay alguna, p. ej. desde el estado vacío).
Future<void> abrirCarpetas(
  BuildContext context, {
  bool escanearSiHayCarpetas = false,
}) async {
  final bloc = context.read<BooksBloc>();
  final cubit = CarpetasCubit(
    carpetas: context.read<CarpetasService>(),
    repository: context.read<BookRepository>(),
  )..cargar();

  await Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) =>
          BlocProvider.value(value: cubit, child: const CarpetasPage()),
    ),
  );

  final estado = cubit.state;
  await cubit.close();
  if (estado.cambiaron ||
      (escanearSiHayCarpetas && estado.carpetas.isNotEmpty)) {
    bloc.add(const ScanBooks());
  }
}
