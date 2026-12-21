import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:squared_circle_tycoon/data/models/backstage_play.dart';
import 'package:squared_circle_tycoon/data/models/match.dart';
import 'package:squared_circle_tycoon/data/models/wrestler.dart';
import 'package:squared_circle_tycoon/logic/booking_provider.dart';
import 'package:squared_circle_tycoon/logic/game_state_provider.dart';
import 'package:squared_circle_tycoon/logic/match_rating_engine.dart';
import 'package:squared_circle_tycoon/logic/promoter_provider.dart';
import 'package:squared_circle_tycoon/ui/modes/promoter/post_show_recap_screen.dart';
import 'package:squared_circle_tycoon/ui/modes/promoter/ratings_war_screen.dart';

Wrestler _makeWrestler({
  required int id,
  required String name,
  int pop = 65,
  int ringSkill = 70,
  int micSkill = 65,
  int stamina = 80,
  int morale = 75,
  int salary = 1500,
  bool isHeel = false,
  bool isHoldingOut = false,
  bool isRetiringSoon = false,
  WrestlingStyle style = WrestlingStyle.technician,
}) {
  return Wrestler()
    ..id = id
    ..name = name
    ..pop = pop
    ..ringSkill = ringSkill
    ..micSkill = micSkill
    ..stamina = stamina
    ..morale = morale
    ..salary = salary
    ..isHeel = isHeel
    ..isHoldingOut = isHoldingOut
    ..retirementWeeksLeft = isRetiringSoon ? 4 : 0
    ..isRetired = false
    ..style = style;
}

Match _makeMatch({
  required List<Wrestler> participants,
  MatchType type = MatchType.standard,
  double rating = 4.2,
  String? winnerName,
  String? loserName,
}) {
  final m = Match()
    ..type = type
    ..rating = rating
    ..winnerName = winnerName ?? (participants.isNotEmpty ? participants.first.name : 'Winner')
    ..loserName = loserName ?? (participants.length > 1 ? participants[1].name : 'Loser')
    ..finishType = 'Pinfall';
  m.inMemoryParticipants.addAll(participants);
  return m;
}

