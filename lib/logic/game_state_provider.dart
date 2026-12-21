import 'dart:io' show Platform; 
import 'dart:math'; 
import 'dart:convert'; 
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart'; 
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/isar_compat.dart';
import 'package:supabase_flutter/supabase_flutter.dart'; 

import '../core/constants.dart';
import '../data/isar_service.dart';
import '../data/models/wrestler.dart';
import '../data/models/match.dart';
import '../data/models/show_history.dart';
import '../data/models/game_save.dart'; 
import '../data/models/tv_network_deal.dart'; 
import '../data/models/sponsorship_deal.dart'; 
import '../data/models/financial_record.dart'; 
import '../data/models/news_item.dart';
import '../data/models/milestone.dart'; 
import '../data/models/yearly_archive.dart';
import '../data/models/backstage_play.dart';

import 'rival_provider.dart'; 
import 'promoter_provider.dart'; 
import 'settings_provider.dart';
import 'booking_provider.dart';
import 'rpg_events_engine.dart';

/// Master Ledger transaction categories for mid-week cash flows.
enum LedgerCategory {
  trainingAndScouting,
  talentBonusAndBuyout,
  capitalExpenditure,
  sponsorUpfront,
  rpgEvent,
  backstagePlay,
}

class BackstagePlayActivationResult {
  final bool ok;
  final String message;

  const BackstagePlayActivationResult({
    required this.ok,
    required this.message,
  });
}

/// Tracks all mid-week cash inflows & outflows before weekly show finalization
/// so every single dollar is captured in the Master Ledger.
class PendingWeeklyLedger {
  final int sponsorUpfrontIncome;
  final int eventIncome;
  final int trainingAndScoutingCosts;
  final int talentBonusAndBuyoutCosts;
  final int capitalExpenditures;
  final int eventExpenses;

  const PendingWeeklyLedger({
    this.sponsorUpfrontIncome = 0,
    this.eventIncome = 0,
    this.trainingAndScoutingCosts = 0,
    this.talentBonusAndBuyoutCosts = 0,
    this.capitalExpenditures = 0,
    this.eventExpenses = 0,
  });

  int get totalIncome => sponsorUpfrontIncome + eventIncome;
  int get totalExpense =>
      trainingAndScoutingCosts +
      talentBonusAndBuyoutCosts +
      capitalExpenditures +
      eventExpenses;
  int get netDelta => totalIncome - totalExpense;
  bool get hasActivity => totalIncome > 0 || totalExpense > 0;

  PendingWeeklyLedger copyWith({
    int? sponsorUpfrontIncome,
    int? eventIncome,
    int? trainingAndScoutingCosts,
    int? talentBonusAndBuyoutCosts,
    int? capitalExpenditures,
    int? eventExpenses,
  }) {
    return PendingWeeklyLedger(
      sponsorUpfrontIncome: sponsorUpfrontIncome ?? this.sponsorUpfrontIncome,
      eventIncome: eventIncome ?? this.eventIncome,
      trainingAndScoutingCosts:
          trainingAndScoutingCosts ?? this.trainingAndScoutingCosts,
      talentBonusAndBuyoutCosts:
          talentBonusAndBuyoutCosts ?? this.talentBonusAndBuyoutCosts,
      capitalExpenditures: capitalExpenditures ?? this.capitalExpenditures,
      eventExpenses: eventExpenses ?? this.eventExpenses,
    );
  }

  Map<String, dynamic> toMap() => {
        'sponsorUpfrontIncome': sponsorUpfrontIncome,
        'eventIncome': eventIncome,
        'trainingAndScoutingCosts': trainingAndScoutingCosts,
        'talentBonusAndBuyoutCosts': talentBonusAndBuyoutCosts,
        'capitalExpenditures': capitalExpenditures,
        'eventExpenses': eventExpenses,
      };

  factory PendingWeeklyLedger.fromMap(Map<String, dynamic> map) {
    return PendingWeeklyLedger(
      sponsorUpfrontIncome: map['sponsorUpfrontIncome'] ?? 0,
      eventIncome: map['eventIncome'] ?? 0,
      trainingAndScoutingCosts: map['trainingAndScoutingCosts'] ?? 0,
      talentBonusAndBuyoutCosts: map['talentBonusAndBuyoutCosts'] ?? 0,
      capitalExpenditures: map['capitalExpenditures'] ?? 0,
      eventExpenses: map['eventExpenses'] ?? 0,
    );
  }
}

class FinancialEntry {
  int week = 1;
  int year = 1;
  int incomeTickets = 0;
  int incomeMerch = 0;
  int incomeSponsors = 0;
  int incomeTvDeal = 0;
  int incomePpv = 0;
  int incomeSponsorUpfront = 0;
  int incomeEvents = 0;
  int expenseSalaries = 0;
  int expenseProduction = 0;
  int expenseRent = 0;
  int expenseFacilities = 0;
  int expenseTrainingScouting = 0;
  int expenseTalentBonuses = 0;
  int expenseCapex = 0;
  int expenseEvents = 0;
  int profit = 0;
  double showRating = 0.0;
  double rivalRating = 0.0; 
  String warResult = "DRAW"; 

  FinancialEntry();

  Map<String, dynamic> toMap() => {
    'week': week, 'year': year, 'incomeTickets': incomeTickets, 'incomeMerch': incomeMerch,
    'incomeSponsors': incomeSponsors, 'incomeTvDeal': incomeTvDeal,
    'incomePpv': incomePpv, 'incomeSponsorUpfront': incomeSponsorUpfront, 'incomeEvents': incomeEvents,
    'expenseSalaries': expenseSalaries, 'expenseProduction': expenseProduction, 'expenseRent': expenseRent,
    'expenseFacilities': expenseFacilities, 'expenseTrainingScouting': expenseTrainingScouting,
    'expenseTalentBonuses': expenseTalentBonuses, 'expenseCapex': expenseCapex, 'expenseEvents': expenseEvents,
    'profit': profit, 'showRating': showRating, 'rivalRating': rivalRating, 'warResult': warResult,
  };

  factory FinancialEntry.fromMap(Map<String, dynamic> map) {
    return FinancialEntry()
      ..week = map['week'] ?? 1
      ..year = map['year'] ?? 1
      ..incomeTickets = map['incomeTickets'] ?? 0
      ..incomeMerch = map['incomeMerch'] ?? 0
      ..incomeSponsors = map['incomeSponsors'] ?? 0
      ..incomeTvDeal = map['incomeTvDeal'] ?? 0
      ..incomePpv = map['incomePpv'] ?? 0
      ..incomeSponsorUpfront = map['incomeSponsorUpfront'] ?? 0
      ..incomeEvents = map['incomeEvents'] ?? 0
      ..expenseSalaries = map['expenseSalaries'] ?? 0
      ..expenseProduction = map['expenseProduction'] ?? 0
      ..expenseRent = map['expenseRent'] ?? 0
      ..expenseFacilities = map['expenseFacilities'] ?? 0
      ..expenseTrainingScouting = map['expenseTrainingScouting'] ?? 0
      ..expenseTalentBonuses = map['expenseTalentBonuses'] ?? 0
      ..expenseCapex = map['expenseCapex'] ?? 0
      ..expenseEvents = map['expenseEvents'] ?? 0
      ..profit = map['profit'] ?? 0
      ..showRating = (map['showRating'] ?? 0.0).toDouble()
      ..rivalRating = (map['rivalRating'] ?? 0.0).toDouble()
      ..warResult = map['warResult'] ?? "DRAW";
  }
}

class GameState {
  final String promotionName;
  final String tvShowName;
  final int cash;
  final int fans;
  final int reputation;
  final int week;
  final int year;
  final List<Match> currentCard;
  final List<String> bookedTitles; // 🚨 REPLACED titleMatchFlags
  final List<FinancialEntry> ledger;
  final List<String> ppvNames;
  final List<String> venueCustomNames; 
  
  final List<SponsorshipDeal> activeSponsors;
  final List<SponsorshipDeal> availableOffers;
  
  final TvNetworkDeal? activeTvDeal; 
  final bool isBiddingWarActive; 
  
  final bool isSandboxMode;
  final int techBroadcast; 
  final int techPyro; 
  final int techAudio;
  final int techMedical;
  final int techAcademy;
  final int venueLevel; 
  final int premierPpvIndex; 
  final bool isLoading; 
  final bool isFullGameUnlocked;
  final PendingWeeklyLedger pendingLedger;
  final Map<String, int> scoutingLimits;
  final List<String> trainedThisWeekNames;
  final int tvWarningStrikes;
  final String? activeAcademyCoach;

  // --- WAVE 1: SHOW RATING BREAKDOWN TELEMETRY ---
  final double lastShowRawAverage;
  final double lastShowPacingMod;
  final List<String> lastShowPacingNotes;
  final double lastShowProductionBonus;
  final bool lastShowWasBroadcastCapped;
  final double lastShowBroadcastCapValue;

  // --- WAVE 2: BACKSTAGE PLAYS & RIVAL COUNTER-PLAYS ---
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
  final String? lastShowBackstagePlayNote;
  final String? lastShowRivalCounterPlayNote;
  final double lastShowFalloutBonusUsed;
  final BackstagePlayType? lastEarnedBriefcasePlay;
  final String? lastEarnedBriefcaseReason;

  GameState({
    this.promotionName = "Squared Circle Wrestling",
    this.tvShowName = "Adrenaline",
    this.cash = 75000,
    this.fans = 100,
    this.reputation = 10,
    this.week = 1,
    this.year = 1,
    this.currentCard = const [],
    this.bookedTitles = const [], // 🚨 REPLACED
    this.ledger = const [],
    this.ppvNames = const [
      "Winter Warfare", "Valentine's Vengeance", "March Massacre",
      "Spring Spectacular", "Total Anarchy", "June Justice", "Summer Scorcher",
      "August Armageddon", "September Slam", "Fright Night",
      "November Nightmare", "Squared Circle Summit"
    ],
    this.venueCustomNames = const ["High School Gym", "Civic Center", "State Arena", "Global Stadium"],
    this.activeSponsors = const [],
    this.availableOffers = const [], 
    
    this.activeTvDeal,
    this.isBiddingWarActive = false,

    this.isSandboxMode = false,
    this.techBroadcast = 1,
    this.techPyro = 1,
    this.techAudio = 1,
    this.techMedical = 1,
    this.techAcademy = 1,
    this.venueLevel = 1, 
    this.premierPpvIndex = 11, 
    this.isLoading = true,
    this.isFullGameUnlocked = false,
    this.pendingLedger = const PendingWeeklyLedger(),
    this.scoutingLimits = const {
      "North America": 0,
      "South America": 0,
      "Asia": 0,
      "Europe": 0,
    },
    this.trainedThisWeekNames = const [],
    this.tvWarningStrikes = 0,
    this.activeAcademyCoach,
    this.lastShowRawAverage = 0.0,
    this.lastShowPacingMod = 1.0,
    this.lastShowPacingNotes = const [],
    this.lastShowProductionBonus = 0.0,
    this.lastShowWasBroadcastCapped = false,
    this.lastShowBroadcastCapValue = 5.0,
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
    this.lastShowBackstagePlayNote,
    this.lastShowRivalCounterPlayNote,
    this.lastShowFalloutBonusUsed = 0.0,
    this.lastEarnedBriefcasePlay,
    this.lastEarnedBriefcaseReason,
  });

  int get playerWins => ledger.where((e) => e.warResult == "VICTORY").length;
  int get rivalWins => ledger.where((e) => e.warResult == "DEFEAT").length;
  int get draws => ledger.where((e) => e.warResult == "DRAW").length;

  int get currentWeek => week;
  int get absoluteWeek => (year * 48) + week;
  int get currentPpvCycle => (absoluteWeek - 1) ~/ 4;

  double get productionQualityBonus => ((techBroadcast - 1) * 0.1) + ((techPyro - 1) * 0.1) + ((techAudio - 1) * 0.1);

  Map<String, dynamic> get currentVenueDetails {
    switch (venueLevel) {
      case 4: return {"name": venueCustomNames[3], "capacity": 60000};
      case 3: return {"name": venueCustomNames[2], "capacity": 15000};
      case 2: return {"name": venueCustomNames[1], "capacity": 2500};
      case 1: 
      default: return {"name": venueCustomNames[0], "capacity": 500};
    }
  }

  bool get isPPV => week % 4 == 0;
  int get targetCardSize => isPPV ? 7 : 5;
  int get maxWeeklyTrainees => techAcademy == 1 ? 2 : (techAcademy == 2 ? 4 : (techAcademy == 3 ? 6 : 12));
  int get maxRehabSlots => techAcademy >= 4 ? 3 : (techAcademy >= 2 ? 2 : 0);
  int get academyWeeklyUpkeep => techAcademy == 1 ? 1000 : (techAcademy == 2 ? 3000 : (techAcademy == 3 ? 7500 : 15000));
  int get prospectPoachWindowWeeks => techAcademy >= 4 ? 6 : 3;
  String get nextPPVName => ppvNames[((week - 1) ~/ 4) % 12];

  GameState copyWith({
    String? promotionName, String? tvShowName, int? cash, int? fans, int? reputation,
    int? week, int? year, List<Match>? currentCard, List<String>? bookedTitles, List<FinancialEntry>? ledger, 
    List<String>? ppvNames, List<String>? venueCustomNames, List<SponsorshipDeal>? activeSponsors,
    List<SponsorshipDeal>? availableOffers, TvNetworkDeal? activeTvDeal, bool clearTvDeal = false, bool? isBiddingWarActive, 
    bool? isSandboxMode, int? techBroadcast, int? techPyro, int? techAudio, int? techMedical, int? techAcademy,
    int? venueLevel, int? premierPpvIndex, bool? isLoading, bool? isFullGameUnlocked,
    PendingWeeklyLedger? pendingLedger, Map<String, int>? scoutingLimits, List<String>? trainedThisWeekNames,
    int? tvWarningStrikes, String? activeAcademyCoach, bool clearAcademyCoach = false,
    double? lastShowRawAverage,
    double? lastShowPacingMod,
    List<String>? lastShowPacingNotes,
    double? lastShowProductionBonus,
    bool? lastShowWasBroadcastCapped,
    double? lastShowBroadcastCapValue,
    List<BackstagePlayType>? briefcasePlays,
    BackstagePlayType? activePlayThisWeek,
    bool clearActivePlay = false,
    int? activePlayTargetMatchIndex,
    bool clearActivePlayTargetMatchIndex = false,
    List<int>? activePlayTargetWrestlerIds,
    int? lastPpvCycleHeavyPlayUsed,
    double? nextWeekFalloutRatingBonus,
    int? rivalPoachAggressionBoostWeeks,
    int? ratingsWarWinStreak,
    BackstagePlayType? activeRivalCounterPlay,
    bool clearActiveRivalCounterPlay = false,
    String? rivalCounterPlayHeadline,
    bool clearRivalCounterPlayHeadline = false,
    bool? pendingRivalRetaliation,
    List<int>? injuryImmuneWrestlerIds,
    String? lastShowBackstagePlayNote,
    bool clearLastShowBackstagePlayNote = false,
    String? lastShowRivalCounterPlayNote,
    bool clearLastShowRivalCounterPlayNote = false,
    double? lastShowFalloutBonusUsed,
    BackstagePlayType? lastEarnedBriefcasePlay,
    bool clearLastEarnedBriefcasePlay = false,
    String? lastEarnedBriefcaseReason,
  }) {
    return GameState(
      promotionName: promotionName ?? this.promotionName,
      tvShowName: tvShowName ?? this.tvShowName,
      cash: cash ?? this.cash,
      fans: fans ?? this.fans,
      reputation: reputation ?? this.reputation,
      week: week ?? this.week,
      year: year ?? this.year,
      currentCard: currentCard ?? this.currentCard,
      bookedTitles: bookedTitles ?? this.bookedTitles, 
      ledger: ledger ?? this.ledger,
      ppvNames: ppvNames ?? this.ppvNames,
      venueCustomNames: venueCustomNames ?? this.venueCustomNames,
      activeSponsors: activeSponsors ?? this.activeSponsors,
      availableOffers: availableOffers ?? this.availableOffers,
      activeTvDeal: clearTvDeal ? null : (activeTvDeal ?? this.activeTvDeal),
      isBiddingWarActive: isBiddingWarActive ?? this.isBiddingWarActive,
      isSandboxMode: isSandboxMode ?? this.isSandboxMode,
      techBroadcast: techBroadcast ?? this.techBroadcast,
      techPyro: techPyro ?? this.techPyro,
      techAudio: techAudio ?? this.techAudio,
      techMedical: techMedical ?? this.techMedical,
      techAcademy: techAcademy ?? this.techAcademy,
      venueLevel: venueLevel ?? this.venueLevel,
      premierPpvIndex: premierPpvIndex ?? this.premierPpvIndex,
      isLoading: isLoading ?? this.isLoading,
      isFullGameUnlocked: isFullGameUnlocked ?? this.isFullGameUnlocked,
      pendingLedger: pendingLedger ?? this.pendingLedger,
      scoutingLimits: scoutingLimits ?? this.scoutingLimits,
      trainedThisWeekNames: trainedThisWeekNames ?? this.trainedThisWeekNames,
      tvWarningStrikes: tvWarningStrikes ?? this.tvWarningStrikes,
      activeAcademyCoach: clearAcademyCoach ? null : (activeAcademyCoach ?? this.activeAcademyCoach),
      lastShowRawAverage: lastShowRawAverage ?? this.lastShowRawAverage,
      lastShowPacingMod: lastShowPacingMod ?? this.lastShowPacingMod,
      lastShowPacingNotes: lastShowPacingNotes ?? this.lastShowPacingNotes,
      lastShowProductionBonus: lastShowProductionBonus ?? this.lastShowProductionBonus,
      lastShowWasBroadcastCapped: lastShowWasBroadcastCapped ?? this.lastShowWasBroadcastCapped,
      lastShowBroadcastCapValue: lastShowBroadcastCapValue ?? this.lastShowBroadcastCapValue,
      briefcasePlays: briefcasePlays ?? this.briefcasePlays,
      activePlayThisWeek: clearActivePlay ? null : (activePlayThisWeek ?? this.activePlayThisWeek),
      activePlayTargetMatchIndex: clearActivePlayTargetMatchIndex
          ? null
          : (activePlayTargetMatchIndex ?? this.activePlayTargetMatchIndex),
      activePlayTargetWrestlerIds: activePlayTargetWrestlerIds ?? this.activePlayTargetWrestlerIds,
      lastPpvCycleHeavyPlayUsed: lastPpvCycleHeavyPlayUsed ?? this.lastPpvCycleHeavyPlayUsed,
      nextWeekFalloutRatingBonus: nextWeekFalloutRatingBonus ?? this.nextWeekFalloutRatingBonus,
      rivalPoachAggressionBoostWeeks: rivalPoachAggressionBoostWeeks ?? this.rivalPoachAggressionBoostWeeks,
      ratingsWarWinStreak: ratingsWarWinStreak ?? this.ratingsWarWinStreak,
      activeRivalCounterPlay: clearActiveRivalCounterPlay
          ? null
          : (activeRivalCounterPlay ?? this.activeRivalCounterPlay),
      rivalCounterPlayHeadline: clearRivalCounterPlayHeadline
          ? null
          : (rivalCounterPlayHeadline ?? this.rivalCounterPlayHeadline),
      pendingRivalRetaliation: pendingRivalRetaliation ?? this.pendingRivalRetaliation,
      injuryImmuneWrestlerIds: injuryImmuneWrestlerIds ?? this.injuryImmuneWrestlerIds,
      lastShowBackstagePlayNote: clearLastShowBackstagePlayNote
          ? null
          : (lastShowBackstagePlayNote ?? this.lastShowBackstagePlayNote),
      lastShowRivalCounterPlayNote: clearLastShowRivalCounterPlayNote
          ? null
          : (lastShowRivalCounterPlayNote ?? this.lastShowRivalCounterPlayNote),
      lastShowFalloutBonusUsed: lastShowFalloutBonusUsed ?? this.lastShowFalloutBonusUsed,
      lastEarnedBriefcasePlay: clearLastEarnedBriefcasePlay
          ? null
          : (lastEarnedBriefcasePlay ?? this.lastEarnedBriefcasePlay),
      lastEarnedBriefcaseReason: clearLastEarnedBriefcasePlay
          ? null
          : (lastEarnedBriefcaseReason ?? this.lastEarnedBriefcaseReason),
    );
  }
}

