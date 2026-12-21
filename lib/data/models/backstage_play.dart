import 'dart:convert';

enum BackstagePlayCategory {
  sabotage,
  showBooster,
  lockerRoom,
}

enum BackstagePlayType {
  leakToDirtSheets,
  counterProgramSlot,
  greaseVenueBooker,
  backroomTampering,
  surpriseLegendCameo,
  overrideBroadcastTruck,
  offScriptShootPromo,
  montrealScrewjob,
  privateTrainerIceBaths,
  underTheTableEnvelope,
}

class BackstagePlaySpec {
  final BackstagePlayType type;
  final String title;
  final BackstagePlayCategory category;
  final int cost;
  final bool isDirty;
  final bool isPpvCycleLimited;
  final String shortEffect;
  final String riskNote;
  final String flavorLine;
  final bool requiresPromoSlot;
  final bool requiresRosterTargets;
  final bool requiresHoldoutTarget;
  final bool targetsMainEvent;
  final int minTargets;
  final int maxTargets;

  const BackstagePlaySpec({
    required this.type,
    required this.title,
    required this.category,
    required this.cost,
    required this.isDirty,
    required this.isPpvCycleLimited,
    required this.shortEffect,
    required this.riskNote,
    required this.flavorLine,
    this.requiresPromoSlot = false,
    this.requiresRosterTargets = false,
    this.requiresHoldoutTarget = false,
    this.targetsMainEvent = false,
    this.minTargets = 0,
    this.maxTargets = 0,
  });

  bool get isImmediateLockerRoom => category == BackstagePlayCategory.lockerRoom;
}

