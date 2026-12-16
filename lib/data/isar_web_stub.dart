// Pure-Dart, zero-FFI Isar web stub & lightweight in-memory engine.
//
// Used ONLY when `dart.library.io` is unavailable (Flutter Web: dart2js / dart2wasm)
// via `lib/data/isar_compat.dart`. Native builds (Windows, macOS, Linux, iOS, Android)
// directly export `package:isar/isar.dart` and never compile this file.

import 'dart:async';
import 'dart:collection';

typedef Id = int;

// ============================================================================
// ANNOTATIONS
// ============================================================================

const collection = Collection();

class Collection {
  final bool inheritance;
  final String? accessor;
  final Set<String> ignore;

  const Collection({
    this.inheritance = true,
    this.accessor,
    this.ignore = const {},
  });
}

const enumerated = Enumerated(EnumType.ordinal);

enum EnumType { ordinal, ordinal32, name, value }

class Enumerated {
  final EnumType type;
  final String? property;

  const Enumerated(this.type, [this.property]);
}

enum IndexType { value, hash, hashElements }

class CompositeIndex {
  final String property;
  final IndexType? type;
  final bool? caseSensitive;

  const CompositeIndex(
    this.property, {
    this.type,
    this.caseSensitive,
  });
}

class Index {
  final List<CompositeIndex> composite;
  final bool unique;
  final bool replace;
  final IndexType? type;
  final bool? caseSensitive;

  const Index({
    this.composite = const [],
    this.unique = false,
    this.replace = false,
    this.type,
    this.caseSensitive,
  });
}

const ignore = Ignore();

class Ignore {
  const Ignore();
}

const embedded = Embedded();

class Embedded {
  final bool inheritance;
  final Set<String> ignore;

  const Embedded({
    this.inheritance = true,
    this.ignore = const {},
  });
}

class Name {
  final String name;
  const Name(this.name);
}

class Backlink {
  final String to;
  const Backlink({required this.to});
}

const size32 = Size32();

class Size32 {
  const Size32();
}

// ============================================================================
// ERRORS, ENUMS & SCHEMA METADATA
// ============================================================================

class IsarError extends Error {
  final String message;
  IsarError(this.message);

  @override
  String toString() => 'IsarError: $message';
}

enum Sort { asc, desc }

enum IsarType {
  bool,
  byte,
  int,
  float,
  long,
  double,
  dateTime,
  string,
  bytes,
  object,
  boolList,
  byteList,
  intList,
  floatList,
  longList,
  doubleList,
  dateTimeList,
  stringList,
  objectList,
}

class PropertySchema {
  final int id;
  final String name;
  final IsarType type;
  final String? target;
  final Map<String, dynamic>? enumMap;

  const PropertySchema({
    required this.id,
    required this.name,
    required this.type,
    this.target,
    this.enumMap,
  });
}

class IndexPropertySchema {
  final String name;
  final IndexType type;
  final bool caseSensitive;

  const IndexPropertySchema({
    required this.name,
    required this.type,
    required this.caseSensitive,
  });
}

class IndexSchema {
  final int id;
  final String name;
  final bool unique;
  final bool replace;
  final List<IndexPropertySchema> properties;

  const IndexSchema({
    required this.id,
    required this.name,
    required this.unique,
    required this.replace,
    required this.properties,
  });
}

class LinkSchema {
  final int id;
  final String name;
  final String target;
  final bool single;

  const LinkSchema({
    required this.id,
    required this.name,
    required this.target,
    required this.single,
  });
}

typedef EstimateSize<OBJ> = int Function(
  OBJ object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
);

typedef Serialize<OBJ> = void Function(
  OBJ object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
);

typedef Deserialize<OBJ> = OBJ Function(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
);

typedef DeserializeProp = dynamic Function(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
);

typedef GetId<OBJ> = Id Function(OBJ object);
typedef GetLinks<OBJ> = List<IsarLinkBase<dynamic>> Function(OBJ object);
typedef Attach<OBJ> = void Function(
  IsarCollection<dynamic> col,
  Id id,
  OBJ object,
);

class Schema<OBJ> {
  final String name;
  final int id;
  final Map<String, PropertySchema> properties;
  final EstimateSize<OBJ> estimateSize;
  final Serialize<OBJ> serialize;
  final Deserialize<OBJ> deserialize;
  final DeserializeProp deserializeProp;
  final String version;

  const Schema({
    required this.name,
    required this.id,
    required this.properties,
    required this.estimateSize,
    required this.serialize,
    required this.deserialize,
    required this.deserializeProp,
    required this.version,
  });
}

class CollectionSchema<OBJ> extends Schema<OBJ> {
  final String idName;
  final Map<String, IndexSchema> indexes;
  final Map<String, LinkSchema> links;
  final Map<Type, Schema<dynamic>> embeddedSchemas;
  final GetId<OBJ> getId;
  final GetLinks<OBJ> getLinks;
  final Attach<OBJ> attach;

  const CollectionSchema({
    required super.name,
    required super.id,
    required super.properties,
    required super.estimateSize,
    required super.serialize,
    required super.deserialize,
    required super.deserializeProp,
    required this.idName,
    required this.indexes,
    required this.links,
    required this.embeddedSchemas,
    required this.getId,
    required this.getLinks,
    required this.attach,
    required super.version,
  });

  Type get objectType => OBJ;