class GameNotifier extends StateNotifier<GameState> {
  final Ref ref;
  Isar? _isarInstance; 
  final Random _rng = Random(); 
  
  String _stagedTitle = ""; // 🚨 CHANGED

  int get absoluteWeek => state.absoluteWeek;

  static String canonicalPairKey(String a, String b) {
    final na = a.trim().toLowerCase();
    final nb = b.trim().toLowerCase();
    return na.compareTo(nb) <= 0 ? '$na|$nb' : '$nb|$na';
  }

  BackstagePlayType _pickStarterBriefcasePlay() {
    return _rng.nextBool()
        ? BackstagePlayType.leakToDirtSheets
        : BackstagePlayType.privateTrainerIceBaths;
  }

  BackstagePlayType _pickBriefcaseDrop(List<BackstagePlayType> owned) {
    final unowned = BackstagePlayType.values
        .where((t) => !owned.contains(t))
        .toList();
    if (unowned.isNotEmpty) {
      return unowned[_rng.nextInt(unowned.length)];
    }
    return BackstagePlayType.values[_rng.nextInt(BackstagePlayType.values.length)];
  }

  GameNotifier(this.ref) : super(GameState()) {
    _initDb();
  }

  @visibleForTesting
  GameNotifier.forTest(this.ref, GameState initialState) : super(initialState);

  Future<Isar> _getDb() async {
    if (_isarInstance != null && _isarInstance!.isOpen) return _isarInstance!;
    final db = await IsarService.open(rethrowOnError: true);
    if (db == null) {
      throw StateError(IsarService.lastError ?? 'Local Isar database is unavailable on this platform.');
    }
    _isarInstance = db;
    return _isarInstance!;
  }

  Future<void> _injectWelcomeEmail(Isar db) async {
    final existingCount = await db.newsItems.count();
    if (existingCount == 0) {
      final now = DateTime.now();
      final starterMessages = [
        NewsItem()
          ..timestamp = now
          ..isRead = false
          ..actionRequired = false
          ..sender = "Assistant GM"
          ..type = "EMAIL"
          ..subject = "Welcome to SCW!"
          ..body = "Boss, Welcome to Squared Circle Wrestling! I'm looking forward to working with you to build the best promotion in the world!\n\nBefore you book Week 1, visit the Broadcasting Hub to sign a Tier 1 TV Deal, check Corporate Partners to lock in your Turnbuckle Sponsor for upfront cash, and head to the Creative Hub to ignite your first rivalries.",
        NewsItem()
          ..timestamp = now.subtract(const Duration(minutes: 2))
          ..isRead = false
          ..actionRequired = false
          ..sender = "The Observer Wire"
          ..type = "DIRT_SHEET"
          ..subject = "BREAKING: Squared Circle Wrestling Launches With 24-Star Roster!"
          ..body = "The pro-wrestling world is buzzing tonight as Squared Circle Wrestling officially opens its doors to challenge Empire Wrestling in the weekly Ratings War. Both promotions enter Week 1 loaded with 24 active competitors and deep developmental pipelines.",
        NewsItem()
          ..timestamp = now.subtract(const Duration(minutes: 4))
          ..isRead = false
          ..actionRequired = false
          ..sender = "@FrontRowNoir"
          ..type = "SOCIAL"
          ..subject = "Trending: #SquaredCircleWrestling Opening Night!"
          ..body = "Doors aren't even open yet and the line outside the High School Gym is wrapped around the block! Let's see what the new promoter books for Week 1! 🔥🏆",
      ];
      await db.writeTxn(() async { await db.newsItems.putAll(starterMessages); });
    }
  }

  Future<void> _initDb() async {
    if (kIsWeb) {
      final db = await _getDb();
      final networkCount = await db.tvNetworkDeals.count();
      if (networkCount == 0) await _seedNetworks();
      await _seedMilestones();
      await _injectWelcomeEmail(db);

      state = state.copyWith(
        isLoading: false,
        isBiddingWarActive: true,
        activeTvDeal: null,
        activeSponsors: [],
        isFullGameUnlocked: !kDemoMode,
        briefcasePlays: [_pickStarterBriefcasePlay()],
      );
      _generateInitialSponsors();
      return;
    }

    try {
      final db = await _getDb(); 
      
      final networkCount = await db.tvNetworkDeals.count();
      if (networkCount == 0) await _seedNetworks();
      
      await _seedMilestones(); 

      final currentDeal = await db.tvNetworkDeals.filter().promotionIdEqualTo(0).findFirst();
      final currentSponsors = await db.sponsorshipDeals.filter().promotionIdEqualTo(0).findAll();
      final existingSave = await db.gameSaves.get(1); 

      bool isDesktop = false;
      try {
        if (!kIsWeb && (Platform.isWindows || Platform.isMacOS || Platform.isLinux)) {
          isDesktop = true;
        }
      } catch (e) {
        // Failsafe
      }

      if (existingSave != null) {
        List<FinancialEntry> loadedLedger = [];
        try {
          loadedLedger = existingSave.ledgerJson.map((e) => FinancialEntry.fromMap(jsonDecode(e))).toList();
        } catch (e) {}

        bool unlockedStatus = isDesktop;
        if (!isDesktop) {
          try { unlockedStatus = existingSave.isFullGameUnlocked; } catch(e) { unlockedStatus = false; }
        }

        PendingWeeklyLedger loadedPending = const PendingWeeklyLedger();
        if (existingSave.pendingLedgerJson != null && existingSave.pendingLedgerJson!.isNotEmpty) {
          try {
            loadedPending = PendingWeeklyLedger.fromMap(jsonDecode(existingSave.pendingLedgerJson!));
          } catch (_) {}
        }

        Map<String, int> loadedScouting = const {
          "North America": 0,
          "South America": 0,
          "Asia": 0,
          "Europe": 0,
        };
        if (existingSave.scoutingLimitsJson != null && existingSave.scoutingLimitsJson!.isNotEmpty) {
          try {
            final decoded = Map<String, dynamic>.from(jsonDecode(existingSave.scoutingLimitsJson!));
            loadedScouting = {
              "North America": (decoded["North America"] ?? 0) as int,
              "South America": (decoded["South America"] ?? 0) as int,
              "Asia": (decoded["Asia"] ?? 0) as int,
              "Europe": (decoded["Europe"] ?? 0) as int,
            };
          } catch (_) {}
        }

        final bool hasSavedBackstage =
            existingSave.backstageStateJson != null &&
                existingSave.backstageStateJson!.trim().isNotEmpty;
        final BackstagePersistentState loadedBackstage = hasSavedBackstage
            ? BackstageStateCodec.decode(existingSave.backstageStateJson)
            : BackstagePersistentState(
                briefcasePlays: [_pickStarterBriefcasePlay()],
              );

        state = state.copyWith(
          week: existingSave.week, year: existingSave.year, cash: existingSave.cash, fans: existingSave.fans,
          reputation: existingSave.reputation, promotionName: existingSave.promotionName, tvShowName: existingSave.tvShowName,
          venueLevel: existingSave.venueLevel, techBroadcast: existingSave.techBroadcast, techPyro: existingSave.techPyro,
          techAudio: existingSave.techAudio, techMedical: existingSave.techMedical,
          techAcademy: existingSave.techAcademy ?? 1,
          premierPpvIndex: existingSave.premierPpvIndex, 
          activeTvDeal: currentDeal, activeSponsors: currentSponsors, isBiddingWarActive: currentDeal == null, isLoading: false,
          ledger: loadedLedger, 
          isFullGameUnlocked: unlockedStatus,
          pendingLedger: loadedPending,
          scoutingLimits: loadedScouting,
          trainedThisWeekNames: existingSave.trainedThisWeekNames ?? const [],
          tvWarningStrikes: existingSave.tvWarningStrikes ?? 0,
          activeAcademyCoach: existingSave.activeAcademyCoach,
          briefcasePlays: loadedBackstage.briefcasePlays,
          activePlayThisWeek: loadedBackstage.activePlayThisWeek,
          activePlayTargetMatchIndex: loadedBackstage.activePlayTargetMatchIndex,
          activePlayTargetWrestlerIds: loadedBackstage.activePlayTargetWrestlerIds,
          lastPpvCycleHeavyPlayUsed: loadedBackstage.lastPpvCycleHeavyPlayUsed,
          nextWeekFalloutRatingBonus: loadedBackstage.nextWeekFalloutRatingBonus,
          rivalPoachAggressionBoostWeeks: loadedBackstage.rivalPoachAggressionBoostWeeks,
          ratingsWarWinStreak: loadedBackstage.ratingsWarWinStreak,
          activeRivalCounterPlay: loadedBackstage.activeRivalCounterPlay,
          rivalCounterPlayHeadline: loadedBackstage.rivalCounterPlayHeadline,
          pendingRivalRetaliation: loadedBackstage.pendingRivalRetaliation,
          injuryImmuneWrestlerIds: loadedBackstage.injuryImmuneWrestlerIds,
        );
      } else {
        state = state.copyWith(
          isLoading: false, 
          isBiddingWarActive: true, 
          activeTvDeal: null, 
          activeSponsors: [],
          isFullGameUnlocked: isDesktop,
          briefcasePlays: [_pickStarterBriefcasePlay()],
        );
      }
      
      _generateInitialSponsors();
      await _injectWelcomeEmail(db);
    } catch (e) {
      debugPrint('GameNotifier._initDb failed: $e');
      state = state.copyWith(
        isLoading: false,
        isBiddingWarActive: true,
        briefcasePlays: state.briefcasePlays.isEmpty
            ? [_pickStarterBriefcasePlay()]
            : state.briefcasePlays,
      );
      _generateInitialSponsors();
    }
  }

  Future<void> _seedMilestones() async {
    final db = await _getDb();
    final count = await db.milestones.count();
    if (count == 0) {
      List<Milestone> badges = [
        Milestone()..key="first_dime"..title="First Dime"..description="Reach \$10,000 in cash."..iconCode=Icons.attach_money.codePoint..isUnlocked=false,
        Milestone()..key="making_payroll"..title="Making Payroll"..description="Reach \$50,000 in cash."..iconCode=Icons.money.codePoint..isUnlocked=false,
        Milestone()..key="six_figures"..title="Six Figures"..description="Reach \$100,000 in cash."..iconCode=Icons.account_balance_wallet.codePoint..isUnlocked=false,
        Milestone()..key="quarter_mil"..title="Quarter Mil"..description="Reach \$250,000 in cash."..iconCode=Icons.savings.codePoint..isUnlocked=false,
        Milestone()..key="half_a_million"..title="Half a Million"..description="Reach \$500,000 in cash."..iconCode=Icons.price_change.codePoint..isUnlocked=false,
        Milestone()..key="rich"..title="Millionaire Club"..description="Reach \$1,000,000 in cash."..iconCode=Icons.monetization_on.codePoint..isUnlocked=false,
        Milestone()..key="big_business"..title="Big Business"..description="Reach \$2,500,000 in cash."..iconCode=Icons.trending_up.codePoint..isUnlocked=false,
        Milestone()..key="empire_builder"..title="Empire Builder"..description="Reach \$5,000,000 in cash."..iconCode=Icons.domain.codePoint..isUnlocked=false,
        Milestone()..key="wall_street_darling"..title="Wall Street Darling"..description="Reach \$10,000,000 in cash."..iconCode=Icons.account_balance.codePoint..isUnlocked=false,
        Milestone()..key="tycoon_status"..title="Tycoon Status"..description="Reach \$25,000,000 in cash."..iconCode=Icons.diamond.codePoint..isUnlocked=false,
        Milestone()..key="cult_following"..title="Cult Following"..description="Reach 10,000 Fans."..iconCode=Icons.group.codePoint..isUnlocked=false,
        Milestone()..key="selling_out_gyms"..title="Selling Out Gyms"..description="Reach 50,000 Fans."..iconCode=Icons.groups.codePoint..isUnlocked=false,
        Milestone()..key="regional_threat"..title="Regional Threat"..description="Reach 100,000 Fans."..iconCode=Icons.map.codePoint..isUnlocked=false,
        Milestone()..key="national_spotlight"..title="National Spotlight"..description="Reach 500,000 Fans."..iconCode=Icons.public.codePoint..isUnlocked=false,
        Milestone()..key="global_phenomenon"..title="Global Phenomenon"..description="Reach 1,000,000 Fans."..iconCode=Icons.language.codePoint..isUnlocked=false,
        Milestone()..key="moving_on_up"..title="Moving on Up"..description="Upgrade to the Civic Center."..iconCode=Icons.business.codePoint..isUnlocked=false,
        Milestone()..key="big_leagues"..title="The Big Leagues"..description="Upgrade to the Arena."..iconCode=Icons.location_city.codePoint..isUnlocked=false,
        Milestone()..key="stadium"..title="Grandest Stage"..description="Upgrade to the Stadium."..iconCode=Icons.stadium.codePoint..isUnlocked=false,
        Milestone()..key="sponsor"..title="Corporate Backing"..description="Sign your first Sponsor."..iconCode=Icons.handshake.codePoint..isUnlocked=false,
        Milestone()..key="sellout_board"..title="Sellout Board"..description="Max out all 3 Sponsors."..iconCode=Icons.storefront.codePoint..isUnlocked=false,
        Milestone()..key="tv_deal"..title="On The Air"..description="Sign your first TV Deal."..iconCode=Icons.tv.codePoint..isUnlocked=false,
        Milestone()..key="prime_time_player"..title="Prime Time Player"..description="Sign a Prime Time TV Deal."..iconCode=Icons.live_tv.codePoint..isUnlocked=false,
        Milestone()..key="late_night_wars"..title="Late Night Wars"..description="Sign a Late Night TV Deal."..iconCode=Icons.nightlight_round.codePoint..isUnlocked=false,
        Milestone()..key="ppv_king"..title="Pay-Per-View King"..description="Host your first PPV Event."..iconCode=Icons.confirmation_number.codePoint..isUnlocked=false,
        Milestone()..key="broadcast_tycoon"..title="Broadcast Tycoon"..description="Upgrade Production to Level 3."..iconCode=Icons.video_camera_front.codePoint..isUnlocked=false,
        Milestone()..key="decent_bout"..title="Decent Bout"..description="Book a 3-Star Match."..iconCode=Icons.star_half.codePoint..isUnlocked=false,
        Milestone()..key="show_stealer"..title="Show Stealer"..description="Book a 4-Star Match."..iconCode=Icons.star.codePoint..isUnlocked=false,
        Milestone()..key="five_star"..title="Five Star Classic"..description="Book a perfect 5-Star Match."..iconCode=Icons.workspace_premium.codePoint..isUnlocked=false,
        Milestone()..key="perfect_card"..title="Perfect Card"..description="Average Show Rating of 4.0+."..iconCode=Icons.auto_awesome.codePoint..isUnlocked=false,
        Milestone()..key="bad_night"..title="Bad Night"..description="Average Show Rating below 2.0."..iconCode=Icons.thumb_down.codePoint..isUnlocked=false,
        Milestone()..key="first_feud"..title="The First Feud"..description="Spark a Rivalry."..iconCode=Icons.people_alt.codePoint..isUnlocked=false,
        Milestone()..key="red_hot"..title="Red Hot"..description="Get a Rivalry to 60+ Heat."..iconCode=Icons.local_fire_department.codePoint..isUnlocked=false,
        Milestone()..key="legendary_grudge"..title="Legendary Grudge"..description="Get a Rivalry to 90+ Heat."..iconCode=Icons.flash_on.codePoint..isUnlocked=false,
        Milestone()..key="world_champ"..title="Changing of the Guard"..description="Crown a new World Champion."..iconCode=Icons.emoji_events.codePoint..isUnlocked=false,
        Milestone()..key="tv_champ"..title="Mid-Card Prestige"..description="Crown a new TV Champion."..iconCode=Icons.military_tech.codePoint..isUnlocked=false,
        Milestone()..key="first_signing"..title="Ink to Paper"..description="Sign a Free Agent."..iconCode=Icons.history_edu.codePoint..isUnlocked=false,
        Milestone()..key="traitor"..title="Traitor!"..description="Poach a Rival Wrestler."..iconCode=Icons.transfer_within_a_station.codePoint..isUnlocked=false,
        Milestone()..key="future_endeavors"..title="Future Endeavors"..description="Release a Wrestler."..iconCode=Icons.outbox.codePoint..isUnlocked=false,
        Milestone()..key="medical_ward"..title="Medical Ward"..description="Place a wrestler on IR."..iconCode=Icons.local_hospital.codePoint..isUnlocked=false,
        Milestone()..key="developmental"..title="Developmental"..description="Scout a Rookie."..iconCode=Icons.school.codePoint..isUnlocked=false,
        Milestone()..key="top_draw"..title="Top Draw"..description="Have a wrestler reach 90+ Pop."..iconCode=Icons.trending_up.codePoint..isUnlocked=false,
        Milestone()..key="workhorse"..title="Workhorse"..description="Have a wrestler reach 90+ Ring Skill."..iconCode=Icons.fitness_center.codePoint..isUnlocked=false,
        Milestone()..key="mic_worker"..title="Mic Worker"..description="Have a wrestler reach 90+ Mic Skill."..iconCode=Icons.mic.codePoint..isUnlocked=false,
        Milestone()..key="locker_room_leader"..title="Locker Room Leader"..description="Get a wrestler to 100 Morale."..iconCode=Icons.mood.codePoint..isUnlocked=false,
        Milestone()..key="win_war"..title="Ratings War Victory"..description="Beat the rival promotion in weekly ratings."..iconCode=Icons.show_chart.codePoint..isUnlocked=false,
        Milestone()..key="first_show"..title="Curtain Jerker"..description="Book and run your very first show."..iconCode=Icons.theater_comedy.codePoint..isUnlocked=false,
        Milestone()..key="survive_month"..title="Surviving the Month"..description="Reach Week 4."..iconCode=Icons.calendar_view_week.codePoint..isUnlocked=false,
        Milestone()..key="half_year"..title="Half a Year"..description="Reach Week 26."..iconCode=Icons.calendar_month.codePoint..isUnlocked=false,
        Milestone()..key="anniversary"..title="Anniversary"..description="Reach Year 1 (Week 52)."..iconCode=Icons.celebration.codePoint..isUnlocked=false,
        Milestone()..key="hall_of_fame"..title="Hall of Fame Tycoon"..description="Complete the Game (Week 156)."..iconCode=Icons.workspace_premium.codePoint..isUnlocked=false,
      ];
      await db.writeTxn(() async { await db.milestones.putAll(badges); });
    }
  }