class BackstagePlayCatalog {
  static const Map<BackstagePlayType, BackstagePlaySpec> _specs = {
    BackstagePlayType.leakToDirtSheets: BackstagePlaySpec(
      type: BackstagePlayType.leakToDirtSheets,
      title: 'Leak to the Dirt Sheets',
      category: BackstagePlayCategory.sabotage,
      cost: 2500,
      isDirty: true,
      isPpvCycleLimited: false,
      shortEffect: 'Drop Empire Wrestling show rating by -0.45★ this week.',
      riskNote: '20% chance Empire retaliates on the next PPV week.',
      flavorLine: '"Off the record? Their main event fell apart in rehearsals."',
    ),
    BackstagePlayType.counterProgramSlot: BackstagePlaySpec(
      type: BackstagePlayType.counterProgramSlot,
      title: 'Counter-Program Slot',
      category: BackstagePlayCategory.sabotage,
      cost: 4000,
      isDirty: false,
      isPpvCycleLimited: false,
      shortEffect:
          'If your Main Event hits 4.0★+, siphon 15% of Empire weekly fan growth.',
      riskNote: 'No dirty scandal risk — requires a 4.0★+ Main Event to cash in.',
      flavorLine: '"Go live opposite their biggest segment and steal the channel."',
    ),
    BackstagePlayType.greaseVenueBooker: BackstagePlaySpec(
      type: BackstagePlayType.greaseVenueBooker,
      title: 'Grease the Venue Booker',
      category: BackstagePlayCategory.sabotage,
      cost: 5000,
      isDirty: true,
      isPpvCycleLimited: false,
      shortEffect: 'Hard-cap Empire Wrestling show rating at 3.75★ this week.',
      riskNote: '25% exposure risk: Dirt Sheet scandal & -5 Reputation.',
      flavorLine: '"Funny how their lighting rig got double-booked across town."',
    ),
    BackstagePlayType.backroomTampering: BackstagePlaySpec(
      type: BackstagePlayType.backroomTampering,
      title: 'Backroom Tampering',
      category: BackstagePlayCategory.sabotage,
      cost: 3500,
      isDirty: true,
      isPpvCycleLimited: false,
      shortEffect:
          'Rattle Empire\'s #1 star (-15 Morale, excluded from weekly star-power average).',
      riskNote: 'Triggers +25% Rival poach aggression against your roster for 2 weeks.',
      flavorLine: '"Just tell their top draw our office door is always open."',
    ),
    BackstagePlayType.surpriseLegendCameo: BackstagePlaySpec(
      type: BackstagePlayType.surpriseLegendCameo,
      title: 'Surprise Legend Cameo',
      category: BackstagePlayCategory.showBooster,
      cost: 6000,
      isDirty: false,
      isPpvCycleLimited: true,
      shortEffect:
          '+0.60★ to Main Event (clamped 5.0★) +10% gate & attendance; counters Rival Leak.',
      riskNote: 'Heavy Show Play — limited to 1 per 4-week PPV cycle.',
      flavorLine: '"Kill the arena lights and hit the glass shatter."',
    ),
    BackstagePlayType.overrideBroadcastTruck: BackstagePlaySpec(
      type: BackstagePlayType.overrideBroadcastTruck,
      title: 'Override Broadcast Truck',
      category: BackstagePlayCategory.showBooster,
      cost: 3000,
      isDirty: false,
      isPpvCycleLimited: true,
      shortEffect:
          'Raise Broadcast Tech rating cap by +0.5★ this week & nullify Rival Dirt Sheet Leak.',
      riskNote: 'Heavy Show Play — limited to 1 per 4-week PPV cycle.',
      flavorLine: '"Push every camera crane into the red — we\'re going prime time."',
    ),
    BackstagePlayType.offScriptShootPromo: BackstagePlaySpec(
      type: BackstagePlayType.offScriptShootPromo,
      title: 'Off-Script Shoot Promo',
      category: BackstagePlayCategory.showBooster,
      cost: 1500,
      isDirty: true,
      isPpvCycleLimited: false,
      shortEffect:
          'Targeted Promo gains +0.50★ & +30 Rivalry Heat for its participants.',
      riskNote: 'Participants with Greed 60+ lose -10 Morale from locker-room heat.',
      flavorLine: '"Tear up the script. Hand them a live mic and step back."',
      requiresPromoSlot: true,
    ),
    BackstagePlayType.montrealScrewjob: BackstagePlaySpec(
      type: BackstagePlayType.montrealScrewjob,
      title: 'The Montreal Screwjob',
      category: BackstagePlayCategory.showBooster,
      cost: 0,
      isDirty: true,
      isPpvCycleLimited: true,
      shortEffect:
          'Force Main Event title change, spike Rivalry Heat to 100 & bank +0.40★ Fallout next week.',
      riskNote:
          'Loser drops -25 Morale and sends an angry Rematch Demand. 1 per PPV cycle.',
      flavorLine: '"Ring the damn bell. We\'ll deal with the locker room tomorrow."',
      targetsMainEvent: true,
    ),
    BackstagePlayType.privateTrainerIceBaths: BackstagePlaySpec(
      type: BackstagePlayType.privateTrainerIceBaths,
      title: 'Private Trainer & Ice Baths',
      category: BackstagePlayCategory.lockerRoom,
      cost: 2500,
      isDirty: false,
      isPpvCycleLimited: false,
      shortEffect:
          'Immediately restore +35 Stamina (up to 100%) and grant injury immunity this week for 1–3 stars.',
      riskNote: 'Immediate Locker Room play — locks your weekly Backstage Play slot.',
      flavorLine: '"Cold plunge, sports massage, and nobody pulls a hamstring tonight."',
      requiresRosterTargets: true,
      minTargets: 1,
      maxTargets: 3,
    ),
    BackstagePlayType.underTheTableEnvelope: BackstagePlaySpec(
      type: BackstagePlayType.underTheTableEnvelope,
      title: 'Under-the-Table Envelope',
      category: BackstagePlayCategory.lockerRoom,
      cost: 3000,
      isDirty: true,
      isPpvCycleLimited: false,
      shortEffect:
          'Immediately end 1 star\'s Holdout, set Morale to 70 & add 8-week holdout cooldown without raising base salary.',
      riskNote: 'Requires an active Holdout star. Locks your weekly Backstage Play slot.',
      flavorLine: '"No lawyers, no contract rewrite — just an unmarked envelope."',
      requiresHoldoutTarget: true,
      minTargets: 1,
      maxTargets: 1,
    ),
  };

