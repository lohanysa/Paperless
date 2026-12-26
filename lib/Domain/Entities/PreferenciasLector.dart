import 'package:equatable/equatable.dart';

/// Colores de la página del lector.
enum TemaLectura { claro, sepia, noche }

/// Tipografías disponibles para leer.
enum FuenteLectura { literata, merriweather, atkinson, sistema }

/// Cómo se avanza por el libro: página a página o con scroll continuo.
enum ModoLectura { paginas, scroll }

/// Apariencia del lector EPUB. Vale para todos los libros.
class PreferenciasLector extends Equatable {
  static const tamanoMinimo = 12.0;
  static const tamanoMaximo = 26.0;

  final double tamano;
  final FuenteLectura fuente;
  final TemaLectura tema;
  final ModoLectura modo;

  const PreferenciasLector({
    this.tamano = 17,
    this.fuente = FuenteLectura.sistema,
    this.tema = TemaLectura.noche,
    this.modo = ModoLectura.paginas,
  });

  PreferenciasLector copyWith({
    double? tamano,
    FuenteLectura? fuente,
    TemaLectura? tema,
    ModoLectura? modo,
  }) => PreferenciasLector(
    tamano: tamano ?? this.tamano,
    fuente: fuente ?? this.fuente,
    tema: tema ?? this.tema,
    modo: modo ?? this.modo,
  );

  @override
  List<Object?> get props => [tamano, fuente, tema, modo];
}