  Future<void> unlockMilestone(String key) async {
    if (kIsWeb) return;
    final db = await _getDb();
    final badge = await db.milestones.filter().keyEqualTo(key).findFirst();
    if (badge != null && !badge.isUnlocked) {
      await db.writeTxn(() async {
        badge.isUnlocked = true;
        badge.unlockDate = DateTime.now();
        await db.milestones.put(badge);
      });
      
      final item = NewsItem()
        ..timestamp = DateTime.now()
        ..isRead = false
        ..actionRequired = false
        ..sender = "System Alert"
        ..type = "EMAIL"
        ..subject = "🏆 MILESTONE UNLOCKED: ${badge.title}"
        ..body = "Congratulations! You have unlocked a Promoter Milestone:\n\n'${badge.description}'\n\nCheck the Trophy Room on your Home Dashboard to view your accomplishments.";
      
      await db.writeTxn(() async { await db.newsItems.put(item); });
    }
  }

  Future<void> seedNetworksIfNeeded() async {
    if (kIsWeb) return;
    final db = await _getDb();
    final existing = await db.tvNetworkDeals.count();
    if (existing == 0) {
      await _seedNetworks();
    }
  }

  Future<void> _seedNetworks() async {
    final db = await _getDb();
    List<TvNetworkDeal> networks = [
      TvNetworkDeal()..networkName="Action 21 TV"..description="High pay, strict minimum."..tierLevel=1..durationInWeeks=12..weeklyPayout=15000..targetMinimumRating=2.0..cannibalizesPPVs=false..ppvBonusMultiplier=1.0,
      TvNetworkDeal()..networkName="Public Access"..description="Safe fallback. No rating demand."..tierLevel=1..durationInWeeks=12..weeklyPayout=5000..targetMinimumRating=0.0..cannibalizesPPVs=false..ppvBonusMultiplier=1.0,
      TvNetworkDeal()..networkName="Combat TV"..description="Premium Cable. Massive payouts."..tierLevel=2..durationInWeeks=24..weeklyPayout=50000..targetMinimumRating=3.0..cannibalizesPPVs=false..ppvBonusMultiplier=1.2,
      TvNetworkDeal()..networkName="Midnight Action"..description="Late night. Great PPV cuts."..tierLevel=2..durationInWeeks=24..weeklyPayout=25000..targetMinimumRating=1.5..cannibalizesPPVs=false..ppvBonusMultiplier=1.5,
      TvNetworkDeal()..networkName="StreamFlix"..description="The Netflix Model. Massive flat fee, eats PPV buys."..tierLevel=3..durationInWeeks=48..weeklyPayout=250000..targetMinimumRating=4.5..cannibalizesPPVs=true..ppvBonusMultiplier=0.0,
      TvNetworkDeal()..networkName="Wrestle+"..description="The AMC+ Model. Standard pay, massive PPV upside."..tierLevel=3..durationInWeeks=48..weeklyPayout=100000..targetMinimumRating=4.0..cannibalizesPPVs=false..ppvBonusMultiplier=2.0,
      TvNetworkDeal()..networkName="Global Prime"..description="Absolute peak broadcasting. The world is watching."..tierLevel=4..durationInWeeks=48..weeklyPayout=500000..targetMinimumRating=4.8..cannibalizesPPVs=true..ppvBonusMultiplier=0.0,
      TvNetworkDeal()..networkName="PPV Worldwide"..description="Smaller weekly take, astronomical PPV bonuses."..tierLevel=4..durationInWeeks=48..weeklyPayout=200000..targetMinimumRating=4.5..cannibalizesPPVs=false..ppvBonusMultiplier=3.0,
    ];
    await db.writeTxn(() async { await db.tvNetworkDeals.putAll(networks); });
  }

  Future<void> resetGame() async {
    final bool isDesktopOrWeb = kIsWeb ||
        (!kIsWeb && (Platform.isWindows || Platform.isMacOS || Platform.isLinux));
    final starterPlay = _pickStarterBriefcasePlay();

    if (kIsWeb) {
      state = GameState(
        week: 1,
        year: 1,
        cash: 75000,
        fans: 100,
        reputation: 10,
        ledger: [],
        isLoading: false,
        isBiddingWarActive: true,
        premierPpvIndex: 11,
        activeSponsors: [],
        availableOffers: [],
        isFullGameUnlocked: true,
        briefcasePlays: [starterPlay],
      );
      _generateInitialSponsors();
      return;
    }

    final db = await _getDb();
    
    await db.writeTxn(() async {
      await db.gameSaves.clear();
      await db.sponsorshipDeals.clear(); 
      await db.financialRecords.clear(); 
      await db.newsItems.clear(); 
      await db.milestones.clear(); 
      await db.yearlyArchives.clear(); 
      
      final deals = await db.tvNetworkDeals.where().findAll();
      for (var d in deals) { d.promotionId = -1; }
      await db.tvNetworkDeals.putAll(deals);
    });

    state = GameState(
      week: 1, year: 1, cash: 75000, fans: 100, reputation: 10, 
      ledger: [], isLoading: false, isBiddingWarActive: true, premierPpvIndex: 11,
      activeSponsors: [], availableOffers: [],
      isFullGameUnlocked: isDesktopOrWeb || state.isFullGameUnlocked,
      briefcasePlays: [starterPlay],
    );

    final networkCount = await db.tvNetworkDeals.count();
    if (networkCount == 0) await _seedNetworks();

    await _seedMilestones();
    _generateInitialSponsors();
    await _injectWelcomeEmail(db); 
    
    await saveGame(); 
  }

  void startNewSeason() => state = state.copyWith(week: 1, year: state.year + 1, currentCard: [], bookedTitles: []); // 🚨 CHANGED
  
  void renamePromotion(String name) { state = state.copyWith(promotionName: name); saveGame(); } 
  void renameTVShow(String name) { state = state.copyWith(tvShowName: name); saveGame(); } 
  void setPremierPpv(int index) { state = state.copyWith(premierPpvIndex: index); saveGame(); } 
  void renamePPV(int i, String n) {
    final list = List<String>.from(state.ppvNames); list[i] = n;
    state = state.copyWith(ppvNames: list); saveGame(); 
  }

  Future<void> signSponsor(SponsorshipDeal deal) async {
    bool slotTaken = state.activeSponsors.any((s) => s.slotTarget == deal.slotTarget);
    if (slotTaken) return; 
    
    deal.promotionId = 0; 
    
    if (!kIsWeb) {
      final db = await _getDb();
      await db.writeTxn(() async { await db.sponsorshipDeals.put(deal); });
    }
    
    if (deal.upfrontBonus > 0) {
      recordTransaction(
        delta: deal.upfrontBonus,
        category: LedgerCategory.sponsorUpfront,
        note: "Sponsor Upfront: ${deal.sponsorName}",
        skipSave: true,
      );
    }

    state = state.copyWith(
      activeSponsors: [...state.activeSponsors, deal], 
      availableOffers: state.availableOffers.where((d) => d.slotTarget != deal.slotTarget).toList()
    );

    await unlockMilestone("sponsor"); 
    if (state.activeSponsors.length >= 3) {
      await unlockMilestone("sellout_board"); 
    }
    
    await saveGame(); 
  }

  Future<void> signTvDeal(TvNetworkDeal deal) async {
    if (!kIsWeb) {
      final db = await _getDb();
      await db.writeTxn(() async {
        final oldDeals = await db.tvNetworkDeals.filter().promotionIdEqualTo(0).findAll();
        for (var d in oldDeals) { d.promotionId = -1; await db.tvNetworkDeals.put(d); }
        deal.promotionId = 0; 
        await db.tvNetworkDeals.put(deal);
      });
    }
    
    state = state.copyWith(activeTvDeal: deal, isBiddingWarActive: false, tvWarningStrikes: 0);
    
    await unlockMilestone("tv_deal"); 
    if (deal.tierLevel == 2) await unlockMilestone("prime_time_player");
    if (deal.tierLevel == 3) await unlockMilestone("late_night_wars");
    
    await saveGame(); 
  }

  void buyTechUpgrade(String type, int cost) {
    if (cost <= 0 || state.cash < cost) return;
    final ok = recordTransaction(
      delta: -cost,
      category: LedgerCategory.capitalExpenditure,
      note: "Tech Upgrade: $type",
      skipSave: true,
    );
    if (!ok) return;

    if (type == "BROADCAST") state = state.copyWith(techBroadcast: (state.techBroadcast + 1).clamp(1, 4));
    if (type == "PYRO") state = state.copyWith(techPyro: (state.techPyro + 1).clamp(1, 4));
    if (type == "AUDIO") state = state.copyWith(techAudio: (state.techAudio + 1).clamp(1, 4));
    if (type == "MEDICAL") state = state.copyWith(techMedical: (state.techMedical + 1).clamp(1, 4));
    if (type == "ACADEMY") {
      final int nextAcademy = (state.techAcademy + 1).clamp(1, 4);
      state = state.copyWith(
        techAcademy: nextAcademy,
        activeAcademyCoach: nextAcademy >= 3 ? (state.activeAcademyCoach ?? "TECHNICAL") : state.activeAcademyCoach,
      );
      if (nextAcademy == 4) {
        ref.read(rosterProvider.notifier).boostAcademyProspectCeilings(5);
      }
    }
    
    if (state.techBroadcast >= 3) {
      unlockMilestone("broadcast_tycoon");
    }
    
    saveGame(); 
  }

  /// Level 3+ Academy: Assign a specialized coach (PROMO, TECHNICAL, BRAWLER, HIGH_FLYER).
  void setAcademyCoach(String coachKey) {
    if (state.techAcademy < 3) return;
    state = state.copyWith(activeAcademyCoach: coachKey);
    saveGame();
  }

  bool purchaseVenueUpgrade() {
    int next = state.venueLevel + 1;
    int cost = next == 2 ? 25000 : (next == 3 ? 250000 : 1000000); 
    int requiredFans = next == 2 ? 10000 : (next == 3 ? 100000 : 500000);
    
    if (state.cash >= cost && state.fans >= requiredFans && next <= 4) {
      final ok = recordTransaction(
        delta: -cost,
        category: LedgerCategory.capitalExpenditure,
        note: "Venue Deed Upgrade (Tier $next)",
        skipSave: true,
      );
      if (!ok) return false;

      state = state.copyWith(
        venueLevel: next, 
        isBiddingWarActive: state.activeTvDeal == null 
      ); 
      _generateInitialSponsors(); 
      
      if (next == 2) unlockMilestone("moving_on_up"); 
      if (next == 3) unlockMilestone("big_leagues"); 
      if (next == 4) unlockMilestone("stadium"); 
      
      saveGame(); 
      return true;
    }
    return false;
  }

  void enterTvNegotiations() {
    state = state.copyWith(isBiddingWarActive: true);
  }

  /// Wave 2: Arm or immediately execute a Backstage Play from the Briefcase.
  Future<BackstagePlayActivationResult> activateBackstagePlay(
    BackstagePlayType play, {
    int? targetMatchIndex,
    List<int> targetWrestlerIds = const [],
  }) async {
    final spec = BackstagePlayCatalog.forType(play);

    if (state.activePlayThisWeek != null) {
      return BackstagePlayActivationResult(
        ok: false,
        message:
            'Already armed ${BackstagePlayCatalog.forType(state.activePlayThisWeek!).title} this week.',
      );
    }
    if (!state.briefcasePlays.contains(play)) {
      return const BackstagePlayActivationResult(
        ok: false,
        message: 'That play is not currently in your Briefcase.',
      );
    }
    if (spec.isPpvCycleLimited &&
        state.lastPpvCycleHeavyPlayUsed == state.currentPpvCycle) {
      return const BackstagePlayActivationResult(
        ok: false,
        message:
            'Heavy Show Play already used in this 4-week PPV cycle. Available again after the next PPV.',
      );
    }
    if (spec.cost > state.cash) {
      return BackstagePlayActivationResult(
        ok: false,
        message: 'Insufficient funds! Requires \$${spec.cost}.',
      );
    }

    int? resolvedMatchIndex = targetMatchIndex;
    if (spec.requiresPromoSlot) {
      final bool validIndex = resolvedMatchIndex != null &&
          resolvedMatchIndex >= 0 &&
          resolvedMatchIndex < state.currentCard.length &&
          state.currentCard[resolvedMatchIndex].type == MatchType.promo;
      if (!validIndex) {
        return const BackstagePlayActivationResult(
          ok: false,
          message: 'Select a booked Promo segment on this week\'s card first.',
        );
      }
    }

    final roster = ref.read(rosterProvider).roster;
    final List<int> uniqueTargetIds = targetWrestlerIds.toSet().toList();

    if (spec.requiresRosterTargets) {
      if (uniqueTargetIds.length < spec.minTargets ||
          uniqueTargetIds.length > spec.maxTargets) {
        return BackstagePlayActivationResult(
          ok: false,
          message:
              'Select between ${spec.minTargets} and ${spec.maxTargets} active roster stars.',
        );
      }
      final validRosterIds = roster.map((w) => w.id).toSet();
      if (!uniqueTargetIds.every(validRosterIds.contains)) {
        return const BackstagePlayActivationResult(
          ok: false,
          message: 'One or more selected wrestlers are not on the active roster.',
        );
      }
    }

    if (spec.requiresHoldoutTarget) {
      if (uniqueTargetIds.length != 1) {
        return const BackstagePlayActivationResult(
          ok: false,
          message: 'Select 1 wrestler currently holding out.',
        );
      }
      final target =
          roster.where((w) => w.id == uniqueTargetIds.first).firstOrNull;
      if (target == null || !target.isHoldingOut) {
        return const BackstagePlayActivationResult(
          ok: false,
          message: 'Selected wrestler is not currently holding out.',
        );
      }
    }

    // Deduct cost via Master Ledger
    if (spec.cost > 0) {
      final paid = recordTransaction(
        delta: -spec.cost,
        category: LedgerCategory.backstagePlay,
        note: 'Backstage Play: ${spec.title}',
        skipSave: true,
      );
      if (!paid) {
        return BackstagePlayActivationResult(
          ok: false,
          message: 'Insufficient funds! Requires \$${spec.cost}.',
        );
      }
    }

    // Consume one copy from briefcase
    final nextBriefcase = List<BackstagePlayType>.from(state.briefcasePlays);
    final removeIdx = nextBriefcase.indexOf(play);
    if (removeIdx != -1) nextBriefcase.removeAt(removeIdx);

    List<int> nextImmuneIds = List<int>.from(state.injuryImmuneWrestlerIds);
    String successMessage = '${spec.title} ARMED for this week\'s show!';

    // Immediately apply Locker Room plays
    if (play == BackstagePlayType.privateTrainerIceBaths) {
      final names = await ref
          .read(rosterProvider.notifier)
          .applyPrivateTrainerIceBaths(uniqueTargetIds);
      nextImmuneIds = {...nextImmuneIds, ...uniqueTargetIds}.toList();
      successMessage =
          'Private Trainer & Ice Baths applied to ${names.join(", ")} (+35 Stamina & injury immune this week)!';
    } else if (play == BackstagePlayType.underTheTableEnvelope) {
      final targetName = await ref
          .read(rosterProvider.notifier)
          .applyUnderTheTableEnvelope(uniqueTargetIds.first, state.absoluteWeek);
      successMessage =
          'Under-the-Table Envelope resolved ${targetName ?? "wrestler"}\'s holdout (Morale 70, 8-week cooldown)!';
    }

    state = state.copyWith(
      briefcasePlays: nextBriefcase,
      activePlayThisWeek: play,
      activePlayTargetMatchIndex: resolvedMatchIndex,
      activePlayTargetWrestlerIds: uniqueTargetIds,
      lastPpvCycleHeavyPlayUsed: spec.isPpvCycleLimited
          ? state.currentPpvCycle
          : state.lastPpvCycleHeavyPlayUsed,
      injuryImmuneWrestlerIds: nextImmuneIds,
    );

    await saveGame();
    return BackstagePlayActivationResult(ok: true, message: successMessage);
  }

  /// Centralized Master Ledger transaction API.
  /// Every mid-week cash inflow/outflow MUST route through this method.
  bool recordTransaction({
    required int delta,
    required LedgerCategory category,
    String? note,
    bool allowNegative = false,
    bool skipSave = false,
  }) {
    if (delta == 0) return true;
    if (delta < 0 && !allowNegative && (state.cash + delta) < 0) {
      return false;
    }

    final pending = state.pendingLedger;
    PendingWeeklyLedger updatedPending = pending;

    if (delta > 0) {
      switch (category) {
        case LedgerCategory.sponsorUpfront:
          updatedPending = pending.copyWith(
            sponsorUpfrontIncome: pending.sponsorUpfrontIncome + delta,
          );
          break;
        case LedgerCategory.rpgEvent:
        default:
          updatedPending = pending.copyWith(
            eventIncome: pending.eventIncome + delta,
          );
          break;
      }
    } else {
      final int cost = -delta;
      switch (category) {
        case LedgerCategory.trainingAndScouting:
          updatedPending = pending.copyWith(
            trainingAndScoutingCosts: pending.trainingAndScoutingCosts + cost,
          );
          break;
        case LedgerCategory.talentBonusAndBuyout:
          updatedPending = pending.copyWith(
            talentBonusAndBuyoutCosts: pending.talentBonusAndBuyoutCosts + cost,
          );
          break;
        case LedgerCategory.capitalExpenditure:
          updatedPending = pending.copyWith(
            capitalExpenditures: pending.capitalExpenditures + cost,
          );
          break;
        case LedgerCategory.rpgEvent:
        case LedgerCategory.sponsorUpfront:
        case LedgerCategory.backstagePlay:
          updatedPending = pending.copyWith(
            eventExpenses: pending.eventExpenses + cost,
          );
          break;
      }
    }

    state = state.copyWith(
      cash: state.cash + delta,
      pendingLedger: updatedPending,
    );
    if (!skipSave) {
      saveGame();
    }
    return true;
  }

