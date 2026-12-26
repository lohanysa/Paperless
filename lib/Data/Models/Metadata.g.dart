// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'Metadata.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types, experimental_member_use

extension GetMetadataCollection on Isar {
  IsarCollection<Metadata> get metadatas => this.collection();
}

const MetadataSchema = CollectionSchema(
  name: r'Metadata',
  id: -437953486446359667,
  properties: {
    r'Status': PropertySchema(id: 0, name: r'Status', type: IsarType.long),
    r'autor': PropertySchema(id: 1, name: r'autor', type: IsarType.string),
    r'coleccion': PropertySchema(
      id: 2,
      name: r'coleccion',
      type: IsarType.string,
    ),
    r'creado': PropertySchema(id: 3, name: r'creado', type: IsarType.dateTime),
    r'favorito': PropertySchema(id: 4, name: r'favorito', type: IsarType.bool),
    r'modificado_archivo': PropertySchema(
      id: 5,
      name: r'modificado_archivo',
      type: IsarType.dateTime,
    ),
    r'nombre': PropertySchema(id: 6, name: r'nombre', type: IsarType.string),
    r'portada': PropertySchema(
      id: 7,
      name: r'portada',
      type: IsarType.longList,
    ),
    r'ruta_archivo': PropertySchema(
      id: 8,
      name: r'ruta_archivo',
      type: IsarType.string,
    ),
    r'ruta_portada': PropertySchema(
      id: 9,
      name: r'ruta_portada',
      type: IsarType.string,
    ),
    r'sinopsis': PropertySchema(
      id: 10,
      name: r'sinopsis',
      type: IsarType.string,
    ),
    r'tipo_archivo': PropertySchema(
      id: 11,
      name: r'tipo_archivo',
      type: IsarType.string,
    ),
    r'total_paginas': PropertySchema(
      id: 12,
      name: r'total_paginas',
      type: IsarType.long,
    ),
    r'ultima_pagina': PropertySchema(
      id: 13,
      name: r'ultima_pagina',
      type: IsarType.long,
    ),
    r'ultima_visto': PropertySchema(
      id: 14,
      name: r'ultima_visto',
      type: IsarType.dateTime,
    ),
  },

  estimateSize: _metadataEstimateSize,
  serialize: _metadataSerialize,
  deserialize: _metadataDeserialize,
  deserializeProp: _metadataDeserializeProp,
  idName: r'id',
  indexes: {
    r'ruta_archivo': IndexSchema(
      id: -5254565307879428010,
      name: r'ruta_archivo',
      unique: true,
      replace: true,
      properties: [
        IndexPropertySchema(
          name: r'ruta_archivo',
          type: IndexType.hash,
          caseSensitive: true,
        ),
      ],
    ),
  },
  links: {},
  embeddedSchemas: {},

  getId: _metadataGetId,
  getLinks: _metadataGetLinks,
  attach: _metadataAttach,
  version: '3.4.1',
);

int _metadataEstimateSize(
  Metadata object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  {
    final value = object.autor;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.coleccion;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.nombre;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.portada;
    if (value != null) {
      bytesCount += 3 + value.length * 8;
    }
  }
  {
    final value = object.ruta_archivo;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.ruta_portada;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.sinopsis;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.tipo_archivo;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  return bytesCount;
}

void _metadataSerialize(
  Metadata object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeLong(offsets[0], object.Status);
  writer.writeString(offsets[1], object.autor);
  writer.writeString(offsets[2], object.coleccion);
  writer.writeDateTime(offsets[3], object.creado);
  writer.writeBool(offsets[4], object.favorito);
  writer.writeDateTime(offsets[5], object.modificado_archivo);
  writer.writeString(offsets[6], object.nombre);
  writer.writeLongList(offsets[7], object.portada);
  writer.writeString(offsets[8], object.ruta_archivo);
  writer.writeString(offsets[9], object.ruta_portada);
  writer.writeString(offsets[10], object.sinopsis);
  writer.writeString(offsets[11], object.tipo_archivo);
  writer.writeLong(offsets[12], object.total_paginas);
  writer.writeLong(offsets[13], object.ultima_pagina);
  writer.writeDateTime(offsets[14], object.ultima_visto);
}

Metadata _metadataDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = Metadata();
  object.Status = reader.readLongOrNull(offsets[0]);
  object.autor = reader.readStringOrNull(offsets[1]);
  object.coleccion = reader.readStringOrNull(offsets[2]);
  object.creado = reader.readDateTimeOrNull(offsets[3]);
  object.favorito = reader.readBoolOrNull(offsets[4]);
  object.id = id;
  object.modificado_archivo = reader.readDateTimeOrNull(offsets[5]);
  object.nombre = reader.readStringOrNull(offsets[6]);
  object.portada = reader.readLongList(offsets[7]);
  object.ruta_archivo = reader.readStringOrNull(offsets[8]);
  object.ruta_portada = reader.readStringOrNull(offsets[9]);
  object.sinopsis = reader.readStringOrNull(offsets[10]);
  object.tipo_archivo = reader.readStringOrNull(offsets[11]);
  object.total_paginas = reader.readLongOrNull(offsets[12]);
  object.ultima_pagina = reader.readLongOrNull(offsets[13]);
  object.ultima_visto = reader.readDateTimeOrNull(offsets[14]);
  return object;
}