  static List<BackstagePlaySpec> get all =>
      BackstagePlayType.values.map((t) => _specs[t]!).toList(growable: false);

  static BackstagePlaySpec forType(BackstagePlayType type) => _specs[type]!;

  static List<BackstagePlaySpec> byCategory(BackstagePlayCategory category) =>
      all.where((s) => s.category == category).toList(growable: false);

  static String categoryLabel(BackstagePlayCategory category) {
    switch (category) {
      case BackstagePlayCategory.sabotage:
        return 'SABOTAGE';
      case BackstagePlayCategory.showBooster:
        return 'SHOW BOOSTER';
      case BackstagePlayCategory.lockerRoom:
        return 'LOCKER ROOM';
    }
  }

  static String rivalCounterPlayHeadline(
    BackstagePlayType play, {
    String? targetWrestlerName,
  }) {
    switch (play) {
      case BackstagePlayType.leakToDirtSheets:
        return 'EMPIRE LEAKS SCW FINISHES TO DIRT SHEETS (-0.30★ SHOW PENALTY UNLESS COUNTERED)';
      case BackstagePlayType.backroomTampering:
        final star = (targetWrestlerName != null && targetWrestlerName.isNotEmpty)
            ? targetWrestlerName.toUpperCase()
            : 'YOUR TOP NON-CHAMPION';
        return 'EMPIRE CAUGHT TAMPERING WITH $star (-10 MORALE ON SHOW NIGHT)';
      case BackstagePlayType.counterProgramSlot:
        return 'EMPIRE RUNS HOTSHOT COUNTER-PROGRAMMING (+0.35★ RIVAL BOOST THIS WEEK)';
      default:
        return 'EMPIRE WRESTLING LAUNCHES BACKSTAGE COUNTER-PLAY!';
    }
  }

  static String rivalCounterPlayCounterHint(BackstagePlayType play) {
    switch (play) {
      case BackstagePlayType.leakToDirtSheets:
        return 'Counter with Override Broadcast Truck or Surprise Legend Cameo.';
      case BackstagePlayType.backroomTampering:
        return 'Protect locker-room morale or fire back with Sabotage.';
      case BackstagePlayType.counterProgramSlot:
        return 'Bring your heaviest PPV main event or Sabotage Empire\'s rating.';
      default:
        return 'Prepare your Backstage Briefcase before going live.';
    }
  }
}

class BackstagePersistentState {
  final List<BackstagePlayType> briefcasePlays;
  final BackstagePlayType? activePlayThisWeek;
  final int? activePlayTargetMatchIndex;
  final List<int> activePlayTargetWrestlerIds;
  final int lastPpvCycleHeavyPlayUsed;
  final double nextWeekFalloutRatingBonus;
  final int rivalPoachAggressionBoostWeeks;
  final int ratingsWarWinStreak;
  final BackstagePlayType? activeRivalCounterPlay;
  final String? rivalCounterPlayHeadline;
  final bool pendingRivalRetaliation;
  final List<int> injuryImmuneWrestlerIds;

  const BackstagePersistentState({
    this.briefcasePlays = const [],
    this.activePlayThisWeek,
    this.activePlayTargetMatchIndex,
    this.activePlayTargetWrestlerIds = const [],
    this.lastPpvCycleHeavyPlayUsed = -1,
    this.nextWeekFalloutRatingBonus = 0.0,
    this.rivalPoachAggressionBoostWeeks = 0,
    this.ratingsWarWinStreak = 0,
    this.activeRivalCounterPlay,
    this.rivalCounterPlayHeadline,
    this.pendingRivalRetaliation = false,
    this.injuryImmuneWrestlerIds = const [],
  });
}

class BackstageStateCodec {
  static BackstagePlayType? _parseType(dynamic raw) {
    if (raw is! String || raw.isEmpty) return null;
    for (final v in BackstagePlayType.values) {
      if (v.name == raw) return v;
    }
    return null;
  }