  void adjustFansAndReputation({int fanDelta = 0, int repDelta = 0}) {
    state = state.copyWith(
      fans: (state.fans + fanDelta).clamp(10, 10000000),
      reputation: (state.reputation + repDelta).clamp(0, 100),
    );
    saveGame();
  }

  void incrementScoutingLimit(String regionName) {
    final next = Map<String, int>.from(state.scoutingLimits);
    next[regionName] = (next[regionName] ?? 0) + 1;
    state = state.copyWith(scoutingLimits: next);
    saveGame();
  }

  void markWrestlerTrainedThisWeek(String wrestlerName) {
    if (state.trainedThisWeekNames.contains(wrestlerName)) return;
    state = state.copyWith(
      trainedThisWeekNames: [...state.trainedThisWeekNames, wrestlerName],
    );
    saveGame();
  }

  void spendCash(
    int amount, {
    LedgerCategory category = LedgerCategory.trainingAndScouting,
    String? note,
  }) {
    recordTransaction(
      delta: -amount,
      category: category,
      note: note,
      allowNegative: true,
    );
  }

  void stageTitleMatch(String titleName) { // 🚨 CHANGED
    _stagedTitle = titleName;
  }

  void addMatchToCard(Match m) {
    state = state.copyWith(
      currentCard: [...state.currentCard, m],
      bookedTitles: [...state.bookedTitles, _stagedTitle] // 🚨 CHANGED
    );
    _stagedTitle = ""; 
  }
  
  void clearCard() => state = state.copyWith(currentCard: [], bookedTitles: []); // 🚨 CHANGED

  void _generateInitialSponsors() {
    final List<SponsorshipDeal> newOffers = [];
    final currentLevel = state.venueLevel;

    if (!state.activeSponsors.any((s) => s.slotTarget == RealEstateSlot.turnbuckle)) {
      newOffers.add(SponsorshipDeal()..sponsorName = "Luigi's Pizza"..description="Consistent local payout."..logoPath="assets/images/sponsor_pizza.png"..slotTarget=RealEstateSlot.turnbuckle..archetype=SponsorArchetype.consistency..durationInWeeks=12..weeksLeft=12..upfrontBonus=0..weeklyPayout=500..performanceBonusThreshold=2.0..performanceBonusAmount=0);
      newOffers.add(SponsorshipDeal()..sponsorName = "Muscle Mass"..description="High bonus for 4+ star Main Events."..logoPath="assets/images/sponsor_gym.png"..slotTarget=RealEstateSlot.turnbuckle..archetype=SponsorArchetype.performance..durationInWeeks=12..weeksLeft=12..upfrontBonus=0..weeklyPayout=100..performanceBonusThreshold=4.0..performanceBonusAmount=2500);
      newOffers.add(SponsorshipDeal()..sponsorName = "CryptoCoin"..description="Massive upfront cash. No weekly pay."..logoPath="assets/images/sponsor_crypto.png"..slotTarget=RealEstateSlot.turnbuckle..archetype=SponsorArchetype.upfrontCash..durationInWeeks=24..weeksLeft=24..upfrontBonus=15000..weeklyPayout=0..performanceBonusThreshold=0.0..performanceBonusAmount=0);
    }

    if (currentLevel >= 2 && !state.activeSponsors.any((s) => s.slotTarget == RealEstateSlot.canvas)) {
      newOffers.add(SponsorshipDeal()..sponsorName = "Monster Energy"..description="Premium energy drink. Wants their massive logo center-ring."..logoPath="assets/images/sponsor_blast.png"..weeklyPayout=4500..upfrontBonus=5000..durationInWeeks=24..weeksLeft=24..slotTarget=RealEstateSlot.canvas..archetype=SponsorArchetype.upfrontCash);
      newOffers.add(SponsorshipDeal()..sponsorName = "Grip Fitness Gear"..description="Performance brand. Pays huge bonuses for 4+ Star main events."..logoPath="assets/images/sponsor_gym.png"..weeklyPayout=2500..upfrontBonus=0..performanceBonusThreshold=4.0..performanceBonusAmount=5000..durationInWeeks=12..weeksLeft=12..slotTarget=RealEstateSlot.canvas..archetype=SponsorArchetype.performance);
    }

    if (currentLevel >= 3 && !state.activeSponsors.any((s) => s.slotTarget == RealEstateSlot.eventName)) {
      newOffers.add(SponsorshipDeal()..sponsorName = "Brosweiser Beer"..description="'Brosweiser Presents: Squared Circle TV'. Massive weekly payouts."..logoPath="assets/images/sponsor_mbs.png"..weeklyPayout=15000..upfrontBonus=20000..durationInWeeks=48..weeksLeft=48..slotTarget=RealEstateSlot.eventName..archetype=SponsorArchetype.upfrontCash);
    }

    if (currentLevel >= 4 && !state.activeSponsors.any((s) => s.slotTarget == RealEstateSlot.titantron)) {
      newOffers.add(SponsorshipDeal()..sponsorName = "Globex Tech Corp"..description="Silicon Valley giant wants the entire entrance Titantron video board."..logoPath="assets/images/sponsor_crypto.png"..weeklyPayout=50000..upfrontBonus=100000..durationInWeeks=48..weeksLeft=48..slotTarget=RealEstateSlot.titantron..archetype=SponsorArchetype.upfrontCash);
      newOffers.add(SponsorshipDeal()..sponsorName = "Prime Video Streaming"..description="Huge performance bonuses if your Stadium shows hit 4.5 Stars."..logoPath="assets/images/sponsor_blast.png"..weeklyPayout=30000..upfrontBonus=0..performanceBonusThreshold=4.5..performanceBonusAmount=40000..durationInWeeks=24..weeksLeft=24..slotTarget=RealEstateSlot.titantron..archetype=SponsorArchetype.performance);
    }

    state = state.copyWith(availableOffers: newOffers);
  }

  Future<void> generatePlayerRosterNews(String wrestlerName, bool isSigning) async {
    final db = await _getDb();
    final item = NewsItem()..timestamp = DateTime.now()..isRead = false..actionRequired = false;
      
    if (isSigning) {
      item.sender = "Social Media";
      item.type = "SOCIAL";
      item.subject = "Trending: #Welcome${wrestlerName.replaceAll(' ', '')}";
      item.body = "Fans are losing their minds online! $wrestlerName just signed a massive deal with ${state.promotionName}! The landscape has officially changed.";
    } else {
      item.sender = "Dirt Sheet";
      item.type = "DIRT_SHEET";
      item.subject = "$wrestlerName Released by ${state.promotionName}";
      item.body = "Confirmed: ${state.promotionName} has officially come to terms with the release of $wrestlerName. Sources say budget cuts were the primary factor.";
    }
    await db.writeTxn(() async { await db.newsItems.put(item); });
  }

  Future<void> generateAiReleaseNews(String wrestlerName) async {
    final db = await _getDb();
    final item = NewsItem()
      ..timestamp = DateTime.now()
      ..isRead = false
      ..actionRequired = false
      ..sender = "Wrestling Observer"
      ..type = "DIRT_SHEET"
      ..subject = "Contract Expired: $wrestlerName"
      ..body = "Empire Wrestling has failed to reach a new deal with $wrestlerName. They are officially a Free Agent!";
    await db.writeTxn(() async { await db.newsItems.put(item); });
  }

  Future<void> generateHoldoutNews(String wrestlerName) async {
    final db = await _getDb();
    final int bonusAsk = (4000 * state.venueLevel).clamp(4000, 40000);
    final item = NewsItem()
      ..timestamp = DateTime.now()
      ..isRead = false
      ..actionRequired = true
      ..sender = wrestlerName
      ..type = "EMAIL"
      ..eventType = "BONUS_DEMAND"
      ..targetWrestlerName = wrestlerName
      ..proposedCashAmount = bonusAsk
      ..subject = "Pay Me What I'm Worth!"
      ..body = "Boss, my popularity has skyrocketed since I signed my last deal. I'm officially holding out. Pay me a \$$bonusAsk Cash Bonus to renegotiate, or I'm sitting out!";
    await db.writeTxn(() async { await db.newsItems.put(item); });
  }

  Future<void> generateVacantTitleNews(String beltName) async {
    final db = await _getDb();
    final item = NewsItem()
      ..timestamp = DateTime.now()
      ..isRead = false
      ..actionRequired = false
      ..sender = "Assistant GM"
      ..type = "EMAIL"
      ..subject = "URGENT: $beltName Vacated!"
      ..body = "Disaster! Our champion's contract expired and they walked out! The $beltName Title is now VACANT. Book a Championship Match immediately to crown a new champion.";
    await db.writeTxn(() async { await db.newsItems.put(item); });
  }