P _metadataDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readLongOrNull(offset)) as P;
    case 1:
      return (reader.readStringOrNull(offset)) as P;
    case 2:
      return (reader.readStringOrNull(offset)) as P;
    case 3:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 4:
      return (reader.readBoolOrNull(offset)) as P;
    case 5:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 6:
      return (reader.readStringOrNull(offset)) as P;
    case 7:
      return (reader.readLongList(offset)) as P;
    case 8:
      return (reader.readStringOrNull(offset)) as P;
    case 9:
      return (reader.readStringOrNull(offset)) as P;
    case 10:
      return (reader.readStringOrNull(offset)) as P;
    case 11:
      return (reader.readStringOrNull(offset)) as P;
    case 12:
      return (reader.readLongOrNull(offset)) as P;
    case 13:
      return (reader.readLongOrNull(offset)) as P;
    case 14:
      return (reader.readDateTimeOrNull(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _metadataGetId(Metadata object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _metadataGetLinks(Metadata object) {
  return [];
}

void _metadataAttach(IsarCollection<dynamic> col, Id id, Metadata object) {
  object.id = id;
}

extension MetadataByIndex on IsarCollection<Metadata> {
  Future<Metadata?> getByRuta_archivo(String? ruta_archivo) {
    return getByIndex(r'ruta_archivo', [ruta_archivo]);
  }

  Metadata? getByRuta_archivoSync(String? ruta_archivo) {
    return getByIndexSync(r'ruta_archivo', [ruta_archivo]);
  }

  Future<bool> deleteByRuta_archivo(String? ruta_archivo) {
    return deleteByIndex(r'ruta_archivo', [ruta_archivo]);
  }

  bool deleteByRuta_archivoSync(String? ruta_archivo) {
    return deleteByIndexSync(r'ruta_archivo', [ruta_archivo]);
  }

  Future<List<Metadata?>> getAllByRuta_archivo(
    List<String?> ruta_archivoValues,
  ) {
    final values = ruta_archivoValues.map((e) => [e]).toList();
    return getAllByIndex(r'ruta_archivo', values);
  }

  List<Metadata?> getAllByRuta_archivoSync(List<String?> ruta_archivoValues) {
    final values = ruta_archivoValues.map((e) => [e]).toList();
    return getAllByIndexSync(r'ruta_archivo', values);
  }

  Future<int> deleteAllByRuta_archivo(List<String?> ruta_archivoValues) {
    final values = ruta_archivoValues.map((e) => [e]).toList();
    return deleteAllByIndex(r'ruta_archivo', values);
  }

  int deleteAllByRuta_archivoSync(List<String?> ruta_archivoValues) {
    final values = ruta_archivoValues.map((e) => [e]).toList();
    return deleteAllByIndexSync(r'ruta_archivo', values);
  }

  Future<Id> putByRuta_archivo(Metadata object) {
    return putByIndex(r'ruta_archivo', object);
  }

  Id putByRuta_archivoSync(Metadata object, {bool saveLinks = true}) {
    return putByIndexSync(r'ruta_archivo', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByRuta_archivo(List<Metadata> objects) {
    return putAllByIndex(r'ruta_archivo', objects);
  }

  List<Id> putAllByRuta_archivoSync(
    List<Metadata> objects, {
    bool saveLinks = true,
  }) {
    return putAllByIndexSync(r'ruta_archivo', objects, saveLinks: saveLinks);
  }
}

extension MetadataQueryWhereSort on QueryBuilder<Metadata, Metadata, QWhere> {
  QueryBuilder<Metadata, Metadata, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension MetadataQueryWhere on QueryBuilder<Metadata, Metadata, QWhereClause> {
  QueryBuilder<Metadata, Metadata, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterWhereClause> idNotEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterWhereClause> idGreaterThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterWhereClause> idLessThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterWhereClause> idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.between(
          lower: lowerId,
          includeLower: includeLower,
          upper: upperId,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterWhereClause> ruta_archivoIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'ruta_archivo', value: [null]),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterWhereClause> ruta_archivoIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'ruta_archivo',
          lower: [null],
          includeLower: false,
          upper: [],
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterWhereClause> ruta_archivoEqualTo(
    String? ruta_archivo,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(
          indexName: r'ruta_archivo',
          value: [ruta_archivo],
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterWhereClause> ruta_archivoNotEqualTo(
    String? ruta_archivo,
  ) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'ruta_archivo',
                lower: [],
                upper: [ruta_archivo],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'ruta_archivo',
                lower: [ruta_archivo],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'ruta_archivo',
                lower: [ruta_archivo],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'ruta_archivo',
                lower: [],
                upper: [ruta_archivo],
                includeUpper: false,
              ),
            );
      }
    });
  }
}

extension MetadataQueryFilter
    on QueryBuilder<Metadata, Metadata, QFilterCondition> {
  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> statusIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'Status'),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> statusIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'Status'),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> statusEqualTo(
    int? value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'Status', value: value),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> statusGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'Status',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> statusLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'Status',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> statusBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'Status',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> autorIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'autor'),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> autorIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'autor'),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> autorEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'autor',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> autorGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'autor',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> autorLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'autor',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> autorBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'autor',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> autorStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'autor',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> autorEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'autor',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> autorContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'autor',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> autorMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'autor',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> autorIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'autor', value: ''),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> autorIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'autor', value: ''),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> coleccionIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'coleccion'),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> coleccionIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'coleccion'),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> coleccionEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'coleccion',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> coleccionGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'coleccion',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> coleccionLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'coleccion',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> coleccionBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'coleccion',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> coleccionStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'coleccion',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> coleccionEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'coleccion',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> coleccionContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'coleccion',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> coleccionMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'coleccion',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> coleccionIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'coleccion', value: ''),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition>
  coleccionIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'coleccion', value: ''),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> creadoIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'creado'),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> creadoIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'creado'),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> creadoEqualTo(
    DateTime? value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'creado', value: value),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> creadoGreaterThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'creado',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> creadoLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'creado',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> creadoBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'creado',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> favoritoIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'favorito'),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> favoritoIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'favorito'),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> favoritoEqualTo(
    bool? value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'favorito', value: value),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'id', value: value),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> idGreaterThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'id',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> idLessThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'id',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> idBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'id',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition>
  modificado_archivoIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'modificado_archivo'),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition>
  modificado_archivoIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'modificado_archivo'),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition>
  modificado_archivoEqualTo(DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'modificado_archivo', value: value),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition>
  modificado_archivoGreaterThan(DateTime? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'modificado_archivo',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition>
  modificado_archivoLessThan(DateTime? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'modificado_archivo',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition>
  modificado_archivoBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'modificado_archivo',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> nombreIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'nombre'),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> nombreIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'nombre'),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> nombreEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'nombre',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> nombreGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'nombre',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> nombreLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'nombre',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> nombreBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'nombre',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> nombreStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'nombre',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> nombreEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'nombre',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> nombreContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'nombre',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> nombreMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'nombre',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> nombreIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'nombre', value: ''),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> nombreIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'nombre', value: ''),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> portadaIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'portada'),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> portadaIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'portada'),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> portadaElementEqualTo(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'portada', value: value),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition>
  portadaElementGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'portada',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition>
  portadaElementLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'portada',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> portadaElementBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'portada',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> portadaLengthEqualTo(
    int length,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'portada', length, true, length, true);
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> portadaIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'portada', 0, true, 0, true);
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> portadaIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'portada', 0, false, 999999, true);
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> portadaLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'portada', 0, true, length, include);
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition>
  portadaLengthGreaterThan(int length, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'portada', length, include, 999999, true);
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> portadaLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'portada',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> ruta_archivoIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'ruta_archivo'),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition>
  ruta_archivoIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'ruta_archivo'),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> ruta_archivoEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'ruta_archivo',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition>
  ruta_archivoGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'ruta_archivo',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> ruta_archivoLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'ruta_archivo',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> ruta_archivoBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'ruta_archivo',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition>
  ruta_archivoStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'ruta_archivo',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> ruta_archivoEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'ruta_archivo',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> ruta_archivoContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'ruta_archivo',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> ruta_archivoMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'ruta_archivo',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition>
  ruta_archivoIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'ruta_archivo', value: ''),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition>
  ruta_archivoIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'ruta_archivo', value: ''),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> ruta_portadaIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'ruta_portada'),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition>
  ruta_portadaIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'ruta_portada'),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> ruta_portadaEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'ruta_portada',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition>
  ruta_portadaGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'ruta_portada',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> ruta_portadaLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'ruta_portada',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> ruta_portadaBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'ruta_portada',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition>
  ruta_portadaStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'ruta_portada',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> ruta_portadaEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'ruta_portada',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> ruta_portadaContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'ruta_portada',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> ruta_portadaMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'ruta_portada',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition>
  ruta_portadaIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'ruta_portada', value: ''),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition>
  ruta_portadaIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'ruta_portada', value: ''),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> sinopsisIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'sinopsis'),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> sinopsisIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'sinopsis'),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> sinopsisEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'sinopsis',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> sinopsisGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'sinopsis',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> sinopsisLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'sinopsis',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> sinopsisBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'sinopsis',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> sinopsisStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'sinopsis',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> sinopsisEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'sinopsis',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> sinopsisContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'sinopsis',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> sinopsisMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'sinopsis',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> sinopsisIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'sinopsis', value: ''),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> sinopsisIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'sinopsis', value: ''),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> tipo_archivoIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'tipo_archivo'),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition>
  tipo_archivoIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'tipo_archivo'),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> tipo_archivoEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'tipo_archivo',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition>
  tipo_archivoGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'tipo_archivo',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> tipo_archivoLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'tipo_archivo',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> tipo_archivoBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'tipo_archivo',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition>
  tipo_archivoStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'tipo_archivo',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> tipo_archivoEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'tipo_archivo',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> tipo_archivoContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'tipo_archivo',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> tipo_archivoMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'tipo_archivo',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition>
  tipo_archivoIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'tipo_archivo', value: ''),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition>
  tipo_archivoIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'tipo_archivo', value: ''),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition>
  total_paginasIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'total_paginas'),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition>
  total_paginasIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'total_paginas'),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> total_paginasEqualTo(
    int? value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'total_paginas', value: value),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition>
  total_paginasGreaterThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'total_paginas',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> total_paginasLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'total_paginas',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> total_paginasBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'total_paginas',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition>
  ultima_paginaIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'ultima_pagina'),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition>
  ultima_paginaIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'ultima_pagina'),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> ultima_paginaEqualTo(
    int? value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'ultima_pagina', value: value),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition>
  ultima_paginaGreaterThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'ultima_pagina',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> ultima_paginaLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'ultima_pagina',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> ultima_paginaBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'ultima_pagina',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> ultima_vistoIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'ultima_visto'),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition>
  ultima_vistoIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'ultima_visto'),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> ultima_vistoEqualTo(
    DateTime? value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'ultima_visto', value: value),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition>
  ultima_vistoGreaterThan(DateTime? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'ultima_visto',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> ultima_vistoLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'ultima_visto',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterFilterCondition> ultima_vistoBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'ultima_visto',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension MetadataQueryObject
    on QueryBuilder<Metadata, Metadata, QFilterCondition> {}

extension MetadataQueryLinks
    on QueryBuilder<Metadata, Metadata, QFilterCondition> {}

extension MetadataQuerySortBy on QueryBuilder<Metadata, Metadata, QSortBy> {
  QueryBuilder<Metadata, Metadata, QAfterSortBy> sortByStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'Status', Sort.asc);
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterSortBy> sortByStatusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'Status', Sort.desc);
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterSortBy> sortByAutor() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'autor', Sort.asc);
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterSortBy> sortByAutorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'autor', Sort.desc);
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterSortBy> sortByColeccion() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'coleccion', Sort.asc);
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterSortBy> sortByColeccionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'coleccion', Sort.desc);
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterSortBy> sortByCreado() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'creado', Sort.asc);
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterSortBy> sortByCreadoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'creado', Sort.desc);
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterSortBy> sortByFavorito() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'favorito', Sort.asc);
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterSortBy> sortByFavoritoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'favorito', Sort.desc);
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterSortBy> sortByModificado_archivo() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'modificado_archivo', Sort.asc);
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterSortBy>
  sortByModificado_archivoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'modificado_archivo', Sort.desc);
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterSortBy> sortByNombre() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'nombre', Sort.asc);
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterSortBy> sortByNombreDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'nombre', Sort.desc);
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterSortBy> sortByRuta_archivo() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ruta_archivo', Sort.asc);
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterSortBy> sortByRuta_archivoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ruta_archivo', Sort.desc);
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterSortBy> sortByRuta_portada() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ruta_portada', Sort.asc);
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterSortBy> sortByRuta_portadaDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ruta_portada', Sort.desc);
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterSortBy> sortBySinopsis() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sinopsis', Sort.asc);
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterSortBy> sortBySinopsisDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sinopsis', Sort.desc);
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterSortBy> sortByTipo_archivo() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tipo_archivo', Sort.asc);
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterSortBy> sortByTipo_archivoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tipo_archivo', Sort.desc);
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterSortBy> sortByTotal_paginas() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'total_paginas', Sort.asc);
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterSortBy> sortByTotal_paginasDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'total_paginas', Sort.desc);
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterSortBy> sortByUltima_pagina() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ultima_pagina', Sort.asc);
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterSortBy> sortByUltima_paginaDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ultima_pagina', Sort.desc);
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterSortBy> sortByUltima_visto() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ultima_visto', Sort.asc);
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterSortBy> sortByUltima_vistoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ultima_visto', Sort.desc);
    });
  }
}