  static String encode(BackstagePersistentState data) {
    final map = <String, dynamic>{
      'briefcasePlays': data.briefcasePlays.map((e) => e.name).toList(),
      'activePlayThisWeek': data.activePlayThisWeek?.name,
      'activePlayTargetMatchIndex': data.activePlayTargetMatchIndex,
      'activePlayTargetWrestlerIds': data.activePlayTargetWrestlerIds,
      'lastPpvCycleHeavyPlayUsed': data.lastPpvCycleHeavyPlayUsed,
      'nextWeekFalloutRatingBonus': data.nextWeekFalloutRatingBonus,
      'rivalPoachAggressionBoostWeeks': data.rivalPoachAggressionBoostWeeks,
      'ratingsWarWinStreak': data.ratingsWarWinStreak,
      'activeRivalCounterPlay': data.activeRivalCounterPlay?.name,
      'rivalCounterPlayHeadline': data.rivalCounterPlayHeadline,
      'pendingRivalRetaliation': data.pendingRivalRetaliation,
      'injuryImmuneWrestlerIds': data.injuryImmuneWrestlerIds,
    };
    return jsonEncode(map);
  }

  static BackstagePersistentState decode(String? rawJson) {
    if (rawJson == null || rawJson.trim().isEmpty) {
      return const BackstagePersistentState();
    }
    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is! Map<String, dynamic>) {
        return const BackstagePersistentState();
      }

      final List<BackstagePlayType> plays = [];
      final rawPlays = decoded['briefcasePlays'];
      if (rawPlays is List) {
        for (final item in rawPlays) {
          final parsed = _parseType(item);
          if (parsed != null && plays.length < 3) {
            plays.add(parsed);
          }
        }
      }

      final List<int> targetIds = [];
      final rawTargetIds = decoded['activePlayTargetWrestlerIds'];
      if (rawTargetIds is List) {
        for (final id in rawTargetIds) {
          if (id is int) targetIds.add(id);
        }
      }

      final List<int> immuneIds = [];
      final rawImmuneIds = decoded['injuryImmuneWrestlerIds'];
      if (rawImmuneIds is List) {
        for (final id in rawImmuneIds) {
          if (id is int) immuneIds.add(id);
        }
      }

      return BackstagePersistentState(
        briefcasePlays: plays,
        activePlayThisWeek: _parseType(decoded['activePlayThisWeek']),
        activePlayTargetMatchIndex: decoded['activePlayTargetMatchIndex'] is int
            ? decoded['activePlayTargetMatchIndex'] as int
            : null,
        activePlayTargetWrestlerIds: targetIds,
        lastPpvCycleHeavyPlayUsed: decoded['lastPpvCycleHeavyPlayUsed'] is int
            ? decoded['lastPpvCycleHeavyPlayUsed'] as int
            : -1,
        nextWeekFalloutRatingBonus:
            (decoded['nextWeekFalloutRatingBonus'] is num)
                ? (decoded['nextWeekFalloutRatingBonus'] as num).toDouble()
                : 0.0,
        rivalPoachAggressionBoostWeeks:
            decoded['rivalPoachAggressionBoostWeeks'] is int
                ? decoded['rivalPoachAggressionBoostWeeks'] as int
                : 0,
        ratingsWarWinStreak: decoded['ratingsWarWinStreak'] is int
            ? decoded['ratingsWarWinStreak'] as int
            : 0,
        activeRivalCounterPlay: _parseType(decoded['activeRivalCounterPlay']),
        rivalCounterPlayHeadline: decoded['rivalCounterPlayHeadline'] is String
            ? decoded['rivalCounterPlayHeadline'] as String
            : null,
        pendingRivalRetaliation: decoded['pendingRivalRetaliation'] == true,
        injuryImmuneWrestlerIds: immuneIds,
      );
    } catch (_) {
      return const BackstagePersistentState();
    }
  }
}