  IsarCollection<OBJ> _createCollection(Isar isar) =>
      IsarCollection<OBJ>._(isar, this);
}

// ============================================================================
// READER & WRITER (Used by generated *.g.dart for property extraction)
// ============================================================================

abstract class IsarReader {
  bool readBool(int offset);
  bool? readBoolOrNull(int offset);
  int readByte(int offset);
  int? readByteOrNull(int offset);
  int readInt(int offset);
  int? readIntOrNull(int offset);
  double readFloat(int offset);
  double? readFloatOrNull(int offset);
  int readLong(int offset);
  int? readLongOrNull(int offset);
  double readDouble(int offset);
  double? readDoubleOrNull(int offset);
  DateTime readDateTime(int offset);
  DateTime? readDateTimeOrNull(int offset);
  String readString(int offset);
  String? readStringOrNull(int offset);
  List<String>? readStringList(int offset);
  List<int>? readLongList(int offset);
  List<bool>? readBoolList(int offset);
  List<double>? readDoubleList(int offset);
  List<DateTime>? readDateTimeList(int offset);
}

abstract class IsarWriter {
  void writeBool(int offset, bool? value);
  void writeByte(int offset, int? value);
  void writeInt(int offset, int? value);
  void writeFloat(int offset, double? value);
  void writeLong(int offset, int? value);
  void writeDouble(int offset, double? value);
  void writeDateTime(int offset, DateTime? value);
  void writeString(int offset, String? value);
  void writeStringList(int offset, List<String?>? value);
  void writeLongList(int offset, List<int?>? value);
  void writeBoolList(int offset, List<bool?>? value);
  void writeDoubleList(int offset, List<double?>? value);
  void writeDateTimeList(int offset, List<DateTime?>? value);
}

class _InMemoryWriter implements IsarWriter {
  final Map<int, dynamic> values = <int, dynamic>{};

  @override
  void writeBool(int offset, bool? value) => values[offset] = value;

  @override
  void writeByte(int offset, int? value) => values[offset] = value;

  @override
  void writeInt(int offset, int? value) => values[offset] = value;

  @override
  void writeFloat(int offset, double? value) => values[offset] = value;

  @override
  void writeLong(int offset, int? value) => values[offset] = value;

  @override
  void writeDouble(int offset, double? value) => values[offset] = value;

  @override
  void writeDateTime(int offset, DateTime? value) => values[offset] = value;

  @override
  void writeString(int offset, String? value) => values[offset] = value;

  @override
  void writeStringList(int offset, List<String?>? value) =>
      values[offset] = value;

  @override
  void writeLongList(int offset, List<int?>? value) => values[offset] = value;

  @override
  void writeBoolList(int offset, List<bool?>? value) => values[offset] = value;

  @override
  void writeDoubleList(int offset, List<double?>? value) =>
      values[offset] = value;

  @override
  void writeDateTimeList(int offset, List<DateTime?>? value) =>
      values[offset] = value;
}

// ============================================================================
// LINKS (Working in-memory links for Match.wrestlers, ShowHistory.matches, etc.)
// ============================================================================

abstract class IsarLinkBase<OBJ> {
  bool _attached = false;
  bool get isAttached => _attached;
  bool get isChanged => false;
  bool get isLoaded => true;

  void attach(
    IsarCollection<dynamic> sourceCollection,
    IsarCollection<OBJ> targetCollection,
    String linkName,
    Id objectId,
  ) {
    _attached = true;
  }

  Future<void> load() async {}
  void loadSync() {}
  Future<void> save() async {}
  void saveSync() {}
  Future<void> reset() async {}
  void resetSync() {}
}

class IsarLink<OBJ> extends IsarLinkBase<OBJ> {
  OBJ? value;

  @override
  Future<void> reset() async {
    value = null;
  }

  @override
  void resetSync() {
    value = null;
  }
}

class IsarLinks<OBJ> extends IsarLinkBase<OBJ> with SetMixin<OBJ> {
  final Set<OBJ> _items = <OBJ>{};

  @override
  bool add(OBJ value) => _items.add(value);

  @override
  bool contains(Object? element) => _items.contains(element);

  @override
  Iterator<OBJ> get iterator => _items.iterator;

  @override
  int get length => _items.length;

  @override
  OBJ? lookup(Object? element) => _items.lookup(element);

  @override
  bool remove(Object? value) => _items.remove(value);

  @override
  Set<OBJ> toSet() => LinkedHashSet<OBJ>.from(_items);

  @override
  Future<void> reset() async {
    _items.clear();
  }

  @override
  void resetSync() {
    _items.clear();
  }
}

// ============================================================================
// QUERY CLAUSES, FILTERS & BUILDER MARKERS
// ============================================================================

abstract class WhereClause {
  const WhereClause();
}

class IdWhereClause extends WhereClause {
  final Id? lower;
  final bool includeLower;
  final Id? upper;
  final bool includeUpper;

  const IdWhereClause.any()
      : lower = null,
        includeLower = true,
        upper = null,
        includeUpper = true;

  const IdWhereClause.greaterThan({
    required this.lower,
    this.includeLower = true,
  })  : upper = null,
        includeUpper = true;

  const IdWhereClause.lessThan({
    required this.upper,
    this.includeUpper = true,
  })  : lower = null,
        includeLower = true;

