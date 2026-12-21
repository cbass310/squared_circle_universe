import 'dart:math';
import 'package:flutter/foundation.dart' show kIsWeb, debugPrint, visibleForTesting;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/isar_compat.dart';
import '../data/isar_service.dart';
import '../data/services/roster_name_pools.dart';
import '../data/models/wrestler.dart';
import '../data/models/match.dart'; 
import '../data/models/show_history.dart';
import '../data/models/game_save.dart';
import '../data/models/rivalry.dart'; 
import '../data/models/news_item.dart'; 
import '../data/models/show_card.dart'; 
import '../data/models/tv_network_deal.dart'; 
import '../data/models/sponsorship_deal.dart'; 
import '../data/models/financial_record.dart';
import '../data/models/milestone.dart';
import '../data/models/yearly_archive.dart';
import 'game_state_provider.dart'; 
import 'rival_provider.dart';      

class UIRivalry {
  final Wrestler wrestlerA;
  final Wrestler wrestlerB;
  final String name;
  final int heat;
  final int durationWeeks;

  UIRivalry({
    required this.wrestlerA,
    required this.wrestlerB,
    required this.name,
    this.heat = 50,
    this.durationWeeks = 0,
  });
}

class TitleInfo {
  final String beltName;
  final String championName;
  final int reignWeeks;

  TitleInfo({
    required this.beltName,
    required this.championName,
    required this.reignWeeks,
  });
}

class AwardResult {
  final String wrestlerOfTheYear;
  final String matchOfTheYear;
  final double matchRating;
  final String tagTeamOfTheYear;
  final String mostImproved;
  final int totalProfit;

  AwardResult({
    required this.wrestlerOfTheYear,
    required this.matchOfTheYear,
    required this.matchRating,
    required this.tagTeamOfTheYear,
    required this.mostImproved,
    required this.totalProfit,
  });
}

class RandomEvent {
  final String title;
  final String description;
  final String optionA;
  final String optionB;
  final Function(WidgetRef) onOptionA;
  final Function(WidgetRef) onOptionB;

  RandomEvent({
    required this.title,
    required this.description,
    required this.optionA,
    required this.optionB,
    required this.onOptionA,
    required this.onOptionB,
  });
}

class RosterState {
  final List<Wrestler> roster;
  final List<Wrestler> injuredReserve; 
  final List<Wrestler> academyProspects;
  final List<Wrestler> freeAgents;
  final List<Wrestler> unscoutedProspects; 
  final List<UIRivalry> activeRivalries; 
  final List<TitleInfo> titleHistory; 
  final int venueLevel; 
  final int bankAccount; 
  final bool isLoading;

  RosterState({
    this.roster = const [], 
    this.injuredReserve = const [],
    this.academyProspects = const [],
    this.freeAgents = const [], 
    this.unscoutedProspects = const [],
    this.activeRivalries = const [],
    this.titleHistory = const [], 
    this.venueLevel = 1, 
    this.bankAccount = 50000, 
    this.isLoading = true
  });

