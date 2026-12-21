// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wrestler.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetWrestlerCollection on Isar {
  IsarCollection<Wrestler> get wrestlers => this.collection();
}

const WrestlerSchema = CollectionSchema(
  name: r'Wrestler',
  id: (-1525385695 * 0x100000000) + 4241855569,
  properties: {
    r'academyReadyWeeks': PropertySchema(
      id: 0,
      name: r'academyReadyWeeks',
      type: IsarType.long,
    ),
    r'activePromise': PropertySchema(
      id: 1,
      name: r'activePromise',
      type: IsarType.string,
    ),
    r'age': PropertySchema(
      id: 2,
      name: r'age',
      type: IsarType.long,
    ),
    r'bonusEmailCooldownUntilWeek': PropertySchema(
      id: 3,
      name: r'bonusEmailCooldownUntilWeek',
      type: IsarType.long,
    ),
    r'cardPosition': PropertySchema(
      id: 4,
      name: r'cardPosition',
      type: IsarType.string,
    ),
    r'careerMileage': PropertySchema(
      id: 5,
      name: r'careerMileage',
      type: IsarType.long,
    ),
    r'companyId': PropertySchema(
      id: 6,
      name: r'companyId',
      type: IsarType.long,
    ),
    r'condition': PropertySchema(
      id: 7,
      name: r'condition',
      type: IsarType.long,
    ),
    r'contractType': PropertySchema(
      id: 8,
      name: r'contractType',
      type: IsarType.byte,
      enumMap: _WrestlercontractTypeEnumValueMap,
    ),
    r'contractWeeks': PropertySchema(
      id: 9,
      name: r'contractWeeks',
      type: IsarType.long,
    ),
    r'contractedPop': PropertySchema(
      id: 10,
      name: r'contractedPop',
      type: IsarType.long,
    ),
    r'cooldownUntilWeek': PropertySchema(
      id: 11,
      name: r'cooldownUntilWeek',
      type: IsarType.long,
    ),
    r'desireToWin': PropertySchema(
      id: 12,
      name: r'desireToWin',
      type: IsarType.long,
    ),
    r'finisherName': PropertySchema(
      id: 13,
      name: r'finisherName',
      type: IsarType.string,
    ),
    r'gimmickStaleness': PropertySchema(
      id: 14,
      name: r'gimmickStaleness',
      type: IsarType.long,
    ),
    r'greed': PropertySchema(
      id: 15,
      name: r'greed',
      type: IsarType.long,
    ),
    r'hasCreativeControl': PropertySchema(
      id: 16,
      name: r'hasCreativeControl',
      type: IsarType.bool,
    ),
    r'holdoutCooldownUntilWeek': PropertySchema(
      id: 17,
      name: r'holdoutCooldownUntilWeek',
      type: IsarType.long,
    ),
    r'imagePath': PropertySchema(
      id: 18,
      name: r'imagePath',
      type: IsarType.string,
    ),
    r'imageUrl': PropertySchema(
      id: 19,
      name: r'imageUrl',
      type: IsarType.string,
    ),
    r'injuryWeeks': PropertySchema(
      id: 20,
      name: r'injuryWeeks',
      type: IsarType.long,
    ),
    r'isChampion': PropertySchema(
      id: 21,
      name: r'isChampion',
      type: IsarType.bool,
    ),
    r'isHeel': PropertySchema(
      id: 22,
      name: r'isHeel',
      type: IsarType.bool,
    ),
    r'isHoldingOut': PropertySchema(
      id: 23,
      name: r'isHoldingOut',
      type: IsarType.bool,
    ),
    r'isInAcademy': PropertySchema(
      id: 24,
      name: r'isInAcademy',
      type: IsarType.bool,
    ),
    r'isInRehabSlot': PropertySchema(
      id: 25,
      name: r'isInRehabSlot',
      type: IsarType.bool,
    ),
    r'isInjured': PropertySchema(
      id: 26,
      name: r'isInjured',
      type: IsarType.bool,
    ),
    r'isOnIR': PropertySchema(
      id: 27,
      name: r'isOnIR',
      type: IsarType.bool,
    ),
    r'isRetired': PropertySchema(
      id: 28,
      name: r'isRetired',
      type: IsarType.bool,
    ),
    r'isRookie': PropertySchema(
      id: 29,
      name: r'isRookie',
      type: IsarType.bool,
    ),
    r'isScouted': PropertySchema(
      id: 30,
      name: r'isScouted',
      type: IsarType.bool,
    ),
    r'isTVChampion': PropertySchema(
      id: 31,
      name: r'isTVChampion',
      type: IsarType.bool,
    ),
    r'lossStreak': PropertySchema(
      id: 32,
      name: r'lossStreak',
      type: IsarType.long,
    ),
    r'loyalty': PropertySchema(
      id: 33,
      name: r'loyalty',
      type: IsarType.long,
    ),
    r'matchesWorked': PropertySchema(
      id: 34,
      name: r'matchesWorked',
      type: IsarType.long,
    ),
    r'micSkill': PropertySchema(
      id: 35,
      name: r'micSkill',
      type: IsarType.long,
    ),
    r'morale': PropertySchema(
      id: 36,
      name: r'morale',
      type: IsarType.long,
    ),
    r'name': PropertySchema(
      id: 37,
      name: r'name',
      type: IsarType.string,
    ),
    r'nickname': PropertySchema(
      id: 38,
      name: r'nickname',
      type: IsarType.string,
    ),
    r'pop': PropertySchema(
      id: 39,
      name: r'pop',
      type: IsarType.long,
    ),
    r'popPotential': PropertySchema(
      id: 40,
      name: r'popPotential',
      type: IsarType.long,
    ),
    r'potentialSkill': PropertySchema(
      id: 41,
      name: r'potentialSkill',
      type: IsarType.long,
    ),
    r'promiseDeadline': PropertySchema(
      id: 42,
      name: r'promiseDeadline',
      type: IsarType.long,
    ),
    r'region': PropertySchema(
      id: 43,
      name: r'region',
      type: IsarType.string,
    ),
    r'retirementWeeksLeft': PropertySchema(
      id: 44,
      name: r'retirementWeeksLeft',
      type: IsarType.long,
    ),
    r'ringSkill': PropertySchema(
      id: 45,
      name: r'ringSkill',
      type: IsarType.long,
    ),
    r'salary': PropertySchema(
      id: 46,
      name: r'salary',
      type: IsarType.long,
    ),
    r'stamina': PropertySchema(
      id: 47,
      name: r'stamina',
      type: IsarType.long,
    ),
    r'style': PropertySchema(
      id: 48,
      name: r'style',
      type: IsarType.byte,
      enumMap: _WrestlerstyleEnumValueMap,
    ),
    r'upfrontBonus': PropertySchema(
      id: 49,
      name: r'upfrontBonus',
      type: IsarType.long,
    ),
    r'weeksUnbooked': PropertySchema(
      id: 50,
      name: r'weeksUnbooked',
      type: IsarType.long,
    ),
    r'winStreak': PropertySchema(
      id: 51,
      name: r'winStreak',
      type: IsarType.long,
    )
  },
  estimateSize: _wrestlerEstimateSize,
  serialize: _wrestlerSerialize,
  deserialize: _wrestlerDeserialize,
  deserializeProp: _wrestlerDeserializeProp,
  idName: r'id',
  indexes: {},
  links: {},
  embeddedSchemas: {},
  getId: _wrestlerGetId,
  getLinks: _wrestlerGetLinks,
  attach: _wrestlerAttach,
  version: '3.1.0+1',
);