  const IdWhereClause.between({
    this.lower,
    this.includeLower = true,
    this.upper,
    this.includeUpper = true,
  });
}

class IndexWhereClause extends WhereClause {
  final String indexName;
  final List<dynamic>? lower;
  final bool includeLower;
  final List<dynamic>? upper;
  final bool includeUpper;

  const IndexWhereClause.any({required this.indexName})
      : lower = null,
        includeLower = true,
        upper = null,
        includeUpper = true;

  const IndexWhereClause.equalTo({
    required this.indexName,
    required List<dynamic> value,
  })  : lower = value,
        includeLower = true,
        upper = value,
        includeUpper = true;

  const IndexWhereClause.between({
    required this.indexName,
    this.lower,
    this.includeLower = true,
    this.upper,
    this.includeUpper = true,
  });
}

class LinkWhereClause extends WhereClause {
  final String linkCollection;
  final String linkName;
  final Id id;

  const LinkWhereClause({
    required this.linkCollection,
    required this.linkName,
    required this.id,
  });
}

enum ConditionType {
  equalTo,
  greaterThan,
  lessThan,
  between,
  startsWith,
  endsWith,
  contains,
  matches,
  isNull,
  isNotNull,
  listLength,
}

abstract class FilterOperation {
  const FilterOperation();
}

class FilterCondition extends FilterOperation {
  final ConditionType type;
  final String property;
  final dynamic value1;
  final bool include1;
  final dynamic value2;
  final bool include2;
  final bool caseSensitive;
  final double epsilon;

  const FilterCondition._({
    required this.type,
    required this.property,
    this.value1,
    this.include1 = true,
    this.value2,
    this.include2 = true,
    this.caseSensitive = true,
    this.epsilon = Query.epsilon,
  });

  const FilterCondition.equalTo({
    required String property,
    required dynamic value,
    bool caseSensitive = true,
    double epsilon = Query.epsilon,
  }) : this._(
          type: ConditionType.equalTo,
          property: property,
          value1: value,
          caseSensitive: caseSensitive,
          epsilon: epsilon,
        );

  const FilterCondition.greaterThan({
    required String property,
    required dynamic value,
    bool include = false,
    bool caseSensitive = true,
    double epsilon = Query.epsilon,
  }) : this._(
          type: ConditionType.greaterThan,
          property: property,
          value1: value,
          include1: include,
          caseSensitive: caseSensitive,
          epsilon: epsilon,
        );

  const FilterCondition.lessThan({
    required String property,
    required dynamic value,
    bool include = false,
    bool caseSensitive = true,
    double epsilon = Query.epsilon,
  }) : this._(
          type: ConditionType.lessThan,
          property: property,
          value1: value,
          include1: include,
          caseSensitive: caseSensitive,
          epsilon: epsilon,
        );

  const FilterCondition.between({
    required String property,
    dynamic lower,
    bool includeLower = true,
    dynamic upper,
    bool includeUpper = true,
    bool caseSensitive = true,
    double epsilon = Query.epsilon,
  }) : this._(
          type: ConditionType.between,
          property: property,
          value1: lower,
          include1: includeLower,
          value2: upper,
          include2: includeUpper,
          caseSensitive: caseSensitive,
          epsilon: epsilon,
        );

  const FilterCondition.startsWith({
    required String property,
    required String value,
    bool caseSensitive = true,
  }) : this._(
          type: ConditionType.startsWith,
          property: property,
          value1: value,
          caseSensitive: caseSensitive,
        );

  const FilterCondition.endsWith({
    required String property,
    required String value,
    bool caseSensitive = true,
  }) : this._(
          type: ConditionType.endsWith,
          property: property,
          value1: value,
          caseSensitive: caseSensitive,
        );

  const FilterCondition.contains({
    required String property,
    required String value,
    bool caseSensitive = true,
  }) : this._(
          type: ConditionType.contains,
          property: property,
          value1: value,
          caseSensitive: caseSensitive,
        );

  const FilterCondition.matches({
    required String property,
    required String wildcard,
    bool caseSensitive = true,
  }) : this._(
          type: ConditionType.matches,
          property: property,
          value1: wildcard,
          caseSensitive: caseSensitive,
        );

  const FilterCondition.isNull({required String property})
      : this._(type: ConditionType.isNull, property: property);

  const FilterCondition.isNotNull({required String property})
      : this._(type: ConditionType.isNotNull, property: property);
}

enum FilterGroupType { and, or, xor, not }

class FilterGroup extends FilterOperation {
  final FilterGroupType type;
  final List<FilterOperation> filters;

  const FilterGroup.and(this.filters) : type = FilterGroupType.and;
  const FilterGroup.or(this.filters) : type = FilterGroupType.or;
  const FilterGroup.xor(this.filters) : type = FilterGroupType.xor;
  FilterGroup.not(FilterOperation filter)
      : type = FilterGroupType.not,
        filters = [filter];
}

class SortProperty {
  final String property;
  final Sort sort;

  const SortProperty({required this.property, required this.sort});
}

class DistinctProperty {
  final String property;
  final bool? caseSensitive;

  const DistinctProperty({required this.property, this.caseSensitive});
}