void main() {
  group('Wave 1 — Economy, Chemistry, Ratings & Pacing', () {
    test('computeDynamicSalary smooths venue multipliers cleanly across tiers 1..4', () {
      final s1 = RosterNotifier.computeDynamicSalary(70, 50, 1, 100000);
      final s2 = RosterNotifier.computeDynamicSalary(70, 50, 2, 100000);
      final s3 = RosterNotifier.computeDynamicSalary(70, 50, 3, 100000);
      final s4 = RosterNotifier.computeDynamicSalary(70, 50, 4, 100000);

      expect(s1, greaterThan(0));
      expect(s2, greaterThan(s1));
      expect(s3, greaterThan(s2));
      expect(s4, greaterThan(s3));
      // Verify smoothed progression (L2/L1 ~= 1.15/0.65 ~= 1.77, no extreme 4x cliff)
      expect(s2 / s1, lessThan(2.0));
      expect(s3 / s2, lessThan(2.0));
      expect(s4 / s3, lessThan(2.0));
    });

    test('canonicalPairKey is symmetric and normalizes case/whitespace', () {
      expect(
        GameNotifier.canonicalPairKey('  Viper Vance ', 'Jack Hammer'),
        equals(GameNotifier.canonicalPairKey('jack hammer', 'VIPER VANCE')),
      );
    });

    test('MatchRatingEngine single source of truth covers stipulation, title, and Farewell Tour', () {
      expect(MatchRatingEngine.getBaseStipulationBonus(MatchType.cage), 0.25);
      expect(MatchRatingEngine.getBaseStipulationBonus(MatchType.ladder), 0.25);
      expect(MatchRatingEngine.getBaseStipulationBonus(MatchType.hardcore), 0.15);
      expect(MatchRatingEngine.getBaseStipulationBonus(MatchType.submission), 0.15);
      expect(MatchRatingEngine.getBaseStipulationBonus(MatchType.standard), 0.0);

      expect(
        MatchRatingEngine.getStipulationSynergy(
          WrestlingStyle.highFlyer,
          WrestlingStyle.brawler,
          MatchType.ladder,
        ),
        0.35,
      );

      // Average across multiple rolls to cancel +/-0.25 RNG variance and verify bonuses
      final a = _makeWrestler(
        id: 1,
        name: 'Face Star',
        pop: 55,
        ringSkill: 55,
        isHeel: false,
        style: WrestlingStyle.technician,
      );
      final b = _makeWrestler(
        id: 2,
        name: 'Heel Star',
        pop: 55,
        ringSkill: 55,
        isHeel: true,
        style: WrestlingStyle.technician,
      );
      final retiringB = _makeWrestler(
        id: 3,
        name: 'Retiring Legend',
        pop: 55,
        ringSkill: 55,
        isHeel: true,
        isRetiringSoon: true,
        style: WrestlingStyle.technician,
      );

      double sumBase = 0;
      double sumTitle = 0;
      double sumFarewell = 0;
      const runs = 120;
      for (int i = 0; i < runs; i++) {
        sumBase += MatchRatingEngine.calculateMatchRating(
          wrestlerA: a,
          wrestlerB: b,
          activeRivalries: const [],
          venueLevel: 1,
          currentFans: 300,
        );
        sumTitle += MatchRatingEngine.calculateMatchRating(
          wrestlerA: a,
          wrestlerB: b,
          activeRivalries: const [],
          venueLevel: 1,
          currentFans: 300,
          isTitleMatch: true,
        );
        sumFarewell += MatchRatingEngine.calculateMatchRating(
          wrestlerA: a,
          wrestlerB: retiringB,
          activeRivalries: const [],
          venueLevel: 1,
          currentFans: 300,
        );
      }

      expect((sumTitle / runs) - (sumBase / runs), closeTo(0.45, 0.12));
      expect((sumFarewell / runs) - (sumBase / runs), closeTo(0.50, 0.12));
    });

    test('BookingNotifier.analyzeShowPacing uses inMemoryParticipants for hot opener & co-main overshadow', () {
      final flyer = _makeWrestler(id: 1, name: 'Jet', pop: 60, style: WrestlingStyle.highFlyer);
      final brawler = _makeWrestler(id: 2, name: 'Bruiser', pop: 60, style: WrestlingStyle.brawler);
      final midA = _makeWrestler(id: 3, name: 'Mid A', pop: 55);
      final midB = _makeWrestler(id: 4, name: 'Mid B', pop: 55);
      final coMainA = _makeWrestler(id: 5, name: 'Mega Co A', pop: 92);
      final coMainB = _makeWrestler(id: 6, name: 'Mega Co B', pop: 90);
      final mainA = _makeWrestler(id: 7, name: 'Main A', pop: 65);
      final mainB = _makeWrestler(id: 8, name: 'Main B', pop: 65);

      final card = [
        _makeMatch(participants: [flyer, brawler]),
        _makeMatch(participants: [midA, midB]),
        _makeMatch(participants: [coMainA, coMainB]),
        _makeMatch(participants: [mainA, mainB]),
      ];

      expect(card.first.effectiveParticipants.length, 2);
      final pacing = BookingNotifier.analyzeShowPacing(card);
      // +0.15 hot opener - 0.15 co-main overshadow = 1.00 net
      expect(pacing.modifier, closeTo(1.00, 0.001));
      expect(pacing.notes.any((n) => n.contains('+15%')), isTrue);
      expect(pacing.notes.any((n) => n.contains('-15%')), isTrue);
    });
  });

  group('Wave 2 — Backstage Plays Catalog, Codec, PPV Cycle & Activation', () {
    test('BackstagePlayCatalog defines all 10 plays with expected metadata and counter-play headlines', () {
      expect(BackstagePlayType.values.length, 10);
      expect(BackstagePlayCatalog.all.length, 10);

      expect(BackstagePlayCatalog.forType(BackstagePlayType.leakToDirtSheets).cost, 2500);
      expect(BackstagePlayCatalog.forType(BackstagePlayType.leakToDirtSheets).isDirty, isTrue);

      expect(BackstagePlayCatalog.forType(BackstagePlayType.counterProgramSlot).cost, 4000);
      expect(BackstagePlayCatalog.forType(BackstagePlayType.counterProgramSlot).isDirty, isFalse);

      expect(BackstagePlayCatalog.forType(BackstagePlayType.greaseVenueBooker).cost, 5000);
      expect(BackstagePlayCatalog.forType(BackstagePlayType.backroomTampering).cost, 3500);

      final legend = BackstagePlayCatalog.forType(BackstagePlayType.surpriseLegendCameo);
      expect(legend.cost, 6000);
      expect(legend.isPpvCycleLimited, isTrue);

      final truck = BackstagePlayCatalog.forType(BackstagePlayType.overrideBroadcastTruck);
      expect(truck.cost, 3000);
      expect(truck.isPpvCycleLimited, isTrue);

      final shoot = BackstagePlayCatalog.forType(BackstagePlayType.offScriptShootPromo);
      expect(shoot.cost, 1500);
      expect(shoot.requiresPromoSlot, isTrue);

      final screwjob = BackstagePlayCatalog.forType(BackstagePlayType.montrealScrewjob);
      expect(screwjob.cost, 0);
      expect(screwjob.isDirty, isTrue);
      expect(screwjob.isPpvCycleLimited, isTrue);

      final iceBaths = BackstagePlayCatalog.forType(BackstagePlayType.privateTrainerIceBaths);
      expect(iceBaths.cost, 2500);
      expect(iceBaths.requiresRosterTargets, isTrue);
      expect(iceBaths.minTargets, 1);
      expect(iceBaths.maxTargets, 3);

      final envelope = BackstagePlayCatalog.forType(BackstagePlayType.underTheTableEnvelope);
      expect(envelope.cost, 3000);
      expect(envelope.requiresHoldoutTarget, isTrue);

      expect(
        BackstagePlayCatalog.rivalCounterPlayHeadline(
          BackstagePlayType.backroomTampering,
          targetWrestlerName: 'Rex Havoc',
        ),
        contains('REX HAVOC'),
      );
      expect(
        BackstagePlayCatalog.rivalCounterPlayCounterHint(BackstagePlayType.leakToDirtSheets),
        contains('Override Broadcast Truck'),
      );
    });

    test('BackstageStateCodec round-trips all fields and handles malformed JSON gracefully', () {
      const original = BackstagePersistentState(
        briefcasePlays: [
          BackstagePlayType.leakToDirtSheets,
          BackstagePlayType.overrideBroadcastTruck,
          BackstagePlayType.privateTrainerIceBaths,
        ],
        activePlayThisWeek: BackstagePlayType.offScriptShootPromo,
        activePlayTargetMatchIndex: 2,
        activePlayTargetWrestlerIds: [11, 22],
        lastPpvCycleHeavyPlayUsed: 14,
        nextWeekFalloutRatingBonus: 0.4,
        rivalPoachAggressionBoostWeeks: 2,
        ratingsWarWinStreak: 2,
        activeRivalCounterPlay: BackstagePlayType.counterProgramSlot,
        rivalCounterPlayHeadline: 'EMPIRE HOTSHOTS PPV WEEK',
        pendingRivalRetaliation: true,
        injuryImmuneWrestlerIds: [11, 22],
      );

      final raw = BackstageStateCodec.encode(original);
      final decoded = BackstageStateCodec.decode(raw);

      expect(decoded.briefcasePlays, equals(original.briefcasePlays));
      expect(decoded.activePlayThisWeek, original.activePlayThisWeek);
      expect(decoded.activePlayTargetMatchIndex, 2);
      expect(decoded.activePlayTargetWrestlerIds, equals([11, 22]));
      expect(decoded.lastPpvCycleHeavyPlayUsed, 14);
      expect(decoded.nextWeekFalloutRatingBonus, closeTo(0.4, 0.0001));
      expect(decoded.rivalPoachAggressionBoostWeeks, 2);
      expect(decoded.ratingsWarWinStreak, 2);
      expect(decoded.activeRivalCounterPlay, BackstagePlayType.counterProgramSlot);
      expect(decoded.rivalCounterPlayHeadline, 'EMPIRE HOTSHOTS PPV WEEK');
      expect(decoded.pendingRivalRetaliation, isTrue);
      expect(decoded.injuryImmuneWrestlerIds, equals([11, 22]));

      // Malformed & null fallback
      final fallback = BackstageStateCodec.decode('{not valid json');
      expect(fallback.briefcasePlays, isEmpty);
      expect(fallback.lastPpvCycleHeavyPlayUsed, -1);
      expect(BackstageStateCodec.decode(null).briefcasePlays, isEmpty);
    });

    test('GameState PPV cycle math groups weeks 1-4 together and rolls over on week 5', () {
      final w1 = GameState(year: 1, week: 1);
      final w4 = GameState(year: 1, week: 4);
      final w5 = GameState(year: 1, week: 5);

      expect(w1.absoluteWeek, 49);
      expect(w4.absoluteWeek, 52);
      expect(w5.absoluteWeek, 53);

      expect(w1.currentPpvCycle, 12);
      expect(w4.currentPpvCycle, 12);
      expect(w5.currentPpvCycle, 13);
    });

    test('activateBackstagePlay validates ownership, funds, PPV-cycle lock, promo target, and applies Locker Room plays', () async {
      final starA = _makeWrestler(id: 101, name: 'Titan Cole', stamina: 50, morale: 80);
      final starB = _makeWrestler(id: 102, name: 'Nova Blade', stamina: 80, morale: 80);
      final holdout = _makeWrestler(
        id: 103,
        name: 'Viper Vance',
        stamina: 90,
        morale: 25,
        salary: 2200,
        isHoldingOut: true,
      );

      final promoSegment = _makeMatch(
        participants: [starA, starB],
        type: MatchType.promo,
      );

      // 1) Validation checks (unowned, insufficient funds, PPV lock, promo target)
      final container1 = ProviderContainer(
        overrides: [
          rosterProvider.overrideWith(
            (ref) => RosterNotifier.forTest(
              ref,
              RosterState(roster: [starA, starB, holdout], isLoading: false),
            ),
          ),
          gameProvider.overrideWith(
            (ref) => GameNotifier.forTest(
              ref,
              GameState(
                year: 1,
                week: 2,
                cash: 2000,
                isLoading: false,
                currentCard: [promoSegment],
                briefcasePlays: const [
                  BackstagePlayType.surpriseLegendCameo,
                  BackstagePlayType.offScriptShootPromo,
                  BackstagePlayType.overrideBroadcastTruck,
                ],
                lastPpvCycleHeavyPlayUsed: GameState(year: 1, week: 2).currentPpvCycle,
              ),
            ),
          ),
        ],
      );
      addTearDown(container1.dispose);

      final gn1 = container1.read(gameProvider.notifier);

      // Not in briefcase
      final unowned = await gn1.activateBackstagePlay(BackstagePlayType.leakToDirtSheets);
      expect(unowned.ok, isFalse);

      // PPV-cycle locked
      final locked = await gn1.activateBackstagePlay(BackstagePlayType.overrideBroadcastTruck);
      expect(locked.ok, isFalse);
      expect(locked.message, contains('PPV cycle'));

      // Missing promo target
      final missingPromo = await gn1.activateBackstagePlay(BackstagePlayType.offScriptShootPromo);
      expect(missingPromo.ok, isFalse);

      // Valid promo target succeeds ($1,500 out of $2,000)
      final armedPromo = await gn1.activateBackstagePlay(
        BackstagePlayType.offScriptShootPromo,
        targetMatchIndex: 0,
      );
      expect(armedPromo.ok, isTrue);
      expect(container1.read(gameProvider).cash, 500);
      expect(container1.read(gameProvider).pendingLedger.eventExpenses, 1500);
      expect(container1.read(gameProvider).activePlayThisWeek, BackstagePlayType.offScriptShootPromo);

      // Already armed this week
      final secondPlay = await gn1.activateBackstagePlay(BackstagePlayType.surpriseLegendCameo);
      expect(secondPlay.ok, isFalse);

      // 2) Locker Room: Private Trainer & Ice Baths (+35 stamina clamped 100 + injury immunity)
      final container2 = ProviderContainer(
        overrides: [
          rosterProvider.overrideWith(
            (ref) => RosterNotifier.forTest(
              ref,
              RosterState(roster: [starA, starB, holdout], isLoading: false),
            ),
          ),
          gameProvider.overrideWith(
            (ref) => GameNotifier.forTest(
              ref,
              GameState(
                year: 1,
                week: 3,
                cash: 10000,
                isLoading: false,
                briefcasePlays: const [BackstagePlayType.privateTrainerIceBaths],
              ),
            ),
          ),
        ],
      );
      addTearDown(container2.dispose);

      final gn2 = container2.read(gameProvider.notifier);
      final badTargets = await gn2.activateBackstagePlay(
        BackstagePlayType.privateTrainerIceBaths,
        targetWrestlerIds: const [],
      );
      expect(badTargets.ok, isFalse);

      final iceResult = await gn2.activateBackstagePlay(
        BackstagePlayType.privateTrainerIceBaths,
        targetWrestlerIds: const [101, 102],
      );
      expect(iceResult.ok, isTrue);

      final roster2 = container2.read(rosterProvider).roster;
      expect(roster2.firstWhere((w) => w.id == 101).stamina, 85); // 50 + 35
      expect(roster2.firstWhere((w) => w.id == 102).stamina, 100); // 80 + 35 clamped to 100
      expect(container2.read(gameProvider).injuryImmuneWrestlerIds, containsAll([101, 102]));
      expect(container2.read(gameProvider).cash, 7500);
      expect(container2.read(gameProvider).pendingLedger.eventExpenses, 2500);
      expect(container2.read(gameProvider).briefcasePlays, isEmpty);

      // 3) Locker Room: Under-the-Table Envelope (ends holdout, morale 70, +8wk cooldown, same salary)
      final container3 = ProviderContainer(
        overrides: [
          rosterProvider.overrideWith(
            (ref) => RosterNotifier.forTest(
              ref,
              RosterState(roster: [starA, holdout], isLoading: false),
            ),
          ),
          gameProvider.overrideWith(
            (ref) => GameNotifier.forTest(
              ref,
              GameState(
                year: 1,
                week: 4,
                cash: 10000,
                isLoading: false,
                briefcasePlays: const [BackstagePlayType.underTheTableEnvelope],
              ),
            ),
          ),
        ],
      );
      addTearDown(container3.dispose);

      final gn3 = container3.read(gameProvider.notifier);
      // Reject non-holdout
      final notHolding = await gn3.activateBackstagePlay(
        BackstagePlayType.underTheTableEnvelope,
        targetWrestlerIds: const [101],
      );
      expect(notHolding.ok, isFalse);

      // Accept active holdout
      final envRes = await gn3.activateBackstagePlay(
        BackstagePlayType.underTheTableEnvelope,
        targetWrestlerIds: const [103],
      );
      expect(envRes.ok, isTrue);

      final updatedHoldout =
          container3.read(rosterProvider).roster.firstWhere((w) => w.id == 103);
      expect(updatedHoldout.isHoldingOut, isFalse);
      expect(updatedHoldout.morale, 70);
      expect(updatedHoldout.salary, 2200); // unchanged base salary
      expect(
        updatedHoldout.holdoutCooldownUntilWeek,
        GameState(year: 1, week: 4).absoluteWeek + 8,
      );
      expect(container3.read(gameProvider).cash, 7000);
      expect(container3.read(gameProvider).pendingLedger.eventExpenses, 3000);
    });
  });

  group('Wave 1 & 2 — Comic-Noir UI Widget Verification', () {
    testWidgets('PostShowRecapScreen renders Rating Breakdown & New Briefcase Play card on compact 600px viewport without overflow',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(420, 600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final a = _makeWrestler(id: 1, name: 'Ace Noir', pop: 80);
      final b = _makeWrestler(id: 2, name: 'Rex Havoc', pop: 78);
      final match = _makeMatch(participants: [a, b], rating: 4.5);

      final ledgerEntry = FinancialEntry()
        ..week = 4
        ..year = 1
        ..showRating = 4.0
        ..rivalRating = 3.6
        ..warResult = 'VICTORY'
        ..profit = 12500
        ..incomeTickets = 20000;

      final testState = GameState(
        year: 1,
        week: 5,
        cash: 90000,
        fans: 4200,
        isLoading: false,
        isFullGameUnlocked: true,
        ledger: [ledgerEntry],
        lastShowRawAverage: 4.35,
        lastShowPacingMod: 1.15,
        lastShowPacingNotes: const ['+15% Hot Opener'],
        lastShowProductionBonus: 0.2,
        lastShowWasBroadcastCapped: true,
        lastShowBroadcastCapValue: 4.0,
        lastShowFalloutBonusUsed: 0.40,
        lastShowBackstagePlayNote: 'Surprise Legend Cameo (+0.6★)',
        lastShowRivalCounterPlayNote: 'Countered Empire Leak',
        lastEarnedBriefcasePlay: BackstagePlayType.montrealScrewjob,
        lastEarnedBriefcaseReason: 'PPV SHOW BONUS DROP',
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            gameProvider.overrideWith((ref) => GameNotifier.forTest(ref, testState)),
            rosterProvider.overrideWith(
              (ref) => RosterNotifier.forTest(ref, RosterState(roster: [a, b], isLoading: false)),
            ),
          ],
          child: MaterialApp(
            home: PostShowRecapScreen(completedCard: [match]),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('RATING BREAKDOWN'), findsOneWidget);
      expect(find.text('RAW AVG'), findsOneWidget);
      expect(find.text('PACING'), findsOneWidget);
      expect(find.text('PROD BONUS'), findsOneWidget);
      expect(find.text('FALLOUT'), findsOneWidget);
      expect(find.text('BACKSTAGE'), findsOneWidget);
      expect(find.text('COUNTER-PLAY'), findsOneWidget);
      expect(find.text('Capped at 4.0★ — Upgrade Broadcast Tech'), findsOneWidget);

      // Scroll down inside the ListView to confirm New Briefcase Play card renders cleanly too
      await tester.scrollUntilVisible(
        find.text('NEW BRIEFCASE PLAY ACQUIRED'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('NEW BRIEFCASE PLAY ACQUIRED'), findsOneWidget);
      expect(find.text('THE MONTREAL SCREWJOB'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('RatingsWarScreen displays DIRT SHEET BREAKING NEWS banner on mobile and desktop layouts',
        (WidgetTester tester) async {
      final counterState = GameState(
        year: 1,
        week: 4,
        isLoading: false,
        activeRivalCounterPlay: BackstagePlayType.leakToDirtSheets,
        rivalCounterPlayHeadline: BackstagePlayCatalog.rivalCounterPlayHeadline(
          BackstagePlayType.leakToDirtSheets,
        ),
      );

      // Mobile viewport
      tester.view.physicalSize = const Size(420, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            gameProvider.overrideWith((ref) => GameNotifier.forTest(ref, counterState)),
          ],
          child: const MaterialApp(home: RatingsWarScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('DIRT SHEET BREAKING NEWS'), findsOneWidget);
      expect(find.textContaining('EMPIRE LEAKS SCW FINISHES'), findsOneWidget);

      // Desktop viewport
      tester.view.physicalSize = const Size(1280, 800);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            gameProvider.overrideWith((ref) => GameNotifier.forTest(ref, counterState)),
          ],
          child: const MaterialApp(home: RatingsWarScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('DIRT SHEET BREAKING NEWS'), findsOneWidget);
      expect(find.textContaining('EMPIRE LEAKS SCW FINISHES'), findsOneWidget);
    });
  });
}
