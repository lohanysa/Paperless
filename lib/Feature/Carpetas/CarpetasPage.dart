import 'package:ConejoLector/Bloc/Carpetas/CarpetasCubit.dart';
import 'package:ConejoLector/Domain/Entities/CarpetaBiblioteca.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Carpetas sugeridas de la memoria interna donde abrir el selector.
/// El valor es el nombre real de la carpeta en Android.
const _sugerencias = <(String etiqueta, String carpeta, IconData icono)>[
  ('Documentos', 'Documents', Icons.description_outlined),
  ('Libros', 'Books', Icons.menu_book_outlined),
];

IconData _iconoSistema(String nombre) => switch (nombre) {
  'Descargas' => Icons.download_outlined,
  'Telegram' => Icons.send_outlined,
  _ => Icons.chat_outlined, // WhatsApp / WhatsApp Business
};

/// Pantalla para elegir en qué carpetas se buscan los libros.
///
/// Requiere un [CarpetasCubit] en el contexto.
class CarpetasPage extends StatelessWidget {
  const CarpetasPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CarpetasCubit>();

    return Scaffold(
      appBar: AppBar(title: const Text('Carpetas de la biblioteca')),
      floatingActionButton: cubit.disponible
          ? FloatingActionButton.extended(
              onPressed: cubit.agregar,
              icon: const Icon(Icons.create_new_folder_outlined),
              label: const Text('Agregar carpeta'),
            )
          : null,
      body: BlocConsumer<CarpetasCubit, CarpetasState>(
        listenWhen: (antes, ahora) =>
            ahora.mensaje != null && antes.idMensaje != ahora.idMensaje,
        listener: (context, state) => ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(state.mensaje!))),
        builder: (context, state) {
          if (!cubit.disponible) {
            return const _Mensaje(
              icono: Icons.phone_android,
              texto: 'Elegir carpetas solo está disponible en Android.',
            );
          }
          if (state.cargando) {
            return const Center(child: CircularProgressIndicator());
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            children: [
              const _Explicacion(),
              const SizedBox(height: 16),
              if (state.sistema.isNotEmpty) ...[
                _CarpetasSistema(
                  sistema: state.sistema,
                  agregadas: {for (final c in state.carpetas) c.id},
                  onElegir: (c) => _agregarDelSistema(context, c),
                ),
                const SizedBox(height: 16),
              ],
              _Sugerencias(onElegir: (c) => cubit.agregar(sugerencia: c)),
              const SizedBox(height: 16),
              _LibrosSueltos(
                onAgregar: cubit.agregarArchivos,
                hayCarpetasSistema: state.sistema.isNotEmpty,
              ),
              const SizedBox(height: 24),
              Text(
                state.carpetas.isEmpty
                    ? 'Aún no elegiste ninguna carpeta'
                    : 'Tus carpetas (${state.carpetas.length})',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              if (state.carpetas.isEmpty)
                const _Mensaje(
                  icono: Icons.folder_off_outlined,
                  texto:
                      'Usa los accesos de arriba o "Agregar carpeta" para '
                      'elegir dónde están tus libros.',
                )
              else
                for (final carpeta in state.carpetas)
                  _TarjetaCarpeta(
                    carpeta: carpeta,
                    onQuitar: () => _confirmarQuitar(context, carpeta),
                  ),
            ],
          );
        },
      ),
    );
  }

  /// Explica el permiso antes de mandar al usuario a los ajustes.
  Future<void> _agregarDelSistema(
    BuildContext context,
    CarpetaSistema carpeta,
  ) async {
    final cubit = context.read<CarpetasCubit>();
    final continuar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Agregar ${carpeta.nombre}'),
        content: const Text(
          'Android no deja elegir esta carpeta con el selector normal. '
          'Para leerla, Conejo Lector necesita el permiso "Acceso a todos '
          'los archivos".\n\n'
          'Se abrirán los ajustes: activa el permiso y vuelve a la app. '
          'Solo se leerán las carpetas que agregues; nunca se modifica ni '
          'borra ningún archivo.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Continuar'),
          ),
        ],
      ),
    );
    if (continuar ?? false) await cubit.agregarDelSistema(carpeta);
  }

  Future<void> _confirmarQuitar(
    BuildContext context,
    CarpetaBiblioteca carpeta,
  ) async {
    final cubit = context.read<CarpetasCubit>();
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('¿Quitar "${carpeta.nombre}"?'),
        content: const Text(
          'Sus libros desaparecerán de la biblioteca junto con su progreso '
          'de lectura. Los archivos NO se borran del teléfono.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Quitar'),
          ),
        ],
      ),
    );
    if (confirmar ?? false) await cubit.quitar(carpeta);
  }
}

