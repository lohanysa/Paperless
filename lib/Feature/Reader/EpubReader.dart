import 'dart:async';
import 'dart:typed_data';

import 'package:ConejoLector/Bloc/Lector/ProgresoLecturaCubit.dart';
import 'package:ConejoLector/Domain/Entities/Book.dart';
import 'package:ConejoLector/Domain/Entities/Capitulo.dart';
import 'package:ConejoLector/Domain/Repositories/ContenidoRepository.dart';
import 'package:ConejoLector/Feature/Reader/PaginadorEpub.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Lector de archivos EPUB paginado por pantalla.
///
/// El texto se reparte en páginas del tamaño de la pantalla con la letra
/// elegida (ver [paginarEpub]), como en cualquier lector de libros: el total
/// de páginas depende del tamaño de letra y de la pantalla.
///
/// El contenido lo provee [ContenidoRepository] y el progreso (índice de
/// página, base 0, y total de páginas) lo gestiona [ProgresoLecturaCubit].
class EpubReader extends StatefulWidget {
  final Book libro;

  const EpubReader({super.key, required this.libro});

  @override
  State<EpubReader> createState() => _EpubReaderState();
}

class _EpubReaderState extends State<EpubReader> {
  // Márgenes de la página (además de la zona segura del sistema).
  static const _margenH = 24.0;
  static const _margenArriba = 20.0;
  static const _altoPie = 36.0;

  // ─── Carga ───────────────────────────────────────────────────────────────────
  bool _cargando = true;
  String? _error;
  List<Capitulo> _capitulos = const [];

  // ─── Paginado ────────────────────────────────────────────────────────────────
  ResultadoPaginado? _paginado;
  ConfigPaginado? _configPaginada;
  ConfigPaginado? _configPendiente;
  int _generacion = 0;
  double _avancePaginado = 0;
  Timer? _debounce;

  // ─── Estado de lectura ───────────────────────────────────────────────────────
  int _pagina = 0;

  /// Dónde está el lector, en términos estables (sobrevive al re-paginar).
  PosicionEpub? _ancla;
  PageController? _pageController;

  // ─── Apariencia ──────────────────────────────────────────────────────────────
  double _fontSize = 17;
  bool _modoOscuro = true;
  bool _barraVisible = false;

  @override
  void initState() {
    super.initState();
    _cargarEpub();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _pageController?.dispose();
    super.dispose();
  }

  Future<void> _cargarEpub() async {
    try {
      final caps = await context.read<ContenidoRepository>().capitulosEpub(
        widget.libro,
      );
      if (!mounted) return;
      setState(() {
        _capitulos = caps;
        _cargando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _cargando = false;
      });
    }
  }

  // ─── Paginado ────────────────────────────────────────────────────────────────

  Color get _colorTexto =>
      _modoOscuro ? Colors.white.withValues(alpha: 0.88) : Colors.black87;

  ConfigPaginado _config(BuildContext context, Size area) {
    final base = DefaultTextStyle.of(context).style;
    // Los colores no influyen en el corte de las páginas: se dibujan aparte.
    return ConfigPaginado(
      area: area,
      estiloTexto: base.merge(
        TextStyle(fontSize: _fontSize, height: 1.6, letterSpacing: 0.2),
      ),
      estiloTitulo: base.merge(
        TextStyle(
          fontSize: _fontSize + 4,
          fontWeight: FontWeight.bold,
          height: 1.4,
        ),
      ),
      escala: MediaQuery.textScalerOf(context),
      alineacion: TextAlign.start,
    );
  }

  /// Pide paginar con [config] si cambió (se agrupan cambios seguidos).
  void _asegurarPaginado(ConfigPaginado config) {
    if (_capitulos.isEmpty) return;
    final vigente = _configPendiente ?? _configPaginada;
    if (vigente != null && vigente.mismaQue(config)) return;
    _configPendiente = config;
    _debounce?.cancel();
    _debounce = Timer(
      _configPaginada == null
          ? Duration.zero
          : const Duration(milliseconds: 250),
      () => _paginar(config),
    );
  }

