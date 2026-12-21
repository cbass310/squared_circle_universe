import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/isar_compat.dart';
import '../data/models/wrestler.dart';
import '../data/models/news_item.dart';
import 'settings_provider.dart';

class RivalState {
  final double rating;
  final int cash;
  RivalState({this.rating = 2.0, this.cash = 100000});
  
  RivalState copyWith({double? rating, int? cash}) {
    return RivalState(rating: rating ?? this.rating, cash: cash ?? this.cash);
  }
}

class RivalNotifier extends StateNotifier<RivalState> {
  final Ref ref;
  Isar? _isar;
  final Random _rng = Random();

  RivalNotifier(this.ref) : super(RivalState()) {
    _init();
  }

  Future<void> _init() async {
    _isar = Isar.getInstance();
  }

  Future<void> runAIWeeklyLogic() async {
    await prepareWeeklyShow();
    await runAIPoachAndSignings();
  }

  /// Phase 1 (runs BEFORE GameNotifier.processWeek): computes Empire Wrestling's
  /// weekly show rating, applying Backroom Tampering if armed by the player.
  Future<void> prepareWeeklyShow({bool backroomTampering = false}) async {
    _isar ??= Isar.getInstance();
    double newRating = 2.0;

    if (_isar == null) {
      newRating = (2.2 + (_rng.nextDouble() * 1.4) - (backroomTampering ? 0.35 : 0.0))
          .clamp(1.0, 5.0);
      state = state.copyWith(rating: double.parse(newRating.toStringAsFixed(1)));
      return;
    }

    final aiRoster = await _isar!.wrestlers
        .filter()
        .companyIdEqualTo(1)
        .and()
        .isOnIREqualTo(false)
        .findAll();

    if (aiRoster.isNotEmpty) {
      aiRoster.sort((a, b) => b.pop.compareTo(a.pop));

      List<Wrestler> activePool = List<Wrestler>.from(aiRoster);
      if (backroomTampering && activePool.isNotEmpty) {
        final Wrestler topStar = activePool.removeAt(0);
        topStar.morale = (topStar.morale - 15).clamp(0, 100);
        await _isar!.writeTxn(() async {
          await _isar!.wrestlers.put(topStar);
        });
      }

      if (activePool.isNotEmpty) {
        int numStars = min(5, activePool.length);
        double totalStarPower = 0.0;

        for (int i = 0; i < numStars; i++) {
          totalStarPower += activePool[i].pop;
        }

        double avgStarPower = totalStarPower / numStars;
        double baseRating = (avgStarPower / 100.0) * 4.5;
        double variance = (_rng.nextDouble() * 1.0) - 0.5;

        newRating = (baseRating + variance).clamp(1.0, 5.0);
      } else {
        newRating = 1.0 + (_rng.nextDouble() * 1.0);
      }
    } else {
      newRating = 1.0 + (_rng.nextDouble() * 1.0);
    }

    state = state.copyWith(rating: double.parse(newRating.toStringAsFixed(1)));
  }

  /// Phase 2 (runs AFTER GameNotifier.processWeek): Empire Wrestling signs free agents
  /// and attempts to poach unhappy SCW talent (boosted +25% for 2 weeks after Backroom Tampering).
  Future<void> runAIPoachAndSignings({int poachAggressionBoostWeeks = 0}) async {
    _isar ??= Isar.getInstance();
    if (_isar == null) return;

    final difficulty = ref.read(settingsProvider).difficulty;
    double signChance = 0.30;
    double poachChance = 0.10;
    int poachMoraleThreshold = 40;

    switch (difficulty) {
      case "EASY":
        signChance = 0.15;
        poachChance = 0.03;
        poachMoraleThreshold = 25;
        break;
      case "HARD":
        signChance = 0.50;
        poachChance = 0.22;
        poachMoraleThreshold = 50;
        break;
      case "TYCOON":
        signChance = 0.65;
        poachChance = 0.35;
        poachMoraleThreshold = 60;
        break;
      case "NORMAL":
      default:
        break;
    }

    if (poachAggressionBoostWeeks > 0) {
      poachChance = (poachChance + 0.25).clamp(0.0, 0.95);
    }

    bool madeBigMove = false;

    if (_rng.nextDouble() < signChance) {
      madeBigMove = await _attemptSignFreeAgent();
    }

    if (!madeBigMove && _rng.nextDouble() < poachChance) {
      madeBigMove = await _attemptPoach(poachMoraleThreshold);
    }

    if (madeBigMove && _rng.nextDouble() < 0.5) {
      final mockNews = NewsItem()
        ..type = "DIRT_SHEET"
        ..subject = "Empire Wrestling Champion Mocks SCW!"
        ..body =
            "On Empire Wrestling TV, their top star cut a massive promo calling Squared Circle Wrestling a minor league."
        ..sender = "The Insider"
        ..timestamp = DateTime.now()
        ..actionRequired = false
        ..isRead = false;

      await _isar!.writeTxn(() async {
        await _isar!.newsItems.put(mockNews);
      });
    }
  }