  // =========================================================================
  // 🚀 PROCESS WEEK ENGINE 
  // =========================================================================
  Future<void> processWeek(List<Wrestler> roster) async {
    if (kDemoMode && state.week > kDemoMaxWeeks) {
      throw Exception("DEMO_LIMIT_REACHED");
    }
    if (!kDemoMode && !state.isFullGameUnlocked && state.week >= 12) {
      throw Exception("DEMO_LIMIT_REACHED");
    }

    final db = await _getDb(); 

    final currentDifficulty = ref.read(settingsProvider).difficulty;
    final double expenseMultiplier = currentDifficulty == "TYCOON" ? 1.2 : 1.0;
    double revenueMultiplier = 1.0;
    switch (currentDifficulty) {
      case "EASY": revenueMultiplier = 1.25; break;
      case "HARD": revenueMultiplier = 0.85; break;
      case "TYCOON": revenueMultiplier = 0.75; break;
      case "NORMAL": default: revenueMultiplier = 1.0; break;
    }

    final academyProspectsForPayroll = await db.wrestlers
        .filter()
        .companyIdEqualTo(0)
        .findAll();
    final List<Wrestler> enrolledProspects = academyProspectsForPayroll
        .where((w) => (w.isInAcademy ?? false) && !(w.isRetired ?? false))
        .toList();
    final List<Wrestler> irInjuredWrestlers = academyProspectsForPayroll
        .where((w) => w.isOnIR == true && !(w.isInAcademy ?? false) && !(w.isRetired ?? false))
        .toList();

    final int mainRosterPayroll = roster.fold(0, (sum, w) => sum + w.salary);
    final int academyStipends = enrolledProspects.fold(0, (sum, w) => sum + w.salary);
    int sal = ((mainRosterPayroll + academyStipends) * expenseMultiplier).round();
    int prod = 0;
    if (state.techBroadcast == 2) prod += 10000;
    if (state.techBroadcast == 3) prod += 50000;
    if (state.techBroadcast >= 4) prod += 85000;
    prod += (state.techPyro - 1) * 2000;
    prod += (state.techAudio - 1) * 2000;
    prod = (prod * expenseMultiplier).round();

    int rent;
    switch(state.venueLevel) {
      case 2: rent = 5000; break; case 3: rent = 50000; break; case 4: rent = 250000; break; case 1: default: rent = 500; break;
    }
    rent = (rent * expenseMultiplier).round();
    
    int facCosts = ((state.techMedical * 2500) + state.academyWeeklyUpkeep);
    facCosts = (facCosts * expenseMultiplier).round();
    int showOperatingExpenses = sal + prod + rent + facCosts;

    final BackstagePlayType? activePlay = state.activePlayThisWeek;
    final BackstagePlayType? activeRivalCounter = state.activeRivalCounterPlay;
    final double consumedFalloutBonus = state.nextWeekFalloutRatingBonus;
    double nextFalloutBonus = 0.0;
    bool nextPendingRetaliation = state.pendingRivalRetaliation;
    int nextPoachAggressionWeeks = activePlay == BackstagePlayType.backroomTampering
        ? 2
        : max(0, state.rivalPoachAggressionBoostWeeks - 1);

    String? backstagePlayNote;
    String? rivalCounterNote;
    final List<NewsItem> extraBackstageNews = [];
    final List<Wrestler> newlyPromisedTitleRunWrestlers = [];

    // Resolve Off-Script Shoot Promo target index if armed
    int? shootPromoSlotIndex;
    if (activePlay == BackstagePlayType.offScriptShootPromo && state.currentCard.isNotEmpty) {
      if (state.activePlayTargetMatchIndex != null &&
          state.activePlayTargetMatchIndex! >= 0 &&
          state.activePlayTargetMatchIndex! < state.currentCard.length &&
          state.currentCard[state.activePlayTargetMatchIndex!].type == MatchType.promo) {
        shootPromoSlotIndex = state.activePlayTargetMatchIndex;
      } else {
        final idx = state.currentCard.indexWhere((m) => m.type == MatchType.promo);
        if (idx != -1) shootPromoSlotIndex = idx;
      }
    }

    // Resolve Surprise Legend Cameo target index (defaults to Main Event)
    int? cameoSlotIndex;
    if (activePlay == BackstagePlayType.surpriseLegendCameo && state.currentCard.isNotEmpty) {
      if (state.activePlayTargetMatchIndex != null &&
          state.activePlayTargetMatchIndex! >= 0 &&
          state.activePlayTargetMatchIndex! < state.currentCard.length) {
        cameoSlotIndex = state.activePlayTargetMatchIndex;
      } else {
        cameoSlotIndex = state.currentCard.length - 1;
      }
    }

    double totalRatingScore = 0.0;
    List<String> weeklyHighlights = [];

    for (int i = 0; i < state.currentCard.length; i++) {
      var match = state.currentCard[i];
      double matchScore = match.rating;
      final bool isMainEvent = i == state.currentCard.length - 1;

      if (i == shootPromoSlotIndex) {
        matchScore = (matchScore + 0.50).clamp(0.0, 5.0);
        match.rating = double.parse(matchScore.toStringAsFixed(1));
        final participants = match.effectiveParticipants;
        final List<String> promoNames = participants.isNotEmpty
            ? participants.map((w) => w.name).toList()
            : [
                if (match.winnerName.isNotEmpty && match.winnerName != "Draw") match.winnerName,
                if (match.loserName.isNotEmpty && match.loserName != "Unknown" && match.loserName != "Draw")
                  match.loserName,
              ];
        if (promoNames.length >= 2) {
          await ref
              .read(rosterProvider.notifier)
              .setOrBoostRivalryHeat(promoNames[0], promoNames[1], delta: 30);
        }
        for (final w in roster) {
          if (promoNames.contains(w.name) && w.greed >= 60) {
            w.morale = (w.morale - 10).clamp(0, 100);
          }
        }
        backstagePlayNote = "Off-Script Shoot Promo (+0.50★, +30 Heat)";
      }

      if (i == cameoSlotIndex) {
        matchScore = (matchScore + 0.60).clamp(0.0, 5.0);
        match.rating = double.parse(matchScore.toStringAsFixed(1));
        backstagePlayNote = "Surprise Legend Cameo (+0.60★ Main Event, +10% Gate)";
      }

      String matchPosition = "MATCH";
      if (i == 0) {
        matchPosition = "OPENER";
      } else if (isMainEvent) {
        matchPosition = "MAIN EVENT";
      } else {
        matchPosition = "MID-CARD";
      }

      String winnerName = match.winnerName;
      String loserName = match.loserName;

      // Montreal Screwjob on Main Event
      final bool isScrewjobMainEvent =
          isMainEvent && activePlay == BackstagePlayType.montrealScrewjob;
      if (isScrewjobMainEvent) {
        final participants = match.effectiveParticipants;
        if ((winnerName.isEmpty || winnerName == "Draw") && participants.isNotEmpty) {
          winnerName = participants.first.name;
          match.winnerName = winnerName;
          if (participants.length >= 2) {
            loserName = participants[1].name;
            match.loserName = loserName;
          }
        }
        if (winnerName.isNotEmpty && loserName.isNotEmpty && loserName != "Unknown") {
          await ref
              .read(rosterProvider.notifier)
              .setOrBoostRivalryHeat(winnerName, loserName, minHeat: 100);
        }
        nextFalloutBonus = 0.40;
        final Wrestler? screwjobLoser =
            roster.where((w) => w.name == loserName).firstOrNull;
        if (screwjobLoser != null) {
          screwjobLoser.morale = (screwjobLoser.morale - 25).clamp(0, 100);
          extraBackstageNews.add(
            NewsItem()
              ..sender = screwjobLoser.name
              ..subject = "REMATCH DEMAND: You Screwed Me!"
              ..body =
                  "Boss, everybody in the building saw what you just pulled in the main event! Ringing the bell like that was a complete setup. I want my rematch immediately — and the locker room is watching."
              ..timestamp = DateTime.now()
              ..isRead = false
              ..actionRequired = false
              ..type = "EMAIL"
              ..targetWrestlerName = screwjobLoser.name,
          );
        }
        backstagePlayNote = "Montreal Screwjob (Heat 100, +0.40★ Fallout Next Week)";
      }

      if (winnerName == "Draw" || winnerName.isEmpty) {
        weeklyHighlights.add("$matchPosition: ${match.finishType} ($matchScore ⭐)");
      } else {
        weeklyHighlights.add("$matchPosition: $winnerName def. $loserName via ${match.finishType} ($matchScore ⭐)");
      }

      // Title handover logic (Title +0.45★ bonus is factored into MatchRatingEngine.calculateMatchRating)
      String titleOnLine = state.bookedTitles.length > i ? state.bookedTitles[i] : "";

      if (titleOnLine.isNotEmpty) {
        if (winnerName.isNotEmpty && winnerName != "Draw") {
          Wrestler? winner = roster.where((w) => w.name == winnerName).firstOrNull;
          Wrestler? loser = roster.where((w) => w.name == loserName).firstOrNull;

          if (winner != null) {
            if (titleOnLine == "World Heavyweight") {
              final bool wasAlreadyChamp = winner.isChampion;
              if (isScrewjobMainEvent) {
                for (final w in roster) {
                  if (w.id != winner.id && w.isChampion) w.isChampion = false;
                }
              } else if (loser != null && loser.id != winner.id) {
                loser.isChampion = false;
              }
              winner.isChampion = true;
              if (winner.isTVChampion) winner.isTVChampion = false;
              if (!wasAlreadyChamp) {
                ref.read(rosterProvider.notifier).recordTitleChange("World Heavyweight", winner.name);
              }
              await unlockMilestone("world_champ");
            } else if (titleOnLine == "Television Title") {
              final bool wasAlreadyChamp = winner.isTVChampion;
              if (isScrewjobMainEvent) {
                for (final w in roster) {
                  if (w.id != winner.id && w.isTVChampion) w.isTVChampion = false;
                }
              } else if (loser != null && loser.id != winner.id) {
                loser.isTVChampion = false;
              }
              winner.isTVChampion = true;
              if (!wasAlreadyChamp) {
                ref.read(rosterProvider.notifier).recordTitleChange("Television Title", winner.name);
              }
              await unlockMilestone("tv_champ");
            }
          }
        }
      }
      totalRatingScore += matchScore;

      if (matchScore >= 3.0) await unlockMilestone("decent_bout");
      if (matchScore >= 4.0) await unlockMilestone("show_stealer");
      if (matchScore >= 5.0) await unlockMilestone("five_star");
    }

    double rawRating = state.currentCard.isEmpty ? 0.0 : (totalRatingScore / state.currentCard.length);
    final pacingAnalysis = BookingNotifier.analyzeShowPacing(state.currentCard);
    final double pacingMod = pacingAnalysis.modifier;
    final List<String> pacingNotes = pacingAnalysis.notes;
    final double totalProductionBonus =
        state.productionQualityBonus + (state.techBroadcast >= 4 ? 0.2 : 0.0);

    double rating = (rawRating * pacingMod) + totalProductionBonus + consumedFalloutBonus;

    // Rival Counter-Play effects on Player show
    if (activeRivalCounter == BackstagePlayType.leakToDirtSheets) {
      final bool countered = activePlay == BackstagePlayType.overrideBroadcastTruck ||
          activePlay == BackstagePlayType.surpriseLegendCameo;
      if (countered) {
        rivalCounterNote = "Rival Dirt Sheet Leak COUNTERED!";
      } else {
        rating -= 0.30;
        rivalCounterNote = "Empire Dirt Sheet Leak (-0.30★)";
      }
    } else if (activeRivalCounter == BackstagePlayType.backroomTampering) {
      final nonChamps = roster
          .where((w) =>
              w.companyId == 0 &&
              !w.isChampion &&
              !w.isTVChampion &&
              !w.isOnIR &&
              !(w.isRetired ?? false))
          .toList()
        ..sort((a, b) => b.pop.compareTo(a.pop));
      if (nonChamps.isNotEmpty) {
        nonChamps.first.morale = (nonChamps.first.morale - 10).clamp(0, 100);
        rivalCounterNote = "Empire Tampering (${nonChamps.first.name} -10 Morale)";
      } else {
        rivalCounterNote = "Empire Backroom Tampering";
      }
    }

    // Rebalanced Broadcast Tech caps: Lv.1: 4.0★, Lv.2: 4.5★, Lv.3+: Uncapped (5.0★)
    double broadcastCap = state.techBroadcast == 1
        ? 4.0
        : (state.techBroadcast == 2 ? 4.5 : 5.0);
    if (activePlay == BackstagePlayType.overrideBroadcastTruck) {
      broadcastCap = (broadcastCap + 0.5).clamp(4.0, 5.0);
      backstagePlayNote =
          "Override Broadcast Truck (Cap raised to ${broadcastCap.toStringAsFixed(1)}★)";
    }

    final bool wasBroadcastCapped = broadcastCap < 5.0 && rating > broadcastCap;
    if (wasBroadcastCapped) {
      rating = broadcastCap;
    }
    rating = double.parse(rating.clamp(0.0, 5.0).toStringAsFixed(1));

    if (rating >= 4.0) await unlockMilestone("perfect_card");
    if (rating < 2.0 && state.currentCard.isNotEmpty) await unlockMilestone("bad_night");

    int tvPayout = 0;
    int ppvPayout = 0;
    final double cameoGateMult =
        activePlay == BackstagePlayType.surpriseLegendCameo ? 1.10 : 1.0;
    int gate = ((state.fans * 15) * revenueMultiplier * cameoGateMult).round();
    int merch = ((state.fans * 8) * revenueMultiplier).round();

    int nextTvStrikes = state.tvWarningStrikes;
    bool tvDealWasCanceled = false;
    bool tvWarningIssued = false;
    String? affectedNetworkName;
    double? requiredTvMinRating;

    if (state.activeTvDeal != null) {
      tvPayout = state.activeTvDeal!.weeklyPayout;
      final double minRating = state.activeTvDeal!.targetMinimumRating;
      if (!state.isPPV && minRating > 0 && rating < minRating) {
        tvPayout = (tvPayout * 0.5).toInt();
        affectedNetworkName = state.activeTvDeal!.networkName;
        requiredTvMinRating = minRating;
        if (currentDifficulty == "TYCOON") {
          nextTvStrikes = state.tvWarningStrikes + 1;
          if (nextTvStrikes >= 2 || (minRating - rating) >= 0.8) {
            tvDealWasCanceled = true;
            nextTvStrikes = 0;
          } else {
            tvWarningIssued = true;
          }
        } else if (currentDifficulty == "HARD") {
          nextTvStrikes = state.tvWarningStrikes + 1;
          if (nextTvStrikes >= 3) {
            tvDealWasCanceled = true;
            nextTvStrikes = 0;
          } else {
            tvWarningIssued = true;
          }
        } else {
          tvWarningIssued = true;
        }
      } else if (!state.isPPV && minRating > 0 && rating >= minRating) {
        nextTvStrikes = 0;
      }

      if (state.isPPV) {
        int currentPpvIndex = ((state.week - 1) ~/ 4) % 12;
        bool isPremier = currentPpvIndex == state.premierPpvIndex;
        double prestigeBonus = isPremier ? 1.5 : 1.0; 

        if (state.activeTvDeal!.cannibalizesPPVs) {
          tvPayout = (state.activeTvDeal!.weeklyPayout * 2 * prestigeBonus).toInt();
        } else {
          ppvPayout = (state.fans * 30 * state.activeTvDeal!.ppvBonusMultiplier * prestigeBonus).toInt();
        }
        
        await unlockMilestone("ppv_king"); 
      }
      tvPayout = (tvPayout * revenueMultiplier).round();
      ppvPayout = (ppvPayout * revenueMultiplier).round();
    } else {
      tvPayout = (1000 * revenueMultiplier).round();
    }

    if (tvDealWasCanceled && state.activeTvDeal != null && !kIsWeb) {
      final canceledDeal = state.activeTvDeal!;
      canceledDeal.promotionId = -1;
      await db.writeTxn(() async {
        await db.tvNetworkDeals.put(canceledDeal);
      });
    }

    int sponPay = 0; List<SponsorshipDeal> dealsToKeep = [];
    double mainEventRating = state.currentCard.isNotEmpty ? state.currentCard.last.rating : 0.0;

    for (var s in state.activeSponsors) {
      bool voidContract = false;
      if (s.archetype == SponsorArchetype.consistency) { if (rating < 2.5) {
        voidContract = true;
      } else {
        sponPay += s.weeklyPayout;
      } } 
      else if (s.archetype == SponsorArchetype.performance) { sponPay += s.weeklyPayout; if (mainEventRating >= s.performanceBonusThreshold) sponPay += s.performanceBonusAmount; }
      else if (s.archetype == SponsorArchetype.upfrontCash) sponPay += s.weeklyPayout; 

      if (!voidContract) { s.weeksLeft -= 1; if (s.weeksLeft > 0) dealsToKeep.add(s); }
    }

    await db.writeTxn(() async {
      final currentDbSponsors = await db.sponsorshipDeals.filter().promotionIdEqualTo(0).findAll();
      for(var dbSponsor in currentDbSponsors) { dbSponsor.promotionId = -1; await db.sponsorshipDeals.put(dbSponsor); }
      for(var keeper in dealsToKeep) { keeper.promotionId = 0; await db.sponsorshipDeals.put(keeper); }
    });

    final PendingWeeklyLedger midWeek = state.pendingLedger;
    // Show cash delta (mid-week cash already hit state.cash when transacted)
    int showCashDelta = (gate + merch + tvPayout + ppvPayout + sponPay) - showOperatingExpenses;
    // Full Master Ledger weekly P&L (Show + all mid-week inflows & outflows)
    int prof = showCashDelta + midWeek.netDelta;

    final finRecord = FinancialRecord()
      ..year = state.year
      ..week = state.week
      ..tvRevenue = tvPayout
      ..ppvRevenue = ppvPayout
      ..ticketSales = gate
      ..merchandiseSales = merch
      ..sponsorshipRevenue = sponPay
      ..sponsorUpfrontIncome = midWeek.sponsorUpfrontIncome
      ..eventIncome = midWeek.eventIncome
      ..rosterPayroll = sal
      ..productionCosts = prod
      ..facilityCosts = facCosts
      ..logisticsCosts = rent
      ..trainingAndScoutingCosts = midWeek.trainingAndScoutingCosts
      ..talentBonusAndBuyoutCosts = midWeek.talentBonusAndBuyoutCosts
      ..capitalExpenditures = midWeek.capitalExpenditures
      ..eventExpenses = midWeek.eventExpenses;
    await db.writeTxn(() async { await db.financialRecords.put(finRecord); });

    List<String> bookedNames = [];
    for (var match in state.currentCard) {
      for (final participant in match.effectiveParticipants) {
        bookedNames.add(participant.name);
      }
      if (match.winnerName.isNotEmpty && match.winnerName != "Draw") bookedNames.add(match.winnerName);
      if (match.loserName.isNotEmpty && match.loserName != "Unknown" && match.loserName != "Draw") bookedNames.add(match.loserName);
    }

    // techMedical + Difficulty scale stamina drain, recovery, morale pressure & injury risk
    int baseRestRecovery = 15;
    int baseStaminaDrain = 15;
    int bookedMoraleGain = 5;
    int unbookedMoraleDrop = 2;

    switch (currentDifficulty) {
      case "EASY":
        baseRestRecovery = 20;
        baseStaminaDrain = 10;
        bookedMoraleGain = 7;
        unbookedMoraleDrop = 1;
        break;
      case "HARD":
        baseRestRecovery = 12;
        baseStaminaDrain = 20;
        bookedMoraleGain = 4;
        unbookedMoraleDrop = 3;
        break;
      case "TYCOON":
        baseRestRecovery = 10;
        baseStaminaDrain = 22;
        bookedMoraleGain = 3;
        unbookedMoraleDrop = 4;
        break;
      case "NORMAL":
      default:
        break;
    }

    final int restRecovery = baseRestRecovery + ((state.techMedical - 1) * 5);
    final int injuredRecovery = 10 + ((state.techMedical - 1) * 5);
    final double injuryRisk = (0.40 - ((state.techMedical - 1) * 0.08)).clamp(0.12, 0.40);
    final int maxExtraInjuryWeeks = (4 - state.techMedical).clamp(1, 3);
    final int staminaDrain = (baseStaminaDrain - ((state.techMedical - 1) * 2)).clamp(6, 22);

    final List<Wrestler> newlyRetiringVeterans = [];
    final List<Wrestler> completedRetirements = [];
    final List<Wrestler> poachedReadyProspects = [];
    final List<Wrestler> extraLifecycleWrites = [];

    // 1. Heal IR wrestlers (including Level 2+ Academy Rehab Slot 2x speed!)
    for (final irW in irInjuredWrestlers) {
      if (irW.isInjured) {
        final bool inRehab = state.techAcademy >= 2 && (irW.isInRehabSlot ?? false);
        irW.injuryWeeks -= inRehab ? 2 : 1;
        if (irW.injuryWeeks <= 0) {
          irW.isInjured = false;
          irW.injuryWeeks = 0;
          irW.isInRehabSlot = false;
          irW.stamina = (65 + (state.techMedical - 1) * 10).clamp(65, 95);
        } else {
          irW.stamina = (irW.stamina + (inRehab ? 25 : injuredRecovery)).clamp(0, 100);
        }
        extraLifecycleWrites.add(irW);
      }
    }

    // 2. Active Main Roster Stamina, Rehab, Veteran Lifecycle & Retirement Pipeline
    for (var w in roster) {
        final bool wasBooked = bookedNames.contains(w.name);
        final bool isVeteran = w.isVeteranPlateau;

        if (w.isInjured) {
            final bool inRehab = state.techAcademy >= 2 && (w.isInRehabSlot ?? false);
            w.injuryWeeks -= inRehab ? 2 : 1;
            w.weeksUnbooked = 0;
            if (w.injuryWeeks <= 0) {
              w.isInjured = false;
              w.injuryWeeks = 0;
              w.isInRehabSlot = false;
              w.stamina = (55 + (state.techMedical - 1) * 10 + (inRehab ? 15 : 0)).clamp(55, 95);
            } else {
              w.stamina += inRehab ? 25 : injuredRecovery;
            } 
        } else {
            if (wasBooked) {
                final int veteranExtraDrain = (isVeteran && w.contractType != ContractType.specialAttraction) ? 3 : 0;
                w.stamina -= (staminaDrain + veteranExtraDrain);
                w.morale += bookedMoraleGain;
                w.weeksUnbooked = 0;
                final bool isInjuryImmune = state.injuryImmuneWrestlerIds.contains(w.id);
                if (!isInjuryImmune && w.stamina < 20 && _rng.nextDouble() < injuryRisk) {
                  w.isInjured = true;
                  w.injuryWeeks = _rng.nextInt(maxExtraInjuryWeeks) + 1;
                }
            } else {
                final int effectiveRecovery = isVeteran ? (restRecovery * 0.65).round() : restRecovery;
                w.stamina += effectiveRecovery;
                // Special Attractions do not lose morale for resting on non-PPV TV weeks
                if (w.contractType != ContractType.specialAttraction || state.isPPV) {
                  w.morale -= unbookedMoraleDrop;
                }
                if (w.companyId == 0 && !w.isOnIR && w.contractType != ContractType.specialAttraction) {
                  w.weeksUnbooked = (w.weeksUnbooked ?? 0) + 1;
                }
            }
        }

        // Extra locker-room pressure on TYCOON when cash is tight
        if (currentDifficulty == "TYCOON" && w.companyId == 0 && state.cash < 20000) {
          w.morale -= 2;
        }

        // Contract week decrement is handled once cleanly by RosterNotifier.processContracts() below.

        if (w.companyId == 0 && !(w.isRetired ?? false)) { 
          if (w.pop >= 90) await unlockMilestone("top_draw");
          if (w.ringSkill >= 90) await unlockMilestone("workhorse");
          if (w.micSkill >= 90) await unlockMilestone("mic_worker");
          if (w.morale >= 100) await unlockMilestone("locker_room_leader");

          // --- VETERAN RETIREMENT & FAREWELL WINDOW ---
          if ((w.retirementWeeksLeft ?? 0) > 0) {
            w.retirementWeeksLeft = w.retirementWeeksLeft! - 1;
            if (w.retirementWeeksLeft! <= 0) {
              w.isRetired = true;
              w.retirementWeeksLeft = 0;
              w.companyId = -2; // Retired legend — exits active roster & frees payroll!
              w.isChampion = false;
              w.isTVChampion = false;
              w.isOnIR = false;
              w.isInRehabSlot = false;
              w.isHoldingOut = false;
              w.salary = 0;
              completedRetirements.add(w);
            }
          } else if (((w.age ?? 26) >= 38 || (w.careerMileage ?? 0) >= 85) &&
              newlyRetiringVeterans.isEmpty &&
              state.week >= 2) {
            final double retireChance = (w.age ?? 26) >= 40 ? 0.22 : 0.08;
            if (_rng.nextDouble() < retireChance) {
              w.retirementWeeksLeft = 3; // 3-week Farewell Match window
              newlyRetiringVeterans.add(w);
            }
          }

          if (w.activePromise.isNotEmpty) {
            bool isFulfilled = false;
            if (w.activePromise == "TITLE_RUN" && (w.isChampion || w.isTVChampion)) {
              isFulfilled = true;
            } else if (w.activePromise == "TV_PUSH" && wasBooked) {
              isFulfilled = true;
            }

            if (isFulfilled) {
              w.activePromise = "";
              w.promiseDeadline = 0;
              w.morale += 25; 
              w.isHoldingOut = false;
            } else {
              w.promiseDeadline -= 1;
              
              if (w.promiseDeadline <= 0) {
                w.activePromise = "";
                w.morale -= 40; 
                
                if (w.morale < 30) {
                  w.isHoldingOut = true; 
                }
              }
            }
          } else {
            if (!wasBooked &&
                w.pop > 75 &&
                !w.isChampion &&
                !w.isTVChampion &&
                !w.isInjured &&
                !w.isHoldingOut &&
                !(w.isRetired ?? false)) {
              if (_rng.nextDouble() < 0.05) {
                w.activePromise = "TITLE_RUN";
                w.promiseDeadline = 4;
                newlyPromisedTitleRunWrestlers.add(w);
              }
            }
          }
        }

        w.stamina = w.stamina.clamp(0, 100);
        w.morale = w.morale.clamp(0, 100);
    }

    // Wave 1: Announce any newly triggered 4-week TITLE_RUN demands immediately in Inbox!
    for (final star in newlyPromisedTitleRunWrestlers) {
      extraBackstageNews.add(
        NewsItem()
          ..sender = star.name
          ..subject = "4-Week Title Shot Demand: ${star.name}"
          ..body =
              "Boss, I was left off the show while sitting at ${star.pop} POP. I deserve championship gold! Put a title around my waist within the next 4 weeks, or expect serious locker-room fallout."
          ..timestamp = DateTime.now()
          ..isRead = false
          ..actionRequired = false
          ..type = "EMAIL"
          ..targetWrestlerName = star.name,
      );
    }

    // 3. SCW Academy Prospect Passive Growth, 70+ OVR Ready Flag & Rival Poach Timer
    final int poachWindow = state.prospectPoachWindowWeeks;
    for (final p in enrolledProspects) {
      // Passive weekly Academy development
      final int passiveGain = state.techAcademy >= 4 ? 2 : 1;
      if (_rng.nextBool()) {
        p.ringSkill = (p.ringSkill + passiveGain).clamp(0, 100);
      } else {
        p.micSkill = (p.micSkill + passiveGain).clamp(0, 100);
      }
      if (state.techAcademy >= 2 && p.pop < p.popPotential && _rng.nextDouble() < 0.45) {
        p.pop = (p.pop + 1).clamp(0, p.popPotential);
      }
      // Level 3+ Specialized Coach weekly passive bonus
      if (state.techAcademy >= 3 && state.activeAcademyCoach != null) {
        switch (state.activeAcademyCoach) {
          case "PROMO":
            p.micSkill = (p.micSkill + 1).clamp(0, 100);
            break;
          case "TECHNICAL":
          case "BRAWLER":
          case "HIGH_FLYER":
            p.ringSkill = (p.ringSkill + 1).clamp(0, 100);
            break;
        }
      }

      if (p.isMainRosterReady) {
        p.academyReadyWeeks = (p.academyReadyWeeks ?? 0) + 1;
        if (p.academyReadyWeeks! >= poachWindow) {
          poachedReadyProspects.add(p);
        }
      }
      extraLifecycleWrites.add(p);
    }

    final currentDifficultyForAI = ref.read(settingsProvider).difficulty;
    
    double signChance = 0.10; 
    int releasePopThreshold = 20;
    int maxRivalRosterSize = 24;

    switch (currentDifficultyForAI) {
      case "EASY": signChance = 0.02; releasePopThreshold = 10; break;
      case "HARD": signChance = 0.25; releasePopThreshold = 35; break;
      case "TYCOON": signChance = 0.50; releasePopThreshold = 50; break;
      case "NORMAL": default: break;
    }

    List<Wrestler> rivalRoster = await db.wrestlers.filter().companyIdEqualTo(1).findAll();
    List<Wrestler> freeAgents = await db.wrestlers.filter().companyIdEqualTo(-1).and().isRookieEqualTo(false).findAll();
    List<Wrestler> updatedAiWrestlers = []; 
    List<Wrestler> newlySignedByAI = [];
    List<Wrestler> newlyReleasedByAI = [];

    rivalRoster.sort((a, b) => a.pop.compareTo(b.pop));

    for (var w in rivalRoster.toList()) {
      if (w.pop < releasePopThreshold || rivalRoster.length > maxRivalRosterSize) {
        w.companyId = -1; 
        w.morale = 50; 
        newlyReleasedByAI.add(w);
        updatedAiWrestlers.add(w); 
        rivalRoster.remove(w);
      }
    }

    freeAgents.sort((a, b) => b.pop.compareTo(a.pop));
    
    int aiSigningsThisWeek = 0;
    int maxSigningsPerWeek = currentDifficultyForAI == "TYCOON" ? 2 : 1; 
    double dynamicSignChance = state.week <= 4 ? (signChance * 0.5) : signChance;

    for (var fa in freeAgents) {
      if (aiSigningsThisWeek >= maxSigningsPerWeek) break; 

      int bossCount = rivalRoster.where((w) => w.pop >= 85).length;
      if (fa.pop >= 85 && bossCount >= 3) continue;

      if (rivalRoster.length < maxRivalRosterSize) {
        if (fa.pop > 65 && _rng.nextDouble() < dynamicSignChance) {
          fa.companyId = 1; 
          fa.contractWeeks = fa.pop >= 90 ? 12 : 48; 
          fa.morale = 100;
          rivalRoster.add(fa);
          newlySignedByAI.add(fa);
          updatedAiWrestlers.add(fa); 
          aiSigningsThisWeek++;
        }
      } else if (rivalRoster.length == maxRivalRosterSize) {
        var worstGuy = rivalRoster.first;
        if (fa.pop >= 80 && fa.pop > worstGuy.pop + 15 && _rng.nextDouble() < dynamicSignChance) {
          worstGuy.companyId = -1;
          worstGuy.morale = 50;
          newlyReleasedByAI.add(worstGuy);
          updatedAiWrestlers.add(worstGuy); 
          rivalRoster.remove(worstGuy);

          fa.companyId = 1;
          fa.contractWeeks = fa.pop >= 90 ? 12 : 48; 
          fa.morale = 100;
          rivalRoster.add(fa);
          newlySignedByAI.add(fa);
          updatedAiWrestlers.add(fa); 
          rivalRoster.sort((a, b) => a.pop.compareTo(b.pop));
          aiSigningsThisWeek++;
        }
      }
    }

    await db.writeTxn(() async { 
      await db.wrestlers.putAll(roster); 
      await db.wrestlers.putAll(updatedAiWrestlers); 
      if (extraLifecycleWrites.isNotEmpty) {
        await db.wrestlers.putAll(extraLifecycleWrites);
      }
    });

    double rival = 3.0;
    try { rival = ref.read(rivalProvider).rating; } catch(e) {}
    
    double fanGrowthMultiplier = 1.0;

    switch (currentDifficulty) {
      case "EASY": rival -= 0.5; rating = (rating + 0.2).clamp(1.5, 5.0); fanGrowthMultiplier = 1.5; break;
      case "HARD": rival += 0.5; fanGrowthMultiplier = 0.8; break;
      case "TYCOON": rival += 1.0; fanGrowthMultiplier = 0.5; break;
      case "NORMAL": default: break;
    }

    // Wave 2 Rival Counter-Play: Counter-Program Slot (+0.35★ to Rival)
    if (activeRivalCounter == BackstagePlayType.counterProgramSlot) {
      rival = (rival + 0.35).clamp(1.0, 5.0);
      rivalCounterNote = "Empire Counter-Programming (+0.35★ Rival)";
    }

    int extraRepPenalty = 0;

    // Wave 2 Player Sabotage Plays against Rival
    if (activePlay == BackstagePlayType.leakToDirtSheets) {
      rival = (rival - 0.45).clamp(1.0, 5.0);
      backstagePlayNote = "Leak to Dirt Sheets (Empire -0.45★)";
      if (_rng.nextDouble() < 0.20) {
        nextPendingRetaliation = true;
      }
    } else if (activePlay == BackstagePlayType.greaseVenueBooker) {
      if (rival > 3.75) rival = 3.75;
      backstagePlayNote = "Grease Venue Booker (Empire capped at 3.75★)";
      if (_rng.nextDouble() < 0.25) {
        extraRepPenalty -= 5;
        backstagePlayNote = "Grease Venue Booker (EXPOSED! -5 Rep)";
        extraBackstageNews.add(
          NewsItem()
            ..sender = "The Observer Wire"
            ..subject = "SCANDAL: ${state.promotionName} Caught Bribing Venue Booker!"
            ..body =
                "Industry sources confirm ${state.promotionName} slipped cash under the table to sabotage Empire Wrestling's venue logistics this week. Reputation takes a -5 hit!"
            ..timestamp = DateTime.now()
            ..isRead = false
            ..actionRequired = false
            ..type = "DIRT_SHEET",
        );
      }
    } else if (activePlay == BackstagePlayType.backroomTampering) {
      backstagePlayNote = "Backroom Tampering (Empire #1 Star rattled)";
    } else if (activePlay == BackstagePlayType.privateTrainerIceBaths) {
      backstagePlayNote = "Private Trainer & Ice Baths (Injury Immunity active)";
    } else if (activePlay == BackstagePlayType.underTheTableEnvelope) {
      backstagePlayNote = "Under-the-Table Envelope (Holdout resolved)";
    }

    rival = double.parse(rival.clamp(1.0, 5.0).toStringAsFixed(1));

    int fChange = 0;
    int repChange = extraRepPenalty;

    if (rating >= 4.5) { fChange = 500 * state.venueLevel; repChange += 2; }
    else if (rating >= 3.5) { fChange = 250 * state.venueLevel; repChange += 1; }
    else if (rating >= 2.5) { fChange = 75 * state.venueLevel; repChange += 0; }
    else if (rating >= 1.5) { fChange = -25 * state.venueLevel; repChange -= 1; }
    else { fChange = -100 * state.venueLevel; repChange -= 2; }

    double diff = rating - rival;
    if (diff > 0) {
      fChange += (diff * 200 * state.venueLevel).toInt(); 
      if (diff >= 1.0) repChange += 1; 
      await unlockMilestone("win_war"); 
    } else if (diff < 0) {
      fChange += (diff * 75 * state.venueLevel).toInt(); 
    }

    // Wave 2: Counter-Program Slot steals 15% of Rival weekly fan growth if Main Event >= 4.0★
    if (activePlay == BackstagePlayType.counterProgramSlot) {
      if (mainEventRating >= 4.0) {
        final int estimatedRivalGrowth = rival >= 4.5
            ? 500 * state.venueLevel
            : (rival >= 3.5 ? 250 * state.venueLevel : 120 * state.venueLevel);
        final int stolenFans = (estimatedRivalGrowth * 0.15).round().clamp(25, 10000);
        fChange += stolenFans;
        backstagePlayNote = "Counter-Program Slot (+$stolenFans Siphoned Fans)";
      } else {
        backstagePlayNote = "Counter-Program Slot (Main Event < 4.0★ — no siphon)";
      }
    }

    if (state.fans < 500 && rating >= 2.5 && fChange < 25) fChange = 25;
    fChange = (fChange * fanGrowthMultiplier).toInt();
    int newFans = (state.fans + fChange).clamp(10, 10000000); 
    int newRep = (state.reputation + repChange).clamp(0, 100);

    if (newFans >= 10000) await unlockMilestone("cult_following");
    if (newFans >= 50000) await unlockMilestone("selling_out_gyms");
    if (newFans >= 100000) await unlockMilestone("regional_threat");
    if (newFans >= 500000) await unlockMilestone("national_spotlight");
    if (newFans >= 1000000) await unlockMilestone("global_phenomenon");

    final int attendanceCount = (gate ~/ 20);
    if (state.currentCard.isNotEmpty) {
      final historyEntry = ShowHistory()
        ..timestamp = DateTime.now()
        ..week = state.week
        ..year = state.year
        ..showName = state.isPPV ? state.nextPPVName : state.tvShowName
        ..avgRating = rating
        ..totalProfit = prof
        ..attendance = attendanceCount
        ..highlights = weeklyHighlights; 
      await db.writeTxn(() async { await db.showHistorys.put(historyEntry); });
    }

    await unlockMilestone("first_show");

    int newCash = state.cash + showCashDelta;
    if (newCash >= 10000) await unlockMilestone("first_dime");
    if (newCash >= 50000) await unlockMilestone("making_payroll");
    if (newCash >= 100000) await unlockMilestone("six_figures");
    if (newCash >= 250000) await unlockMilestone("quarter_mil");
    if (newCash >= 500000) await unlockMilestone("half_a_million");
    if (newCash >= 1000000) await unlockMilestone("rich");
    if (newCash >= 2500000) await unlockMilestone("big_business");
    if (newCash >= 5000000) await unlockMilestone("empire_builder");
    if (newCash >= 10000000) await unlockMilestone("wall_street_darling");
    if (newCash >= 25000000) await unlockMilestone("tycoon_status");

    if (state.week >= 4) await unlockMilestone("survive_month");
    if (state.week >= 26) await unlockMilestone("half_year");
    if (state.week >= 52) await unlockMilestone("anniversary");
    if (state.year >= 2 && state.week >= 52) await unlockMilestone("sophomore_year");

    if (extraBackstageNews.isNotEmpty) {
      await db.writeTxn(() async {
        await db.newsItems.putAll(extraBackstageNews);
      });
    }

    await _generateWeeklyCommunications(
      rating,
      rival,
      roster,
      state.currentCard,
      newlySignedByAI,
      newlyReleasedByAI,
      projectedCash: newCash,
      tvDealCanceled: tvDealWasCanceled,
      tvWarningIssued: tvWarningIssued,
      affectedNetworkName: affectedNetworkName,
      requiredTvMinRating: requiredTvMinRating,
      tvWarningStrikes: nextTvStrikes,
      difficulty: currentDifficulty,
      poachedReadyProspects: poachedReadyProspects,
      newlyRetiringVeterans: newlyRetiringVeterans,
      completedRetirements: completedRetirements,
    );

    final String warResult =
        rating > rival ? "VICTORY" : (rating < rival ? "DEFEAT" : "DRAW");

    // Wave 2: Briefcase drops (PPV end + 3-win Ratings War streak)
    final List<BackstagePlayType> nextBriefcase =
        List<BackstagePlayType>.from(state.briefcasePlays);
    BackstagePlayType? earnedPlay;
    String? earnedReason;
    int nextWinStreak =
        warResult == "VICTORY" ? (state.ratingsWarWinStreak + 1) : 0;

    if (state.week % 4 == 0 && nextBriefcase.length < 3) {
      final drop = _pickBriefcaseDrop(nextBriefcase);
      nextBriefcase.add(drop);
      earnedPlay = drop;
      earnedReason = "PPV BONUS BRIEFCASE DROP";
    }

    if (nextWinStreak >= 3) {
      nextWinStreak = 0;
      if (nextBriefcase.length < 3) {
        final drop = _pickBriefcaseDrop(nextBriefcase);
        nextBriefcase.add(drop);
        earnedPlay = drop;
        earnedReason = earnedReason != null
            ? "PPV + 3-WIN STREAK BRIEFCASE DROP"
            : "3-WEEK RATINGS WAR WIN STREAK";
      }
    }

    // Wave 2: Roll Rival Counter-Play whenever the upcoming week is a PPV week
    BackstagePlayType? nextRivalCounterPlay;
    String? nextRivalCounterHeadline;
    final bool upcomingWeekIsPpv = ((state.week + 1) % 4 == 0);
    if (upcomingWeekIsPpv) {
      final double counterChance = nextPendingRetaliation
          ? 1.0
          : ((currentDifficulty == "HARD" || currentDifficulty == "TYCOON")
              ? 0.30
              : 0.25);
      if (_rng.nextDouble() < counterChance) {
        nextPendingRetaliation = false;
        const pool = [
          BackstagePlayType.leakToDirtSheets,
          BackstagePlayType.backroomTampering,
          BackstagePlayType.counterProgramSlot,
        ];
        nextRivalCounterPlay = pool[_rng.nextInt(pool.length)];
        String? topNonChampName;
        if (nextRivalCounterPlay == BackstagePlayType.backroomTampering) {
          final nonChamps = roster
              .where((w) =>
                  w.companyId == 0 &&
                  !w.isChampion &&
                  !w.isTVChampion &&
                  !w.isOnIR &&
                  !(w.isRetired ?? false))
              .toList()
            ..sort((a, b) => b.pop.compareTo(a.pop));
          topNonChampName = nonChamps.isNotEmpty ? nonChamps.first.name : null;
        }
        nextRivalCounterHeadline = BackstagePlayCatalog.rivalCounterPlayHeadline(
          nextRivalCounterPlay,
          targetWrestlerName: topNonChampName,
        );
      }
    }

    state = state.copyWith(
      cash: newCash, 
      fans: newFans, 
      reputation: newRep, 
      week: state.week + 1,
      clearTvDeal: tvDealWasCanceled,
      isBiddingWarActive: tvDealWasCanceled ? true : state.isBiddingWarActive,
      tvWarningStrikes: nextTvStrikes,
      ledger: [
        FinancialEntry()
          ..week = state.week
          ..year = state.year
          ..incomeTickets = gate
          ..incomeMerch = merch
          ..incomeSponsors = sponPay
          ..incomeTvDeal = tvPayout
          ..incomePpv = ppvPayout
          ..incomeSponsorUpfront = midWeek.sponsorUpfrontIncome
          ..incomeEvents = midWeek.eventIncome
          ..expenseSalaries = sal
          ..expenseProduction = prod
          ..expenseRent = rent
          ..expenseFacilities = facCosts
          ..expenseTrainingScouting = midWeek.trainingAndScoutingCosts
          ..expenseTalentBonuses = midWeek.talentBonusAndBuyoutCosts
          ..expenseCapex = midWeek.capitalExpenditures
          ..expenseEvents = midWeek.eventExpenses
          ..profit = prof
          ..showRating = rating
          ..rivalRating = rival
          ..warResult = warResult,
        ...state.ledger
      ],
      currentCard: [], 
      bookedTitles: [], // 🚨 REPLACED titleMatchFlags
      activeSponsors: dealsToKeep,
      pendingLedger: const PendingWeeklyLedger(),
      trainedThisWeekNames: const [],
      lastShowRawAverage: double.parse(rawRating.toStringAsFixed(2)),
      lastShowPacingMod: pacingMod,
      lastShowPacingNotes: pacingNotes,
      lastShowProductionBonus: double.parse(totalProductionBonus.toStringAsFixed(2)),
      lastShowWasBroadcastCapped: wasBroadcastCapped,
      lastShowBroadcastCapValue: broadcastCap,
      briefcasePlays: nextBriefcase,
      clearActivePlay: true,
      clearActivePlayTargetMatchIndex: true,
      activePlayTargetWrestlerIds: const [],
      nextWeekFalloutRatingBonus: nextFalloutBonus,
      rivalPoachAggressionBoostWeeks: nextPoachAggressionWeeks,
      ratingsWarWinStreak: nextWinStreak,
      activeRivalCounterPlay: nextRivalCounterPlay,
      clearActiveRivalCounterPlay: nextRivalCounterPlay == null,
      rivalCounterPlayHeadline: nextRivalCounterHeadline,
      clearRivalCounterPlayHeadline: nextRivalCounterHeadline == null,
      pendingRivalRetaliation: nextPendingRetaliation,
      injuryImmuneWrestlerIds: const [],
      lastShowBackstagePlayNote: backstagePlayNote,
      clearLastShowBackstagePlayNote: backstagePlayNote == null,
      lastShowRivalCounterPlayNote: rivalCounterNote,
      clearLastShowRivalCounterPlayNote: rivalCounterNote == null,
      lastShowFalloutBonusUsed: consumedFalloutBonus,
      lastEarnedBriefcasePlay: earnedPlay,
      clearLastEarnedBriefcasePlay: earnedPlay == null,
      lastEarnedBriefcaseReason: earnedReason,
    );

    _generateInitialSponsors();
    await saveGame(); 

    if (isSupabaseInitialized) {
      try {
        final supabase = Supabase.instance.client;
        final user = supabase.auth.currentUser;
        
        if (user != null) {
          final int legacyScore = (newCash ~/ 1000) + newFans + (newRep * 100);
          
          await supabase.from('leaderboard').upsert({
            'user_id': user.id,
            'promoter_name': state.promotionName,
            'current_year': state.year,
            'current_week': state.week, 
            'total_score': legacyScore,
            'updated_at': DateTime.now().toIso8601String(),
          });
        }
      } catch (e) {
        debugPrint("Silent Leaderboard Sync Failed: $e");
      }
    }
    
    await ref.read(rosterProvider.notifier).decayRivalries();
    await ref.read(rosterProvider.notifier).processContracts();
    ref.read(rosterProvider.notifier).advanceTitleReigns();
    ref.read(rosterProvider.notifier).loadRoster(); 
  }
  