// QueryBuilder state marker mixins matching package:isar
mixin QWhere implements QWhereClause, QFilter, QSortBy, QDistinct, QOffset, QLimit, QQueryProperty, QQueryOperations {}
mixin QWhereClause {}
mixin QWhereOr {}
mixin QAfterWhere implements QWhereClause, QFilter, QSortBy, QDistinct, QOffset, QLimit, QQueryProperty, QQueryOperations {}
mixin QAfterWhereClause implements QWhereOr, QFilter, QSortBy, QDistinct, QOffset, QLimit, QQueryProperty, QQueryOperations {}
mixin QFilter {}
mixin QFilterCondition {}
mixin QFilterOperator {}
mixin QAfterFilterCondition implements QFilterOperator, QSortBy, QDistinct, QOffset, QLimit, QQueryProperty, QQueryOperations {}
mixin QSortBy {}
mixin QSortThenBy {}
mixin QAfterSortBy implements QSortThenBy, QDistinct, QOffset, QLimit, QQueryProperty, QQueryOperations {}
mixin QDistinct implements QOffset, QLimit, QQueryProperty, QQueryOperations {}
mixin QOffset implements QLimit, QQueryProperty, QQueryOperations {}
mixin QLimit implements QQueryProperty, QQueryOperations {}
mixin QQueryProperty implements QQueryOperations {}
mixin QQueryOperations {}

typedef FilterQuery<OBJ> = QueryBuilder<OBJ, OBJ, QAfterFilterCondition>
    Function(QueryBuilder<OBJ, OBJ, QFilterCondition> q);

// ============================================================================
// QUERY & QUERY BUILDER
// ============================================================================

class Query<T> {
  static const double epsilon = 0.00001;

  final List<T> Function() _execute;
  final Stream<void> _changes;

  Query._(this._execute, this._changes);

  Future<List<T>> findAll() async => _execute();
  List<T> findAllSync() => _execute();

  Future<T?> findFirst() async {
    final res = _execute();
    return res.isEmpty ? null : res.first;
  }

  T? findFirstSync() {
    final res = _execute();
    return res.isEmpty ? null : res.first;
  }

  Future<int> count() async => _execute().length;
  int countSync() => _execute().length;

  Stream<List<T>> watch({bool fireImmediately = false}) async* {
    if (fireImmediately) {
      yield _execute();
    }
    await for (final _ in _changes) {
      yield _execute();
    }
  }

  Stream<void> watchLazy({bool fireImmediately = false}) async* {
    if (fireImmediately) {
      yield null;
    }
    yield* _changes;
  }
}

class QueryBuilder<OBJ, R, S> {
  final IsarCollection<OBJ> _collection;
  final List<WhereClause> _whereClauses;
  final Sort _whereSort;
  final bool _whereDistinct;
  final List<FilterOperation> _filters;
  final bool _pendingOr;
  final bool _pendingNot;
  final List<SortProperty> _sortBy;
  final List<DistinctProperty> _distinctBy;
  final int? _offset;
  final int? _limit;
  final String? _propertyName;

  QueryBuilder._({
    required IsarCollection<OBJ> collection,
    List<WhereClause> whereClauses = const [],
    Sort whereSort = Sort.asc,
    bool whereDistinct = false,
    List<FilterOperation> filters = const [],
    bool pendingOr = false,
    bool pendingNot = false,
    List<SortProperty> sortBy = const [],
    List<DistinctProperty> distinctBy = const [],
    int? offset,
    int? limit,
    String? propertyName,
  })  : _collection = collection,
        _whereClauses = whereClauses,
        _whereSort = whereSort,
        _whereDistinct = whereDistinct,
        _filters = filters,
        _pendingOr = pendingOr,
        _pendingNot = pendingNot,
        _sortBy = sortBy,
        _distinctBy = distinctBy,
        _offset = offset,
        _limit = limit,
        _propertyName = propertyName;

  Sort get whereSort => _whereSort;

  static QueryBuilder<OBJ, R, S> apply<OBJ, R, S>(
    QueryBuilder<OBJ, dynamic, dynamic> query,
    QueryBuilder<OBJ, dynamic, dynamic> Function(
      QueryBuilder<OBJ, dynamic, dynamic> query,
    ) transform,
  ) {
    final next = transform(query);
    return QueryBuilder<OBJ, R, S>._(
      collection: next._collection,
      whereClauses: next._whereClauses,
      whereSort: next._whereSort,
      whereDistinct: next._whereDistinct,
      filters: next._filters,
      pendingOr: next._pendingOr,
      pendingNot: next._pendingNot,
      sortBy: next._sortBy,
      distinctBy: next._distinctBy,
      offset: next._offset,
      limit: next._limit,
      propertyName: next._propertyName,
    );
  }

  QueryBuilder<OBJ, R, S> addWhereClause(WhereClause clause) {
    return QueryBuilder<OBJ, R, S>._(
      collection: _collection,
      whereClauses: [..._whereClauses, clause],
      whereSort: _whereSort,
      whereDistinct: _whereDistinct,
      filters: _filters,
      pendingOr: _pendingOr,
      pendingNot: _pendingNot,
      sortBy: _sortBy,
      distinctBy: _distinctBy,
      offset: _offset,
      limit: _limit,
      propertyName: _propertyName,
    );
  }