  Future<void> _paginar(ConfigPaginado config) async {
    final gen = ++_generacion;
    final resultado = await paginarEpub(
      _capitulos,
      config,
      cancelado: () => !mounted || gen != _generacion,
      alAvanzar: (a) {
        if (mounted && gen == _generacion && _paginado == null) {
          setState(() => _avancePaginado = a);
        }
      },
    );
    if (resultado == null || !mounted || gen != _generacion) return;

    final total = resultado.paginas.length;
    int destino;
    if (_ancla != null) {
      destino = resultado.paginaDe(_ancla!);
    } else {
      // Primera apertura: progreso guardado. Si el total cambió (otra letra
      // u otra pantalla), se ajusta en proporción.
      final guardada = widget.libro.ultimaPagina;
      final totalGuardado = widget.libro.totalPaginas;
      destino = (totalGuardado <= 1 || totalGuardado == total)
          ? guardada
          : (guardada / (totalGuardado - 1) * (total - 1)).round();
    }
    destino = destino.clamp(0, total - 1);

    _pageController?.dispose();
    setState(() {
      _paginado = resultado;
      _configPaginada = config;
      _configPendiente = null;
      _pagina = destino;
      _ancla = resultado.paginas[destino].inicio;
      _pageController = PageController(initialPage: destino);
    });
    _informarProgreso();
  }

  // ─── Progreso ────────────────────────────────────────────────────────────────

  void _informarProgreso() {
    final p = _paginado;
    if (p == null) return;
    context.read<ProgresoLecturaCubit>().actualizar(
      posicion: _pagina,
      total: p.paginas.length,
    );
  }

  Future<void> _alIntentarSalir(bool didPop, Object? _) async {
    if (didPop) return;
    await context.read<ProgresoLecturaCubit>().esperarGuardado();
    if (mounted) Navigator.of(context).pop();
  }

  // ─── Navegación ──────────────────────────────────────────────────────────────