  RosterState copyWith({
    List<Wrestler>? roster, 
    List<Wrestler>? injuredReserve,
    List<Wrestler>? academyProspects,
    List<Wrestler>? freeAgents, 
    List<Wrestler>? unscoutedProspects,
    List<UIRivalry>? activeRivalries, 
    List<TitleInfo>? titleHistory,
    int? venueLevel,
    int? bankAccount,
    bool? isLoading
  }) {
    return RosterState(
      roster: roster ?? this.roster,
      injuredReserve: injuredReserve ?? this.injuredReserve,
      academyProspects: academyProspects ?? this.academyProspects,
      freeAgents: freeAgents ?? this.freeAgents,
      unscoutedProspects: unscoutedProspects ?? this.unscoutedProspects,
      activeRivalries: activeRivalries ?? this.activeRivalries,
      titleHistory: titleHistory ?? this.titleHistory,
      venueLevel: venueLevel ?? this.venueLevel,
      bankAccount: bankAccount ?? this.bankAccount,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class RosterNotifier extends StateNotifier<RosterState> {
  final Ref ref;
  Isar? _isar;
  final Random _rng = Random();

  RosterNotifier(this.ref) : super(RosterState()) {
    _init();
  }

  @visibleForTesting
  RosterNotifier.forTest(this.ref, RosterState initialState) : super(initialState);

  Future<void> _init() async {
    if (kIsWeb) {
      _seedInMemoryRoster();
      return;
    }

    try {
      _isar = await IsarService.open(rethrowOnError: true);
      if (_isar == null) {
        state = state.copyWith(isLoading: false);
        return;
      }

      final count = await _isar!.wrestlers.count();
      if (count < 24) { 
        await factoryReset(); 
      } else {
        await loadRoster();
        _initTitles(); 
      }
    } catch (e) {
      debugPrint('RosterNotifier._init failed: $e');
      state = state.copyWith(isLoading: false);
    }
  }

  void _seedInMemoryRoster() {
    final bosses = _generateBossCharacters();
    final generatedPool = _generateRandomRoster(90);
    generatedPool.sort((a, b) => b.pop.compareTo(a.pop));

    for (int i = 0; i < 24; i++) {
      generatedPool[i * 2].companyId = 0;
      generatedPool[i * 2].cardPosition = i < 6 ? "Main Eventer" : i < 16 ? "Mid-Carder" : "Opener";
      if (i == 0) generatedPool[i * 2].isChampion = true;
      if (i == 4) generatedPool[i * 2].isTVChampion = true;

      generatedPool[(i * 2) + 1].companyId = 1;
      generatedPool[(i * 2) + 1].cardPosition = i < 6 ? "Main Eventer" : i < 16 ? "Mid-Carder" : "Opener";
    }

    final prospectPool = _generateRandomRoster(20, isRookie: true);
    // Seed 2 starter prospects directly into the SCW Academy
    for (int i = 0; i < 2 && i < prospectPool.length; i++) {
      prospectPool[i].companyId = 0;
      prospectPool[i].isInAcademy = true;
      prospectPool[i].isScouted = true;
      prospectPool[i].salary = 200;
      prospectPool[i].pop = (54 + _rng.nextInt(12)).clamp(50, 68);
      prospectPool[i].ringSkill = (58 + _rng.nextInt(12)).clamp(52, 70);
      prospectPool[i].micSkill = (50 + _rng.nextInt(14)).clamp(45, 66);
      prospectPool[i].popPotential = (82 + _rng.nextInt(13)).clamp(80, 96);
      prospectPool[i].potentialSkill = prospectPool[i].popPotential;
    }
    final all = [...bosses, ...generatedPool];

    state = state.copyWith(
      roster: all.where((w) => w.companyId == 0 && !(w.isInAcademy ?? false) && !(w.isRetired ?? false)).toList(),
      injuredReserve: const [],
      academyProspects: prospectPool.where((w) => w.companyId == 0 && (w.isInAcademy ?? false)).toList(),
      freeAgents: all.where((w) => w.companyId == -1 && !(w.isRetired ?? false)).toList(),
      unscoutedProspects: prospectPool.where((w) => w.companyId == -1).toList(),
      activeRivalries: const [],
      titleHistory: const [],
      isLoading: false,
    );
    _initTitles();
  }

  // 🚨 THE NEW DYNAMIC ECONOMY CALCULATOR 🚨
  static int computeDynamicSalary(
    int pop,
    int greed,
    int venueLevel,
    int companyCash,
  ) {
    // 1. Base Scale: Exponential growth for top stars
    double baseValue = pop * 12.0;
    if (pop >= 70) baseValue = pop * 25.0;
    if (pop >= 85) baseValue = pop * 60.0;
    if (pop >= 95) baseValue = pop * 100.0;

    // 2. Smoothed Venue Multiplier (removes brutal L2->L3->L4 cliff)
    double venueMultiplier = 0.65;
    if (venueLevel == 2) venueMultiplier = 1.15;
    if (venueLevel == 3) venueMultiplier = 2.0;
    if (venueLevel >= 4) venueMultiplier = 3.5;

    // 3. The Greed Factor (0.7x to 1.7x)
    double greedMultiplier = 0.7 + (greed / 100.0);

    // 4. The Wealth Tax (or Desperation Discount)
    double wealthTax = 1.0;
    if (companyCash > 5000000) {
      wealthTax = 1.5;
    } else if (companyCash > 1000000) {
      wealthTax = 1.25;
    } else if (companyCash < 25000) {
      wealthTax = 0.85; // Wrestlers take a cut to help a struggling company!
    }

    int finalSalary =
        (baseValue * venueMultiplier * greedMultiplier * wealthTax).toInt();

    // Round to the nearest 100 for clean UI numbers (e.g. $15,400 instead of $15,432)
    int roundedSalary = (finalSalary / 100).round() * 100;
    if (roundedSalary < 100) roundedSalary = 100; // Absolute floor

    return roundedSalary;
  }

  int calculateDynamicSalary(
    int pop,
    int greed,
    int venueLevel,
    int companyCash,
  ) {
    return computeDynamicSalary(pop, greed, venueLevel, companyCash);
  }

  Future<void> loadRoster() async {
    if (_isar == null) {
      state = state.copyWith(isLoading: false);
      return;
    }
    
    try {
      final allWrestlers = await _isar!.wrestlers.where().findAll();
      final gameState = ref.read(gameProvider);
      int absoluteWeek = (gameState.year * 48) + gameState.week;
      
      final rosterList = allWrestlers
          .where((w) =>
              w.companyId == 0 &&
              w.isOnIR != true &&
              !(w.isInAcademy ?? false) &&
              !(w.isRetired ?? false))
          .toList();
      final irList = allWrestlers
          .where((w) =>
              w.companyId == 0 &&
              w.isOnIR == true &&
              !(w.isInAcademy ?? false) &&
              !(w.isRetired ?? false))
          .toList();
      final academyList = allWrestlers
          .where((w) =>
              w.companyId == 0 &&
              (w.isInAcademy ?? false) &&
              !(w.isRetired ?? false))
          .toList();
      
      final freeAgentList = allWrestlers.where((w) => 
        w.companyId == -1 && 
        w.isRookie != true && 
        !(w.isRetired ?? false) &&
        absoluteWeek >= w.cooldownUntilWeek
      ).toList();
      
      final prospectList = allWrestlers
          .where((w) => w.companyId == -1 && w.isRookie == true && !(w.isRetired ?? false))
          .toList();
      
      List<UIRivalry> mappedRivalries = [];
      
      try {
        final allDbRivalries = await _isar!.rivalrys.where().findAll();
        final allTalent = [...rosterList, ...irList, ...freeAgentList];

        for (var r in allDbRivalries) {
          if (r.status == RivalryStatus.active) {
            Wrestler? wA;
            Wrestler? wB;
            
            for (var w in allTalent) {
              if (w.name == r.wrestler1Name) wA = w;
              if (w.name == r.wrestler2Name) wB = w;
            }
            
            if (wA != null && wB != null) {
              mappedRivalries.add(
                UIRivalry( 
                  wrestlerA: wA,
                  wrestlerB: wB,
                  name: "${wA.name} vs ${wB.name}",
                  heat: r.heat,
                  durationWeeks: r.durationWeeks,
                )
              );
            }
          }
        }
      } catch (e) {
        print("Rivalry Schema Missing: $e");
      }

      state = state.copyWith(
        roster: rosterList, 
        injuredReserve: irList,
        academyProspects: academyList,
        freeAgents: freeAgentList, 
        unscoutedProspects: prospectList,
        activeRivalries: mappedRivalries, 
        isLoading: false
      );
    } catch (e) {
      state = state.copyWith(isLoading: false);
    }
  }

  void _initTitles() {
    if (state.titleHistory.isEmpty && state.roster.isNotEmpty) {
      Wrestler? worldChamp;
      Wrestler? tvChamp;
      
      for (var w in state.roster) {
        if (w.isChampion == true) worldChamp = w;
        if (w.isTVChampion == true) tvChamp = w;
      }

      state = state.copyWith(titleHistory: [
        if (worldChamp != null) TitleInfo(beltName: "World Heavyweight", championName: worldChamp.name, reignWeeks: 1),
        if (tvChamp != null) TitleInfo(beltName: "Television Title", championName: tvChamp.name, reignWeeks: 1),
      ]);
    }
  }

  void advanceTitleReigns() {
    List<TitleInfo> updated = List.from(state.titleHistory);
    if (updated.isNotEmpty) {
      var wIdx = updated.lastIndexWhere((t) => t.beltName.contains("World"));
      if (wIdx != -1) {
        updated[wIdx] = TitleInfo(beltName: updated[wIdx].beltName, championName: updated[wIdx].championName, reignWeeks: updated[wIdx].reignWeeks + 1);
      }

      var tIdx = updated.lastIndexWhere((t) => t.beltName.contains("Television"));
      if (tIdx != -1) {
        updated[tIdx] = TitleInfo(beltName: updated[tIdx].beltName, championName: updated[tIdx].championName, reignWeeks: updated[tIdx].reignWeeks + 1);
      }
    }
    state = state.copyWith(titleHistory: updated);
  }

  void recordTitleChange(String belt, String newChamp) {
    List<TitleInfo> updated = List.from(state.titleHistory);
    updated.add(TitleInfo(beltName: belt, championName: newChamp, reignWeeks: 1));
    state = state.copyWith(titleHistory: updated);
  }

  Future<void> moveToIR(Wrestler w) async {
    if (_isar == null) return;
    if (state.injuredReserve.length >= 3) return; 
    if (!w.isInjured) return; 

    await _isar!.writeTxn(() async {
      w.isOnIR = true;
      w.isChampion = false; 
      w.isTVChampion = false;
      await _isar!.wrestlers.put(w);
    });
    
    await ref.read(gameProvider.notifier).unlockMilestone("medical_ward");
    await loadRoster();
  }

  Future<void> removeFromIR(Wrestler w) async {
    if (_isar == null) return;
    if (state.roster.length >= 24) return; 

    await _isar!.writeTxn(() async {
      w.isOnIR = false;
      await _isar!.wrestlers.put(w);
    });
    await loadRoster();
  }

  Future<void> triggerWeek27FreeAgencyDump() async {
    if (_isar == null) return;
    
    await _isar!.writeTxn(() async {
      final allUnsigned = await _isar!.wrestlers.filter().companyIdEqualTo(-1).findAll();
      final unsignedProspects = allUnsigned.where((w) => w.isRookie == true).toList();
      
      for (var prospect in unsignedProspects) {
        prospect.isRookie = false; 
        prospect.isScouted = true; 
      }
      await _isar!.wrestlers.putAll(unsignedProspects);
    });
    
    await loadRoster();
  }

  Future<void> evaluateShowForNewFeuds(List<Match> completedCard) async {
    if (completedCard.isEmpty || _isar == null) return;
    
    final gameState = ref.read(gameProvider);

    await _isar!.writeTxn(() async {
      final allWrestlers = await _isar!.wrestlers.where().findAll();
      
      for (var m in completedCard) {
        final bool isDraw = m.winnerName == "Draw" || m.winnerName.isEmpty;
        for (String wName in [m.winnerName, m.loserName]) {
          if (wName.isEmpty || wName == "Draw" || wName == "Unknown") continue;

          try {
            final w = allWrestlers.firstWhere((w) => w.name == wName);
            w.matchesWorked += 1;
            final int mileageAdded = (m.type == MatchType.hardcore || m.type == MatchType.cage || m.type == MatchType.ladder) ? 3 : 2;
            w.careerMileage = (w.careerMileage ?? 0) + mileageAdded;

            if (!isDraw) {
              if (w.name == m.winnerName) {
                w.winStreak = (w.winStreak ?? 0) + 1;
                w.lossStreak = 0;
                // AgentNote.putOver grants immediate +1 Pop boost (up to potential)
                if (m.agentNote == AgentNote.putOver && w.pop < w.popPotential) {
                  w.pop = (w.pop + 1).clamp(0, w.popPotential);
                }
              } else if (w.name == m.loserName) {
                w.lossStreak = (w.lossStreak ?? 0) + 1;
                w.winStreak = 0;
              }
            }

            // Every 5 matches, they grow +1 POP (Up to their potential cap)
            if (w.matchesWorked % 5 == 0 && w.pop < w.popPotential) {
              w.pop += 1;
              
              // 🚨 The Fair Market Update: They demand more money when they evolve naturally!
              if (w.pop >= 90 && w.contractType != ContractType.specialAttraction) {
                w.contractType = ContractType.specialAttraction;
                w.hasCreativeControl = true;
                w.salary = calculateDynamicSalary(w.pop, w.greed, gameState.venueLevel, gameState.cash);
              }
            }
            await _isar!.wrestlers.put(w);
          } catch (e) {
            // Ignored if generic opponent
          }
        }
      }
    });

    final Set<String> showHeatedPairs = {};

    Match mainEvent = completedCard.last;
    String w1 = mainEvent.winnerName;
    String w2 = mainEvent.loserName;

    if (mainEvent.rating >= 3.0 &&
        w1.isNotEmpty &&
        w2.isNotEmpty &&
        w1 != "Draw" &&
        w2 != "Draw" &&
        w1 != "Unknown" &&
        w2 != "Unknown") {
      final pairKey = GameNotifier.canonicalPairKey(w1, w2);
      if (showHeatedPairs.add(pairKey)) {
        await addMatchInteraction(w1, w2);
      }
    }

    for (int i = 0; i < completedCard.length - 1; i++) {
      Match m = completedCard[i];
      String mw1 = m.winnerName;
      String mw2 = m.loserName;

      if (m.rating >= 4.0 &&
          mw1.isNotEmpty &&
          mw2.isNotEmpty &&
          mw1 != "Draw" &&
          mw2 != "Draw" &&
          mw1 != "Unknown" &&
          mw2 != "Unknown") {
        final pairKey = GameNotifier.canonicalPairKey(mw1, mw2);
        if (showHeatedPairs.add(pairKey)) {
          await addMatchInteraction(mw1, mw2);
        }
      }
    }
  }

  Future<void> addMatchInteraction(String w1, String w2) async {
    if (_isar == null || w1 == w2) return;
    
    try {
      await _isar!.writeTxn(() async {
        final allRivalries = await _isar!.rivalrys.where().findAll();
        
        Rivalry? existing;
        for (var r in allRivalries) {
          if ((r.wrestler1Name == w1 && r.wrestler2Name == w2) ||
              (r.wrestler1Name == w2 && r.wrestler2Name == w1)) {
            existing = r;
            break;
          }
        }

        if (existing != null) {
          existing.heat = (existing.heat + 25).clamp(0, 100);
          existing.status = RivalryStatus.active;
          await _isar!.rivalrys.put(existing);
          
          if (existing.heat >= 60) await ref.read(gameProvider.notifier).unlockMilestone("red_hot");
          if (existing.heat >= 90) await ref.read(gameProvider.notifier).unlockMilestone("legendary_grudge");
          
        } else {
          var newRiv = Rivalry(
            wrestler1Name: w1,
            wrestler2Name: w2,
            heat: 45, 
            durationWeeks: 0,
            status: RivalryStatus.active,
          );
          await _isar!.rivalrys.put(newRiv);
          
          await ref.read(gameProvider.notifier).unlockMilestone("first_feud");
        }
      });
    } catch (e) {
      print("Safe Fail: Rivalry write skipped due to missing schema.");
    }
    await loadRoster();
  }

  /// Creative Hub: Manually start a rivalry between two active roster stars.
  Future<void> startManualRivalry(String w1, String w2) async {
    _isar ??= await IsarService.open();
    if (_isar == null || w1 == w2) return;
    await addMatchInteraction(w1, w2);
  }

  /// Creative Hub: Escalate an active rivalry with a promo angle ($500 via Master Ledger).
  Future<void> escalateRivalry(int rivalryId, {int cost = 500}) async {
    _isar ??= await IsarService.open();
    if (_isar == null) return;
    final gameState = ref.read(gameProvider);
    if (gameState.cash < cost) {
      throw Exception("Insufficient funds! Promo angle costs \$$cost.");
    }
    final r = await _isar!.rivalrys.get(rivalryId);
    if (r == null) return;

    final ok = ref.read(gameProvider.notifier).recordTransaction(
      delta: -cost,
      category: LedgerCategory.rpgEvent,
      note: "Rivalry Escalation: ${r.wrestler1Name} vs ${r.wrestler2Name}",
    );
    if (!ok) throw Exception("Insufficient funds!");

    await _isar!.writeTxn(() async {
      r.heat = (r.heat + 15).clamp(0, 100);
      r.status = RivalryStatus.active;
      await _isar!.rivalrys.put(r);
    });
    if (r.heat >= 60) await ref.read(gameProvider.notifier).unlockMilestone("red_hot");
    if (r.heat >= 90) await ref.read(gameProvider.notifier).unlockMilestone("legendary_grudge");
    await loadRoster();
  }

  /// Creative Hub: Conclude an active rivalry cleanly.
  Future<void> concludeRivalry(int rivalryId) async {
    _isar ??= await IsarService.open();
    if (_isar == null) return;
    final r = await _isar!.rivalrys.get(rivalryId);
    if (r == null) return;
    await _isar!.writeTxn(() async {
      r.status = RivalryStatus.concluded;
      await _isar!.rivalrys.put(r);
    });
    await loadRoster();
  }

  Future<void> decayRivalries() async {
    if (_isar == null) return;
    
    try {
      await _isar!.writeTxn(() async {
        final allRivalries = await _isar!.rivalrys.where().findAll();
        for (var r in allRivalries) {
          if (r.status == RivalryStatus.active) {
            r.heat -= 10; 
            r.durationWeeks += 1;
            if (r.heat <= 0) {
              r.heat = 0;
              r.status = RivalryStatus.concluded; 
            }
            await _isar!.rivalrys.put(r);
          }
        }
      });
    } catch (e) {
      print("Safe Fail: Rivalry decay skipped due to missing schema.");
    }
    await loadRoster();
  }
  
  Future<void> processContracts() async {
    if (_isar == null) return;
    
    List<String> playerExpired = [];
    List<String> rivalExpired = [];
    List<String> playerHoldouts = [];
    bool worldVacated = false;
    bool tvVacated = false;

    final gameState = ref.read(gameProvider);
    int absoluteWeek = (gameState.year * 48) + gameState.week;

    await _isar!.writeTxn(() async {
      final allWrestlers = await _isar!.wrestlers.where().findAll();
      List<Wrestler> toUpdate = [];

      for (var w in allWrestlers) {
        if (w.companyId != -1 && !(w.isInAcademy ?? false) && !(w.isRetired ?? false)) {
          w.contractWeeks -= 1;

          // Contract Expired!
          if (w.contractWeeks <= 0) {
            if (w.companyId == 0) {
              playerExpired.add(w.name);
              if (w.isChampion) worldVacated = true;
              if (w.isTVChampion) tvVacated = true;
            } else if (w.companyId == 1) {
              rivalExpired.add(w.name);
            }

            w.companyId = -1; 
            w.morale = 50;
            w.isHoldingOut = false;
            w.isChampion = false;
            w.isTVChampion = false;
            w.isOnIR = false; 

            if (w.pop >= 90 || w.contractType == ContractType.specialAttraction) {
              w.cooldownUntilWeek = absoluteWeek + 8;
            } else {
              w.cooldownUntilWeek = 0;
            }
          } 
          // Contract Still Active -> Check for Holdouts!
          else {
            if (!w.isHoldingOut && w.companyId == 0) {
              if (absoluteWeek >= w.holdoutCooldownUntilWeek) {
                int currentMarketValue = calculateDynamicSalary(w.pop, w.greed, gameState.venueLevel, gameState.cash);
                
                bool popSpikeHoldout = w.pop >= (w.contractedPop + 15);
                // 🚨 THE FIX: If they are making less than 50% of what they deserve at your new venue level, they hold out!
                bool severelyUnderpaid = w.salary < (currentMarketValue * 0.5);

                if ((popSpikeHoldout || severelyUnderpaid) && w.greed >= 60) {
                  w.isHoldingOut = true; 
                  w.morale = 0; 
                  playerHoldouts.add(w.name);
                }
              }
            } else if (w.isHoldingOut) {
              w.morale = 0; 
            }
          }
          toUpdate.add(w);
        }
      }
      await _isar!.wrestlers.putAll(toUpdate);
    });
    
    final gameNotifier = ref.read(gameProvider.notifier);
    
    for (String name in playerExpired) { await gameNotifier.generatePlayerRosterNews(name, false); }
    for (String name in rivalExpired) { await gameNotifier.generateAiReleaseNews(name); }
    for (String name in playerHoldouts) { await gameNotifier.generateHoldoutNews(name); }
    if (worldVacated) await gameNotifier.generateVacantTitleNews("World Heavyweight");
    if (tvVacated) await gameNotifier.generateVacantTitleNews("Television");

    await loadRoster();
  }

  Future<void> hireWrestler(Wrestler wrestler, {bool preserveNegotiatedTerms = false}) async {
    if (_isar == null) return;
    if (state.roster.length >= 24) {
      throw Exception("Roster Full (24/24)! Place an injured star on the IR or release someone first.");
    }

    final gameState = ref.read(gameProvider);
    final int absoluteWeek = gameState.absoluteWeek;

    await _isar!.writeTxn(() async { 
      wrestler.companyId = 0; 
      wrestler.contractedPop = wrestler.pop;
      wrestler.holdoutCooldownUntilWeek = absoluteWeek + 12;
      if (!preserveNegotiatedTerms) {
        wrestler.contractWeeks = 12 + _rng.nextInt(12);
        // When signed directly without custom negotiation, adjust salary to promotion's wealth/venue
        wrestler.salary = calculateDynamicSalary(wrestler.pop, wrestler.greed, gameState.venueLevel, gameState.cash);
      }
      wrestler.isHoldingOut = false; 
      wrestler.isRookie = false; 
      wrestler.isScouted = true;
      wrestler.isOnIR = false;
      await _isar!.wrestlers.put(wrestler); 
    });
    
    await ref.read(gameProvider.notifier).generatePlayerRosterNews(wrestler.name, true);
    await ref.read(gameProvider.notifier).unlockMilestone("first_signing");
    await loadRoster();
  }

  Future<void> releaseWrestler(Wrestler wrestler) async {
    if (_isar == null) return;
    await _isar!.writeTxn(() async { 
      wrestler.companyId = -1; 
      wrestler.morale = 50; 
      wrestler.isHoldingOut = false;
      wrestler.isOnIR = false;
      wrestler.isChampion = false;
      wrestler.isTVChampion = false;
      await _isar!.wrestlers.put(wrestler); 
    });

    await ref.read(gameProvider.notifier).generatePlayerRosterNews(wrestler.name, false);
    await ref.read(gameProvider.notifier).unlockMilestone("future_endeavors");
    await loadRoster();
  }

  void upgradeVenue() {
    if (state.venueLevel < 4) {
      state = state.copyWith(venueLevel: state.venueLevel + 1);
    }
  }

  void deductCash(int amount) {
    state = state.copyWith(bankAccount: state.bankAccount - amount);
  }

  Future<void> _seedInitialRoster() async {
    if (_isar == null) return;
    List<Wrestler> databaseInjection = [];

    databaseInjection.addAll(_generateBossCharacters());
    List<Wrestler> generatedPool = _generateRandomRoster(90);
    generatedPool.sort((a, b) => b.pop.compareTo(a.pop));

    for (int i = 0; i < 24; i++) {
      generatedPool[i * 2].companyId = 0;
      generatedPool[i * 2].cardPosition = i < 6 ? "Main Eventer" : i < 16 ? "Mid-Carder" : "Opener"; 
      
      if (i == 0) generatedPool[i * 2].isChampion = true; 
      if (i == 4) generatedPool[i * 2].isTVChampion = true; 
      
      generatedPool[(i * 2) + 1].companyId = 1;
      generatedPool[(i * 2) + 1].cardPosition = i < 6 ? "Main Eventer" : i < 16 ? "Mid-Carder" : "Opener";
    }

    List<Wrestler> prospectPool = _generateRandomRoster(20, isRookie: true);
    // Enroll 2 starter prospects directly into the SCW Academy so the facility is active Day 1
    for (int i = 0; i < 2 && i < prospectPool.length; i++) {
      prospectPool[i].companyId = 0;
      prospectPool[i].isInAcademy = true;
      prospectPool[i].isScouted = true;
      prospectPool[i].salary = 200;
      prospectPool[i].pop = (54 + _rng.nextInt(12)).clamp(50, 68);
      prospectPool[i].ringSkill = (58 + _rng.nextInt(12)).clamp(52, 70);
      prospectPool[i].micSkill = (50 + _rng.nextInt(14)).clamp(45, 66);
      prospectPool[i].popPotential = (82 + _rng.nextInt(13)).clamp(80, 96);
      prospectPool[i].potentialSkill = prospectPool[i].popPotential;
    }

    databaseInjection.addAll(generatedPool);
    databaseInjection.addAll(prospectPool);

    await _isar!.writeTxn(() async {
      await _isar!.wrestlers.putAll(databaseInjection);
    });
  }

  List<Wrestler> _generateBossCharacters() {
    return [
      _buildBoss("Kid Ariel", WrestlingStyle.highFlyer, 92, 90, 88, greed: 70, imagePath: "assets/images/kid_ariel.png"),
      _buildBoss("Richard Sterling", WrestlingStyle.technician, 94, 98, 95, isHeel: true, greed: 90, imagePath: "assets/images/richard_sterling.png"),
      _buildBoss("Major Tom Justice", WrestlingStyle.powerhouse, 96, 85, 90, loyalty: 95, imagePath: "assets/images/major_tom.png"),
      _buildBoss("Jax Cassidy", WrestlingStyle.brawler, 93, 88, 85, imagePath: "assets/images/jax_cassidy.png"),
      _buildBoss("Smiley Pete Carnage", WrestlingStyle.hardcore, 89, 75, 80, greed: 40, imagePath: "assets/images/smiley_pete.png"),
      _buildBoss("Malachi the Harbinger", WrestlingStyle.powerhouse, 98, 80, 85, isHeel: true, imagePath: "assets/images/malachi.png"),
      _buildBoss("The Iron Saint", WrestlingStyle.technician, 95, 99, 70, loyalty: 80, imagePath: "assets/images/iron_saint.png"),
      _buildBoss("Velvet Rico", WrestlingStyle.entertainer, 91, 75, 99, isHeel: true, greed: 95, imagePath: "assets/images/velvet_rico.png"),
      _buildBoss("Tank Abbott", WrestlingStyle.brawler, 90, 85, 60, loyalty: 40, imagePath: "assets/images/tank_abbott.png"),
      _buildBoss("Chuck The Hammer", WrestlingStyle.powerhouse, 88, 80, 60, greed: 85, imagePath: "assets/images/chuck_hammer.png"),
    ];
  }

  Wrestler _buildBoss(String name, WrestlingStyle style, int pop, int ring, int mic, {bool isHeel = false, int greed = 75, int loyalty = 50, required String imagePath}) {
    return Wrestler()
      ..name = name
      ..style = style
      ..pop = pop
      ..ringSkill = ring
      ..micSkill = mic
      ..popPotential = 99 
      ..contractType = pop >= 90 ? ContractType.specialAttraction : ContractType.standard
      ..salary = calculateDynamicSalary(pop, greed, 1, 50000) 
      ..companyId = -1 
      ..isHeel = isHeel
      ..greed = greed
      ..loyalty = loyalty
      ..contractWeeks = 0
      ..isScouted = true 
      ..isRookie = false
      ..isOnIR = false
      ..isChampion = false
      ..isTVChampion = false
      ..isHoldingOut = false
      ..imagePath = imagePath
      ..cardPosition = "Main Eventer"
      ..age = 34 + _rng.nextInt(6)
      ..careerMileage = 42 + _rng.nextInt(25);
  }

  String _avatarForStyle(WrestlingStyle style) {
    switch (style) {
      case WrestlingStyle.brawler: return "assets/images/avatar_brawler.png";
      case WrestlingStyle.technician: return "assets/images/avatar_technician.png";
      case WrestlingStyle.highFlyer: return "assets/images/avatar_highflyer.png";
      case WrestlingStyle.powerhouse: return "assets/images/avatar_powerhouse.png";
      case WrestlingStyle.giant: return "assets/images/avatar_giant.png";
      case WrestlingStyle.luchador: return "assets/images/avatar_luchador.png";
      case WrestlingStyle.entertainer: return "assets/images/avatar_entertainer.png";
      case WrestlingStyle.hardcore: return "assets/images/avatar_hardcore.png";
      case WrestlingStyle.strongStyle: return "assets/images/avatar_brawler.png";
      case WrestlingStyle.submissionSpecialist: return "assets/images/avatar_technician.png";
    }
  }

  String _finisherForStyle(WrestlingStyle style) {
    const map = <WrestlingStyle, List<String>>{
      WrestlingStyle.brawler: ["Concrete Lariat", "Street Sweeper", "Lights Out Elbow", "Back Alley Buster"],
      WrestlingStyle.technician: ["Noir Crossface", "Scorpion Clutch", "Bridging German Suplex", "Iron Armbar"],
      WrestlingStyle.highFlyer: ["Skyline 450", "Shooting Star Drop", "Phoenix Spiral", "Midnight Moonsault"],
      WrestlingStyle.powerhouse: ["Jackhammer Bomb", "Spine Shatterer", "Titan Press", "Powerhouse Driver"],
      WrestlingStyle.giant: ["Colossus Chokeslam", "Earthquake Splash", "Tower of Doom", "World Ender"],
      WrestlingStyle.luchador: ["La Mística", "Tornado Hurricanrana", "El Fuego Splash", "Estrella Driver"],
      WrestlingStyle.entertainer: ["Showstopper Cutter", "Spotlight DDT", "Velvet Curtain", "Box Office Slam"],
      WrestlingStyle.hardcore: ["Barbed Wire Driver", "Table Breaker", "Death Valley Crash", "Chairshot Finale"],
      WrestlingStyle.strongStyle: ["Rainmaker Lariat", "Kinshasa Knee", "Kamigoye Strike", "Hidden Blade Elbow"],
      WrestlingStyle.submissionSpecialist: ["Guillotine Choke", "Calf Crusher", "Triangle Armbar", "Sleeper Hold"],
    };
    final list = map[style] ?? const ["Signature Finisher"];
    return list[_rng.nextInt(list.length)];
  }

  /// Registers first, last, and full name tokens for strict deduplication.
  void _registerExistingNames(
    Iterable<String> names,
    Set<String> usedFirsts,
    Set<String> usedLasts,
    Set<String> usedFulls,
  ) {
    for (final name in names) {
      final cleaned = name.trim();
      if (cleaned.isEmpty) continue;
      usedFulls.add(cleaned.toLowerCase());
      final parts = cleaned.split(RegExp(r'\s+'));
      if (parts.isNotEmpty) usedFirsts.add(parts.first.toLowerCase());
      if (parts.length > 1) usedLasts.add(parts.last.toLowerCase());
    }
  }

  List<Wrestler> _generateRandomRoster(int count, {bool isRookie = false}) {
    List<Wrestler> pool = [];
    final Set<String> usedFirsts = {};
    final Set<String> usedLasts = {};
    final Set<String> usedFulls = {};
    _registerExistingNames(
      const [
        "Kid Ariel", "Richard Sterling", "Major Tom Justice", "Jax Cassidy",
        "Smiley Pete Carnage", "Malachi the Harbinger", "The Iron Saint",
        "Velvet Rico", "Tank Abbott", "Chuck The Hammer",
      ],
      usedFirsts,
      usedLasts,
      usedFulls,
    );
    const regions = ["North America", "South America", "Asia", "Europe"];
    
    if (isRookie && count == 20) {
      List<String> archetypes = [
        "GENERATIONAL", 
        "DECENT", "DECENT", "DECENT", "DECENT",
        "SCRUB", "SCRUB", "SCRUB", "SCRUB", "SCRUB", 
        "SCRUB", "SCRUB", "SCRUB", "SCRUB", "SCRUB", 
        "SCRUB", "SCRUB", "SCRUB", "SCRUB", "SCRUB"
      ];
      archetypes.shuffle(_rng); 

      for (int i = 0; i < count; i++) {
        final String region = regions[i % regions.length];
        final identity = RosterNamePools.generateUniqueIdentity(
          region: region,
          usedFirstNames: usedFirsts,
          usedLastNames: usedLasts,
          usedFullNames: usedFulls,
          rng: _rng,
        );
        final WrestlingStyle style = RosterNamePools.pickStyleForRegion(region, _rng);
        
        int basePop;
        int baseRing;
        int potential;

        if (archetypes[i] == "GENERATIONAL") {
          basePop = 60 + _rng.nextInt(15); 
          baseRing = 70 + _rng.nextInt(15); 
          potential = 95 + _rng.nextInt(5); 
        } else if (archetypes[i] == "DECENT") {
          basePop = 35 + _rng.nextInt(15); 
          baseRing = 45 + _rng.nextInt(15); 
          potential = 82 + _rng.nextInt(12); 
        } else {
          basePop = 15 + _rng.nextInt(15); 
          baseRing = 20 + _rng.nextInt(15); 
          potential = 60 + _rng.nextInt(20);
        }
        
        int greedVal = 40 + _rng.nextInt(60);

        pool.add(
          Wrestler()
            ..name = identity.fullName
            ..nickname = identity.nickname
            ..style = style
            ..region = region
            ..imagePath = _avatarForStyle(style)
            ..finisherName = _finisherForStyle(style)
            ..pop = basePop
            ..ringSkill = baseRing
            ..micSkill = (basePop * 0.8).toInt() + _rng.nextInt(15)
            ..popPotential = potential
            ..potentialSkill = potential
            ..salary = calculateDynamicSalary(basePop, greedVal, 1, 50000)
            ..companyId = -1 
            ..isHeel = _rng.nextBool()
            ..greed = greedVal
            ..loyalty = 40 + _rng.nextInt(60)
            ..contractWeeks = 12 + _rng.nextInt(40)
            ..contractedPop = basePop
            ..isRookie = true
            ..isScouted = false 
            ..isOnIR = false 
            ..isChampion = false
            ..isTVChampion = false
            ..isHoldingOut = false
            ..cardPosition = "Opener"
            ..age = 19 + _rng.nextInt(5)
            ..careerMileage = _rng.nextInt(6)
            ..isInAcademy = false
            ..academyReadyWeeks = 0
            ..isInRehabSlot = false
            ..isRetired = false
        );
      }
      return pool;
    }

    for (int i = 0; i < count; i++) {
      final String region = regions[i % regions.length];
      final identity = RosterNamePools.generateUniqueIdentity(
        region: region,
        usedFirstNames: usedFirsts,
        usedLastNames: usedLasts,
        usedFullNames: usedFulls,
        rng: _rng,
      );
      final WrestlingStyle style = RosterNamePools.pickStyleForRegion(region, _rng);
      
      int basePop = 30 + _rng.nextInt(40); 
      int baseRing = 40 + _rng.nextInt(40); 
      int greedVal = 40 + _rng.nextInt(60);
      int potential = (basePop + 10 + _rng.nextInt(30)).clamp(basePop, 99);
      
      pool.add(
        Wrestler()
          ..name = identity.fullName
          ..nickname = identity.nickname
          ..style = style
          ..region = region
          ..imagePath = _avatarForStyle(style)
          ..finisherName = _finisherForStyle(style)
          ..pop = basePop
          ..ringSkill = baseRing
          ..micSkill = (basePop * 0.8).toInt() + _rng.nextInt(15)
          ..popPotential = potential
          ..potentialSkill = potential
          ..salary = calculateDynamicSalary(basePop, greedVal, 1, 50000)
          ..companyId = -1 
          ..isHeel = _rng.nextBool()
          ..greed = greedVal
          ..loyalty = 40 + _rng.nextInt(60)
          ..contractWeeks = 12 + _rng.nextInt(40)
          ..contractedPop = basePop
          ..isRookie = false
          ..isScouted = true 
          ..isOnIR = false 
          ..isChampion = false
          ..isTVChampion = false
          ..isHoldingOut = false
          ..cardPosition = "Opener"
          ..age = 23 + _rng.nextInt(15)
          ..careerMileage = 8 + _rng.nextInt(48)
          ..isInAcademy = false
          ..academyReadyWeeks = 0
          ..isInRehabSlot = false
          ..isRetired = false
      );
    }
    return pool;
  }

  Future<void> factoryReset({bool resetGameState = true}) async {
    if (kIsWeb) {
      if (resetGameState) {
        try { await ref.read(gameProvider.notifier).resetGame(); } catch (_) {}
      }
      _seedInMemoryRoster();
      return;
    }

    _isar ??= await IsarService.open(rethrowOnError: true);
    if (_isar == null) {
      state = state.copyWith(isLoading: false);
      throw StateError(IsarService.lastError ?? 'Could not open local Isar database.');
    }
    
    try {
      await _isar!.writeTxn(() async {
        await _isar!.wrestlers.clear();
        await _isar!.matchs.clear();        
        await _isar!.showHistorys.clear(); 
        try { await _isar!.rivalrys.clear(); } catch(e) {} 
        if (resetGameState) {
          await _isar!.gameSaves.clear();    
          await _isar!.newsItems.clear(); 
          await _isar!.tvNetworkDeals.clear(); 
          await _isar!.sponsorshipDeals.clear(); 
          await _isar!.financialRecords.clear(); 
        }
      });

      state = RosterState(
          roster: [], 
          injuredReserve: [],
          academyProspects: [],
          freeAgents: [], 
          unscoutedProspects: [],
          activeRivalries: [], 
          titleHistory: [], 
          venueLevel: 1, 
          bankAccount: 50000, 
          isLoading: true
      );

      if (resetGameState) {
        await ref.read(gameProvider.notifier).resetGame();
      }
      try { ref.refresh(rivalProvider); } catch (e) {}

      await _seedInitialRoster();
      await loadRoster(); 
      _initTitles();
    } finally {
      if (state.isLoading) {
        state = state.copyWith(isLoading: false);
      }
    }
  }

  Future<void> renameWrestler(Wrestler w, String newName) async {
    if (_isar == null) return;
    await _isar!.writeTxn(() async { w.name = newName; await _isar!.wrestlers.put(w); });
    await loadRoster();
  }

  Future<void> repackageWrestler(Wrestler w, WrestlingStyle newStyle) async {
    if (_isar == null) return;
    await _isar!.writeTxn(() async { w.style = newStyle; await _isar!.wrestlers.put(w); });
    await loadRoster();
  }

  AwardResult calculateYearEndAwards() {
      return AwardResult(
          wrestlerOfTheYear: "Kid Aerial",
          matchOfTheYear: "Main Event",
          matchRating: 4.5,
          tagTeamOfTheYear: "N/A",
          mostImproved: "The Rookie",
          totalProfit: 100000
      );
  }

  Future<void> _adjustAllRosterMorale(int delta) async {
    if (_isar == null) return;
    await _isar!.writeTxn(() async {
      final active = await _isar!.wrestlers.filter().companyIdEqualTo(0).findAll();
      for (final w in active) {
        w.morale = (w.morale + delta).clamp(0, 100);
      }
      await _isar!.wrestlers.putAll(active);
    });
    await loadRoster();
  }

  /// Generates a backstage promoter RPG scenario whose financial choices
  /// route strictly through GameNotifier.recordTransaction (Master Ledger).
  RandomEvent? checkForRandomEvent({bool force = false}) {
    if (!force && _rng.nextDouble() > 0.35) return null;
    final gameState = ref.read(gameProvider);
    final int scale = gameState.venueLevel;

    final List<RandomEvent> scenarios = [
      RandomEvent(
        title: "VIRAL BACKSTAGE CLIP",
        description: "A heated backstage exchange from your locker room just went viral online! Local press wants an exclusive paid interview.",
        optionA: "Sell Exclusive (+\$${2500 * scale}, +${150 * scale} Fans)",
        optionB: "Keep It Kayfabe (+3 Rep, Locker Room +8 Morale)",
        onOptionA: (wRef) {
          wRef.read(gameProvider.notifier).recordTransaction(
            delta: 2500 * scale,
            category: LedgerCategory.rpgEvent,
            note: "Viral Clip Licensing",
          );
          wRef.read(gameProvider.notifier).adjustFansAndReputation(fanDelta: 150 * scale);
        },
        onOptionB: (wRef) {
          wRef.read(gameProvider.notifier).adjustFansAndReputation(repDelta: 3);
          _adjustAllRosterMorale(8);
        },
      ),
      RandomEvent(
        title: "MERCH TRUCK OVERRUN",
        description: "Fans are lining up around the block for limited-edition noir T-shirts. Your printer offers an emergency rush batch.",
        optionA: "Rush Print (-\$${1500 * scale} -> +\$${4000 * scale} revenue)",
        optionB: "Pass on Risk (+${100 * scale} Fans)",
        onOptionA: (wRef) {
          wRef.read(gameProvider.notifier).recordTransaction(
            delta: -(1500 * scale),
            category: LedgerCategory.rpgEvent,
            note: "Merch Rush Print Cost",
            allowNegative: true,
          );
          wRef.read(gameProvider.notifier).recordTransaction(
            delta: 4000 * scale,
            category: LedgerCategory.rpgEvent,
            note: "Limited Merch Surge",
          );
        },
        onOptionB: (wRef) {
          wRef.read(gameProvider.notifier).adjustFansAndReputation(fanDelta: 100 * scale);
        },
      ),
      RandomEvent(
        title: "EQUIPMENT TRUCK BREAKDOWN",
        description: "The lighting rig van broke down 40 miles from the arena! You can pay emergency tow & rental fees or run a stripped-down underground setup.",
        optionA: "Pay Emergency Rental (-\$${2000 * scale}, +2 Rep)",
        optionB: "Run Gritty Underground (-2 Rep, +${100 * scale} Cult Fans)",
        onOptionA: (wRef) {
          wRef.read(gameProvider.notifier).recordTransaction(
            delta: -(2000 * scale),
            category: LedgerCategory.rpgEvent,
            note: "Emergency Rig Rental",
            allowNegative: true,
          );
          wRef.read(gameProvider.notifier).adjustFansAndReputation(repDelta: 2);
        },
        onOptionB: (wRef) {
          wRef.read(gameProvider.notifier).adjustFansAndReputation(fanDelta: 100 * scale, repDelta: -2);
        },
      ),
      RandomEvent(
        title: "CHARITY GALA INVITATION",
        description: "City officials invited your top stars to headline a local charity banquet ahead of the next broadcast.",
        optionA: "Sponsor Banquet (-\$${1500 * scale}, +4 Rep, +${250 * scale} Fans)",
        optionB: "Send Autographed Gear (+1 Rep)",
        onOptionA: (wRef) {
          wRef.read(gameProvider.notifier).recordTransaction(
            delta: -(1500 * scale),
            category: LedgerCategory.rpgEvent,
            note: "Charity Gala Sponsorship",
            allowNegative: true,
          );
          wRef.read(gameProvider.notifier).adjustFansAndReputation(fanDelta: 250 * scale, repDelta: 4);
        },
        onOptionB: (wRef) {
          wRef.read(gameProvider.notifier).adjustFansAndReputation(repDelta: 1);
        },
      ),
      RandomEvent(
        title: "LOCKER ROOM TENSION",
        description: "Two veterans got into a loud argument in catering over who goes on last. The locker room is watching how you lead.",
        optionA: "Cater Steak Dinner (-\$${1000 * scale}, +12 All Morale)",
        optionB: "Fine Both Troublemakers (+\$${1500 * scale}, -8 All Morale)",
        onOptionA: (wRef) {
          wRef.read(gameProvider.notifier).recordTransaction(
            delta: -(1000 * scale),
            category: LedgerCategory.rpgEvent,
            note: "Locker Room Catering",
            allowNegative: true,
          );
          _adjustAllRosterMorale(12);
        },
        onOptionB: (wRef) {
          wRef.read(gameProvider.notifier).recordTransaction(
            delta: 1500 * scale,
            category: LedgerCategory.rpgEvent,
            note: "Locker Room Conduct Fines",
          );
          _adjustAllRosterMorale(-8);
        },
      ),
      RandomEvent(
        title: "LOCAL SPONSOR CROSS-PROMO",
        description: "A regional energy brand wants a quick backstage vignette featuring your promotion's logo.",
        optionA: "Film Spot (+\$${3000 * scale}, -1 Rep)",
        optionB: "Decline Commercialization (+2 Rep, +5 Morale)",
        onOptionA: (wRef) {
          wRef.read(gameProvider.notifier).recordTransaction(
            delta: 3000 * scale,
            category: LedgerCategory.rpgEvent,
            note: "Backstage Sponsor Vignette",
          );
          wRef.read(gameProvider.notifier).adjustFansAndReputation(repDelta: -1);
        },
        onOptionB: (wRef) {
          wRef.read(gameProvider.notifier).adjustFansAndReputation(repDelta: 2);
          _adjustAllRosterMorale(5);
        },
      ),
    ];

    return scenarios[_rng.nextInt(scenarios.length)];
  }

  /// Region-authentic scouting (L1 North America -> L2 South America -> L3 Asia -> L4 Europe).
  /// Checks funds & regional caps before deducting through the Master Ledger.
  Future<Wrestler?> scoutRegion(String region, int cost) async { 
    if (_isar == null) return null;
    final gameState = ref.read(gameProvider);
    final int currentCount = gameState.scoutingLimits[region] ?? 0;
    if (currentCount >= 5) {
      throw Exception("$region has been fully scouted (5/5)!");
    }
    if (gameState.cash < cost) {
      throw Exception("Insufficient funds to scout $region!");
    }

    final allWrestlers = await _isar!.wrestlers.where().findAll();
    final Set<String> usedFirsts = {};
    final Set<String> usedLasts = {};
    final Set<String> usedFulls = {};
    _registerExistingNames(
      allWrestlers.where((w) => !(w.isRetired ?? false)).map((w) => w.name),
      usedFirsts,
      usedLasts,
      usedFulls,
    );

    // Try matching an unscouted rookie from this exact region first
    Wrestler? prospect;
    final regionalRookies = allWrestlers
        .where((w) => w.companyId == -1 && w.isRookie == true && w.isScouted != true && w.region == region)
        .toList();

    if (regionalRookies.isNotEmpty) {
      prospect = regionalRookies.first;
      await _isar!.writeTxn(() async {
        prospect!.isScouted = true;
        prospect.isRookie = false;
        prospect.potentialSkill = prospect.popPotential;
        await _isar!.wrestlers.put(prospect);
      });
    } else {
      // Generate a fresh, region-authentic prospect scaled by region tier + Academy level!
      final int tier = region == "Europe"
          ? 4
          : region == "Asia"
              ? 3
              : region == "South America"
                  ? 2
                  : 1;
      final int academyBonus = gameState.techAcademy >= 4
          ? 12
          : (gameState.techAcademy - 1) * 4;
      final double genChance = (0.10 + (tier * 0.08) + ((gameState.techAcademy - 1) * 0.06)).clamp(0.10, 0.55);
      final double decentChance = 0.45 + (tier * 0.08);
      final double roll = _rng.nextDouble();

      int basePop;
      int baseRing;
      int potential;
      if (roll < genChance) {
        basePop = (55 + tier * 5 + _rng.nextInt(12)).clamp(40, 88);
        baseRing = (62 + tier * 6 + _rng.nextInt(12)).clamp(45, 94);
        potential = (92 + _rng.nextInt(8)).clamp(90, 99);
      } else if (roll < genChance + decentChance || gameState.techAcademy >= 4) {
        basePop = (35 + tier * 4 + _rng.nextInt(14)).clamp(25, 78);
        baseRing = (42 + tier * 5 + _rng.nextInt(14)).clamp(30, 85);
        potential = (78 + tier * 3 + academyBonus + _rng.nextInt(8)).clamp(78, 96);
      } else {
        basePop = (18 + tier * 3 + _rng.nextInt(12)).clamp(15, 55);
        baseRing = (22 + tier * 4 + _rng.nextInt(12)).clamp(20, 60);
        potential = (62 + tier * 3 + academyBonus + _rng.nextInt(14)).clamp(60, 86);
      }

      final style = RosterNamePools.pickStyleForRegion(region, _rng);
      final identity = RosterNamePools.generateUniqueIdentity(
        region: region,
        usedFirstNames: usedFirsts,
        usedLastNames: usedLasts,
        usedFullNames: usedFulls,
        rng: _rng,
      );
      final greedVal = 35 + _rng.nextInt(60);
      final newProspect = Wrestler()
        ..name = identity.fullName
        ..nickname = identity.nickname
        ..style = style
        ..region = region
        ..imagePath = _avatarForStyle(style)
        ..finisherName = _finisherForStyle(style)
        ..pop = basePop
        ..ringSkill = baseRing
        ..micSkill = (basePop * 0.85).toInt() + _rng.nextInt(15)
        ..popPotential = potential
        ..potentialSkill = potential
        ..salary = calculateDynamicSalary(basePop, greedVal, gameState.venueLevel, gameState.cash)
        ..companyId = -1
        ..isHeel = _rng.nextBool()
        ..greed = greedVal
        ..loyalty = 40 + _rng.nextInt(60)
        ..contractWeeks = 12 + _rng.nextInt(36)
        ..contractedPop = basePop
        ..isRookie = false
        ..isScouted = true
        ..isOnIR = false
        ..isChampion = false
        ..isTVChampion = false
        ..isHoldingOut = false
        ..cardPosition = "Opener"
        ..age = 19 + _rng.nextInt(5)
        ..careerMileage = _rng.nextInt(5)
        ..isInAcademy = false
        ..academyReadyWeeks = 0
        ..isInRehabSlot = false
        ..isRetired = false;

      await _isar!.writeTxn(() async {
        await _isar!.wrestlers.put(newProspect);
      });
      prospect = newProspect;
    }

    // Deduct via Master Ledger & persist regional scouting counter
    final gameNotifier = ref.read(gameProvider.notifier);
    gameNotifier.recordTransaction(
      delta: -cost,
      category: LedgerCategory.trainingAndScouting,
      note: "Regional Scout: $region",
    );
    gameNotifier.incrementScoutingLimit(region);

    await gameNotifier.unlockMilestone("developmental");
    await loadRoster();
    return prospect; 
  }
  
  Future<void> scoutProspect(Wrestler w, int cost) async {
    if (_isar == null) return;
    final gameState = ref.read(gameProvider);
    if (gameState.cash < cost) {
      throw Exception("Insufficient funds to scout ${w.name}!");
    }
    
    await _isar!.writeTxn(() async {
      w.isScouted = true;
      w.potentialSkill = w.popPotential;
      await _isar!.wrestlers.put(w);
    });

    ref.read(gameProvider.notifier).recordTransaction(
      delta: -cost,
      category: LedgerCategory.trainingAndScouting,
      note: "Deep Scout: ${w.name}",
    );

    await ref.read(gameProvider.notifier).unlockMilestone("developmental");
    await loadRoster();
  }

  /// Enrolls a newly scouted prospect directly into the SCW Academy (separate from 12-person main roster cap).
  Future<void> enrollInAcademy(Wrestler w, {int stipendCost = 1000}) async {
    if (_isar == null) return;
    final gameState = ref.read(gameProvider);
    if (state.academyProspects.length >= 8) {
      throw Exception("SCW Academy is full (8/8 trainees)! Call up or release a prospect first.");
    }
    if (gameState.cash < stipendCost) {
      throw Exception("Insufficient funds! Academy enrollment stipend costs \$$stipendCost.");
    }

    await _isar!.writeTxn(() async {
      w.companyId = 0;
      w.isInAcademy = true;
      w.isRookie = true;
      w.isScouted = true;
      w.isOnIR = false;
      w.isHoldingOut = false;
      w.isRetired = false;
      w.academyReadyWeeks = 0;
      w.salary = 200; // Developmental stipend
      w.contractWeeks = 48;
      w.age = w.age ?? (19 + _rng.nextInt(5));
      w.careerMileage = w.careerMileage ?? 0;
      // Level 4 Global Flagship Academy immediately raises prospect stat ceiling
      if (gameState.techAcademy >= 4) {
        w.popPotential = (w.popPotential + 5).clamp(60, 99);
        w.potentialSkill = w.popPotential;
      }
      await _isar!.wrestlers.put(w);
    });

    ref.read(gameProvider.notifier).recordTransaction(
      delta: -stipendCost,
      category: LedgerCategory.trainingAndScouting,
      note: "Academy Enrollment: ${w.name}",
    );
    await loadRoster();
  }

  /// Calls up an SCW Academy prospect to the active Main Roster and adds their full salary to payroll.
  Future<void> callUpProspect(Wrestler w) async {
    if (_isar == null) return;
    if (state.roster.length >= 24) {
      throw Exception("Main Roster Full (24/24)! Move an injured star to IR or release someone first.");
    }

    final gameState = ref.read(gameProvider);
    final int newSalary = calculateDynamicSalary(w.pop, w.greed, gameState.venueLevel, gameState.cash);

    await _isar!.writeTxn(() async {
      w.companyId = 0;
      w.isInAcademy = false;
      w.isRookie = false;
      w.isScouted = true;
      w.isOnIR = false;
      w.isHoldingOut = false;
      w.academyReadyWeeks = 0;
      w.contractedPop = w.pop;
      w.holdoutCooldownUntilWeek = gameState.absoluteWeek + 12;
      w.salary = newSalary;
      w.contractWeeks = 24;
      w.morale = (w.morale + 15).clamp(0, 100);
      w.cardPosition = w.overallRating >= 75 ? "Mid-Carder" : "Opener";
      await _isar!.wrestlers.put(w);
    });

    await ref.read(gameProvider.notifier).generatePlayerRosterNews(w.name, true);
    await ref.read(gameProvider.notifier).unlockMilestone("first_signing");
    await loadRoster();
  }

  /// Level 2+ Academy: Assign or remove an injured main-roster wrestler from an Injury Rehab slot (2x recovery).
  Future<void> toggleRehabSlot(Wrestler w) async {
    if (_isar == null) return;
    final gameState = ref.read(gameProvider);
    if (gameState.techAcademy < 2) {
      throw Exception("Upgrade Academy to Level 2 (Regional Dojo) to unlock Injury Rehab slots!");
    }
    if (!w.isInjured) {
      throw Exception("${w.name} is not currently injured.");
    }

    final bool currentlyAssigned = w.isInRehabSlot ?? false;
    if (!currentlyAssigned) {
      final allPlayer = [...state.roster, ...state.injuredReserve];
      final int usedSlots = allPlayer.where((x) => x.isInjured && (x.isInRehabSlot ?? false)).length;
      if (usedSlots >= gameState.maxRehabSlots) {
        throw Exception("All ${gameState.maxRehabSlots} Rehab Slots are currently occupied!");
      }
    }

    await _isar!.writeTxn(() async {
      w.isInRehabSlot = !currentlyAssigned;
      await _isar!.wrestlers.put(w);
    });
    await loadRoster();
  }

  /// Level 4 Global Flagship Academy perk: raises stat ceilings for all enrolled Academy prospects.
  Future<void> boostAcademyProspectCeilings(int bonus) async {
    if (_isar == null) return;
    final prospects = await _isar!.wrestlers
        .filter()
        .companyIdEqualTo(0)
        .findAll();
    final enrolled = prospects.where((w) => w.isInAcademy ?? false).toList();
    if (enrolled.isEmpty) return;

    await _isar!.writeTxn(() async {
      for (final p in enrolled) {
        p.popPotential = (p.popPotential + bonus).clamp(60, 99);
        p.potentialSkill = p.popPotential;
      }
      await _isar!.wrestlers.putAll(enrolled);
    });
    await loadRoster();
  }

  /// Veteran Lifecycle: Transition an aging main-eventer to PPV-only Special Attraction status.
  Future<void> transitionToSpecialAttraction(Wrestler w, {int bonusCost = 0}) async {
    if (_isar == null) return;
    final gameState = ref.read(gameProvider);
    if (w.contractType == ContractType.specialAttraction) {
      throw Exception("${w.name} is already a Special Attraction!");
    }
    if (w.pop < 75 && !w.isVeteranPlateau) {
      throw Exception("Only veteran main-eventers (75+ POP or Veteran Plateau) can become Special Attractions.");
    }
    if (bonusCost > 0 && gameState.cash < bonusCost) {
      throw Exception("Insufficient funds for Special Attraction signing bonus (\$$bonusCost)!");
    }

    if (bonusCost > 0) {
      final ok = ref.read(gameProvider.notifier).recordTransaction(
        delta: -bonusCost,
        category: LedgerCategory.talentBonusAndBuyout,
        note: "Special Attraction Deal: ${w.name}",
      );
      if (!ok) throw Exception("Insufficient funds!");
    }

    await _isar!.writeTxn(() async {
      w.contractType = ContractType.specialAttraction;
      w.hasCreativeControl = true;
      w.pop = (w.pop + 3).clamp(0, 99);
      if (w.pop > w.popPotential) w.popPotential = w.pop;
      w.morale = (w.morale + 20).clamp(0, 100);
      w.retirementWeeksLeft = null; // Extends career on limited PPV schedule
      w.contractedPop = w.pop;
      w.holdoutCooldownUntilWeek = gameState.absoluteWeek + 12;
      w.salary = calculateDynamicSalary(w.pop, w.greed, gameState.venueLevel, gameState.cash);
      await _isar!.wrestlers.put(w);
    });
    await loadRoster();
  }

  Future<void> trainingAction(Wrestler w, String type, int cost) async {
    if (_isar == null) return;
    
    final gameState = ref.read(gameProvider);
    if (gameState.cash < cost) {
      throw Exception("Insufficient funds! Need \$$cost.");
    }

    final bool isWeeklySlotSession =
        type != "BONUS" && type != "MORALE" && type != "HEAL" && type != "MEDICAL";

    if (isWeeklySlotSession) {
      if (gameState.trainedThisWeekNames.contains(w.name)) {
        throw Exception("${w.name} already completed a session this week!");
      }
      if (gameState.trainedThisWeekNames.length >= gameState.maxWeeklyTrainees) {
        throw Exception(
          "Weekly Academy capacity reached (${gameState.trainedThisWeekNames.length}/${gameState.maxWeeklyTrainees})! Upgrade the Performance Center to train more talent each week.",
        );
      }
    }

    // Performance Center tier scaling: L1=+2, L2=+3 (Regional Dojo), L3=+3 (+Coach), L4=+4 (+Coach)
    int skillGain = gameState.techAcademy >= 4
        ? 4
        : (gameState.techAcademy >= 2 ? 3 : 2);

    // Level 3+ Specialized Coach bonus
    final String? coach = gameState.techAcademy >= 3 ? gameState.activeAcademyCoach : null;
    int coachBonusRing = 0;
    int coachBonusMic = 0;
    int coachBonusPop = 0;
    int coachBonusStamina = 0;

    if (coach == "PROMO") {
      if (type == "MIC" || type == "MIC SKILL") coachBonusMic = 2;
      if (type == "POP" || type == "POPULARITY") coachBonusPop = 1;
    } else if (coach == "TECHNICAL") {
      if (type == "RING" || type == "RING SKILL") coachBonusRing = 2;
      if (type == "CONDITIONING") coachBonusRing = 2;
    } else if (coach == "BRAWLER") {
      if (type == "RING" || type == "RING SKILL") {
        coachBonusRing = 2;
        coachBonusPop = 1;
      }
    } else if (coach == "HIGH_FLYER") {
      if (type == "RING" || type == "RING SKILL" || type == "CONDITIONING") {
        coachBonusRing = 2;
        coachBonusStamina = 10;
      }
    }

    // Veteran Plateau: aging/high-mileage stars improve at half speed
    if (w.isVeteranPlateau && isWeeklySlotSession) {
      skillGain = (skillGain / 2).ceil().clamp(1, 4);
      coachBonusRing = (coachBonusRing / 2).floor();
      coachBonusMic = (coachBonusMic / 2).floor();
    }

    bool hitCap = false;

    await _isar!.writeTxn(() async {
      if (type == "MIC" || type == "MIC SKILL") {
        if (w.micSkill >= 100) {
          hitCap = true;
        } else {
          w.micSkill = (w.micSkill + skillGain + coachBonusMic).clamp(0, 100);
        }
      }
      
      if (type == "POP" || type == "POPULARITY") {
        if (w.pop >= w.popPotential) {
          hitCap = true; 
        } else {
          final int basePopGain = gameState.techAcademy >= 4 ? 2 : 1;
          final int popGain = w.isVeteranPlateau
              ? 1
              : (basePopGain + coachBonusPop);
          w.pop = (w.pop + popGain).clamp(0, w.popPotential);
          
          if (w.pop >= 90 && !(w.isInAcademy ?? false) && w.contractType != ContractType.specialAttraction) {
            w.contractType = ContractType.specialAttraction;
            w.greed = (w.greed + 25).clamp(0, 100);
            w.hasCreativeControl = true;
            w.salary = calculateDynamicSalary(w.pop, w.greed, gameState.venueLevel, gameState.cash);
          }
        }
      }

      if (type == "RING" || type == "RING SKILL") {
        if (w.ringSkill >= 100) {
          hitCap = true;
        } else {
          w.ringSkill = (w.ringSkill + skillGain + coachBonusRing).clamp(0, 100);
          if (coachBonusPop > 0 && w.pop < w.popPotential) {
            w.pop = (w.pop + coachBonusPop).clamp(0, w.popPotential);
          }
          if (coachBonusStamina > 0) {
            w.stamina = (w.stamina + coachBonusStamina).clamp(0, 100);
          }
        }
      }

      if (type == "HEAL" || type == "MEDICAL") {
        w.stamina = 100;
        w.condition = 100;
        w.isInjured = false;
        w.injuryWeeks = 0;
        w.isInRehabSlot = false;
      }

      if (type == "GIMMICK" || type == "GIMMICK REFRESH") {
        w.gimmickStaleness = 0;
        w.morale = (w.morale + 10).clamp(0, 100);
      }

      if (type == "CONDITIONING") {
        w.stamina = 100;
        w.condition = 100;
        w.ringSkill = (w.ringSkill + 1 + coachBonusRing).clamp(0, 100);
      }
      
      if (type == "BONUS" || type == "MORALE") { 
        w.morale = 100; 
        w.isHoldingOut = false; 
        w.contractedPop = w.pop; 
        w.holdoutCooldownUntilWeek = gameState.absoluteWeek + 12;
        w.salary = calculateDynamicSalary(w.pop, w.greed, gameState.venueLevel, gameState.cash);
      }

      if (!hitCap) {
        await _isar!.wrestlers.put(w);
      }
    });

    if (hitCap) {
      throw Exception("${w.name} has already reached their maximum cap for $type!");
    }

    final LedgerCategory category = (type == "BONUS" || type == "MORALE")
        ? LedgerCategory.talentBonusAndBuyout
        : LedgerCategory.trainingAndScouting;

    ref.read(gameProvider.notifier).recordTransaction(
      delta: -cost,
      category: category,
      note: "$type: ${w.name}",
    );

    if (isWeeklySlotSession) {
      ref.read(gameProvider.notifier).markWrestlerTrainedThisWeek(w.name);
    }

    await loadRoster();
  }

  /// Level 4 Performance Center: Pair a veteran mentor with a younger star.
  Future<String> runMentorSession(Wrestler veteran, Wrestler trainee, int cost) async {
    if (_isar == null) return "Database Error.";
    final gameState = ref.read(gameProvider);
    if (gameState.techAcademy < 4) {
      throw Exception("Requires Level 4 Global Performance Center!");
    }
    if (gameState.cash < cost) {
      throw Exception("Insufficient funds! Mentor Session costs \$$cost.");
    }
    if (veteran.id == trainee.id) {
      throw Exception("Select two different wrestlers!");
    }

    bool breakthrough = false;
    await _isar!.writeTxn(() async {
      trainee.ringSkill = (trainee.ringSkill + 4).clamp(0, 100);
      trainee.micSkill = (trainee.micSkill + 3).clamp(0, 100);
      trainee.morale = (trainee.morale + 10).clamp(0, 100);
      veteran.morale = (veteran.morale + 5).clamp(0, 100);

      // 30% chance of a generational potential breakthrough!
      if (trainee.popPotential < 99 && _rng.nextDouble() < 0.30) {
        trainee.popPotential = (trainee.popPotential + 3).clamp(0, 99);
        trainee.potentialSkill = trainee.popPotential;
        breakthrough = true;
      }

      await _isar!.wrestlers.putAll([veteran, trainee]);
    });

    ref.read(gameProvider.notifier).recordTransaction(
      delta: -cost,
      category: LedgerCategory.trainingAndScouting,
      note: "Mentor Session: ${veteran.name} -> ${trainee.name}",
    );
    ref.read(gameProvider.notifier).markWrestlerTrainedThisWeek(trainee.name);
    await loadRoster();

    return breakthrough
        ? "BREAKTHROUGH! ${veteran.name} mentored ${trainee.name} (+4 Ring, +3 Mic) and unlocked +3 MAX POTENTIAL (now ${trainee.popPotential})!"
        : "${veteran.name} mentored ${trainee.name} in a private clinic (+4 Ring Skill, +3 Mic Skill, +10 Morale)!";
  }

  Future<String> runPracticeMatch(Wrestler a, Wrestler b) async { 
    if (_isar == null) return "Database Error.";
    final gameState = ref.read(gameProvider);

    if (a.isInjured || b.isInjured) {
      throw Exception("Injured wrestlers cannot spar! Heal them first.");
    }
    if (a.stamina < 30 || b.stamina < 30) {
      throw Exception("Both wrestlers need at least 30% Stamina to spar safely.");
    }
    if (gameState.trainedThisWeekNames.contains(a.name) || gameState.trainedThisWeekNames.contains(b.name)) {
      throw Exception("One of these wrestlers already completed a Performance Center session this week.");
    }

    final int ringGain = gameState.techAcademy >= 3 ? 3 : 2;
    final int staminaCost = gameState.techAcademy >= 3 ? 20 : 25;

    await _isar!.writeTxn(() async {
      a.ringSkill = (a.ringSkill + ringGain).clamp(0, 100);
      a.stamina = (a.stamina - staminaCost).clamp(0, 100);
      
      b.ringSkill = (b.ringSkill + ringGain).clamp(0, 100);
      b.stamina = (b.stamina - staminaCost).clamp(0, 100);
      
      await _isar!.wrestlers.putAll([a, b]);
    });

    ref.read(gameProvider.notifier).markWrestlerTrainedThisWeek(a.name);
    ref.read(gameProvider.notifier).markWrestlerTrainedThisWeek(b.name);
    await loadRoster();
    return "${a.name} and ${b.name} completed a sharp sparring clinic! Both gained +$ringGain Ring Skill (-$staminaCost% Stamina)."; 
  }

  /// Applies real Phase 3 match/promo/chaos impacts (Pop, Stamina, Morale, Alignment Turn, Injury Scare, Rivalry Heat).
  Future<void> applySegmentEffects({
    required Wrestler primary,
    Wrestler? secondary,
    int primaryPopDelta = 0,
    int secondaryPopDelta = 0,
    int extraStaminaDrain = 0,
    int moraleDelta = 0,
    bool flipPrimaryAlignment = false,
    double injuryScareChance = 0.0,
    int rivalryHeatDelta = 0,
  }) async {
    if (_isar == null) return;
    await _isar!.writeTxn(() async {
      final dbPrimary = await _isar!.wrestlers.get(primary.id);
      final dbSecondary = secondary != null ? await _isar!.wrestlers.get(secondary.id) : null;

      if (dbPrimary != null) {
        if (primaryPopDelta != 0) {
          dbPrimary.pop = (dbPrimary.pop + primaryPopDelta).clamp(10, dbPrimary.popPotential);
        }
        if (extraStaminaDrain != 0) {
          dbPrimary.stamina = (dbPrimary.stamina - extraStaminaDrain).clamp(5, 100);
        }
        if (moraleDelta != 0) {
          dbPrimary.morale = (dbPrimary.morale + moraleDelta).clamp(0, 100);
        }
        if (flipPrimaryAlignment) {
          dbPrimary.isHeel = !dbPrimary.isHeel;
        }
        await _isar!.wrestlers.put(dbPrimary);
      }

      if (dbSecondary != null) {
        if (secondaryPopDelta != 0) {
          dbSecondary.pop = (dbSecondary.pop + secondaryPopDelta).clamp(10, dbSecondary.popPotential);
        }
        if (extraStaminaDrain != 0) {
          dbSecondary.stamina = (dbSecondary.stamina - extraStaminaDrain).clamp(5, 100);
        }
        if (injuryScareChance > 0 && _rng.nextDouble() < injuryScareChance && !dbSecondary.isInjured) {
          dbSecondary.isInjured = true;
          dbSecondary.injuryWeeks = 1 + _rng.nextInt(2);
        }
        await _isar!.wrestlers.put(dbSecondary);
      }

      if (secondary != null && rivalryHeatDelta != 0) {
        final allRivalries = await _isar!.rivalrys.where().findAll();
        Rivalry? existing;
        for (final r in allRivalries) {
          if ((r.wrestler1Name == primary.name && r.wrestler2Name == secondary.name) ||
              (r.wrestler1Name == secondary.name && r.wrestler2Name == primary.name)) {
            existing = r;
            break;
          }
        }
        if (existing != null) {
          existing.heat = (existing.heat + rivalryHeatDelta).clamp(0, 100);
          existing.status = RivalryStatus.active;
          await _isar!.rivalrys.put(existing);
        } else if (rivalryHeatDelta >= 20) {
          await _isar!.rivalrys.put(
            Rivalry(
              wrestler1Name: primary.name,
              wrestler2Name: secondary.name,
              heat: (35 + rivalryHeatDelta).clamp(40, 100),
              durationWeeks: 0,
              status: RivalryStatus.active,
            ),
          );
        }
      }
    });
    await loadRoster();
  }

  Future<void> turnHeelFace(Wrestler w) async {
    if (_isar == null) return;
    await _isar!.writeTxn(() async { w.isHeel = !w.isHeel; await _isar!.wrestlers.put(w); });
    await loadRoster();
  }

  Future<void> clearDatabaseForImport() async {
    if (_isar == null) return;
    await _isar!.writeTxn(() async { await _isar!.wrestlers.clear(); });
    state = state.copyWith(roster: [], freeAgents: [], isLoading: true);
  }

  Future<void> importWrestlers(List<Wrestler> newRoster) async {
    if (_isar == null) return;
    await _isar!.writeTxn(() async { await _isar!.wrestlers.putAll(newRoster); });
    await loadRoster();
  }

  /// Wave 2 Locker Room Play: Immediately restore +35 Stamina (clamped 100) for 1-3 roster stars.
  /// Works cleanly on both native Isar and Web/test in-memory state.
  Future<List<String>> applyPrivateTrainerIceBaths(List<int> wrestlerIds) async {
    final Set<int> targetSet = wrestlerIds.toSet();
    final List<String> updatedNames = [];

    if (_isar != null) {
      await _isar!.writeTxn(() async {
        final List<Wrestler> toPut = [];
        for (final id in targetSet) {
          final w = await _isar!.wrestlers.get(id);
          if (w != null && w.companyId == 0) {
            w.stamina = (w.stamina + 35).clamp(0, 100);
            toPut.add(w);
            updatedNames.add(w.name);
          }
        }
        if (toPut.isNotEmpty) {
          await _isar!.wrestlers.putAll(toPut);
        }
      });
      await loadRoster();
    }

    // Always synchronize in-memory state (essential for Web & unit tests)
    final updatedRoster = state.roster.map((w) {
      if (targetSet.contains(w.id)) {
        if (!updatedNames.contains(w.name)) {
          w.stamina = (w.stamina + 35).clamp(0, 100);
          updatedNames.add(w.name);
        }
      }
      return w;
    }).toList();
    state = state.copyWith(roster: updatedRoster);
    return updatedNames;
  }

  /// Wave 2 Locker Room Play: Immediately end 1 holdout, set Morale to 70, and apply
  /// an 8-week holdout cooldown without changing base salary.
  Future<String?> applyUnderTheTableEnvelope(
    int wrestlerId,
    int absoluteWeek,
  ) async {
    String? targetName;

    if (_isar != null) {
      await _isar!.writeTxn(() async {
        final w = await _isar!.wrestlers.get(wrestlerId);
        if (w != null && w.companyId == 0) {
          w.isHoldingOut = false;
          w.morale = 70;
          w.holdoutCooldownUntilWeek = absoluteWeek + 8;
          await _isar!.wrestlers.put(w);
          targetName = w.name;
        }
      });
      await loadRoster();
    }

    final updatedRoster = state.roster.map((w) {
      if (w.id == wrestlerId) {
        w.isHoldingOut = false;
        w.morale = 70;
        w.holdoutCooldownUntilWeek = absoluteWeek + 8;
        targetName ??= w.name;
      }
      return w;
    }).toList();
    state = state.copyWith(roster: updatedRoster);
    return targetName;
  }

  /// Wave 2 Show Play helper: boost or set rivalry heat (e.g. Off-Script Shoot +30, Screwjob -> 100).
  Future<void> setOrBoostRivalryHeat(
    String w1,
    String w2, {
    int delta = 0,
    int? minHeat,
  }) async {
    if (w1.isEmpty || w2.isEmpty || w1 == w2) return;

    if (_isar != null) {
      try {
        await _isar!.writeTxn(() async {
          final allRivalries = await _isar!.rivalrys.where().findAll();
          Rivalry? existing;
          for (final r in allRivalries) {
            if ((r.wrestler1Name == w1 && r.wrestler2Name == w2) ||
                (r.wrestler1Name == w2 && r.wrestler2Name == w1)) {
              existing = r;
              break;
            }
          }
          if (existing != null) {
            int nextHeat = (existing.heat + delta).clamp(0, 100);
            if (minHeat != null && nextHeat < minHeat) nextHeat = minHeat.clamp(0, 100);
            existing.heat = nextHeat;
            existing.status = RivalryStatus.active;
            await _isar!.rivalrys.put(existing);
            if (existing.heat >= 60) {
              await ref.read(gameProvider.notifier).unlockMilestone("red_hot");
            }
            if (existing.heat >= 90) {
              await ref.read(gameProvider.notifier).unlockMilestone("legendary_grudge");
            }
          } else {
            int initialHeat = (40 + delta).clamp(40, 100);
            if (minHeat != null && initialHeat < minHeat) {
              initialHeat = minHeat.clamp(0, 100);
            }
            await _isar!.rivalrys.put(
              Rivalry(
                wrestler1Name: w1,
                wrestler2Name: w2,
                heat: initialHeat,
                durationWeeks: 0,
                status: RivalryStatus.active,
              ),
            );
            await ref.read(gameProvider.notifier).unlockMilestone("first_feud");
            if (initialHeat >= 60) {
              await ref.read(gameProvider.notifier).unlockMilestone("red_hot");
            }
            if (initialHeat >= 90) {
              await ref.read(gameProvider.notifier).unlockMilestone("legendary_grudge");
            }
          }
        });
        await loadRoster();
        return;
      } catch (_) {}
    }

    // In-memory / Web fallback
    final updated = List<UIRivalry>.from(state.activeRivalries);
    final idx = updated.indexWhere((r) =>
        (r.wrestlerA.name == w1 && r.wrestlerB.name == w2) ||
        (r.wrestlerA.name == w2 && r.wrestlerB.name == w1));
    if (idx != -1) {
      final cur = updated[idx];
      int nextHeat = (cur.heat + delta).clamp(0, 100);
      if (minHeat != null && nextHeat < minHeat) nextHeat = minHeat.clamp(0, 100);
      updated[idx] = UIRivalry(
        wrestlerA: cur.wrestlerA,
        wrestlerB: cur.wrestlerB,
        name: cur.name,
        heat: nextHeat,
        durationWeeks: cur.durationWeeks,
      );
      state = state.copyWith(activeRivalries: updated);
    } else {
      final wA = state.roster.where((w) => w.name == w1).firstOrNull;
      final wB = state.roster.where((w) => w.name == w2).firstOrNull;
      if (wA != null && wB != null) {
        int initialHeat = (40 + delta).clamp(40, 100);
        if (minHeat != null && initialHeat < minHeat) {
          initialHeat = minHeat.clamp(0, 100);
        }
        updated.add(
          UIRivalry(
            wrestlerA: wA,
            wrestlerB: wB,
            name: "${wA.name} vs ${wB.name}",
            heat: initialHeat,
            durationWeeks: 0,
          ),
        );
        state = state.copyWith(activeRivalries: updated);
      }
    }
  }

  /// Wave 2 helper: adjust morale for named roster stars (optional minGreed filter).
  Future<void> adjustWrestlerMoraleByNames(
    List<String> names,
    int delta, {
    int? minGreed,
  }) async {
    if (names.isEmpty || delta == 0) return;
    final Set<String> nameSet = names.toSet();

    if (_isar != null) {
      await _isar!.writeTxn(() async {
        final allPlayer =
            await _isar!.wrestlers.filter().companyIdEqualTo(0).findAll();
        final List<Wrestler> toPut = [];
        for (final w in allPlayer) {
          if (nameSet.contains(w.name) &&
              (minGreed == null || w.greed >= minGreed)) {
            w.morale = (w.morale + delta).clamp(0, 100);
            toPut.add(w);
          }
        }
        if (toPut.isNotEmpty) {
          await _isar!.wrestlers.putAll(toPut);
        }
      });
      await loadRoster();
      return;
    }

    final updatedRoster = state.roster.map((w) {
      if (nameSet.contains(w.name) &&
          (minGreed == null || w.greed >= minGreed)) {
        w.morale = (w.morale + delta).clamp(0, 100);
      }
      return w;
    }).toList();
    state = state.copyWith(roster: updatedRoster);
  }
}

final rosterProvider = StateNotifierProvider<RosterNotifier, RosterState>((ref) {
  return RosterNotifier(ref);
});