  QueryBuilder<OBJ, R, S> addFilterCondition(FilterOperation condition) {
    final FilterOperation op =
        _pendingNot ? FilterGroup.not(condition) : condition;
    List<FilterOperation> nextFilters;
    if (_pendingOr && _filters.isNotEmpty) {
      final prev = _filters.last;
      nextFilters = [
        ..._filters.sublist(0, _filters.length - 1),
        FilterGroup.or([prev, op]),
      ];
    } else {
      nextFilters = [..._filters, op];
    }

    return QueryBuilder<OBJ, R, S>._(
      collection: _collection,
      whereClauses: _whereClauses,
      whereSort: _whereSort,
      whereDistinct: _whereDistinct,
      filters: nextFilters,
      pendingOr: false,
      pendingNot: false,
      sortBy: _sortBy,
      distinctBy: _distinctBy,
      offset: _offset,
      limit: _limit,
      propertyName: _propertyName,
    );
  }

  QueryBuilder<OBJ, R, S> addSortBy(String property, Sort sort) {
    return QueryBuilder<OBJ, R, S>._(
      collection: _collection,
      whereClauses: _whereClauses,
      whereSort: _whereSort,
      whereDistinct: _whereDistinct,
      filters: _filters,
      pendingOr: _pendingOr,
      pendingNot: _pendingNot,
      sortBy: [..._sortBy, SortProperty(property: property, sort: sort)],
      distinctBy: _distinctBy,
      offset: _offset,
      limit: _limit,
      propertyName: _propertyName,
    );
  }

  QueryBuilder<OBJ, R, S> addDistinctBy(String property,
      {bool? caseSensitive}) {
    return QueryBuilder<OBJ, R, S>._(
      collection: _collection,
      whereClauses: _whereClauses,
      whereSort: _whereSort,
      whereDistinct: _whereDistinct,
      filters: _filters,
      pendingOr: _pendingOr,
      pendingNot: _pendingNot,
      sortBy: _sortBy,
      distinctBy: [
        ..._distinctBy,
        DistinctProperty(property: property, caseSensitive: caseSensitive),
      ],
      offset: _offset,
      limit: _limit,
      propertyName: _propertyName,
    );
  }

  QueryBuilder<OBJ, R, S> addPropertyName(String property) {
    return QueryBuilder<OBJ, R, S>._(
      collection: _collection,
      whereClauses: _whereClauses,
      whereSort: _whereSort,
      whereDistinct: _whereDistinct,
      filters: _filters,
      pendingOr: _pendingOr,
      pendingNot: _pendingNot,
      sortBy: _sortBy,
      distinctBy: _distinctBy,
      offset: _offset,
      limit: _limit,
      propertyName: property,
    );
  }

  QueryBuilder<OBJ, R, S> link<TARGET>(
    FilterQuery<TARGET> filter,
    String linkName,
  ) =>
      this;

  QueryBuilder<OBJ, R, S> linkLength(
    String linkName,
    int lower,
    bool includeLower,
    int upper,
    bool includeUpper,
  ) =>
      this;

  QueryBuilder<OBJ, R, S> listLength(
    String property,
    int lower,
    bool includeLower,
    int upper,
    bool includeUpper,
  ) =>
      this;

  QueryBuilder<OBJ, R, S> _copyWith({
    bool? pendingOr,
    bool? pendingNot,
    int? offset,
    int? limit,
  }) {
    return QueryBuilder<OBJ, R, S>._(
      collection: _collection,
      whereClauses: _whereClauses,
      whereSort: _whereSort,
      whereDistinct: _whereDistinct,
      filters: _filters,
      pendingOr: pendingOr ?? _pendingOr,
      pendingNot: pendingNot ?? _pendingNot,
      sortBy: _sortBy,
      distinctBy: _distinctBy,
      offset: offset ?? _offset,
      limit: limit ?? _limit,
      propertyName: _propertyName,
    );
  }

  List<R> _execute() {
    final results = _collection._runQuery(
      filters: _filters,
      sortBy: _sortBy,
      distinctBy: _distinctBy,
      offset: _offset,
      limit: _limit,
      propertyName: _propertyName,
    );
    return results.cast<R>();
  }

  Query<R> build() => Query<R>._(_execute, _collection._changes.stream);
}

extension QueryWhereOrExt<OBJ, R> on QueryBuilder<OBJ, R, QWhereOr> {
  QueryBuilder<OBJ, R, QWhereClause> or() =>
      QueryBuilder.apply(this, (q) => q);
}

extension QueryFilterExt<OBJ, R> on QueryBuilder<OBJ, R, QFilter> {
  QueryBuilder<OBJ, R, QFilterCondition> filter() =>
      QueryBuilder.apply(this, (q) => q);
}

extension QueryFilterAndOrExt<OBJ, R> on QueryBuilder<OBJ, R, QFilterOperator> {
  QueryBuilder<OBJ, R, QFilterCondition> and() =>
      QueryBuilder.apply(this, (q) => q._copyWith(pendingOr: false));

  QueryBuilder<OBJ, R, QFilterCondition> or() =>
      QueryBuilder.apply(this, (q) => q._copyWith(pendingOr: true));
}

extension QueryFilterNotGroupExt<OBJ, R>
    on QueryBuilder<OBJ, R, QFilterCondition> {
  QueryBuilder<OBJ, R, QFilterCondition> not() =>
      QueryBuilder.apply(this, (q) => q._copyWith(pendingNot: true));

  QueryBuilder<OBJ, R, QAfterFilterCondition> group(FilterQuery<OBJ> q) {
    final sub = q(QueryBuilder<OBJ, OBJ, QFilterCondition>._(
      collection: _collection,
    ));
    if (sub._filters.isEmpty) {
      return QueryBuilder.apply(this, (query) => query);
    }
    final groupOp = sub._filters.length == 1
        ? sub._filters.first
        : FilterGroup.and(sub._filters);
    return QueryBuilder.apply(
      this,
      (query) => query.addFilterCondition(groupOp),
    );
  }
}

