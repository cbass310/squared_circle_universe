import 'dart:async';
import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/wrestler.dart';
import '../data/models/match.dart';
import 'game_state_provider.dart';
import 'sound_manager.dart';
import 'promoter_provider.dart';
import 'match_rating_engine.dart';
import 'match_outcomes_engine.dart';
import 'promo_outcomes_engine.dart';
import 'settings_provider.dart';
import '../data/models/rivalry.dart' as db;

class CommentaryLog {
  final String message;
  final String type;
  final String speaker;
  CommentaryLog(this.message, [this.type = "MOVE", this.speaker = "VIC"]);
}

class BookingState {
  final List<CommentaryLog> liveLogs;
  final List<Wrestler> participants;
  final bool isSimulating;
  final bool isFinished;
  final double currentMatchRating;
  final double momentum;
  final MatchType selectedType;
  final AgentNote selectedNote;
  final FinishStyle selectedFinishStyle;
  final PromoSegmentType selectedPromoType;
  final String selectedTitle;
  final Wrestler? selectedWinner;

  BookingState({
    this.liveLogs = const [],
    this.participants = const [],
    this.isSimulating = false,
    this.isFinished = false,
    this.currentMatchRating = 0.0,
    this.momentum = 0.5,
    this.selectedType = MatchType.standard,
    this.selectedNote = AgentNote.cleanFinish,
    this.selectedFinishStyle = FinishStyle.clean,
    this.selectedPromoType = PromoSegmentType.inRingCallOut,
    this.selectedTitle = "",
    this.selectedWinner,
  });

  BookingState copyWith({
    List<CommentaryLog>? liveLogs,
    List<Wrestler>? participants,
    bool? isSimulating,
    bool? isFinished,
    double? currentMatchRating,
    double? momentum,
    MatchType? selectedType,
    AgentNote? selectedNote,
    FinishStyle? selectedFinishStyle,
    PromoSegmentType? selectedPromoType,
    String? selectedTitle,
    Wrestler? selectedWinner,
  }) {
    return BookingState(
      liveLogs: liveLogs ?? this.liveLogs,
      participants: participants ?? this.participants,
      isSimulating: isSimulating ?? this.isSimulating,
      isFinished: isFinished ?? this.isFinished,
      currentMatchRating: currentMatchRating ?? this.currentMatchRating,
      momentum: momentum ?? this.momentum,
      selectedType: selectedType ?? this.selectedType,
      selectedNote: selectedNote ?? this.selectedNote,
      selectedFinishStyle: selectedFinishStyle ?? this.selectedFinishStyle,
      selectedPromoType: selectedPromoType ?? this.selectedPromoType,
      selectedTitle: selectedTitle ?? this.selectedTitle,
      selectedWinner: selectedWinner ?? this.selectedWinner,
    );
  }
}

class BookingNotifier extends StateNotifier<BookingState> {
  final Ref ref;
  final Random _rng = Random();
  Timer? _simTimer;

  BookingNotifier(this.ref) : super(BookingState());

  void addParticipant(Wrestler w) {
    if (state.participants.length < 2 && !state.participants.contains(w)) {
      state = state.copyWith(participants: [...state.participants, w]);
    }
  }

  void removeParticipant(Wrestler w) {
    state = state.copyWith(
      participants: state.participants.where((p) => p != w).toList(),
    );
  }

  void setMatchType(MatchType type) =>
      state = state.copyWith(selectedType: type);

  void setAgentNote(AgentNote note) =>
      state = state.copyWith(selectedNote: note);

  void setFinishStyle(FinishStyle style) {
    AgentNote mappedNote;
    switch (style) {
      case FinishStyle.clean:
        mappedNote = AgentNote.cleanFinish;
        break;
      case FinishStyle.dustyCheap:
        mappedNote = AgentNote.screwjob;
        break;
      case FinishStyle.interference:
        mappedNote = AgentNote.outsideInterference;
        break;
      case FinishStyle.squash:
        mappedNote = AgentNote.putOver;
        break;
      case FinishStyle.callItInTheRing:
        mappedNote = AgentNote.standard;
        break;
    }
    state = state.copyWith(
      selectedFinishStyle: style,
      selectedNote: mappedNote,
    );
  }

  void setPromoType(PromoSegmentType type) =>
      state = state.copyWith(selectedPromoType: type);