extension MetadataQuerySortThenBy
    on QueryBuilder<Metadata, Metadata, QSortThenBy> {
  QueryBuilder<Metadata, Metadata, QAfterSortBy> thenByStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'Status', Sort.asc);
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterSortBy> thenByStatusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'Status', Sort.desc);
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterSortBy> thenByAutor() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'autor', Sort.asc);
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterSortBy> thenByAutorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'autor', Sort.desc);
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterSortBy> thenByColeccion() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'coleccion', Sort.asc);
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterSortBy> thenByColeccionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'coleccion', Sort.desc);
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterSortBy> thenByCreado() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'creado', Sort.asc);
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterSortBy> thenByCreadoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'creado', Sort.desc);
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterSortBy> thenByFavorito() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'favorito', Sort.asc);
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterSortBy> thenByFavoritoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'favorito', Sort.desc);
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterSortBy> thenByModificado_archivo() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'modificado_archivo', Sort.asc);
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterSortBy>
  thenByModificado_archivoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'modificado_archivo', Sort.desc);
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterSortBy> thenByNombre() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'nombre', Sort.asc);
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterSortBy> thenByNombreDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'nombre', Sort.desc);
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterSortBy> thenByRuta_archivo() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ruta_archivo', Sort.asc);
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterSortBy> thenByRuta_archivoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ruta_archivo', Sort.desc);
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterSortBy> thenByRuta_portada() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ruta_portada', Sort.asc);
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterSortBy> thenByRuta_portadaDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ruta_portada', Sort.desc);
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterSortBy> thenBySinopsis() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sinopsis', Sort.asc);
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterSortBy> thenBySinopsisDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sinopsis', Sort.desc);
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterSortBy> thenByTipo_archivo() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tipo_archivo', Sort.asc);
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterSortBy> thenByTipo_archivoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'tipo_archivo', Sort.desc);
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterSortBy> thenByTotal_paginas() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'total_paginas', Sort.asc);
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterSortBy> thenByTotal_paginasDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'total_paginas', Sort.desc);
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterSortBy> thenByUltima_pagina() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ultima_pagina', Sort.asc);
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterSortBy> thenByUltima_paginaDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ultima_pagina', Sort.desc);
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterSortBy> thenByUltima_visto() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ultima_visto', Sort.asc);
    });
  }

  QueryBuilder<Metadata, Metadata, QAfterSortBy> thenByUltima_vistoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ultima_visto', Sort.desc);
    });
  }
}