  Future<void> saveGame() async {
      if (kIsWeb) return;
      try {
        final db = await _getDb(); 
        final save = GameSave()
            ..id = 1
            ..week = state.week
            ..year = state.year
            ..cash = state.cash
            ..fans = state.fans
            ..reputation = state.reputation
            ..promotionName = state.promotionName
            ..tvShowName = state.tvShowName
            ..venueLevel = state.venueLevel
            ..techBroadcast = state.techBroadcast
            ..techPyro = state.techPyro
            ..techAudio = state.techAudio
            ..techMedical = state.techMedical
            ..techAcademy = state.techAcademy
            ..premierPpvIndex = state.premierPpvIndex
            ..ledgerJson = state.ledger.map((e) => jsonEncode(e.toMap())).toList()
            ..isFullGameUnlocked = state.isFullGameUnlocked
            ..pendingLedgerJson = jsonEncode(state.pendingLedger.toMap())
            ..scoutingLimitsJson = jsonEncode(state.scoutingLimits)
            ..trainedThisWeekNames = state.trainedThisWeekNames
            ..tvWarningStrikes = state.tvWarningStrikes
            ..activeAcademyCoach = state.activeAcademyCoach
            ..backstageStateJson = BackstageStateCodec.encode(
              BackstagePersistentState(
                briefcasePlays: state.briefcasePlays,
                activePlayThisWeek: state.activePlayThisWeek,
                activePlayTargetMatchIndex: state.activePlayTargetMatchIndex,
                activePlayTargetWrestlerIds: state.activePlayTargetWrestlerIds,
                lastPpvCycleHeavyPlayUsed: state.lastPpvCycleHeavyPlayUsed,
                nextWeekFalloutRatingBonus: state.nextWeekFalloutRatingBonus,
                rivalPoachAggressionBoostWeeks: state.rivalPoachAggressionBoostWeeks,
                ratingsWarWinStreak: state.ratingsWarWinStreak,
                activeRivalCounterPlay: state.activeRivalCounterPlay,
                rivalCounterPlayHeadline: state.rivalCounterPlayHeadline,
                pendingRivalRetaliation: state.pendingRivalRetaliation,
                injuryImmuneWrestlerIds: state.injuryImmuneWrestlerIds,
              ),
            );
        await db.writeTxn(() async { await db.gameSaves.put(save); });
      } catch (e) {
        debugPrint('saveGame skipped: $e');
      }
  }