  void _irAPagina(int idx, {bool animar = false}) {
    final p = _paginado;
    final c = _pageController;
    if (p == null || c == null || !c.hasClients) return;
    final destino = idx.clamp(0, p.paginas.length - 1);
    if (animar && (destino - _pagina).abs() == 1) {
      c.animateToPage(
        destino,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    } else {
      c.jumpToPage(destino);
    }
  }

  void _alCambiarPagina(int idx) {
    setState(() {
      _pagina = idx;
      _ancla = _paginado!.paginas[idx].inicio;
    });
    _informarProgreso();
  }

  /// Toque: tercio izquierdo = atrás, derecho = adelante, centro = barras.
  void _alTocar(TapUpDetails d, double ancho) {
    final x = d.localPosition.dx;
    if (_barraVisible) {
      setState(() => _barraVisible = false);
    } else if (x < ancho / 3) {
      _irAPagina(_pagina - 1, animar: true);
    } else if (x > ancho * 2 / 3) {
      _irAPagina(_pagina + 1, animar: true);
    } else {
      setState(() => _barraVisible = true);
    }
  }

  // ─── Índice ──────────────────────────────────────────────────────────────────

  void _mostrarIndice() {
    final p = _paginado;
    if (p == null) return;
    final capActual = p.capituloDe(_pagina);
    // Las continuaciones de un capítulo partido en varios archivos no son
    // entradas reales del índice.
    final entradas = [
      for (var i = 0; i < _capitulos.length; i++)
        if (!_capitulos[i].titulo.endsWith('(cont.)')) i,
    ];
    final seleccion = entradas.lastWhere(
      (i) => i <= capActual,
      orElse: () => entradas.isEmpty ? 0 : entradas.first,
    );

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _modoOscuro ? const Color(0xFF1A1A2E) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.3,
        maxChildSize: 0.9,
        expand: false,
        builder: (_, scrollCtrl) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Text(
                'Índice',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: _modoOscuro ? Colors.white : Colors.black87,
                ),
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView.builder(
                controller: scrollCtrl,
                itemCount: entradas.length,
                itemBuilder: (_, j) {
                  final i = entradas[j];
                  final actual = i == seleccion;
                  return ListTile(
                    title: Text(
                      _capitulos[i].titulo,
                      style: TextStyle(
                        fontSize: 14,
                        color: _modoOscuro ? Colors.white70 : Colors.black87,
                        fontWeight: actual
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                    trailing: Text(
                      '${p.inicioCapitulo[i] + 1}',
                      style: TextStyle(
                        fontSize: 12,
                        color: _modoOscuro ? Colors.white38 : Colors.black38,
                      ),
                    ),
                    leading: actual
                        ? Icon(
                            Icons.bookmark,
                            color: Theme.of(context).colorScheme.primary,
                            size: 18,
                          )
                        : const SizedBox(width: 18),
                    onTap: () {
                      Navigator.pop(ctx);
                      _irAPagina(p.inicioCapitulo[i]);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Apariencia ──────────────────────────────────────────────────────────────

  void _cambiarLetra(double v) => setState(() => _fontSize = v);

  void _mostrarOpciones() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: _modoOscuro ? const Color(0xFF1A1A2E) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final color = _modoOscuro ? Colors.white : Colors.black87;
          final secundario = _modoOscuro ? Colors.white70 : Colors.black54;
          return Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Apariencia',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: color,
                  ),
                ),
                const SizedBox(height: 20),
                Text('Tamaño de fuente', style: TextStyle(color: secundario)),
                Row(
                  children: [
                    IconButton(
                      icon: Icon(Icons.text_decrease, color: color),
                      onPressed: _fontSize > 12
                          ? () {
                              _cambiarLetra(_fontSize - 1);
                              setModalState(() {});
                            }
                          : null,
                    ),
                    Expanded(
                      child: Slider(
                        value: _fontSize,
                        min: 12,
                        max: 26,
                        divisions: 14,
                        label: '${_fontSize.round()}pt',
                        onChanged: (v) {
                          _cambiarLetra(v);
                          setModalState(() {});
                        },
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.text_increase, color: color),
                      onPressed: _fontSize < 26
                          ? () {
                              _cambiarLetra(_fontSize + 1);
                              setModalState(() {});
                            }
                          : null,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Modo oscuro', style: TextStyle(color: secundario)),
                    Switch(
                      value: _modoOscuro,
                      onChanged: (v) {
                        setState(() => _modoOscuro = v);
                        setModalState(() {});
                      },
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ─── Build ───────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bgColor = _modoOscuro
        ? const Color(0xFF0F0F1A)
        : const Color(0xFFFAF8F3);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: _alIntentarSalir,
      child: Scaffold(
        backgroundColor: bgColor,
        body: Stack(
          children: [
            _buildContenido(theme),
            AnimatedPositioned(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              top: _barraVisible ? 0 : -120,
              left: 0,
              right: 0,
              child: _buildAppBar(),
            ),
            AnimatedPositioned(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              bottom: _barraVisible ? 0 : -160,
              left: 0,
              right: 0,
              child: _buildBottomBar(theme),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCargando(ThemeData theme, String texto, [double? valor]) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(
            color: theme.colorScheme.primary,
            value: valor,
          ),
          const SizedBox(height: 16),
          Text(
            texto,
            style: TextStyle(color: _colorTexto.withValues(alpha: 0.6)),
          ),
        ],
      ),
    );
  }

  Widget _buildContenido(ThemeData theme) {
    if (_cargando) return _buildCargando(theme, 'Cargando libro…');
    if (_error != null) return _buildError();
    if (_capitulos.isEmpty) {
      return Center(
        child: Text(
          'No se pudo extraer el contenido del EPUB.',
          style: TextStyle(color: _colorTexto),
          textAlign: TextAlign.center,
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final pad = MediaQuery.paddingOf(context);
        final area = Size(
          constraints.maxWidth - 2 * _margenH,
          constraints.maxHeight -
              pad.top -
              _margenArriba -
              pad.bottom -
              _altoPie,
        );
        final config = _config(context, area);
        // Fuera del build: puede llamar a setState.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _asegurarPaginado(config);
        });

        final p = _paginado;
        final ctrl = _pageController;
        if (p == null || ctrl == null) {
          return _buildCargando(
            theme,
            'Paginando… ${(_avancePaginado * 100).round()}%',
            _avancePaginado > 0 ? _avancePaginado : null,
          );
        }

        // Mientras se re-pagina (otra letra), se dibuja con la config
        // anterior para que lo medido y lo dibujado coincidan.
        final dibujo = _configPaginada!;
        return Stack(
          children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapUp: (d) => _alTocar(d, constraints.maxWidth),
              child: PageView.builder(
                controller: ctrl,
                itemCount: p.paginas.length,
                onPageChanged: _alCambiarPagina,
                itemBuilder: (_, i) => Padding(
                  padding: EdgeInsets.fromLTRB(
                    _margenH,
                    pad.top + _margenArriba,
                    _margenH,
                    pad.bottom + _altoPie,
                  ),
                  child: _buildPagina(p.paginas[i], dibujo),
                ),
              ),
            ),
            // Pie: número de página.
            Positioned(
              left: 0,
              right: 0,
              bottom: pad.bottom + 10,
              child: IgnorePointer(
                child: Text(
                  '${_pagina + 1} / ${p.paginas.length}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: _colorTexto.withValues(alpha: 0.45),
                  ),
                ),
              ),
            ),
            if (_configPendiente != null)
              Positioned(
                top: pad.top + 4,
                right: 12,
                child: SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildPagina(PaginaEpub pagina, ConfigPaginado config) {
    final color = _colorTexto;
    return ClipRect(
      child: OverflowBox(
        alignment: Alignment.topCenter,
        maxHeight: double.infinity,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final f in pagina.fragmentos)
              Padding(
                padding: EdgeInsets.only(top: f.arriba, bottom: f.abajo),
                child: switch (f) {
                  FragmentoTexto(:final texto, :final esTitulo) => Text(
                    texto,
                    style: (esTitulo ? config.estiloTitulo : config.estiloTexto)
                        .copyWith(color: color),
                    textAlign: config.alineacion,
                    textScaler: config.escala,
                  ),
                  FragmentoImagen(:final bytes, :final alto) => _buildImagen(
                    bytes,
                    alto,
                  ),
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildImagen(Uint8List bytes, double alto) {
    final ancho = MediaQuery.sizeOf(context).width;
    return SizedBox(
      height: alto,
      child: GestureDetector(
        onLongPress: () => _verImagen(bytes),
        child: Image.memory(
          bytes,
          fit: BoxFit.contain,
          gaplessPlayback: true,
          cacheWidth: (ancho * MediaQuery.devicePixelRatioOf(context)).round(),
          errorBuilder: (_, _, _) => const SizedBox.shrink(),
        ),
      ),
    );
  }

  void _verImagen(Uint8List bytes) {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black,
      builder: (ctx) => GestureDetector(
        onTap: () => Navigator.pop(ctx),
        child: InteractiveViewer(
          maxScale: 5,
          child: Center(child: Image.memory(bytes, fit: BoxFit.contain)),
        ),
      ),
    );
  }

  // ─── Barras ──────────────────────────────────────────────────────────────────

  Widget _buildAppBar() {
    final overlayColor = _modoOscuro
        ? Colors.black87
        : Colors.white.withValues(alpha: 0.95);
    final color = _modoOscuro ? Colors.white : Colors.black87;
    final secundario = _modoOscuro ? Colors.white70 : Colors.black54;
    final p = _paginado;
    final capitulo = p == null || _capitulos.isEmpty
        ? null
        : _capitulos[p.capituloDe(_pagina)].titulo;

    return Container(
      decoration: BoxDecoration(
        color: overlayColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            IconButton(
              icon: Icon(Icons.arrow_back_ios_new, color: color),
              onPressed: () => Navigator.maybePop(context),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.libro.nombre,
                    style: TextStyle(
                      color: color,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (capitulo != null)
                    Text(
                      capitulo,
                      style: TextStyle(color: secundario, fontSize: 12),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
            IconButton(
              icon: Icon(Icons.format_size, color: secundario),
              tooltip: 'Apariencia',
              onPressed: _mostrarOpciones,
            ),
            IconButton(
              icon: Icon(Icons.list_alt_outlined, color: secundario),
              tooltip: 'Índice',
              onPressed: _paginado != null ? _mostrarIndice : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomBar(ThemeData theme) {
    final overlayColor = _modoOscuro
        ? Colors.black87
        : Colors.white.withValues(alpha: 0.95);
    final textColor = _modoOscuro ? Colors.white70 : Colors.black54;
    final total = _paginado?.paginas.length ?? 0;
    final progreso = total > 0 ? (_pagina + 1) / total : 0.0;

    return Container(
      decoration: BoxDecoration(
        color: overlayColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
          child: Row(
            children: [
              IconButton(
                icon: Icon(Icons.chevron_left, color: textColor, size: 28),
                onPressed: _pagina > 0 ? () => _irAPagina(_pagina - 1) : null,
              ),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (total > 1)
                      Slider(
                        value: _pagina.toDouble().clamp(0, total - 1.0),
                        min: 0,
                        max: total - 1.0,
                        onChanged: (v) => _irAPagina(v.round()),
                      ),
                    Text(
                      'Página ${_pagina + 1} de $total · '
                      '${(progreso * 100).toStringAsFixed(0)}%',
                      style: TextStyle(color: textColor, fontSize: 12),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(Icons.chevron_right, color: textColor, size: 28),
                onPressed: _pagina < total - 1
                    ? () => _irAPagina(_pagina + 1)
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildError() {
    final textColor = _colorTexto;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.broken_image_outlined,
              size: 64,
              color: textColor.withValues(alpha: 0.4),
            ),
            const SizedBox(height: 16),
            Text(
              'No se pudo abrir el EPUB',
              style: TextStyle(color: textColor, fontSize: 16),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(
                _error!,
                style: TextStyle(
                  color: textColor.withValues(alpha: 0.5),
                  fontSize: 12,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => Navigator.maybePop(context),
              icon: const Icon(Icons.arrow_back),
              label: const Text('Volver'),
            ),
          ],
        ),
      ),
    );
  }
}