  void setTitleMatch(String title) =>
      state = state.copyWith(selectedTitle: title);

  void setWinner(Wrestler? w) => state = state.copyWith(selectedWinner: w);

  void reset() {
    _simTimer?.cancel();
    state = BookingState(participants: []);
  }

  double calculateShowPacingModifier(List<Match> bookedMatches) {
    double pacingMultiplier = 1.0;
    if (bookedMatches.isEmpty) return pacingMultiplier;

    Match opener = bookedMatches.first;
    if (opener.wrestlers.isNotEmpty && opener.wrestlers.length >= 2) {
      Wrestler w1 = opener.wrestlers.elementAt(0);
      Wrestler w2 = opener.wrestlers.elementAt(1);

      bool hasFastPaced = (w1.style == WrestlingStyle.highFlyer ||
          w2.style == WrestlingStyle.highFlyer ||
          w1.style == WrestlingStyle.brawler ||
          w2.style == WrestlingStyle.brawler);
      bool isSluggish = (w1.style == WrestlingStyle.powerhouse &&
          w2.style == WrestlingStyle.powerhouse);

      if (hasFastPaced) pacingMultiplier += 0.15;
      if (isSluggish) pacingMultiplier -= 0.10;
    }

    if (bookedMatches.length >= 4) {
      Match coMain = bookedMatches[bookedMatches.length - 2];
      Match mainEvent = bookedMatches.last;

      if (coMain.wrestlers.length >= 2 && mainEvent.wrestlers.length >= 2) {
        int coMainPop =
            coMain.wrestlers.elementAt(0).pop + coMain.wrestlers.elementAt(1).pop;
        int mainPop = mainEvent.wrestlers.elementAt(0).pop +
            mainEvent.wrestlers.elementAt(1).pop;

        if (coMainPop > mainPop) {
          pacingMultiplier -= 0.15;
        }
      }
    }

    return pacingMultiplier;
  }