  Future<void> processYearEnd() async {
    final db = await _getDb();

    // 1. Calculate the final Win-Loss-Draw Record and Profits
    int yearlyWins = state.playerWins;
    int yearlyLosses = state.rivalWins;
    int yearlyDraws = state.draws;
    int yearlyProfit = state.ledger.fold(0, (sum, e) => sum + e.profit);

    // 2. Find the Event of the Year from the Database
    final allShows = await db.showHistorys.filter().yearEqualTo(state.year).findAll();
    double highestRating = 0.0;
    String bestShowName = "N/A";

    if (allShows.isNotEmpty) {
      allShows.sort((a, b) => b.avgRating.compareTo(a.avgRating));
      bestShowName = allShows.first.showName;
      highestRating = allShows.first.avgRating;
    }

    // 3. Find the Wrestler of the Year
    final allWrestlers = await db.wrestlers.where().findAll();
    allWrestlers.sort((a, b) => b.pop.compareTo(a.pop));
    String woty = allWrestlers.isNotEmpty ? allWrestlers.first.name : "N/A";

    // 4. Create the Yearly Snapshot!
    final archive = YearlyArchive()
      ..year = state.year
      ..wins = yearlyWins
      ..losses = yearlyLosses
      ..draws = yearlyDraws
      ..totalProfit = yearlyProfit
      ..bestShowName = bestShowName
      ..bestShowRating = highestRating
      ..wrestlerOfTheYear = woty;

    // 5. Save the snapshot, age active wrestlers +1 year, and WIPE the weekly history clean!
    await db.writeTxn(() async {
      await db.yearlyArchives.put(archive);
      await db.showHistorys.clear(); // Wipes the Creative Hub History Tab
      await db.financialRecords.clear(); // Keeps the DB fast
      for (final w in allWrestlers) {
        if (!(w.isRetired ?? false)) {
          w.age = (w.age ?? 26) + 1;
        }
      }
      await db.wrestlers.putAll(allWrestlers);
    });

    // 6. Supabase Cloud Sync
    if (isSupabaseInitialized) {
      try {
        final supabase = Supabase.instance.client;
        final user = supabase.auth.currentUser;
        
        if (user != null) {
          final int legacyScore = (state.cash ~/ 1000) + state.fans + (state.reputation * 100);
          await supabase.from('tycoon_scores').insert({
            'user_id': user.id,
            'promotion_name': state.promotionName,
            'score': legacyScore,
          });
        }
      } catch (e) {}
    }

    // 7. Reset the week to 1, add a year, and WIPE the War Room ledger!
    state = state.copyWith(week: 1, year: state.year + 1, ledger: []);
    await saveGame();
  }

  /// Resolves an interactive RPG email from the Communications Hub.
  /// Returns a status message on success, or null if insufficient funds / invalid.
  Future<String?> resolveEmailAction(NewsItem msg, String choiceKey) async {
    if (msg.resolvedAction != null && msg.resolvedAction!.isNotEmpty) {
      return msg.resolvedAction;
    }

    final String eventType = msg.eventType ?? "";
    final int cost = msg.proposedCashAmount ?? (2000 * state.venueLevel);
    final String? targetName = msg.targetWrestlerName;
    String summary = "Acknowledged.";

    if (eventType == "UNBOOKED_DEMAND" ||
        eventType == "TITLE_SHOT_REQUEST" ||
        eventType == "BONUS_DEMAND") {
      if (choiceKey == "PAY_BONUS") {
        if (state.cash < cost) return null;
        final ok = recordTransaction(
          delta: -cost,
          category: LedgerCategory.talentBonusAndBuyout,
          note: "Locker Room Bonus (${targetName ?? msg.sender})",
        );
        if (!ok) return null;
      } else if (choiceKey == "OFFER_HALF") {
        final int halfCost = (cost ~/ 2).clamp(500, cost);
        if (state.cash < halfCost) return null;
        final ok = recordTransaction(
          delta: -halfCost,
          category: LedgerCategory.talentBonusAndBuyout,
          note: "Merch Cut Bonus (${targetName ?? msg.sender})",
        );
        if (!ok) return null;
      }

      if (!kIsWeb) {
        final db = await _getDb();
        Wrestler? target;
        if (targetName != null && targetName.isNotEmpty) {
          target = await db.wrestlers
              .filter()
              .nameEqualTo(targetName)
              .findFirst();
        }

        if (target != null) {
          if (eventType == "UNBOOKED_DEMAND") {
            if (choiceKey == "PROMISE_PUSH") {
              target.activePromise = "TV_PUSH";
              target.promiseDeadline = 2;
              target.morale = (target.morale + 12).clamp(0, 100);
              summary = "Promised ${target.name} a TV push within 2 weeks (+12 Morale).";
            } else if (choiceKey == "PAY_BONUS") {
              target.morale = (target.morale + 20).clamp(0, 100);
              target.weeksUnbooked = 0;
              target.isHoldingOut = false;
              summary = "Paid \$$cost bonus to ${target.name} (+20 Morale, logged in Master Ledger).";
            } else {
              target.morale = (target.morale - 15).clamp(0, 100);
              summary = "Told ${target.name} to wait their turn (-15 Morale).";
            }
          } else if (eventType == "TITLE_SHOT_REQUEST") {
            if (choiceKey == "PROMISE_TITLE") {
              target.activePromise = "TITLE_RUN";
              target.promiseDeadline = 4;
              target.morale = (target.morale + 15).clamp(0, 100);
              summary = "Promised ${target.name} a title run within 4 weeks (+15 Morale).";
            } else if (choiceKey == "PAY_BONUS") {
              target.morale = (target.morale + 12).clamp(0, 100);
              summary = "Paid \$$cost main-event bonus to ${target.name} (+12 Morale, logged in Master Ledger).";
            } else {
              target.morale = (target.morale - 12).clamp(0, 100);
              summary = "Told ${target.name} to earn a title shot (-12 Morale).";
            }
          } else if (eventType == "BONUS_DEMAND") {
            if (choiceKey == "PAY_BONUS") {
              target.morale = (target.morale + 20).clamp(0, 100);
              target.isHoldingOut = false;
              target.contractedPop = target.pop;
              target.holdoutCooldownUntilWeek = state.absoluteWeek + 10;
              target.bonusEmailCooldownUntilWeek = state.absoluteWeek + 8;
              final int marketSalary = RosterNotifier.computeDynamicSalary(
                target.pop,
                target.greed,
                state.venueLevel,
                state.cash,
              );
              final int salaryFloor = (marketSalary * 0.70).round();
              if (target.salary < salaryFloor) {
                target.salary = salaryFloor;
              }
              summary = "Paid \$$cost bonus to ${target.name} (+20 Morale, salary floor adjusted, 10-wk holdout cooldown).";
            } else if (choiceKey == "OFFER_HALF") {
              final int halfCost = (cost ~/ 2).clamp(500, cost);
              target.morale = (target.morale + 10).clamp(0, 100);
              target.contractedPop = target.pop;
              target.holdoutCooldownUntilWeek = state.absoluteWeek + 10;
              target.bonusEmailCooldownUntilWeek = state.absoluteWeek + 8;
              if (target.morale >= 50) target.isHoldingOut = false;
              summary = "Paid \$$halfCost merch cut to ${target.name} (+10 Morale, 10-wk holdout cooldown).";
            } else {
              target.morale = (target.morale - 18).clamp(0, 100);
              if (target.morale < 30) target.isHoldingOut = true;
              summary = "Denied ${target.name}'s bonus request (-18 Morale).";
            }
          }

          await db.writeTxn(() async {
            await db.wrestlers.put(target!);
          });
          await ref.read(rosterProvider.notifier).loadRoster();
        } else {
          summary = "Response recorded for ${targetName ?? msg.sender}.";
        }
      }
    } else if (eventType == "BOARD_WARNING" || eventType == "TV_WARNING") {
      if (choiceKey == "PROMO_BLITZ") {
        if (state.cash < cost) return null;
        final ok = recordTransaction(
          delta: -cost,
          category: LedgerCategory.rpgEvent,
          note: "Emergency Promo Blitz",
        );
        if (!ok) return null;
        final int fanGain = 150 * state.venueLevel;
        adjustFansAndReputation(fanDelta: fanGain, repDelta: 2);
        summary = "Launched \$$cost Promo Blitz (+$fanGain Fans, +2 Rep, logged in Master Ledger).";
      } else if (choiceKey == "HOLD_MEETING") {
        if (!kIsWeb) {
          final db = await _getDb();
          final activeRoster = await db.wrestlers
              .filter()
              .companyIdEqualTo(0)
              .and()
              .isOnIREqualTo(false)
              .findAll();
          for (final w in activeRoster) {
            w.morale = (w.morale + 4).clamp(0, 100);
          }
          await db.writeTxn(() async {
            await db.wrestlers.putAll(activeRoster);
          });
          await ref.read(rosterProvider.notifier).loadRoster();
        }
        summary = "Held a locker-room rally (+4 Morale across active roster).";
      } else {
        summary = "Acknowledged — staying the course.";
      }
    } else if (eventType == "PROSPECT_POACH") {
      if (!kIsWeb && targetName != null && targetName.isNotEmpty) {
        final db = await _getDb();
        final target = await db.wrestlers.filter().nameEqualTo(targetName).findFirst();
        if (target == null) {
          summary = "Prospect is no longer in the SCW Academy.";
        } else if (choiceKey == "CALL_UP") {
          // Throws if active roster is already 12/12 so the player can free a slot first
          await ref.read(rosterProvider.notifier).callUpProspect(target);
          summary = "Called up ${target.name} to the Main Roster (\$${target.salary}/wk added to Master Ledger payroll)!";
        } else {
          // Let Rival Sign -> removes from Academy and logs developmental buyout fee to Master Ledger
          target.companyId = 1;
          target.isInAcademy = false;
          target.isRookie = false;
          target.academyReadyWeeks = 0;
          target.contractWeeks = 36;
          target.morale = 90;
          await db.writeTxn(() async {
            await db.wrestlers.put(target);
          });
          recordTransaction(
            delta: cost,
            category: LedgerCategory.rpgEvent,
            note: "Academy Buyout Fee: ${target.name}",
          );
          await ref.read(rosterProvider.notifier).loadRoster();
          summary = "Empire Wrestling signed ${target.name} — collected \$$cost developmental buyout (logged in Master Ledger).";
        }
      }
    } else if (eventType == "VETERAN_RETIREMENT") {
      if (!kIsWeb && targetName != null && targetName.isNotEmpty) {
        final db = await _getDb();
        final target = await db.wrestlers.filter().nameEqualTo(targetName).findFirst();
        if (target == null) {
          summary = "Veteran retirement recorded.";
        } else if (choiceKey == "SPECIAL_ATTRACTION_EXT") {
          if (state.cash < cost) return null;
          await ref.read(rosterProvider.notifier).transitionToSpecialAttraction(target, bonusCost: cost);
          summary = "Signed ${target.name} to a PPV-only Special Attraction extension (-\$$cost logged in Master Ledger)!";
        } else {
          target.morale = 100;
          await db.writeTxn(() async {
            await db.wrestlers.put(target);
          });
          await ref.read(rosterProvider.notifier).loadRoster();
          summary = "Approved ${target.name}'s Farewell Tour (${target.retirementWeeksLeft ?? 3} weeks left — book their Farewell Match for +0.5★ bonus!).";
        }
      }
    } else if (eventType == "RPG_CURVEBALL") {
      final spec = RpgEventsEngine.findInteractiveById(msg.curveballId);
      final choices = spec?.choices?.call(state.venueLevel) ?? const <CurveballChoiceSpec>[];
      final selected = choices.where((c) => c.key == choiceKey).firstOrNull;
      if (selected != null) {
        if (selected.cashDelta < 0 && state.cash < -selected.cashDelta) {
          return null;
        }
        if (selected.cashDelta != 0) {
          final ok = recordTransaction(
            delta: selected.cashDelta,
            category: LedgerCategory.rpgEvent,
            note: "RPG Curveball: ${spec!.id}",
          );
          if (!ok) return null;
        }
        if (selected.fanDelta != 0 || selected.repDelta != 0) {
          adjustFansAndReputation(
            fanDelta: selected.fanDelta,
            repDelta: selected.repDelta,
          );
        }
        if (selected.moraleDelta != 0 && !kIsWeb) {
          final db = await _getDb();
          if (selected.affectsAllRoster) {
            final active = await db.wrestlers
                .filter()
                .companyIdEqualTo(0)
                .and()
                .isOnIREqualTo(false)
                .findAll();
            for (final w in active) {
              w.morale = (w.morale + selected.moraleDelta).clamp(0, 100);
            }
            await db.writeTxn(() async {
              await db.wrestlers.putAll(active);
            });
          } else if (targetName != null && targetName.isNotEmpty) {
            final target = await db.wrestlers.filter().nameEqualTo(targetName).findFirst();
            if (target != null) {
              target.morale = (target.morale + selected.moraleDelta).clamp(0, 100);
              await db.writeTxn(() async {
                await db.wrestlers.put(target);
              });
            }
          }
          await ref.read(rosterProvider.notifier).loadRoster();
        }
        final String moneyTag = selected.cashDelta != 0
            ? " (${selected.cashDelta > 0 ? '+' : '-'}\$${selected.cashDelta.abs()} logged in Master Ledger)"
            : "";
        summary = "${selected.label}$moneyTag";
      }
    }

    if (!kIsWeb) {
      final db = await _getDb();
      msg.isRead = true;
      msg.actionRequired = false;
      msg.resolvedAction = summary;
      await db.writeTxn(() async {
        await db.newsItems.put(msg);
      });
    } else {
      msg.isRead = true;
      msg.actionRequired = false;
      msg.resolvedAction = summary;
    }

    return summary;
  }