class _Explicacion extends StatelessWidget {
  const _Explicacion();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: theme.colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.lock_outline,
              color: theme.colorScheme.onSecondaryContainer,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Elige las carpetas donde guardas tus PDF y EPUB. '
                'Conejo Lector solo podrá leer esas carpetas (y sus '
                'subcarpetas).\n\n'
                'Puedes elegir carpetas de la memoria interna o de la '
                'tarjeta SD desde el menú ☰ del selector.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSecondaryContainer,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Sugerencias extends StatelessWidget {
  final ValueChanged<String?> onElegir;

  const _Sugerencias({required this.onElegir});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Accesos rápidos', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (etiqueta, carpeta, icono) in _sugerencias)
              ActionChip(
                avatar: Icon(icono, size: 18),
                label: Text(etiqueta),
                onPressed: () => onElegir(carpeta),
              ),
            ActionChip(
              avatar: const Icon(Icons.folder_open, size: 18),
              label: const Text('Otra carpeta…'),
              onPressed: () => onElegir(null),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Con el selector, Android 11 o superior no deja elegir "Descargas" '
          'ni la raíz del almacenamiento: para esas usa los botones de '
          'arriba.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

/// Agregar libros uno a uno con el selector de ARCHIVOS: funciona en
/// Descargas y WhatsApp sin permisos especiales (versión Google Play).
class _LibrosSueltos extends StatelessWidget {
  final VoidCallback onAgregar;
  final bool hayCarpetasSistema;

  const _LibrosSueltos({
    required this.onAgregar,
    required this.hayCarpetasSistema,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          hayCarpetasSistema
              ? 'Libros sueltos'
              : 'Libros de Descargas, WhatsApp o Telegram',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: onAgregar,
          icon: const Icon(Icons.note_add_outlined),
          label: const Text('Agregar libros…'),
        ),
        const SizedBox(height: 8),
        Text(
          'Elige uno o varios PDF/EPUB (por ejemplo en Descargas o en '
          'Android/media/com.whatsapp). Los libros nuevos que descargues '
          'después hay que agregarlos de la misma forma.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

/// Descargas, WhatsApp, Telegram: carpetas que el selector no deja elegir.
class _CarpetasSistema extends StatelessWidget {
  final List<CarpetaSistema> sistema;
  final Set<String> agregadas;
  final ValueChanged<CarpetaSistema> onElegir;

  const _CarpetasSistema({
    required this.sistema,
    required this.agregadas,
    required this.onElegir,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Descargas y apps de mensajería',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final c in sistema)
              agregadas.contains(c.ruta)
                  ? Chip(
                      avatar: const Icon(Icons.check, size: 18),
                      label: Text(c.nombre),
                    )
                  : ActionChip(
                      avatar: Icon(_iconoSistema(c.nombre), size: 18),
                      label: Text(c.nombre),
                      onPressed: () => onElegir(c),
                    ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Incluye los libros descargados con el navegador y los recibidos '
          'por WhatsApp o Telegram. Requiere "Acceso a todos los archivos".',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _TarjetaCarpeta extends StatelessWidget {
  final CarpetaBiblioteca carpeta;
  final VoidCallback onQuitar;

  const _TarjetaCarpeta({required this.carpeta, required this.onQuitar});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.folder),
        title: Text(carpeta.nombre),
        subtitle: Text(carpeta.descripcion),
        trailing: IconButton(
          tooltip: 'Quitar carpeta',
          icon: const Icon(Icons.delete_outline),
          onPressed: onQuitar,
        ),
      ),
    );
  }
}

class _Mensaje extends StatelessWidget {
  final IconData icono;
  final String texto;

  const _Mensaje({required this.icono, required this.texto});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      child: Column(
        children: [
          Icon(icono, size: 48, color: Theme.of(context).disabledColor),
          const SizedBox(height: 12),
          Text(texto, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