extension QueryOffsetExt<OBJ, R> on QueryBuilder<OBJ, R, QOffset> {
  QueryBuilder<OBJ, R, QLimit> offset(int offset) =>
      QueryBuilder.apply(this, (q) => q._copyWith(offset: offset));
}

extension QueryLimitExt<OBJ, R> on QueryBuilder<OBJ, R, QLimit> {
  QueryBuilder<OBJ, R, QQueryProperty> limit(int limit) =>
      QueryBuilder.apply(this, (q) => q._copyWith(limit: limit));
}

extension QueryExecute<OBJ, R> on QueryBuilder<OBJ, R, QQueryOperations> {
  Future<List<R>> findAll() async => _execute();
  List<R> findAllSync() => _execute();

  Future<R?> findFirst() async {
    final res = _execute();
    return res.isEmpty ? null : res.first;
  }

  R? findFirstSync() {
    final res = _execute();
    return res.isEmpty ? null : res.first;
  }

  Future<int> count() async => _execute().length;
  int countSync() => _execute().length;

  Future<bool> deleteFirst() async {
    final first = await findFirst();
    if (first == null) return false;
    final id = _collection._schema.getId(first as OBJ);
    return _collection.delete(id);
  }

  Future<int> deleteAll() async {
    final items = _execute();
    final ids = items
        .map((e) => _collection._schema.getId(e as OBJ))
        .toList();
    return _collection.deleteAll(ids);
  }

  Stream<List<R>> watch({bool fireImmediately = false}) =>
      build().watch(fireImmediately: fireImmediately);

  Stream<void> watchLazy({bool fireImmediately = false}) =>
      build().watchLazy(fireImmediately: fireImmediately);
}

// ============================================================================
// IN-MEMORY COLLECTION
// ============================================================================

class IsarCollection<OBJ> {
  final Isar isar;
  final CollectionSchema<OBJ> _schema;
  final Map<int, OBJ> _store = <int, OBJ>{};
  final StreamController<void> _changes = StreamController<void>.broadcast();
  int _nextId = 1;

  late final List<int> _offsets = List<int>.generate(
    _schema.properties.length + 1,
    (i) => i,
  );

  IsarCollection._(this.isar, this._schema);

  String get name => _schema.name;

  void _notify() {
    if (!_changes.isClosed) {
      _changes.add(null);
    }
  }

  Map<String, dynamic> _extractProps(OBJ obj) {
    final writer = _InMemoryWriter();
    try {
      _schema.serialize(obj, writer, _offsets, const {});
    } catch (_) {
      // Ignore uninitialized late fields on partial objects
    }
    final map = <String, dynamic>{'id': _schema.getId(obj)};
    for (final entry in _schema.properties.entries) {
      map[entry.key] = writer.values[entry.value.id];
    }
    return map;
  }

  Id _assignId(OBJ obj) {
    var id = _schema.getId(obj);
    if (id == Isar.autoIncrement || id <= 0) {
      while (_store.containsKey(_nextId)) {
        _nextId++;
      }
      id = _nextId++;
      _schema.attach(this, id, obj);
    } else if (id >= _nextId) {
      _nextId = id + 1;
    }
    return id;
  }

  Future<OBJ?> get(Id id) async => _store[id];
  OBJ? getSync(Id id) => _store[id];

  Future<List<OBJ?>> getAll(List<Id> ids) async =>
      ids.map((id) => _store[id]).toList();
  List<OBJ?> getAllSync(List<Id> ids) => ids.map((id) => _store[id]).toList();

  Future<Id> put(OBJ object) async => putSync(object);

  Id putSync(OBJ object, {bool saveLinks = true}) {
    final id = _assignId(object);
    _store[id] = object;
    _notify();
    return id;
  }

  Future<List<Id>> putAll(List<OBJ> objects) async => putAllSync(objects);

  List<Id> putAllSync(List<OBJ> objects, {bool saveLinks = true}) {
    final ids = <Id>[];
    for (final obj in objects) {
      final id = _assignId(obj);
      _store[id] = obj;
      ids.add(id);
    }
    if (objects.isNotEmpty) _notify();
    return ids;
  }

  Future<bool> delete(Id id) async => deleteSync(id);

  bool deleteSync(Id id) {
    final removed = _store.remove(id) != null;
    if (removed) _notify();
    return removed;
  }

  Future<int> deleteAll(List<Id> ids) async => deleteAllSync(ids);

  int deleteAllSync(List<Id> ids) {
    int count = 0;
    for (final id in ids) {
      if (_store.remove(id) != null) count++;
    }
    if (count > 0) _notify();
    return count;
  }

  Future<void> clear() async => clearSync();

  void clearSync() {
    if (_store.isNotEmpty) {
      _store.clear();
      _notify();
    }
  }

  Future<int> count() async => _store.length;
  int countSync() => _store.length;