  Future<void> _generateWeeklyCommunications(
    double showRating,
    double rivalRating,
    List<Wrestler> roster,
    List<Match> card,
    List<Wrestler> aiSignings,
    List<Wrestler> aiReleases, {
    required int projectedCash,
    required bool tvDealCanceled,
    required bool tvWarningIssued,
    String? affectedNetworkName,
    double? requiredTvMinRating,
    int tvWarningStrikes = 0,
    String difficulty = "NORMAL",
    List<Wrestler> poachedReadyProspects = const [],
    List<Wrestler> newlyRetiringVeterans = const [],
    List<Wrestler> completedRetirements = const [],
  }) async {
    if (kIsWeb) return;
    final db = await _getDb();
    List<NewsItem> newMessages = [];
    final String showTitle = state.isPPV ? state.nextPPVName : state.tvShowName;

    // 0. PHASE 2 PRIORITY ALERTS: ACADEMY POACHING & VETERAN RETIREMENTS
    for (final p in poachedReadyProspects) {
      final existingPoach = await db.newsItems
          .filter()
          .eventTypeEqualTo("PROSPECT_POACH")
          .and()
          .targetWrestlerNameEqualTo(p.name)
          .findFirst();
      if (existingPoach != null && (existingPoach.resolvedAction == null || existingPoach.resolvedAction!.isEmpty)) {
        continue;
      }
      final int buyoutFee = (p.overallRating * 150 * state.venueLevel).clamp(5000, 75000);
      newMessages.add(
        NewsItem()
          ..sender = "SCW Academy Director"
          ..subject = "POACH ALERT: Empire Wrestling Bids on ${p.name}!"
          ..body = "${p.name} (${p.overallRating} OVR — MAIN ROSTER READY) has been sitting in the SCW Academy for ${p.academyReadyWeeks ?? state.prospectPoachWindowWeeks} weeks.\n\nEmpire Wrestling just submitted a formal offer! Call them up to your Main Roster now, or let them sign with Empire Wrestling and collect a \$$buyoutFee developmental buyout fee."
          ..timestamp = DateTime.now()
          ..isRead = false
          ..actionRequired = true
          ..type = "EMAIL"
          ..eventType = "PROSPECT_POACH"
          ..targetWrestlerName = p.name
          ..proposedCashAmount = buyoutFee,
      );
    }

    for (final vet in newlyRetiringVeterans) {
      final int extBonus = (vet.salary * 3).clamp(3000, 50000);
      newMessages.add(
        NewsItem()
          ..sender = vet.name
          ..subject = "FAREWELL ANNOUNCEMENT: Hanging Up My Boots"
          ..body = "Boss, after ${vet.matchesWorked} battles in the ring (Age ${vet.age ?? 38}), my body is telling me it's time to step away.\n\nI have ${vet.retirementWeeksLeft ?? 3} weeks left before I officially retire and come off your payroll. Book me in a Farewell Match to send the fans home happy—or if you want one more PPV-only run, offer me a Special Attraction extension (\$$extBonus)."
          ..timestamp = DateTime.now()
          ..isRead = false
          ..actionRequired = true
          ..type = "EMAIL"
          ..eventType = "VETERAN_RETIREMENT"
          ..targetWrestlerName = vet.name
          ..proposedCashAmount = extBonus,
      );
    }

    for (final retired in completedRetirements) {
      newMessages.add(
        NewsItem()
          ..sender = "SCW Front Office"
          ..subject = "LEGEND RETIRED: ${retired.name} Exits Active Roster"
          ..body = "${retired.name} has officially retired from active competition after a storied career! Their roster spot is now open and their weekly salary has been removed from your Master Ledger payroll."
          ..timestamp = DateTime.now()
          ..isRead = false
          ..actionRequired = false
          ..type = "EMAIL",
      );
      newMessages.add(
        NewsItem()
          ..sender = "Wrestling Observer"
          ..subject = "THANK YOU, ${retired.name.toUpperCase()}!"
          ..body = "Fans across the industry are paying tribute to ${retired.name}, who officially retired from ${state.promotionName} this week after ${retired.matchesWorked} matches."
          ..timestamp = DateTime.now()
          ..isRead = false
          ..actionRequired = false
          ..type = "DIRT_SHEET",
      );
    }

    // 1. RICH DIRT SHEET SHOW REACTION (Always active every week)
    if (card.isNotEmpty) {
      final Match mainEvent = card.last;
      final Match bestMatch = card.reduce((a, b) => a.rating >= b.rating ? a : b);
      final String warLine = showRating > rivalRating
          ? "${state.promotionName} beat Empire Wrestling ($showRating★ vs $rivalRating★) in the weekly ratings war!"
          : (showRating < rivalRating
              ? "Empire Wrestling edged out ${state.promotionName} ($rivalRating★ vs $showRating★) this week."
              : "Both promotions tied at $showRating★ in a dead heat.");
      final String meLine = (mainEvent.winnerName.isNotEmpty && mainEvent.winnerName != "Draw")
          ? "${mainEvent.winnerName} defeated ${mainEvent.loserName} via ${mainEvent.finishType} (${mainEvent.rating}★)."
          : "The main event ended in a dramatic ${mainEvent.finishType} (${mainEvent.rating}★).";
      final String motnLine = bestMatch != mainEvent
          ? "\n\nMatch of the Night honors went to ${bestMatch.winnerName} vs ${bestMatch.loserName} (${bestMatch.rating}★)."
          : "";

      newMessages.add(
        NewsItem()
          ..sender = "The Insider"
          ..subject = "Show Recap: $showTitle ($showRating★)"
          ..body = "$meLine$motnLine\n\nRatings War Update: $warLine"
          ..timestamp = DateTime.now()
          ..isRead = false
          ..actionRequired = false
          ..type = "DIRT_SHEET",
      );
    }

    // 2. SOCIAL MEDIA REACTION (Always active every week)
    String socialSubject = "";
    String socialBody = "";
    if (showRating >= 4.0) {
      socialSubject = "Trending: #$showTitle Classic!";
      socialBody = "Just finished watching $showTitle. Absolutely incredible wrestling tonight! $showRating stars easy. 📈🔥";
    } else if (showRating >= 3.0) {
      socialSubject = "Trending: Solid $showTitle";
      socialBody = "Good matches on $showTitle tonight ($showRating★). The card flowed nicely and left fans wanting next week's show. 👍";
    } else if (showRating >= 2.0) {
      socialSubject = "Trending: Mixed Reactions";
      socialBody = "$showTitle ($showRating★) had a few bright spots, but the crowd expects hotter feuds and bigger main events.";
    } else {
      socialSubject = "Trending: Refund Please";
      socialBody = "That $showTitle ($showRating★) card was rough. The booking needs a serious shakeup next week. 📉🗑️";
    }
    newMessages.add(
      NewsItem()
        ..sender = "@SmarkyMark"
        ..subject = socialSubject
        ..body = socialBody
        ..timestamp = DateTime.now()
        ..isRead = false
        ..actionRequired = false
        ..type = "SOCIAL",
    );

    // 3. LIVING WORLD INTERACTIVE EMAIL TRIGGERS (1–2 contextual office/locker-room emails per week!)
    int interactiveEmailsSent = 0;

    // 3A. TV Deal Cancellation or Network Warning (highest priority)
    if (tvDealCanceled && affectedNetworkName != null) {
      newMessages.add(
        NewsItem()
          ..sender = "$affectedNetworkName Executives"
          ..subject = "CONTRACT TERMINATED: Dropped from $affectedNetworkName!"
          ..body = "We gave you fair warning. $showTitle pulled a $showRating★ rating against our ${requiredTvMinRating?.toStringAsFixed(1) ?? ''}★ minimum.\n\nEffective immediately, $affectedNetworkName has CANCELED your broadcast contract. Head to the Broadcasting Hub to negotiate a new network deal."
          ..timestamp = DateTime.now()
          ..isRead = false
          ..actionRequired = false
          ..type = "EMAIL"
          ..eventType = "TV_CANCELED",
      );
      interactiveEmailsSent++;
    } else if (tvWarningIssued && affectedNetworkName != null) {
      final int blitzCost = (2000 * state.venueLevel).clamp(2000, 40000);
      final String strikeText = difficulty == "TYCOON"
          ? "Strike $tvWarningStrikes of 2 — ONE MORE MISS AND WE PULL THE PLUG."
          : (difficulty == "HARD"
              ? "Strike $tvWarningStrikes of 3 — repeated misses will terminate your TV deal."
              : "Your weekly TV payout was slashed by 50% this week.");
      newMessages.add(
        NewsItem()
          ..sender = "$affectedNetworkName Executives"
          ..subject = "NETWORK WARNING: Ratings Below ${requiredTvMinRating?.toStringAsFixed(1) ?? ''}★!"
          ..body = "$showTitle only scored $showRating★ this week, falling short of our ${requiredTvMinRating?.toStringAsFixed(1) ?? ''}★ requirement.\n\n$strikeText\n\nHow do you want to respond before next week's broadcast?"
          ..timestamp = DateTime.now()
          ..isRead = false
          ..actionRequired = true
          ..type = "EMAIL"
          ..eventType = "TV_WARNING"
          ..proposedCashAmount = blitzCost,
      );
      interactiveEmailsSent++;
    }

    // 3B. Unbooked Wrestler Sitting Off TV for 2+ Weeks
    final playerHealthy = roster
        .where((w) => w.companyId == 0 && !w.isOnIR && !w.isInjured)
        .toList();
    final neglected = playerHealthy
        .where((w) => (w.weeksUnbooked ?? 0) >= 2 && !w.isHoldingOut)
        .toList()
      ..sort((a, b) {
        final cmp = (b.weeksUnbooked ?? 0).compareTo(a.weeksUnbooked ?? 0);
        return cmp != 0 ? cmp : b.pop.compareTo(a.pop);
      });

    if (neglected.isNotEmpty && interactiveEmailsSent < 2) {
      final Wrestler w = neglected.first;
      final int weeksOff = w.weeksUnbooked ?? 2;
      final int bonusAsk = (w.salary * 2).clamp(1500, 15000);
      newMessages.add(
        NewsItem()
          ..sender = w.name
          ..subject = "Put Me On TV! ($weeksOff Weeks Unbooked)"
          ..body = "Boss, I've been sitting in catering for $weeksOff straight weeks while other people get all the TV time. I didn't sign with ${state.promotionName} to collect dust.\n\nBook me on the next card, pay me a \$$bonusAsk quiet bonus to make it right, or tell me to my face that you don't have plans for me."
          ..timestamp = DateTime.now()
          ..isRead = false
          ..actionRequired = true
          ..type = "EMAIL"
          ..eventType = "UNBOOKED_DEMAND"
          ..targetWrestlerName = w.name
          ..proposedCashAmount = bonusAsk,
      );
      interactiveEmailsSent++;
    }

    // 3C. Top Star Requesting a Title Shot OR Bonus
    if (interactiveEmailsSent < 2 && playerHealthy.isNotEmpty) {
      final int absWeek = state.absoluteWeek;
      final topContenders = playerHealthy
          .where((w) =>
              !w.isChampion &&
              !w.isTVChampion &&
              w.pop >= 60 &&
              w.activePromise.isEmpty &&
              !w.isHoldingOut &&
              absWeek >= w.bonusEmailCooldownUntilWeek &&
              absWeek >= w.holdoutCooldownUntilWeek &&
              (neglected.isEmpty || w.name != neglected.first.name))
          .toList()
        ..sort((a, b) => b.pop.compareTo(a.pop));

      final bonusCandidates = playerHealthy
          .where((w) =>
              !w.isHoldingOut &&
              absWeek >= w.bonusEmailCooldownUntilWeek &&
              absWeek >= w.holdoutCooldownUntilWeek &&
              (w.pop >= 65 || w.morale < 65 || w.greed >= 60) &&
              (neglected.isEmpty || w.name != neglected.first.name))
          .toList()
        ..sort((a, b) => b.pop.compareTo(a.pop));

      final bool preferTitleShot =
          topContenders.isNotEmpty && (_rng.nextBool() || bonusCandidates.isEmpty);

      if (preferTitleShot) {
        final Wrestler star = topContenders[_rng.nextInt(min(3, topContenders.length))];
        final int bonusAsk = (star.salary * 3).clamp(2500, 25000);
        newMessages.add(
          NewsItem()
            ..sender = star.name
            ..subject = "I Want a Championship Opportunity"
            ..body = "Look at the crowd reactions I'm getting every week (${star.pop} POP). Fans want to see me wearing gold!\n\nPromise me a title run within the next 4 weeks, slip me a \$$bonusAsk main-event bonus while I wait, or tell me to get back in line."
            ..timestamp = DateTime.now()
            ..isRead = false
            ..actionRequired = true
            ..type = "EMAIL"
            ..eventType = "TITLE_SHOT_REQUEST"
            ..targetWrestlerName = star.name
            ..proposedCashAmount = bonusAsk,
        );
        interactiveEmailsSent++;
      } else if (bonusCandidates.isNotEmpty) {
        final Wrestler star = bonusCandidates[_rng.nextInt(min(3, bonusCandidates.length))];
        final int bonusAsk = (star.salary * 3).clamp(2000, 30000);
        star.bonusEmailCooldownUntilWeek = absWeek + 6;
        await db.writeTxn(() async {
          await db.wrestlers.put(star);
        });
        newMessages.add(
          NewsItem()
            ..sender = star.name
            ..subject = "Locker Room Bonus Request"
            ..body = "Boss, I've been putting my body on the line every week for ${state.promotionName}, and Empire Wrestling is throwing huge money around the industry.\n\nA \$$bonusAsk performance bonus would keep me locked in and motivated. What do you say?"
            ..timestamp = DateTime.now()
            ..isRead = false
            ..actionRequired = true
            ..type = "EMAIL"
            ..eventType = "BONUS_DEMAND"
            ..targetWrestlerName = star.name
            ..proposedCashAmount = bonusAsk,
        );
        interactiveEmailsSent++;
      }
    }

    // 3D. Assistant GM / Board Warnings if Cash or Ratings Drop
    final bool cashLow = projectedCash < 20000;
    final bool ratingDropped = showRating < 2.5;
    final bool losingRatingsWar = state.week >= 3 && state.rivalWins > state.playerWins;

    if ((cashLow || ratingDropped || losingRatingsWar) && interactiveEmailsSent < 2) {
      final int blitzCost = (1500 * state.venueLevel).clamp(1500, 30000);
      final String sender = cashLow ? "Board of Directors" : "Assistant GM";
      final String subject = cashLow
          ? "URGENT: Cash Reserves Critically Low (\$$projectedCash)"
          : (ratingDropped
              ? "Assistant GM: Crowd Cooling Off ($showRating★)"
              : "Board Warning: Losing the Ratings War");
      final String body = cashLow
          ? "Our cash reserves dropped to \$$projectedCash! Trim expensive payroll or land a stronger TV/Sponsor deal fast—hitting \$0 means bankruptcy.\n\nWe can rally the locker room for free, or invest \$$blitzCost into an emergency promo blitz to spike next week's ticket sales."
          : (ratingDropped
              ? "$showTitle only pulled $showRating★ this week. Our audience expects hotter rivalries and stronger main events.\n\nDo you want to authorize a \$$blitzCost local promo blitz, rally the locker room, or stay the course?"
              : "Empire Wrestling holds the lead in the weekly ratings war (${state.rivalWins} to ${state.playerWins}). The Board expects a stronger main event next week.\n\nChoose how to respond:");

      newMessages.add(
        NewsItem()
          ..sender = sender
          ..subject = subject
          ..body = body
          ..timestamp = DateTime.now()
          ..isRead = false
          ..actionRequired = true
          ..type = "EMAIL"
          ..eventType = "BOARD_WARNING"
          ..proposedCashAmount = blitzCost,
      );
      interactiveEmailsSent++;
    }

    // 3E. Milestone / Storyline Guidance Emails
    if (state.week == 1) {
      newMessages.add(
        NewsItem()
          ..sender = "Assistant GM"
          ..subject = "Week 1 Wrap-Up & Scouting Tip"
          ..body = "First show is in the books, Boss! Keep an eye on talent stamina—overworked wrestlers risk injury. Also remember that weekly TV cards now feature 5 match slots and PPVs feature 7 slots, and you can use 'Auto-Fill Open Slots' anytime."
          ..timestamp = DateTime.now()
          ..isRead = false
          ..actionRequired = false
          ..type = "EMAIL",
      );
    } else if (state.week == 3) {
      newMessages.add(
        NewsItem()
          ..sender = "Assistant GM"
          ..subject = "PPV Next Week: 7-Match Card!"
          ..body = "Heads up—our first Pay-Per-View (${state.nextPPVName}) is next week! PPVs feature 7 match slots and generate massive revenue when Rivalry Heat is high."
          ..timestamp = DateTime.now()
          ..isRead = false
          ..actionRequired = false
          ..type = "EMAIL",
      );
    } else if (state.week == 10) {
      newMessages.add(
        NewsItem()
          ..sender = "HR Department"
          ..subject = "Contract Expirations Coming Up"
          ..body = "Keep an eye on the Roster screen. Several talent contracts are nearing expiration—if they hit Free Agency, Empire Wrestling may swoop in!"
          ..timestamp = DateTime.now()
          ..isRead = false
          ..actionRequired = false
          ..type = "EMAIL",
      );
    }

    if (state.week == 12 || state.week == 24 || state.week == 36) {
      String performance = "";
      if (state.playerWins > state.rivalWins && projectedCash >= 100000) {
        performance = "Excellent work, Boss. You are dominating the rival promotion in the TV ratings and our profit margins are fantastic. Keep this momentum going into the next quarter.";
      } else if (state.playerWins > state.rivalWins) {
        performance = "We are very pleased that we are winning the ratings war against the competition. However, keep a close eye on the budget. Ratings don't matter if we go bankrupt.";
      } else if (projectedCash >= 100000) {
        performance = "Financially, the company is in a great spot and your budget management is commendable. But we are getting crushed in the TV ratings! You need hotter storylines and better matches.";
      } else {
        performance = "UNACCEPTABLE. We are losing the ratings war AND bleeding cash. If you don't turn this around by year-end, the Board will demand major changes.";
      }
      newMessages.add(
        NewsItem()
          ..sender = "Board of Directors"
          ..subject = "Q${state.week ~/ 12} Performance Review"
          ..body = performance
          ..timestamp = DateTime.now()
          ..isRead = false
          ..actionRequired = false
          ..type = "EMAIL",
      );
    }

    // 4. EXTRA DIRT SHEET & AI INDUSTRY MOVEMENT
    var banger = card.where((m) => m.rating >= 4.5).firstOrNull;
    if (banger != null && banger.winnerName.isNotEmpty && banger.winnerName != "Draw") {
      newMessages.add(
        NewsItem()
          ..sender = "Wrestling Observer"
          ..subject = "Match of the Year Contender?"
          ..body = "Fans are buzzing about ${banger.winnerName} vs ${banger.loserName} (${banger.rating}★) on $showTitle. An instant classic in ring psychology!"
          ..timestamp = DateTime.now()
          ..isRead = false
          ..actionRequired = false
          ..type = "DIRT_SHEET",
      );
    }

    for (var w in aiSignings) {
      if (w.pop >= 85) {
        newMessages.add(NewsItem()..sender = "Wrestling Observer"..subject = "MAJOR SIGNING: ${w.name} to Empire Wrestling!"..body = "The wrestling world is shocked! Empire Wrestling just backed up the Brinks truck to sign ${w.name} to an exclusive deal. This shifts the balance of power!"..timestamp = DateTime.now()..isRead = false..actionRequired = false..type = "DIRT_SHEET");
        newMessages.add(NewsItem()..sender = "Assistant GM"..subject = "Boss, did you see this?!"..body = "They just signed ${w.name}! We completely missed out on a top star. We need to counter-program this immediately."..timestamp = DateTime.now()..isRead = false..actionRequired = false..type = "EMAIL");
      } else if (w.pop >= 70) {
        newMessages.add(NewsItem()..sender = "Wrestling Observer"..subject = "Empire Wrestling signs ${w.name}"..body = "Solid mid-card acquisition for the competition as they pick up ${w.name} from free agency."..timestamp = DateTime.now()..isRead = false..actionRequired = false..type = "DIRT_SHEET");
      }
    }

    for (var w in aiReleases) {
      if (w.pop >= 75) {
        newMessages.add(NewsItem()..sender = "Wrestling Observer"..subject = "SHOCKING RELEASE: ${w.name}"..body = "We can confirm Empire Wrestling has officially released ${w.name}. Could be a huge free-agent pickup for us!"..timestamp = DateTime.now()..isRead = false..actionRequired = false..type = "DIRT_SHEET");
      }
    }

    // 4B. PHASE 3: 32-EVENT WEEKLY RPG CURVEBALLS (Inbox + Dirt Sheet/Social)
    final curveballs = RpgEventsEngine.generateWeeklyCurveballs(
      playerRoster: playerHealthy,
      promotionName: state.promotionName,
      venueLevel: state.venueLevel,
      rng: _rng,
    );
    newMessages.addAll(curveballs);

    if (newMessages.isNotEmpty) {
      await db.writeTxn(() async { await db.newsItems.putAll(newMessages); });
    }
  }
}

final gameProvider = StateNotifierProvider<GameNotifier, GameState>((ref) => GameNotifier(ref));