  Future<void> startMatchSimulation(List<Wrestler> participants) async {
    if (participants.isEmpty) return;
    _simTimer?.cancel();

    final gameState = ref.read(gameProvider);
    final rosterState = ref.read(rosterProvider);
    final String difficulty = ref.read(settingsProvider).difficulty;

    final bool isPromoSegment = state.selectedType == MatchType.promo ||
        state.selectedType == MatchType.ambush;

    double targetRating = 1.0;
    const double startRating = 0.5;
    final List<CommentaryLog> initialLogs = [];

    MatchOutcome? rolledMatchOutcome;
    ChaosRollEvent? rolledChaos;
    PromoOutcome? rolledPromoOutcome;

    if (!isPromoSegment && participants.length == 2) {
      final List<db.Rivalry> engineRivalries = [];
      for (final localRivalry in rosterState.activeRivalries) {
        engineRivalries.add(
          db.Rivalry(
            wrestler1Name: localRivalry.wrestlerA.name,
            wrestler2Name: localRivalry.wrestlerB.name,
            heat: localRivalry.heat,
            status: db.RivalryStatus.active,
          ),
        );
      }

      targetRating = MatchRatingEngine.calculateMatchRating(
        wrestlerA: participants[0],
        wrestlerB: participants[1],
        activeRivalries: engineRivalries,
        venueLevel: gameState.venueLevel,
        currentFans: gameState.fans,
        matchType: state.selectedType,
        difficulty: difficulty,
      );

      final chem = MatchRatingEngine.evaluateStyleChemistry(
        participants[0].style,
        participants[1].style,
      );
      if (chem.multiplier >= 1.15) {
        initialLogs.add(
          CommentaryLog(
            "STYLE CLASH: ${chem.label} — ${chem.description}",
            "INFO",
            "VIC",
          ),
        );
      }

      rolledMatchOutcome =
          MatchOutcomesEngine.pickOutcome(state.selectedFinishStyle, _rng);
      rolledChaos = MatchOutcomesEngine.rollChaosEvent(
        participants[0],
        participants[1],
        _rng,
      );

      targetRating += rolledMatchOutcome.ratingDelta;
      if (rolledChaos != null) {
        targetRating += rolledChaos.ratingDelta;
      }

      if (state.selectedType == MatchType.cage ||
          state.selectedType == MatchType.ladder) {
        targetRating += 0.35;
      }
      if (state.selectedType == MatchType.hardcore) {
        targetRating += 0.20;
      }
      if (state.selectedTitle.isNotEmpty) {
        targetRating += 0.45;
      }

      final bool isW1Heel = participants[0].isHeel;
      final bool isW2Heel = participants[1].isHeel;
      if (isW1Heel && isW2Heel) {
        initialLogs.add(
          CommentaryLog(
            "The crowd has no one to cheer for here. Two villains in the ring, and the fans are split.",
            "INFO",
            "CYRUS",
          ),
        );
      } else if (!isW1Heel && !isW2Heel) {
        initialLogs.add(
          CommentaryLog(
            "Two fan favorites going at it! Pure sporting competition inside the squared circle.",
            "INFO",
            "VIC",
          ),
        );
      } else {
        initialLogs.add(
          CommentaryLog(
            "Classic good versus evil here, Vic! The crowd is absolutely eating this up!",
            "INFO",
            "CYRUS",
          ),
        );
      }
    } else {
      final PromoSegmentType promoType =
          state.selectedType == MatchType.ambush &&
                  state.selectedPromoType == PromoSegmentType.inRingCallOut
              ? PromoSegmentType.backstageAmbush
              : state.selectedPromoType;
      rolledPromoOutcome = PromoOutcomesEngine.pickOutcome(promoType, _rng);

      final double avgMic =
          participants.fold<int>(0, (sum, w) => sum + w.micSkill) /
              participants.length;
      final double avgPop =
          participants.fold<int>(0, (sum, w) => sum + w.pop) /
              participants.length;
      targetRating = ((avgMic * 0.65 + avgPop * 0.35) / 20.0) +
          rolledPromoOutcome.ratingDelta;

      initialLogs.add(
        CommentaryLog(
          "SEGMENT: ${PromoOutcomesEngine.segmentLabel(promoType)}",
          "INFO",
          "VIC",
        ),
      );
    }

    final double minFloor = difficulty == "EASY" ? 1.5 : 0.5;
    targetRating = targetRating.clamp(minFloor, 5.0);

    if (targetRating >= 4.2) {
      initialLogs.add(
        CommentaryLog(
          "The atmosphere in the building is absolutely electric!",
          "INFO",
          "VIC",
        ),
      );
    } else if (targetRating <= 1.6) {
      initialLogs.add(
        CommentaryLog(
          "The crowd seems restless tonight. They need to work hard to win them over.",
          "INFO",
          "CYRUS",
        ),
      );
    }

    state = state.copyWith(
      isSimulating: true,
      isFinished: false,
      liveLogs: initialLogs,
      currentMatchRating: startRating,
      momentum: 0.5,
    );

    try {
      ref.read(soundProvider).playSound("bell.mp3");
    } catch (_) {}

    const List<String> moves = [
      "Headlock",
      "Suplex",
      "DDT",
      "Knife-Edge Chop",
      "Powerbomb",
      "Top Rope Splash",
      "Submission Hold",
      "Enzuigiri",
    ];
    const List<String> hardcore = [
      "Hit with a Trash Can!",
      "Kendo Stick Shot!",
      "Thrown through a Table!",
      "Steel Chair Shot!",
    ];
    const List<String> cage = [
      "Thrown into the steel!",
      "Climbing the cage...",
      "Diving off the top of the steel!",
      "Smashed into the mesh!",
    ];
    const List<String> promos = [
      "Grabs the mic...",
      "Fires up the crowd!",
      "Calls out the locker room!",
      "Drops a scorching verbal jab!",
    ];
    const List<String> ambushes = [
      "Attacks from behind!",
      "It's a chaotic brawl!",
      "Security is rushing out!",
      "Smashes them into the barricade!",
    ];

    List<String> currentPool = moves;
    if (state.selectedType == MatchType.hardcore) currentPool = hardcore;
    if (state.selectedType == MatchType.cage) currentPool = cage;
    if (state.selectedType == MatchType.promo) currentPool = promos;
    if (state.selectedType == MatchType.ambush) currentPool = ambushes;

    final int duration = 7 + _rng.nextInt(5);
    int currentTick = 0;
    final int chaosTick =
        rolledChaos != null ? (duration ~/ 2).clamp(2, duration - 1) : -1;

    double ratingIncrement = (targetRating - startRating) / duration;
    if (ratingIncrement < 0) ratingIncrement = 0;

    _simTimer = Timer.periodic(const Duration(milliseconds: 900), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      currentTick++;

      if (currentTick == chaosTick && rolledChaos != null) {
        state = state.copyWith(
          liveLogs: [
            ...state.liveLogs,
            CommentaryLog(
              rolledChaos.commentaryLine,
              "INFO",
              rolledChaos.speaker,
            ),
          ],
          momentum:
              (state.momentum + (_rng.nextDouble() * 0.3 - 0.15)).clamp(0.0, 1.0),
          currentMatchRating:
              (state.currentMatchRating + ratingIncrement).clamp(0.0, 5.0),
        );
        return;
      }

      final Wrestler actor = participants[_rng.nextInt(participants.length)];
      final String action = currentPool[_rng.nextInt(currentPool.length)];

      if (action.contains("Suplex") ||
          action.contains("Powerbomb") ||
          action.contains("Table") ||
          action.contains("steel")) {
        try {
          ref.read(soundProvider).playSound("slam.mp3");
        } catch (_) {}
      }

      if (currentTick >= duration) {
        timer.cancel();
        _finishMatch(
          participants,
          targetRating,
          outcome: rolledMatchOutcome,
          chaos: rolledChaos,
          promoOutcome: rolledPromoOutcome,
        );
      } else {
        String logText = "${actor.name} performs: $action";
        if (isPromoSegment) {
          logText = "${actor.name}: $action";
        }

        final String speaker = _rng.nextBool() ? "VIC" : "CYRUS";

        state = state.copyWith(
          liveLogs: [
            ...state.liveLogs,
            CommentaryLog(logText, "MOVE", speaker),
          ],
          momentum:
              (state.momentum + (_rng.nextDouble() * 0.2 - 0.1)).clamp(0.0, 1.0),
          currentMatchRating:
              (state.currentMatchRating + ratingIncrement).clamp(0.0, 5.0),
        );
      }
    });
  }

  void _finishMatch(
    List<Wrestler> participants,
    double finalEngineScore, {
    MatchOutcome? outcome,
    ChaosRollEvent? chaos,
    PromoOutcome? promoOutcome,
  }) {
    final bool isPromoSegment = state.selectedType == MatchType.promo ||
        state.selectedType == MatchType.ambush;

    Wrestler winner =
        state.selectedWinner ?? participants[_rng.nextInt(participants.length)];
    Wrestler? loserObj;
    String designatedLoser = "Unknown";
    final List<CommentaryLog> finishLogs = [];

    if (participants.length == 2) {
      loserObj = participants.firstWhere(
        (p) => p.name != winner.name,
        orElse: () => participants[0],
      );

      // Creative Control check (only for wrestling matches)
      if (!isPromoSegment &&
          loserObj.hasCreativeControl &&
          state.selectedWinner != null) {
        winner = loserObj;
        loserObj = participants.firstWhere((p) => p.name != winner.name);
        designatedLoser = loserObj.name;
        finishLogs.add(
          CommentaryLog(
            "WAIT! ${winner.name} invoked Creative Control and hijacked the finish!",
            "INFO",
            "VIC",
          ),
        );
      } else if (!isPromoSegment && (outcome?.flipsWinner ?? false)) {
        // Upset / Reversal outcome swaps the booked winner!
        final Wrestler prevWinner = winner;
        winner = loserObj;
        loserObj = prevWinner;
        designatedLoser = loserObj.name;
      } else {
        designatedLoser = loserObj.name;
      }
    } else if (participants.length == 1) {
      designatedLoser = isPromoSegment ? "The Locker Room" : "Local Jobber";
    }

    String finishText;
    String finishLabel;
    String winnerNameToSave = winner.name;

    if (isPromoSegment && promoOutcome != null) {
      final String targetName = loserObj?.name ?? "the entire locker room";
      finishLogs.add(
        CommentaryLog(
          promoOutcome.commentary(winner.name, targetName),
          "INFO",
          "VIC",
        ),
      );
      finishText = "🎤 ${promoOutcome.title}: ${winner.name}";
      finishLabel = promoOutcome.title;

      ref.read(rosterProvider.notifier).applySegmentEffects(
            primary: winner,
            secondary: loserObj,
            primaryPopDelta: promoOutcome.speakerPopDelta,
            secondaryPopDelta: promoOutcome.rivalPopDelta,
            flipPrimaryAlignment: promoOutcome.flipsAlignment,
            rivalryHeatDelta: promoOutcome.heatDelta,
          );
    } else if (outcome != null) {
      final String finisherName = (winner.finisherName?.trim().isNotEmpty ?? false)
          ? winner.finisherName!.trim()
          : "Signature Finisher";
      finishLogs.add(
        CommentaryLog(
          outcome.commentary(winner.name, designatedLoser, finisherName),
          "INFO",
          "VIC",
        ),
      );

      if (outcome.isDraw) {
        winnerNameToSave = "Draw";
        finishText = "🔔 ${outcome.title.toUpperCase()}!";
      } else if (state.selectedTitle.isNotEmpty) {
        finishText =
            "🏆 AND NEW ${state.selectedTitle.toUpperCase()} CHAMPION: ${winner.name}!";
      } else {
        finishText = "🔔 Winner (${outcome.finishLabel}): ${winner.name}!";
      }
      finishLabel = outcome.finishLabel;

      ref.read(rosterProvider.notifier).applySegmentEffects(
            primary: winner,
            secondary: loserObj,
            primaryPopDelta:
                outcome.winnerPopDelta + (chaos?.winnerPopDelta ?? 0),
            secondaryPopDelta:
                outcome.loserPopDelta + (chaos?.loserPopDelta ?? 0),
            extraStaminaDrain:
                outcome.extraStaminaDrain + (chaos?.extraStaminaDrain ?? 0),
            moraleDelta: chaos?.moraleDelta ?? 0,
            injuryScareChance: chaos?.injuryScareChance ?? 0.0,
            rivalryHeatDelta: outcome.rivalryHeatDelta + (chaos?.heatDelta ?? 0),
          );
    } else {
      finishText = state.selectedTitle.isNotEmpty
          ? "🏆 AND NEW ${state.selectedTitle.toUpperCase()} CHAMPION: ${winner.name}!"
          : "🔔 Winner: ${winner.name}!";
      finishLabel = "Pinfall";
    }

    if (state.selectedNote == AgentNote.screwjob ||
        state.selectedFinishStyle == FinishStyle.dustyCheap ||
        state.selectedFinishStyle == FinishStyle.interference) {
      try {
        ref.read(soundProvider).playCrowd("BOO");
      } catch (_) {}
    } else {
      try {
        ref.read(soundProvider).playSound("bell.mp3");
        Future.delayed(const Duration(milliseconds: 600), () {
          if (winner.isHeel) {
            ref.read(soundProvider).playCrowd("BOO");
          } else {
            ref.read(soundProvider).playCrowd("POP");
          }
        });
      } catch (_) {}
    }

    final match = Match()
      ..id = 100000
      ..winnerName = winnerNameToSave
      ..loserName = designatedLoser
      ..finishType = finishLabel
      ..type = state.selectedType
      ..agentNote = state.selectedNote
      ..rating = double.parse(finalEngineScore.toStringAsFixed(1))
      ..chaosEventNote = chaos?.title
      ..promoSubtype =
          isPromoSegment ? PromoOutcomesEngine.segmentLabel(state.selectedPromoType) : null;

    match.wrestlers.addAll(participants);

    if (participants.length >= 2) {
      if (state.selectedNote == AgentNote.screwjob ||
          state.selectedFinishStyle == FinishStyle.interference) {
        ref
            .read(rosterProvider.notifier)
            .addMatchInteraction(participants[0].name, participants[1].name);
        ref
            .read(rosterProvider.notifier)
            .addMatchInteraction(participants[0].name, participants[1].name);
      } else {
        ref
            .read(rosterProvider.notifier)
            .addMatchInteraction(participants[0].name, participants[1].name);
      }
    }

    ref.read(gameProvider.notifier).addMatchToCard(match);

    state = state.copyWith(
      isSimulating: true,
      isFinished: true,
      currentMatchRating: finalEngineScore,
      liveLogs: [
        ...state.liveLogs,
        ...finishLogs,
        CommentaryLog(finishText, "FINISH", "RING"),
      ],
    );
  }

  @override
  void dispose() {
    _simTimer?.cancel();
    super.dispose();
  }
}

final bookingProvider =
    StateNotifierProvider.autoDispose<BookingNotifier, BookingState>(
  (ref) => BookingNotifier(ref),
);