  QueryBuilder<OBJ, OBJ, QWhere> where({
    bool distinct = false,
    Sort sort = Sort.asc,
  }) {
    return QueryBuilder<OBJ, OBJ, QWhere>._(
      collection: this,
      whereDistinct: distinct,
      whereSort: sort,
    );
  }

  QueryBuilder<OBJ, OBJ, QFilterCondition> filter() {
    return QueryBuilder<OBJ, OBJ, QFilterCondition>._(collection: this);
  }

  Stream<void> watchLazy({bool fireImmediately = false}) async* {
    if (fireImmediately) yield null;
    yield* _changes.stream;
  }

  // Index helper methods used by generated *ByIndex extensions
  OBJ? _findByIndex(String indexName, List<Object?> key) {
    final idx = _schema.indexes[indexName];
    if (idx == null || idx.properties.isEmpty || key.isEmpty) return null;
    final propName = idx.properties.first.name;
    final target = key.first;
    for (final obj in _store.values) {
      final props = _extractProps(obj);
      if (props[propName] == target) return obj;
    }
    return null;
  }

  Future<OBJ?> getByIndex(String indexName, List<Object?> key) async =>
      _findByIndex(indexName, key);
  OBJ? getByIndexSync(String indexName, List<Object?> key) =>
      _findByIndex(indexName, key);

  Future<List<OBJ?>> getAllByIndex(
          String indexName, List<List<Object?>> keys) async =>
      keys.map((k) => _findByIndex(indexName, k)).toList();
  List<OBJ?> getAllByIndexSync(String indexName, List<List<Object?>> keys) =>
      keys.map((k) => _findByIndex(indexName, k)).toList();

  Future<bool> deleteByIndex(String indexName, List<Object?> key) async =>
      deleteByIndexSync(indexName, key);
  bool deleteByIndexSync(String indexName, List<Object?> key) {
    final obj = _findByIndex(indexName, key);
    if (obj == null) return false;
    return deleteSync(_schema.getId(obj));
  }

  Future<int> deleteAllByIndex(
          String indexName, List<List<Object?>> keys) async =>
      deleteAllByIndexSync(indexName, keys);
  int deleteAllByIndexSync(String indexName, List<List<Object?>> keys) {
    int count = 0;
    for (final k in keys) {
      if (deleteByIndexSync(indexName, k)) count++;
    }
    return count;
  }

  Future<Id> putByIndex(String indexName, OBJ object) async =>
      putByIndexSync(indexName, object);
  Id putByIndexSync(String indexName, OBJ object, {bool saveLinks = true}) =>
      putSync(object, saveLinks: saveLinks);

  Future<List<Id>> putAllByIndex(String indexName, List<OBJ> objects) async =>
      putAllByIndexSync(indexName, objects);
  List<Id> putAllByIndexSync(String indexName, List<OBJ> objects,
          {bool saveLinks = true}) =>
      putAllSync(objects, saveLinks: saveLinks);

  // Query execution engine
  List<dynamic> _runQuery({
    required List<FilterOperation> filters,
    required List<SortProperty> sortBy,
    required List<DistinctProperty> distinctBy,
    int? offset,
    int? limit,
    String? propertyName,
  }) {
    final entries = <MapEntry<OBJ, Map<String, dynamic>>>[];
    for (final obj in _store.values) {
      final props = _extractProps(obj);
      bool matches = true;
      for (final f in filters) {
        if (!_evalFilter(f, props)) {
          matches = false;
          break;
        }
      }
      if (matches) {
        entries.add(MapEntry(obj, props));
      }
    }

    if (sortBy.isNotEmpty) {
      entries.sort((a, b) {
        for (final s in sortBy) {
          final cmp = _compareDynamic(a.value[s.property], b.value[s.property]);
          if (cmp != 0) {
            return s.sort == Sort.asc ? cmp : -cmp;
          }
        }
        return 0;
      });
    }

    List<MapEntry<OBJ, Map<String, dynamic>>> sliced = entries;
    if (offset != null && offset > 0) {
      sliced = offset >= sliced.length ? [] : sliced.sublist(offset);
    }
    if (limit != null && limit >= 0 && limit < sliced.length) {
      sliced = sliced.sublist(0, limit);
    }

    if (propertyName != null) {
      return sliced.map((e) => e.value[propertyName]).toList();
    }
    return sliced.map((e) => e.key).toList();
  }

  dynamic _normalizeFilterValue(dynamic value, PropertySchema? prop) {
    if (value is Enum && prop?.enumMap != null) {
      return prop!.enumMap![value.name] ?? value.index;
    }
    return value;
  }