extension MetadataQueryWhereDistinct
    on QueryBuilder<Metadata, Metadata, QDistinct> {
  QueryBuilder<Metadata, Metadata, QDistinct> distinctByStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'Status');
    });
  }

  QueryBuilder<Metadata, Metadata, QDistinct> distinctByAutor({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'autor', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Metadata, Metadata, QDistinct> distinctByColeccion({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'coleccion', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Metadata, Metadata, QDistinct> distinctByCreado() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'creado');
    });
  }

  QueryBuilder<Metadata, Metadata, QDistinct> distinctByFavorito() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'favorito');
    });
  }

  QueryBuilder<Metadata, Metadata, QDistinct> distinctByModificado_archivo() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'modificado_archivo');
    });
  }

  QueryBuilder<Metadata, Metadata, QDistinct> distinctByNombre({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'nombre', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Metadata, Metadata, QDistinct> distinctByPortada() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'portada');
    });
  }

  QueryBuilder<Metadata, Metadata, QDistinct> distinctByRuta_archivo({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'ruta_archivo', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Metadata, Metadata, QDistinct> distinctByRuta_portada({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'ruta_portada', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Metadata, Metadata, QDistinct> distinctBySinopsis({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'sinopsis', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Metadata, Metadata, QDistinct> distinctByTipo_archivo({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'tipo_archivo', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Metadata, Metadata, QDistinct> distinctByTotal_paginas() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'total_paginas');
    });
  }

  QueryBuilder<Metadata, Metadata, QDistinct> distinctByUltima_pagina() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'ultima_pagina');
    });
  }

  QueryBuilder<Metadata, Metadata, QDistinct> distinctByUltima_visto() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'ultima_visto');
    });
  }
}