  Future<bool> _attemptSignFreeAgent() async {
    final currentRivalRoster = await _isar!.wrestlers.filter().companyIdEqualTo(1).findAll();
    final freeAgents = await _isar!.wrestlers.filter().companyIdEqualTo(-1).and().isRookieEqualTo(false).findAll();
    if (freeAgents.isEmpty) return false;

    // 🚨 ROSTER ROLES: Count Bosses (85+ Pop)
    int currentBosses = currentRivalRoster.where((w) => w.pop >= 85).length;
    List<Wrestler> validTargets = freeAgents;
    
    // If they already have 3 Bosses, they are FORCED to sign mid-carders/openers
    if (currentBosses >= 3) {
      validTargets = freeAgents.where((w) => w.pop < 85).toList();
    }
    
    if (validTargets.isEmpty) return false;

    validTargets.shuffle();
    final newSigning = validTargets.first;
    
    Wrestler? releasedWrestler;

    if (currentRivalRoster.length >= 24) {
      currentRivalRoster.sort((a, b) => a.pop.compareTo(b.pop));
      releasedWrestler = currentRivalRoster.first; 
      releasedWrestler.companyId = -1;
      releasedWrestler.morale = 50;
    }

    newSigning.companyId = 1;
    newSigning.morale = 100;
    // 🚨 MERCENARY CONTRACT: 90+ pop guys only sign for 12 weeks!
    newSigning.contractWeeks = newSigning.pop >= 90 ? 12 : 48; 

    final signNews = NewsItem()
        ..type = "DIRT_SHEET"
        ..subject = "Rivals Sign ${newSigning.name}"
        ..body = "Empire Wrestling continues their spending spree by picking up ${newSigning.name} off the free agent market."
        ..sender = "Wrestling Observer"
        ..timestamp = DateTime.now()
        ..actionRequired = false
        ..isRead = false;

    await _isar!.writeTxn(() async {
      if (releasedWrestler != null) await _isar!.wrestlers.put(releasedWrestler);
      await _isar!.wrestlers.put(newSigning);
      await _isar!.newsItems.put(signNews);
    });
    return true;
  }

  Future<bool> _attemptPoach(int moraleThreshold) async {
    final currentRivalRoster = await _isar!.wrestlers.filter().companyIdEqualTo(1).findAll();
    final playerRoster = await _isar!.wrestlers.filter().companyIdEqualTo(0).findAll();
    final unhappy = playerRoster.where((w) => w.morale < moraleThreshold || w.isHoldingOut).toList();
    
    if (unhappy.isEmpty) return false;

    // 🚨 ROSTER ROLES: Count Bosses (85+ Pop)
    int currentBosses = currentRivalRoster.where((w) => w.pop >= 85).length;
    List<Wrestler> validTargets = unhappy;
    
    if (currentBosses >= 3) {
      validTargets = unhappy.where((w) => w.pop < 85).toList();
    }
    
    if (validTargets.isEmpty) return false;

    validTargets.shuffle();
    final traitor = validTargets.first;
    
    Wrestler? releasedWrestler;

    if (currentRivalRoster.length >= 24) {
      currentRivalRoster.sort((a, b) => a.pop.compareTo(b.pop));
      releasedWrestler = currentRivalRoster.first; 
      releasedWrestler.companyId = -1;
      releasedWrestler.morale = 50;
    }

    traitor.companyId = 1;
    traitor.morale = 100;
    // 🚨 MERCENARY CONTRACT: 90+ pop guys only sign for 12 weeks!
    traitor.contractWeeks = traitor.pop >= 90 ? 12 : 48; 
    traitor.isHoldingOut = false;
    traitor.isChampion = false;
    traitor.isTVChampion = false;

    final poachNews = NewsItem()
        ..type = "DIRT_SHEET"
        ..subject = "BREAKING: ${traitor.name} JUMPS SHIP!"
        ..body = "In a shocking betrayal, ${traitor.name} has left Squared Circle Wrestling and signed an exclusive deal with Empire Wrestling!"
        ..sender = "Wrestling Observer"
        ..timestamp = DateTime.now()
        ..actionRequired = false
        ..isRead = false;

    await _isar!.writeTxn(() async {
      if (releasedWrestler != null) await _isar!.wrestlers.put(releasedWrestler);
      await _isar!.wrestlers.put(traitor);
      await _isar!.newsItems.put(poachNews);
    });
    return true;
  }
}

final rivalProvider = StateNotifierProvider<RivalNotifier, RivalState>((ref) => RivalNotifier(ref));