  bool _evalFilter(FilterOperation op, Map<String, dynamic> props) {
    if (op is FilterGroup) {
      switch (op.type) {
        case FilterGroupType.and:
          return op.filters.every((f) => _evalFilter(f, props));
        case FilterGroupType.or:
          return op.filters.any((f) => _evalFilter(f, props));
        case FilterGroupType.xor:
          return op.filters.where((f) => _evalFilter(f, props)).length == 1;
        case FilterGroupType.not:
          return op.filters.isEmpty || !_evalFilter(op.filters.first, props);
      }
    }
    if (op is FilterCondition) {
      final propSchema = _schema.properties[op.property];
      final actual = props[op.property];
      final v1 = _normalizeFilterValue(op.value1, propSchema);
      final v2 = _normalizeFilterValue(op.value2, propSchema);

      switch (op.type) {
        case ConditionType.isNull:
          return actual == null;
        case ConditionType.isNotNull:
          return actual != null;
        case ConditionType.equalTo:
          if (actual is String && v1 is String && !op.caseSensitive) {
            return actual.toLowerCase() == v1.toLowerCase();
          }
          if (actual is double && v1 is num) {
            return (actual - v1).abs() <= op.epsilon;
          }
          return actual == v1;
        case ConditionType.greaterThan:
          final cmp = _compareDynamic(actual, v1, caseSensitive: op.caseSensitive);
          return op.include1 ? cmp >= 0 : cmp > 0;
        case ConditionType.lessThan:
          final cmp = _compareDynamic(actual, v1, caseSensitive: op.caseSensitive);
          return op.include1 ? cmp <= 0 : cmp < 0;
        case ConditionType.between:
          final cmpLow =
              _compareDynamic(actual, v1, caseSensitive: op.caseSensitive);
          final cmpHigh =
              _compareDynamic(actual, v2, caseSensitive: op.caseSensitive);
          final lowOk = v1 == null || (op.include1 ? cmpLow >= 0 : cmpLow > 0);
          final highOk =
              v2 == null || (op.include2 ? cmpHigh <= 0 : cmpHigh < 0);
          return lowOk && highOk;
        case ConditionType.startsWith:
          if (actual is! String || v1 is! String) return false;
          return op.caseSensitive
              ? actual.startsWith(v1)
              : actual.toLowerCase().startsWith(v1.toLowerCase());
        case ConditionType.endsWith:
          if (actual is! String || v1 is! String) return false;
          return op.caseSensitive
              ? actual.endsWith(v1)
              : actual.toLowerCase().endsWith(v1.toLowerCase());
        case ConditionType.contains:
          if (actual is! String || v1 is! String) return false;
          return op.caseSensitive
              ? actual.contains(v1)
              : actual.toLowerCase().contains(v1.toLowerCase());
        case ConditionType.matches:
          if (actual is! String || v1 is! String) return false;
          final pattern =
              '^${RegExp.escape(v1).replaceAll(r'\*', '.*').replaceAll(r'\?', '.')}\$';
          return RegExp(pattern, caseSensitive: op.caseSensitive)
              .hasMatch(actual);
        case ConditionType.listLength:
          return true;
      }
    }
    return true;
  }

  int _compareDynamic(dynamic a, dynamic b, {bool caseSensitive = true}) {
    if (a == null && b == null) return 0;
    if (a == null) return -1;
    if (b == null) return 1;
    if (a is num && b is num) return a.compareTo(b);
    if (a is DateTime && b is DateTime) return a.compareTo(b);
    if (a is bool && b is bool) return (a ? 1 : 0).compareTo(b ? 1 : 0);
    if (a is String && b is String) {
      return caseSensitive
          ? a.compareTo(b)
          : a.toLowerCase().compareTo(b.toLowerCase());
    }
    return a.toString().compareTo(b.toString());
  }
}

// ============================================================================
// ISAR INSTANCE (Web In-Memory Implementation)
// ============================================================================

class Isar {
  /// JS-safe sentinel matching negative auto-increment semantics without
  /// exceeding 53-bit IEEE-754 integer precision in `dart2js`.
  static const Id autoIncrement = -9007199254740991;
  static const String defaultName = 'default';

  static final Map<String, Isar> _instances = <String, Isar>{};

  final String name;
  final Map<Type, IsarCollection<dynamic>> _collections =
      <Type, IsarCollection<dynamic>>{};
  bool _isOpen = true;

  Isar._(this.name, List<CollectionSchema<dynamic>> schemas) {
    for (final schema in schemas) {
      _collections[schema.objectType] = schema._createCollection(this);
    }
  }

  bool get isOpen => _isOpen;

  static Set<String> get instanceNames => _instances.keys.toSet();

  static Isar? getInstance([String name = defaultName]) => _instances[name];

  static Future<Isar> open(
    List<CollectionSchema<dynamic>> schemas, {
    required String directory,
    String name = defaultName,
    int maxSizeMiB = 1024,
    bool inspector = false,
  }) async {
    final existing = _instances[name];
    if (existing != null && existing.isOpen) {
      return existing;
    }
    final instance = Isar._(name, schemas);
    _instances[name] = instance;
    return instance;
  }

  IsarCollection<T> collection<T>() {
    final col = _collections[T];
    if (col == null) {
      throw IsarError('Collection for type $T is not registered.');
    }
    return col as IsarCollection<T>;
  }

  Future<T> writeTxn<T>(
    Future<T> Function() callback, {
    bool silent = false,
  }) async {
    return await callback();
  }

  T writeTxnSync<T>(
    T Function() callback, {
    bool silent = false,
  }) {
    return callback();
  }

  Future<T> txn<T>(Future<T> Function() callback) async {
    return await callback();
  }

  T txnSync<T>(T Function() callback) {
    return callback();
  }

  Future<void> clear() async {
    for (final col in _collections.values) {
      col.clearSync();
    }
  }

  Future<bool> close({bool deleteFromDisk = false}) async {
    if (!_isOpen) return false;
    _isOpen = false;
    _instances.remove(name);
    for (final col in _collections.values) {
      if (deleteFromDisk) col.clearSync();
      await col._changes.close();
    }
    return true;
  }
}