extension MetadataQueryProperty
    on QueryBuilder<Metadata, Metadata, QQueryProperty> {
  QueryBuilder<Metadata, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<Metadata, int?, QQueryOperations> StatusProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'Status');
    });
  }

  QueryBuilder<Metadata, String?, QQueryOperations> autorProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'autor');
    });
  }

  QueryBuilder<Metadata, String?, QQueryOperations> coleccionProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'coleccion');
    });
  }

  QueryBuilder<Metadata, DateTime?, QQueryOperations> creadoProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'creado');
    });
  }

  QueryBuilder<Metadata, bool?, QQueryOperations> favoritoProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'favorito');
    });
  }

  QueryBuilder<Metadata, DateTime?, QQueryOperations>
  modificado_archivoProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'modificado_archivo');
    });
  }

  QueryBuilder<Metadata, String?, QQueryOperations> nombreProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'nombre');
    });
  }

  QueryBuilder<Metadata, List<int>?, QQueryOperations> portadaProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'portada');
    });
  }

  QueryBuilder<Metadata, String?, QQueryOperations> ruta_archivoProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'ruta_archivo');
    });
  }

  QueryBuilder<Metadata, String?, QQueryOperations> ruta_portadaProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'ruta_portada');
    });
  }

  QueryBuilder<Metadata, String?, QQueryOperations> sinopsisProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'sinopsis');
    });
  }

  QueryBuilder<Metadata, String?, QQueryOperations> tipo_archivoProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'tipo_archivo');
    });
  }

  QueryBuilder<Metadata, int?, QQueryOperations> total_paginasProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'total_paginas');
    });
  }

  QueryBuilder<Metadata, int?, QQueryOperations> ultima_paginaProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'ultima_pagina');
    });
  }

  QueryBuilder<Metadata, DateTime?, QQueryOperations> ultima_vistoProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'ultima_visto');
    });
  }
}
