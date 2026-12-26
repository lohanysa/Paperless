import 'package:ConejoLector/Bloc/Lector/PreferenciasLectorCubit.dart';
import 'package:ConejoLector/Domain/Entities/PreferenciasLector.dart';
import 'package:ConejoLector/Feature/Tema/TemaLector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Abre los controles de apariencia sin oscurecer la página, para ver el
/// resultado de cada cambio al momento.
Future<void> mostrarPanelApariencia(BuildContext context) {
  final cubit = context.read<PreferenciasLectorCubit>();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    // El color lo pone el panel: el de la hoja queda fijo al abrirla y no
    // seguiría al cambio de tema.
    backgroundColor: Colors.transparent,
    barrierColor: Colors.transparent,
    elevation: 0,
    builder: (_) =>
        BlocProvider.value(value: cubit, child: const PanelApariencia()),
  );
}

class PanelApariencia extends StatelessWidget {
  const PanelApariencia({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PreferenciasLectorCubit>();
    final prefs = context.watch<PreferenciasLectorCubit>().state;
    final tema = TemaLector.de(prefs.tema);
    final etiqueta = TextStyle(color: tema.secundario);

    return Theme(
      data: tema.controles,
      child: Material(
        color: tema.superficie,
        elevation: 12,
        shadowColor: Colors.black,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Apariencia',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: tema.titulo,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: prefs == const PreferenciasLector()
                          ? null
                          : cubit.restablecer,
                      child: const Text('Restablecer'),
                    ),
                  ],
                ),
                Text('Tema', style: etiqueta),
                const SizedBox(height: 8),
                Row(
                  spacing: 8,
                  children: [
                    for (final t in TemaLectura.values)
                      Expanded(
                        child: _Opcion(
                          texto: TemaLector.de(t).nombre,
                          elegida: t == prefs.tema,
                          fondo: TemaLector.de(t).fondo,
                          color: TemaLector.de(t).texto,
                          onTap: () => cubit.cambiarTema(t),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Text('Desplazamiento', style: etiqueta),
                const SizedBox(height: 8),
                Row(
                  spacing: 8,
                  children: [
                    for (final (modo, nombre) in const [
                      (ModoLectura.paginas, 'Por páginas'),
                      (ModoLectura.scroll, 'Scroll'),
                    ])
                      Expanded(
                        child: _Opcion(
                          texto: nombre,
                          elegida: modo == prefs.modo,
                          fondo: tema.fondo,
                          color: tema.texto,
                          onTap: () => cubit.cambiarModo(modo),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Text('Tamaño', style: etiqueta),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.text_decrease),
                      tooltip: 'Disminuir letra',
                      color: tema.titulo,
                      onPressed: prefs.tamano > PreferenciasLector.tamanoMinimo
                          ? () => cubit.cambiarTamano(prefs.tamano - 1)
                          : null,
                    ),
                    Expanded(
                      child: Slider(
                        value: prefs.tamano,
                        min: PreferenciasLector.tamanoMinimo,
                        max: PreferenciasLector.tamanoMaximo,
                        divisions:
                            (PreferenciasLector.tamanoMaximo -
                                    PreferenciasLector.tamanoMinimo)
                                .round(),
                        semanticFormatterCallback: (v) =>
                            'Tamaño de letra ${v.round()}',
                        onChanged: cubit.cambiarTamano,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.text_increase),
                      tooltip: 'Aumentar letra',
                      color: tema.titulo,
                      onPressed: prefs.tamano < PreferenciasLector.tamanoMaximo
                          ? () => cubit.cambiarTamano(prefs.tamano + 1)
                          : null,
                    ),
                    Text(
                      '${prefs.tamano.round()}',
                      style: TextStyle(color: tema.titulo),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text('Letra', style: etiqueta),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final f in FuenteLectura.values)
                      _Opcion(
                        texto: f.nombre,
                        familia: f.familia,
                        elegida: f == prefs.fuente,
                        fondo: tema.fondo,
                        color: tema.texto,
                        onTap: () => cubit.cambiarFuente(f),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Botón de opción única que se muestra con su propio color o tipografía.
class _Opcion extends StatelessWidget {
  final String texto;
  final String? familia;
  final bool elegida;
  final Color fondo;
  final Color color;
  final VoidCallback onTap;

  const _Opcion({
    required this.texto,
    this.familia,
    required this.elegida,
    required this.fondo,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: elegida,
      inMutuallyExclusiveGroup: true,
      child: Material(
        color: fondo,
        shape: RoundedRectangleBorder(
          side: BorderSide(
            color: elegida ? esquema.primary : esquema.outline,
            width: elegida ? 3 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Text(
              texto,
              textAlign: TextAlign.center,
              style: TextStyle(color: color, fontFamily: familia, fontSize: 15),
            ),
          ),
        ),
      ),
    );
  }
}