int _wrestlerEstimateSize(
  Wrestler object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.activePromise.length * 3;
  bytesCount += 3 + object.cardPosition.length * 3;
  {
    final value = object.finisherName;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.imagePath;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.imageUrl;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.name.length * 3;
  {
    final value = object.nickname;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.region;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  return bytesCount;
}

void _wrestlerSerialize(
  Wrestler object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeLong(offsets[0], object.academyReadyWeeks);
  writer.writeString(offsets[1], object.activePromise);
  writer.writeLong(offsets[2], object.age);
  writer.writeLong(offsets[3], object.bonusEmailCooldownUntilWeek);
  writer.writeString(offsets[4], object.cardPosition);
  writer.writeLong(offsets[5], object.careerMileage);
  writer.writeLong(offsets[6], object.companyId);
  writer.writeLong(offsets[7], object.condition);
  writer.writeByte(offsets[8], object.contractType.index);
  writer.writeLong(offsets[9], object.contractWeeks);
  writer.writeLong(offsets[10], object.contractedPop);
  writer.writeLong(offsets[11], object.cooldownUntilWeek);
  writer.writeLong(offsets[12], object.desireToWin);
  writer.writeString(offsets[13], object.finisherName);
  writer.writeLong(offsets[14], object.gimmickStaleness);
  writer.writeLong(offsets[15], object.greed);
  writer.writeBool(offsets[16], object.hasCreativeControl);
  writer.writeLong(offsets[17], object.holdoutCooldownUntilWeek);
  writer.writeString(offsets[18], object.imagePath);
  writer.writeString(offsets[19], object.imageUrl);
  writer.writeLong(offsets[20], object.injuryWeeks);
  writer.writeBool(offsets[21], object.isChampion);
  writer.writeBool(offsets[22], object.isHeel);
  writer.writeBool(offsets[23], object.isHoldingOut);
  writer.writeBool(offsets[24], object.isInAcademy);
  writer.writeBool(offsets[25], object.isInRehabSlot);
  writer.writeBool(offsets[26], object.isInjured);
  writer.writeBool(offsets[27], object.isOnIR);
  writer.writeBool(offsets[28], object.isRetired);
  writer.writeBool(offsets[29], object.isRookie);
  writer.writeBool(offsets[30], object.isScouted);
  writer.writeBool(offsets[31], object.isTVChampion);
  writer.writeLong(offsets[32], object.lossStreak);
  writer.writeLong(offsets[33], object.loyalty);
  writer.writeLong(offsets[34], object.matchesWorked);
  writer.writeLong(offsets[35], object.micSkill);
  writer.writeLong(offsets[36], object.morale);
  writer.writeString(offsets[37], object.name);
  writer.writeString(offsets[38], object.nickname);
  writer.writeLong(offsets[39], object.pop);
  writer.writeLong(offsets[40], object.popPotential);
  writer.writeLong(offsets[41], object.potentialSkill);
  writer.writeLong(offsets[42], object.promiseDeadline);
  writer.writeString(offsets[43], object.region);
  writer.writeLong(offsets[44], object.retirementWeeksLeft);
  writer.writeLong(offsets[45], object.ringSkill);
  writer.writeLong(offsets[46], object.salary);
  writer.writeLong(offsets[47], object.stamina);
  writer.writeByte(offsets[48], object.style.index);
  writer.writeLong(offsets[49], object.upfrontBonus);
  writer.writeLong(offsets[50], object.weeksUnbooked);
  writer.writeLong(offsets[51], object.winStreak);
}

Wrestler _wrestlerDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = Wrestler();
  object.academyReadyWeeks = reader.readLongOrNull(offsets[0]);
  object.activePromise = reader.readString(offsets[1]);
  object.age = reader.readLongOrNull(offsets[2]);
  object.bonusEmailCooldownUntilWeek = reader.readLong(offsets[3]);
  object.cardPosition = reader.readString(offsets[4]);
  object.careerMileage = reader.readLongOrNull(offsets[5]);
  object.companyId = reader.readLong(offsets[6]);
  object.condition = reader.readLong(offsets[7]);
  object.contractType =
      _WrestlercontractTypeValueEnumMap[reader.readByteOrNull(offsets[8])] ??
          ContractType.standard;
  object.contractWeeks = reader.readLong(offsets[9]);
  object.contractedPop = reader.readLong(offsets[10]);
  object.cooldownUntilWeek = reader.readLong(offsets[11]);
  object.desireToWin = reader.readLong(offsets[12]);
  object.finisherName = reader.readStringOrNull(offsets[13]);
  object.gimmickStaleness = reader.readLong(offsets[14]);
  object.greed = reader.readLong(offsets[15]);
  object.hasCreativeControl = reader.readBool(offsets[16]);
  object.holdoutCooldownUntilWeek = reader.readLong(offsets[17]);
  object.id = id;
  object.imagePath = reader.readStringOrNull(offsets[18]);
  object.imageUrl = reader.readStringOrNull(offsets[19]);
  object.injuryWeeks = reader.readLong(offsets[20]);
  object.isChampion = reader.readBool(offsets[21]);
  object.isHeel = reader.readBool(offsets[22]);
  object.isHoldingOut = reader.readBool(offsets[23]);
  object.isInAcademy = reader.readBoolOrNull(offsets[24]);
  object.isInRehabSlot = reader.readBoolOrNull(offsets[25]);
  object.isInjured = reader.readBool(offsets[26]);
  object.isOnIR = reader.readBool(offsets[27]);
  object.isRetired = reader.readBoolOrNull(offsets[28]);
  object.isRookie = reader.readBool(offsets[29]);
  object.isScouted = reader.readBool(offsets[30]);
  object.isTVChampion = reader.readBool(offsets[31]);
  object.lossStreak = reader.readLongOrNull(offsets[32]);
  object.loyalty = reader.readLong(offsets[33]);
  object.matchesWorked = reader.readLong(offsets[34]);
  object.micSkill = reader.readLong(offsets[35]);
  object.morale = reader.readLong(offsets[36]);
  object.name = reader.readString(offsets[37]);
  object.nickname = reader.readStringOrNull(offsets[38]);
  object.pop = reader.readLong(offsets[39]);
  object.popPotential = reader.readLong(offsets[40]);
  object.potentialSkill = reader.readLong(offsets[41]);
  object.promiseDeadline = reader.readLong(offsets[42]);
  object.region = reader.readStringOrNull(offsets[43]);
  object.retirementWeeksLeft = reader.readLongOrNull(offsets[44]);
  object.ringSkill = reader.readLong(offsets[45]);
  object.salary = reader.readLong(offsets[46]);
  object.stamina = reader.readLong(offsets[47]);
  object.style =
      _WrestlerstyleValueEnumMap[reader.readByteOrNull(offsets[48])] ??
          WrestlingStyle.brawler;
  object.upfrontBonus = reader.readLong(offsets[49]);
  object.weeksUnbooked = reader.readLongOrNull(offsets[50]);
  object.winStreak = reader.readLongOrNull(offsets[51]);
  return object;
}

P _wrestlerDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readLongOrNull(offset)) as P;
    case 1:
      return (reader.readString(offset)) as P;
    case 2:
      return (reader.readLongOrNull(offset)) as P;
    case 3:
      return (reader.readLong(offset)) as P;
    case 4:
      return (reader.readString(offset)) as P;
    case 5:
      return (reader.readLongOrNull(offset)) as P;
    case 6:
      return (reader.readLong(offset)) as P;
    case 7:
      return (reader.readLong(offset)) as P;
    case 8:
      return (_WrestlercontractTypeValueEnumMap[
              reader.readByteOrNull(offset)] ??
          ContractType.standard) as P;
    case 9:
      return (reader.readLong(offset)) as P;
    case 10:
      return (reader.readLong(offset)) as P;
    case 11:
      return (reader.readLong(offset)) as P;
    case 12:
      return (reader.readLong(offset)) as P;
    case 13:
      return (reader.readStringOrNull(offset)) as P;
    case 14:
      return (reader.readLong(offset)) as P;
    case 15:
      return (reader.readLong(offset)) as P;
    case 16:
      return (reader.readBool(offset)) as P;
    case 17:
      return (reader.readLong(offset)) as P;
    case 18:
      return (reader.readStringOrNull(offset)) as P;
    case 19:
      return (reader.readStringOrNull(offset)) as P;
    case 20:
      return (reader.readLong(offset)) as P;
    case 21:
      return (reader.readBool(offset)) as P;
    case 22:
      return (reader.readBool(offset)) as P;
    case 23:
      return (reader.readBool(offset)) as P;
    case 24:
      return (reader.readBoolOrNull(offset)) as P;
    case 25:
      return (reader.readBoolOrNull(offset)) as P;
    case 26:
      return (reader.readBool(offset)) as P;
    case 27:
      return (reader.readBool(offset)) as P;
    case 28:
      return (reader.readBoolOrNull(offset)) as P;
    case 29:
      return (reader.readBool(offset)) as P;
    case 30:
      return (reader.readBool(offset)) as P;
    case 31:
      return (reader.readBool(offset)) as P;
    case 32:
      return (reader.readLongOrNull(offset)) as P;
    case 33:
      return (reader.readLong(offset)) as P;
    case 34:
      return (reader.readLong(offset)) as P;
    case 35:
      return (reader.readLong(offset)) as P;
    case 36:
      return (reader.readLong(offset)) as P;
    case 37:
      return (reader.readString(offset)) as P;
    case 38:
      return (reader.readStringOrNull(offset)) as P;
    case 39:
      return (reader.readLong(offset)) as P;
    case 40:
      return (reader.readLong(offset)) as P;
    case 41:
      return (reader.readLong(offset)) as P;
    case 42:
      return (reader.readLong(offset)) as P;
    case 43:
      return (reader.readStringOrNull(offset)) as P;
    case 44:
      return (reader.readLongOrNull(offset)) as P;
    case 45:
      return (reader.readLong(offset)) as P;
    case 46:
      return (reader.readLong(offset)) as P;
    case 47:
      return (reader.readLong(offset)) as P;
    case 48:
      return (_WrestlerstyleValueEnumMap[reader.readByteOrNull(offset)] ??
          WrestlingStyle.brawler) as P;
    case 49:
      return (reader.readLong(offset)) as P;
    case 50:
      return (reader.readLongOrNull(offset)) as P;
    case 51:
      return (reader.readLongOrNull(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

const _WrestlercontractTypeEnumValueMap = {
  'standard': 0,
  'specialAttraction': 1,
  'partTime': 2,
};
const _WrestlercontractTypeValueEnumMap = {
  0: ContractType.standard,
  1: ContractType.specialAttraction,
  2: ContractType.partTime,
};
const _WrestlerstyleEnumValueMap = {
  'brawler': 0,
  'technician': 1,
  'highFlyer': 2,
  'powerhouse': 3,
  'giant': 4,
  'luchador': 5,
  'entertainer': 6,
  'hardcore': 7,
  'strongStyle': 8,
  'submissionSpecialist': 9,
};
const _WrestlerstyleValueEnumMap = {
  0: WrestlingStyle.brawler,
  1: WrestlingStyle.technician,
  2: WrestlingStyle.highFlyer,
  3: WrestlingStyle.powerhouse,
  4: WrestlingStyle.giant,
  5: WrestlingStyle.luchador,
  6: WrestlingStyle.entertainer,
  7: WrestlingStyle.hardcore,
  8: WrestlingStyle.strongStyle,
  9: WrestlingStyle.submissionSpecialist,
};

Id _wrestlerGetId(Wrestler object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _wrestlerGetLinks(Wrestler object) {
  return [];
}

void _wrestlerAttach(IsarCollection<dynamic> col, Id id, Wrestler object) {
  object.id = id;
}

extension WrestlerQueryWhereSort on QueryBuilder<Wrestler, Wrestler, QWhere> {
  QueryBuilder<Wrestler, Wrestler, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension WrestlerQueryWhere on QueryBuilder<Wrestler, Wrestler, QWhereClause> {
  QueryBuilder<Wrestler, Wrestler, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterWhereClause> idNotEqualTo(Id id) {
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

  QueryBuilder<Wrestler, Wrestler, QAfterWhereClause> idGreaterThan(Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterWhereClause> idLessThan(Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterWhereClause> idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: lowerId,
        includeLower: includeLower,
        upper: upperId,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension WrestlerQueryFilter
    on QueryBuilder<Wrestler, Wrestler, QFilterCondition> {
  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      academyReadyWeeksIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'academyReadyWeeks',
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      academyReadyWeeksIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'academyReadyWeeks',
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      academyReadyWeeksEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'academyReadyWeeks',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      academyReadyWeeksGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'academyReadyWeeks',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      academyReadyWeeksLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'academyReadyWeeks',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      academyReadyWeeksBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'academyReadyWeeks',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> activePromiseEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'activePromise',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      activePromiseGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'activePromise',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> activePromiseLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'activePromise',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> activePromiseBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'activePromise',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      activePromiseStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'activePromise',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> activePromiseEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'activePromise',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> activePromiseContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'activePromise',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> activePromiseMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'activePromise',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      activePromiseIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'activePromise',
        value: '',
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      activePromiseIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'activePromise',
        value: '',
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> ageIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'age',
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> ageIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'age',
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> ageEqualTo(
      int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'age',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> ageGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'age',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> ageLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'age',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> ageBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'age',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      bonusEmailCooldownUntilWeekEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'bonusEmailCooldownUntilWeek',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      bonusEmailCooldownUntilWeekGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'bonusEmailCooldownUntilWeek',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      bonusEmailCooldownUntilWeekLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'bonusEmailCooldownUntilWeek',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      bonusEmailCooldownUntilWeekBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'bonusEmailCooldownUntilWeek',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> cardPositionEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'cardPosition',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      cardPositionGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'cardPosition',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> cardPositionLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'cardPosition',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> cardPositionBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'cardPosition',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      cardPositionStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'cardPosition',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> cardPositionEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'cardPosition',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> cardPositionContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'cardPosition',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> cardPositionMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'cardPosition',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      cardPositionIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'cardPosition',
        value: '',
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      cardPositionIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'cardPosition',
        value: '',
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      careerMileageIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'careerMileage',
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      careerMileageIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'careerMileage',
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> careerMileageEqualTo(
      int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'careerMileage',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      careerMileageGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'careerMileage',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> careerMileageLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'careerMileage',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> careerMileageBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'careerMileage',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> companyIdEqualTo(
      int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'companyId',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> companyIdGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'companyId',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> companyIdLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'companyId',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> companyIdBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'companyId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> conditionEqualTo(
      int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'condition',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> conditionGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'condition',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> conditionLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'condition',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> conditionBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'condition',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> contractTypeEqualTo(
      ContractType value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'contractType',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      contractTypeGreaterThan(
    ContractType value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'contractType',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> contractTypeLessThan(
    ContractType value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'contractType',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> contractTypeBetween(
    ContractType lower,
    ContractType upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'contractType',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> contractWeeksEqualTo(
      int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'contractWeeks',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      contractWeeksGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'contractWeeks',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> contractWeeksLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'contractWeeks',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> contractWeeksBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'contractWeeks',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> contractedPopEqualTo(
      int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'contractedPop',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      contractedPopGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'contractedPop',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> contractedPopLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'contractedPop',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> contractedPopBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'contractedPop',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      cooldownUntilWeekEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'cooldownUntilWeek',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      cooldownUntilWeekGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'cooldownUntilWeek',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      cooldownUntilWeekLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'cooldownUntilWeek',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      cooldownUntilWeekBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'cooldownUntilWeek',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> desireToWinEqualTo(
      int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'desireToWin',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      desireToWinGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'desireToWin',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> desireToWinLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'desireToWin',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> desireToWinBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'desireToWin',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> finisherNameIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'finisherName',
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      finisherNameIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'finisherName',
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> finisherNameEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'finisherName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      finisherNameGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'finisherName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> finisherNameLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'finisherName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> finisherNameBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'finisherName',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      finisherNameStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'finisherName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> finisherNameEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'finisherName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> finisherNameContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'finisherName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> finisherNameMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'finisherName',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      finisherNameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'finisherName',
        value: '',
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      finisherNameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'finisherName',
        value: '',
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      gimmickStalenessEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'gimmickStaleness',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      gimmickStalenessGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'gimmickStaleness',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      gimmickStalenessLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'gimmickStaleness',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      gimmickStalenessBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'gimmickStaleness',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> greedEqualTo(
      int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'greed',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> greedGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'greed',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> greedLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'greed',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> greedBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'greed',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      hasCreativeControlEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'hasCreativeControl',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      holdoutCooldownUntilWeekEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'holdoutCooldownUntilWeek',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      holdoutCooldownUntilWeekGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'holdoutCooldownUntilWeek',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      holdoutCooldownUntilWeekLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'holdoutCooldownUntilWeek',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      holdoutCooldownUntilWeekBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'holdoutCooldownUntilWeek',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> idGreaterThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> idLessThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> idBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'id',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> imagePathIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'imagePath',
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> imagePathIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'imagePath',
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> imagePathEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'imagePath',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> imagePathGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'imagePath',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> imagePathLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'imagePath',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> imagePathBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'imagePath',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> imagePathStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'imagePath',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> imagePathEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'imagePath',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> imagePathContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'imagePath',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> imagePathMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'imagePath',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> imagePathIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'imagePath',
        value: '',
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      imagePathIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'imagePath',
        value: '',
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> imageUrlIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'imageUrl',
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> imageUrlIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'imageUrl',
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> imageUrlEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'imageUrl',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> imageUrlGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'imageUrl',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> imageUrlLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'imageUrl',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> imageUrlBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'imageUrl',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> imageUrlStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'imageUrl',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> imageUrlEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'imageUrl',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> imageUrlContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'imageUrl',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> imageUrlMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'imageUrl',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> imageUrlIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'imageUrl',
        value: '',
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> imageUrlIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'imageUrl',
        value: '',
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> injuryWeeksEqualTo(
      int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'injuryWeeks',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      injuryWeeksGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'injuryWeeks',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> injuryWeeksLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'injuryWeeks',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> injuryWeeksBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'injuryWeeks',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> isChampionEqualTo(
      bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'isChampion',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> isHeelEqualTo(
      bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'isHeel',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> isHoldingOutEqualTo(
      bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'isHoldingOut',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> isInAcademyIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'isInAcademy',
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      isInAcademyIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'isInAcademy',
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> isInAcademyEqualTo(
      bool? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'isInAcademy',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      isInRehabSlotIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'isInRehabSlot',
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      isInRehabSlotIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'isInRehabSlot',
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> isInRehabSlotEqualTo(
      bool? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'isInRehabSlot',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> isInjuredEqualTo(
      bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'isInjured',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> isOnIREqualTo(
      bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'isOnIR',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> isRetiredIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'isRetired',
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> isRetiredIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'isRetired',
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> isRetiredEqualTo(
      bool? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'isRetired',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> isRookieEqualTo(
      bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'isRookie',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> isScoutedEqualTo(
      bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'isScouted',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> isTVChampionEqualTo(
      bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'isTVChampion',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> lossStreakIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'lossStreak',
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      lossStreakIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'lossStreak',
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> lossStreakEqualTo(
      int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'lossStreak',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> lossStreakGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'lossStreak',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> lossStreakLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'lossStreak',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> lossStreakBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'lossStreak',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> loyaltyEqualTo(
      int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'loyalty',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> loyaltyGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'loyalty',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> loyaltyLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'loyalty',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> loyaltyBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'loyalty',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> matchesWorkedEqualTo(
      int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'matchesWorked',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      matchesWorkedGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'matchesWorked',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> matchesWorkedLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'matchesWorked',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> matchesWorkedBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'matchesWorked',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> micSkillEqualTo(
      int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'micSkill',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> micSkillGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'micSkill',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> micSkillLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'micSkill',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> micSkillBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'micSkill',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> moraleEqualTo(
      int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'morale',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> moraleGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'morale',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> moraleLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'morale',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> moraleBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'morale',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> nameEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> nameGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> nameLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> nameBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'name',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> nameStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> nameEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> nameContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> nameMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'name',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> nameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'name',
        value: '',
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> nameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'name',
        value: '',
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> nicknameIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'nickname',
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> nicknameIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'nickname',
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> nicknameEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'nickname',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> nicknameGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'nickname',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> nicknameLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'nickname',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> nicknameBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'nickname',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> nicknameStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'nickname',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> nicknameEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'nickname',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> nicknameContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'nickname',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> nicknameMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'nickname',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> nicknameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'nickname',
        value: '',
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> nicknameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'nickname',
        value: '',
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> popEqualTo(
      int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'pop',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> popGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'pop',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> popLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'pop',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> popBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'pop',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> popPotentialEqualTo(
      int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'popPotential',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      popPotentialGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'popPotential',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> popPotentialLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'popPotential',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> popPotentialBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'popPotential',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> potentialSkillEqualTo(
      int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'potentialSkill',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      potentialSkillGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'potentialSkill',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      potentialSkillLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'potentialSkill',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> potentialSkillBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'potentialSkill',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      promiseDeadlineEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'promiseDeadline',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      promiseDeadlineGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'promiseDeadline',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      promiseDeadlineLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'promiseDeadline',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      promiseDeadlineBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'promiseDeadline',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> regionIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'region',
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> regionIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'region',
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> regionEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'region',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> regionGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'region',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> regionLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'region',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> regionBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'region',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> regionStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'region',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> regionEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'region',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> regionContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'region',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> regionMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'region',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> regionIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'region',
        value: '',
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> regionIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'region',
        value: '',
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      retirementWeeksLeftIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'retirementWeeksLeft',
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      retirementWeeksLeftIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'retirementWeeksLeft',
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      retirementWeeksLeftEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'retirementWeeksLeft',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      retirementWeeksLeftGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'retirementWeeksLeft',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      retirementWeeksLeftLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'retirementWeeksLeft',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      retirementWeeksLeftBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'retirementWeeksLeft',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> ringSkillEqualTo(
      int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'ringSkill',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> ringSkillGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'ringSkill',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> ringSkillLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'ringSkill',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> ringSkillBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'ringSkill',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> salaryEqualTo(
      int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'salary',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> salaryGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'salary',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> salaryLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'salary',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> salaryBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'salary',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> staminaEqualTo(
      int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'stamina',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> staminaGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'stamina',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> staminaLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'stamina',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> staminaBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'stamina',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> styleEqualTo(
      WrestlingStyle value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'style',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> styleGreaterThan(
    WrestlingStyle value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'style',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> styleLessThan(
    WrestlingStyle value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'style',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> styleBetween(
    WrestlingStyle lower,
    WrestlingStyle upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'style',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> upfrontBonusEqualTo(
      int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'upfrontBonus',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      upfrontBonusGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'upfrontBonus',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> upfrontBonusLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'upfrontBonus',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> upfrontBonusBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'upfrontBonus',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      weeksUnbookedIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'weeksUnbooked',
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      weeksUnbookedIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'weeksUnbooked',
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> weeksUnbookedEqualTo(
      int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'weeksUnbooked',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition>
      weeksUnbookedGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'weeksUnbooked',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> weeksUnbookedLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'weeksUnbooked',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> weeksUnbookedBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'weeksUnbooked',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> winStreakIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'winStreak',
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> winStreakIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'winStreak',
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> winStreakEqualTo(
      int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'winStreak',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> winStreakGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'winStreak',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> winStreakLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'winStreak',
        value: value,
      ));
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterFilterCondition> winStreakBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'winStreak',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension WrestlerQueryObject
    on QueryBuilder<Wrestler, Wrestler, QFilterCondition> {}

extension WrestlerQueryLinks
    on QueryBuilder<Wrestler, Wrestler, QFilterCondition> {}

extension WrestlerQuerySortBy on QueryBuilder<Wrestler, Wrestler, QSortBy> {
  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByAcademyReadyWeeks() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'academyReadyWeeks', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByAcademyReadyWeeksDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'academyReadyWeeks', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByActivePromise() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'activePromise', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByActivePromiseDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'activePromise', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByAge() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'age', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByAgeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'age', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy>
      sortByBonusEmailCooldownUntilWeek() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'bonusEmailCooldownUntilWeek', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy>
      sortByBonusEmailCooldownUntilWeekDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'bonusEmailCooldownUntilWeek', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByCardPosition() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cardPosition', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByCardPositionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cardPosition', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByCareerMileage() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'careerMileage', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByCareerMileageDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'careerMileage', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByCompanyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'companyId', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByCompanyIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'companyId', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByCondition() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'condition', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByConditionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'condition', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByContractType() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'contractType', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByContractTypeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'contractType', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByContractWeeks() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'contractWeeks', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByContractWeeksDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'contractWeeks', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByContractedPop() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'contractedPop', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByContractedPopDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'contractedPop', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByCooldownUntilWeek() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cooldownUntilWeek', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByCooldownUntilWeekDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cooldownUntilWeek', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByDesireToWin() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'desireToWin', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByDesireToWinDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'desireToWin', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByFinisherName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'finisherName', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByFinisherNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'finisherName', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByGimmickStaleness() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'gimmickStaleness', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByGimmickStalenessDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'gimmickStaleness', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByGreed() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'greed', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByGreedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'greed', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByHasCreativeControl() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasCreativeControl', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy>
      sortByHasCreativeControlDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasCreativeControl', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy>
      sortByHoldoutCooldownUntilWeek() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'holdoutCooldownUntilWeek', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy>
      sortByHoldoutCooldownUntilWeekDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'holdoutCooldownUntilWeek', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByImagePath() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'imagePath', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByImagePathDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'imagePath', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByImageUrl() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'imageUrl', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByImageUrlDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'imageUrl', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByInjuryWeeks() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'injuryWeeks', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByInjuryWeeksDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'injuryWeeks', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByIsChampion() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isChampion', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByIsChampionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isChampion', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByIsHeel() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isHeel', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByIsHeelDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isHeel', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByIsHoldingOut() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isHoldingOut', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByIsHoldingOutDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isHoldingOut', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByIsInAcademy() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isInAcademy', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByIsInAcademyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isInAcademy', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByIsInRehabSlot() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isInRehabSlot', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByIsInRehabSlotDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isInRehabSlot', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByIsInjured() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isInjured', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByIsInjuredDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isInjured', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByIsOnIR() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isOnIR', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByIsOnIRDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isOnIR', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByIsRetired() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isRetired', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByIsRetiredDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isRetired', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByIsRookie() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isRookie', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByIsRookieDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isRookie', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByIsScouted() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isScouted', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByIsScoutedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isScouted', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByIsTVChampion() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isTVChampion', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByIsTVChampionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isTVChampion', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByLossStreak() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lossStreak', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByLossStreakDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lossStreak', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByLoyalty() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'loyalty', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByLoyaltyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'loyalty', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByMatchesWorked() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'matchesWorked', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByMatchesWorkedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'matchesWorked', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByMicSkill() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'micSkill', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByMicSkillDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'micSkill', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByMorale() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'morale', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByMoraleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'morale', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByNickname() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'nickname', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByNicknameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'nickname', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByPop() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pop', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByPopDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pop', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByPopPotential() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'popPotential', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByPopPotentialDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'popPotential', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByPotentialSkill() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'potentialSkill', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByPotentialSkillDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'potentialSkill', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByPromiseDeadline() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'promiseDeadline', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByPromiseDeadlineDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'promiseDeadline', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByRegion() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'region', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByRegionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'region', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByRetirementWeeksLeft() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'retirementWeeksLeft', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy>
      sortByRetirementWeeksLeftDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'retirementWeeksLeft', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByRingSkill() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ringSkill', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByRingSkillDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ringSkill', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortBySalary() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'salary', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortBySalaryDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'salary', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByStamina() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'stamina', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByStaminaDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'stamina', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByStyle() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'style', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByStyleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'style', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByUpfrontBonus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'upfrontBonus', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByUpfrontBonusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'upfrontBonus', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByWeeksUnbooked() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'weeksUnbooked', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByWeeksUnbookedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'weeksUnbooked', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByWinStreak() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'winStreak', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> sortByWinStreakDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'winStreak', Sort.desc);
    });
  }
}

extension WrestlerQuerySortThenBy
    on QueryBuilder<Wrestler, Wrestler, QSortThenBy> {
  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByAcademyReadyWeeks() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'academyReadyWeeks', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByAcademyReadyWeeksDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'academyReadyWeeks', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByActivePromise() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'activePromise', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByActivePromiseDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'activePromise', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByAge() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'age', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByAgeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'age', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy>
      thenByBonusEmailCooldownUntilWeek() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'bonusEmailCooldownUntilWeek', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy>
      thenByBonusEmailCooldownUntilWeekDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'bonusEmailCooldownUntilWeek', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByCardPosition() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cardPosition', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByCardPositionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cardPosition', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByCareerMileage() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'careerMileage', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByCareerMileageDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'careerMileage', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByCompanyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'companyId', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByCompanyIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'companyId', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByCondition() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'condition', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByConditionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'condition', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByContractType() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'contractType', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByContractTypeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'contractType', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByContractWeeks() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'contractWeeks', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByContractWeeksDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'contractWeeks', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByContractedPop() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'contractedPop', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByContractedPopDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'contractedPop', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByCooldownUntilWeek() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cooldownUntilWeek', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByCooldownUntilWeekDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cooldownUntilWeek', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByDesireToWin() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'desireToWin', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByDesireToWinDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'desireToWin', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByFinisherName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'finisherName', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByFinisherNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'finisherName', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByGimmickStaleness() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'gimmickStaleness', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByGimmickStalenessDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'gimmickStaleness', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByGreed() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'greed', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByGreedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'greed', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByHasCreativeControl() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasCreativeControl', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy>
      thenByHasCreativeControlDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasCreativeControl', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy>
      thenByHoldoutCooldownUntilWeek() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'holdoutCooldownUntilWeek', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy>
      thenByHoldoutCooldownUntilWeekDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'holdoutCooldownUntilWeek', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByImagePath() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'imagePath', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByImagePathDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'imagePath', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByImageUrl() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'imageUrl', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByImageUrlDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'imageUrl', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByInjuryWeeks() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'injuryWeeks', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByInjuryWeeksDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'injuryWeeks', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByIsChampion() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isChampion', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByIsChampionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isChampion', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByIsHeel() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isHeel', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByIsHeelDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isHeel', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByIsHoldingOut() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isHoldingOut', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByIsHoldingOutDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isHoldingOut', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByIsInAcademy() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isInAcademy', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByIsInAcademyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isInAcademy', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByIsInRehabSlot() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isInRehabSlot', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByIsInRehabSlotDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isInRehabSlot', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByIsInjured() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isInjured', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByIsInjuredDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isInjured', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByIsOnIR() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isOnIR', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByIsOnIRDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isOnIR', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByIsRetired() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isRetired', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByIsRetiredDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isRetired', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByIsRookie() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isRookie', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByIsRookieDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isRookie', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByIsScouted() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isScouted', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByIsScoutedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isScouted', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByIsTVChampion() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isTVChampion', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByIsTVChampionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isTVChampion', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByLossStreak() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lossStreak', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByLossStreakDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lossStreak', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByLoyalty() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'loyalty', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByLoyaltyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'loyalty', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByMatchesWorked() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'matchesWorked', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByMatchesWorkedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'matchesWorked', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByMicSkill() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'micSkill', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByMicSkillDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'micSkill', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByMorale() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'morale', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByMoraleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'morale', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByNickname() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'nickname', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByNicknameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'nickname', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByPop() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pop', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByPopDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pop', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByPopPotential() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'popPotential', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByPopPotentialDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'popPotential', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByPotentialSkill() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'potentialSkill', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByPotentialSkillDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'potentialSkill', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByPromiseDeadline() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'promiseDeadline', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByPromiseDeadlineDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'promiseDeadline', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByRegion() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'region', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByRegionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'region', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByRetirementWeeksLeft() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'retirementWeeksLeft', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy>
      thenByRetirementWeeksLeftDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'retirementWeeksLeft', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByRingSkill() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ringSkill', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByRingSkillDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ringSkill', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenBySalary() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'salary', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenBySalaryDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'salary', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByStamina() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'stamina', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByStaminaDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'stamina', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByStyle() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'style', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByStyleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'style', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByUpfrontBonus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'upfrontBonus', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByUpfrontBonusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'upfrontBonus', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByWeeksUnbooked() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'weeksUnbooked', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByWeeksUnbookedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'weeksUnbooked', Sort.desc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByWinStreak() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'winStreak', Sort.asc);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QAfterSortBy> thenByWinStreakDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'winStreak', Sort.desc);
    });
  }
}

extension WrestlerQueryWhereDistinct
    on QueryBuilder<Wrestler, Wrestler, QDistinct> {
  QueryBuilder<Wrestler, Wrestler, QDistinct> distinctByAcademyReadyWeeks() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'academyReadyWeeks');
    });
  }

  QueryBuilder<Wrestler, Wrestler, QDistinct> distinctByActivePromise(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'activePromise',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QDistinct> distinctByAge() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'age');
    });
  }

  QueryBuilder<Wrestler, Wrestler, QDistinct>
      distinctByBonusEmailCooldownUntilWeek() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'bonusEmailCooldownUntilWeek');
    });
  }

  QueryBuilder<Wrestler, Wrestler, QDistinct> distinctByCardPosition(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'cardPosition', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QDistinct> distinctByCareerMileage() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'careerMileage');
    });
  }

  QueryBuilder<Wrestler, Wrestler, QDistinct> distinctByCompanyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'companyId');
    });
  }

  QueryBuilder<Wrestler, Wrestler, QDistinct> distinctByCondition() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'condition');
    });
  }

  QueryBuilder<Wrestler, Wrestler, QDistinct> distinctByContractType() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'contractType');
    });
  }

  QueryBuilder<Wrestler, Wrestler, QDistinct> distinctByContractWeeks() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'contractWeeks');
    });
  }

  QueryBuilder<Wrestler, Wrestler, QDistinct> distinctByContractedPop() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'contractedPop');
    });
  }

  QueryBuilder<Wrestler, Wrestler, QDistinct> distinctByCooldownUntilWeek() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'cooldownUntilWeek');
    });
  }

  QueryBuilder<Wrestler, Wrestler, QDistinct> distinctByDesireToWin() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'desireToWin');
    });
  }

  QueryBuilder<Wrestler, Wrestler, QDistinct> distinctByFinisherName(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'finisherName', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QDistinct> distinctByGimmickStaleness() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'gimmickStaleness');
    });
  }

  QueryBuilder<Wrestler, Wrestler, QDistinct> distinctByGreed() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'greed');
    });
  }

  QueryBuilder<Wrestler, Wrestler, QDistinct> distinctByHasCreativeControl() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'hasCreativeControl');
    });
  }

  QueryBuilder<Wrestler, Wrestler, QDistinct>
      distinctByHoldoutCooldownUntilWeek() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'holdoutCooldownUntilWeek');
    });
  }

  QueryBuilder<Wrestler, Wrestler, QDistinct> distinctByImagePath(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'imagePath', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QDistinct> distinctByImageUrl(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'imageUrl', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QDistinct> distinctByInjuryWeeks() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'injuryWeeks');
    });
  }

  QueryBuilder<Wrestler, Wrestler, QDistinct> distinctByIsChampion() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isChampion');
    });
  }

  QueryBuilder<Wrestler, Wrestler, QDistinct> distinctByIsHeel() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isHeel');
    });
  }

  QueryBuilder<Wrestler, Wrestler, QDistinct> distinctByIsHoldingOut() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isHoldingOut');
    });
  }

  QueryBuilder<Wrestler, Wrestler, QDistinct> distinctByIsInAcademy() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isInAcademy');
    });
  }

  QueryBuilder<Wrestler, Wrestler, QDistinct> distinctByIsInRehabSlot() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isInRehabSlot');
    });
  }

  QueryBuilder<Wrestler, Wrestler, QDistinct> distinctByIsInjured() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isInjured');
    });
  }

  QueryBuilder<Wrestler, Wrestler, QDistinct> distinctByIsOnIR() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isOnIR');
    });
  }

  QueryBuilder<Wrestler, Wrestler, QDistinct> distinctByIsRetired() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isRetired');
    });
  }

  QueryBuilder<Wrestler, Wrestler, QDistinct> distinctByIsRookie() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isRookie');
    });
  }

  QueryBuilder<Wrestler, Wrestler, QDistinct> distinctByIsScouted() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isScouted');
    });
  }

  QueryBuilder<Wrestler, Wrestler, QDistinct> distinctByIsTVChampion() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isTVChampion');
    });
  }

  QueryBuilder<Wrestler, Wrestler, QDistinct> distinctByLossStreak() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lossStreak');
    });
  }

  QueryBuilder<Wrestler, Wrestler, QDistinct> distinctByLoyalty() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'loyalty');
    });
  }

  QueryBuilder<Wrestler, Wrestler, QDistinct> distinctByMatchesWorked() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'matchesWorked');
    });
  }

  QueryBuilder<Wrestler, Wrestler, QDistinct> distinctByMicSkill() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'micSkill');
    });
  }

  QueryBuilder<Wrestler, Wrestler, QDistinct> distinctByMorale() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'morale');
    });
  }

  QueryBuilder<Wrestler, Wrestler, QDistinct> distinctByName(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'name', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QDistinct> distinctByNickname(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'nickname', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QDistinct> distinctByPop() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'pop');
    });
  }

  QueryBuilder<Wrestler, Wrestler, QDistinct> distinctByPopPotential() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'popPotential');
    });
  }

  QueryBuilder<Wrestler, Wrestler, QDistinct> distinctByPotentialSkill() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'potentialSkill');
    });
  }

  QueryBuilder<Wrestler, Wrestler, QDistinct> distinctByPromiseDeadline() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'promiseDeadline');
    });
  }

  QueryBuilder<Wrestler, Wrestler, QDistinct> distinctByRegion(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'region', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Wrestler, Wrestler, QDistinct> distinctByRetirementWeeksLeft() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'retirementWeeksLeft');
    });
  }

  QueryBuilder<Wrestler, Wrestler, QDistinct> distinctByRingSkill() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'ringSkill');
    });
  }

  QueryBuilder<Wrestler, Wrestler, QDistinct> distinctBySalary() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'salary');
    });
  }

  QueryBuilder<Wrestler, Wrestler, QDistinct> distinctByStamina() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'stamina');
    });
  }

  QueryBuilder<Wrestler, Wrestler, QDistinct> distinctByStyle() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'style');
    });
  }

  QueryBuilder<Wrestler, Wrestler, QDistinct> distinctByUpfrontBonus() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'upfrontBonus');
    });
  }

  QueryBuilder<Wrestler, Wrestler, QDistinct> distinctByWeeksUnbooked() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'weeksUnbooked');
    });
  }

  QueryBuilder<Wrestler, Wrestler, QDistinct> distinctByWinStreak() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'winStreak');
    });
  }
}

extension WrestlerQueryProperty
    on QueryBuilder<Wrestler, Wrestler, QQueryProperty> {
  QueryBuilder<Wrestler, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<Wrestler, int?, QQueryOperations> academyReadyWeeksProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'academyReadyWeeks');
    });
  }

  QueryBuilder<Wrestler, String, QQueryOperations> activePromiseProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'activePromise');
    });
  }

  QueryBuilder<Wrestler, int?, QQueryOperations> ageProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'age');
    });
  }

  QueryBuilder<Wrestler, int, QQueryOperations>
      bonusEmailCooldownUntilWeekProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'bonusEmailCooldownUntilWeek');
    });
  }

  QueryBuilder<Wrestler, String, QQueryOperations> cardPositionProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'cardPosition');
    });
  }

  QueryBuilder<Wrestler, int?, QQueryOperations> careerMileageProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'careerMileage');
    });
  }

  QueryBuilder<Wrestler, int, QQueryOperations> companyIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'companyId');
    });
  }

  QueryBuilder<Wrestler, int, QQueryOperations> conditionProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'condition');
    });
  }

  QueryBuilder<Wrestler, ContractType, QQueryOperations>
      contractTypeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'contractType');
    });
  }

  QueryBuilder<Wrestler, int, QQueryOperations> contractWeeksProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'contractWeeks');
    });
  }

  QueryBuilder<Wrestler, int, QQueryOperations> contractedPopProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'contractedPop');
    });
  }

  QueryBuilder<Wrestler, int, QQueryOperations> cooldownUntilWeekProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'cooldownUntilWeek');
    });
  }

  QueryBuilder<Wrestler, int, QQueryOperations> desireToWinProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'desireToWin');
    });
  }

  QueryBuilder<Wrestler, String?, QQueryOperations> finisherNameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'finisherName');
    });
  }

  QueryBuilder<Wrestler, int, QQueryOperations> gimmickStalenessProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'gimmickStaleness');
    });
  }

  QueryBuilder<Wrestler, int, QQueryOperations> greedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'greed');
    });
  }

  QueryBuilder<Wrestler, bool, QQueryOperations> hasCreativeControlProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'hasCreativeControl');
    });
  }

  QueryBuilder<Wrestler, int, QQueryOperations>
      holdoutCooldownUntilWeekProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'holdoutCooldownUntilWeek');
    });
  }

  QueryBuilder<Wrestler, String?, QQueryOperations> imagePathProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'imagePath');
    });
  }

  QueryBuilder<Wrestler, String?, QQueryOperations> imageUrlProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'imageUrl');
    });
  }

  QueryBuilder<Wrestler, int, QQueryOperations> injuryWeeksProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'injuryWeeks');
    });
  }

  QueryBuilder<Wrestler, bool, QQueryOperations> isChampionProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isChampion');
    });
  }

  QueryBuilder<Wrestler, bool, QQueryOperations> isHeelProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isHeel');
    });
  }

  QueryBuilder<Wrestler, bool, QQueryOperations> isHoldingOutProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isHoldingOut');
    });
  }

  QueryBuilder<Wrestler, bool?, QQueryOperations> isInAcademyProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isInAcademy');
    });
  }

  QueryBuilder<Wrestler, bool?, QQueryOperations> isInRehabSlotProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isInRehabSlot');
    });
  }

  QueryBuilder<Wrestler, bool, QQueryOperations> isInjuredProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isInjured');
    });
  }

  QueryBuilder<Wrestler, bool, QQueryOperations> isOnIRProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isOnIR');
    });
  }

  QueryBuilder<Wrestler, bool?, QQueryOperations> isRetiredProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isRetired');
    });
  }

  QueryBuilder<Wrestler, bool, QQueryOperations> isRookieProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isRookie');
    });
  }

  QueryBuilder<Wrestler, bool, QQueryOperations> isScoutedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isScouted');
    });
  }

  QueryBuilder<Wrestler, bool, QQueryOperations> isTVChampionProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isTVChampion');
    });
  }

  QueryBuilder<Wrestler, int?, QQueryOperations> lossStreakProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lossStreak');
    });
  }

  QueryBuilder<Wrestler, int, QQueryOperations> loyaltyProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'loyalty');
    });
  }

  QueryBuilder<Wrestler, int, QQueryOperations> matchesWorkedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'matchesWorked');
    });
  }

  QueryBuilder<Wrestler, int, QQueryOperations> micSkillProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'micSkill');
    });
  }

  QueryBuilder<Wrestler, int, QQueryOperations> moraleProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'morale');
    });
  }

  QueryBuilder<Wrestler, String, QQueryOperations> nameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'name');
    });
  }

  QueryBuilder<Wrestler, String?, QQueryOperations> nicknameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'nickname');
    });
  }

  QueryBuilder<Wrestler, int, QQueryOperations> popProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'pop');
    });
  }

  QueryBuilder<Wrestler, int, QQueryOperations> popPotentialProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'popPotential');
    });
  }

  QueryBuilder<Wrestler, int, QQueryOperations> potentialSkillProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'potentialSkill');
    });
  }

  QueryBuilder<Wrestler, int, QQueryOperations> promiseDeadlineProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'promiseDeadline');
    });
  }

  QueryBuilder<Wrestler, String?, QQueryOperations> regionProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'region');
    });
  }

  QueryBuilder<Wrestler, int?, QQueryOperations> retirementWeeksLeftProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'retirementWeeksLeft');
    });
  }

  QueryBuilder<Wrestler, int, QQueryOperations> ringSkillProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'ringSkill');
    });
  }

  QueryBuilder<Wrestler, int, QQueryOperations> salaryProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'salary');
    });
  }

  QueryBuilder<Wrestler, int, QQueryOperations> staminaProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'stamina');
    });
  }

  QueryBuilder<Wrestler, WrestlingStyle, QQueryOperations> styleProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'style');
    });
  }

  QueryBuilder<Wrestler, int, QQueryOperations> upfrontBonusProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'upfrontBonus');
    });
  }

  QueryBuilder<Wrestler, int?, QQueryOperations> weeksUnbookedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'weeksUnbooked');
    });
  }

  QueryBuilder<Wrestler, int?, QQueryOperations> winStreakProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'winStreak');
    });
  }
}
