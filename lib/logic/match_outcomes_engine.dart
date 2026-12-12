import 'dart:math';
import '../data/models/wrestler.dart';

enum FinishStyle {
  clean,
  dustyCheap,
  interference,
  squash,
  callItInTheRing,
}

class MatchOutcome {
  final String id;
  final FinishStyle style;
  final String title;
  final String finishLabel;
  final double ratingDelta;
  final int winnerPopDelta;
  final int loserPopDelta;
  final int rivalryHeatDelta;
  final int extraStaminaDrain;
  final bool isDraw;
  final bool flipsWinner;
  final String Function(String winner, String loser, String finisher) commentary;

  const MatchOutcome({
    required this.id,
    required this.style,
    required this.title,
    required this.finishLabel,
    this.ratingDelta = 0.0,
    this.winnerPopDelta = 0,
    this.loserPopDelta = 0,
    this.rivalryHeatDelta = 15,
    this.extraStaminaDrain = 0,
    this.isDraw = false,
    this.flipsWinner = false,
    required this.commentary,
  });
}

class ChaosRollEvent {
  final String title;
  final double ratingDelta;
  final int heatDelta;
  final int winnerPopDelta;
  final int loserPopDelta;
  final int extraStaminaDrain;
  final double injuryScareChance;
  final int moraleDelta;
  final String commentaryLine;
  final String speaker;

  const ChaosRollEvent({
    required this.title,
    this.ratingDelta = 0.0,
    this.heatDelta = 0,
    this.winnerPopDelta = 0,
    this.loserPopDelta = 0,
    this.extraStaminaDrain = 0,
    this.injuryScareChance = 0.0,
    this.moraleDelta = 0,
    required this.commentaryLine,
    this.speaker = "VIC",
  });
}

/// Phase 3 Match Outcomes Engine:
/// 30 distinct, flavor-rich match outcomes across 5 Finish Styles + 18% Chaos Roll curveballs.
class MatchOutcomesEngine {
  static String finishStyleLabel(FinishStyle style) {
    switch (style) {
      case FinishStyle.clean:
        return "CLEAN FINISH";
      case FinishStyle.dustyCheap:
        return "DUSTY / CHEAP";
      case FinishStyle.interference:
        return "INTERFERENCE";
      case FinishStyle.squash:
        return "SQUASH";
      case FinishStyle.callItInTheRing:
        return "OPEN / CALL IT IN THE RING";
    }
  }

  static String finishStyleSubtitle(FinishStyle style) {
    switch (style) {
      case FinishStyle.clean:
        return "Decisive pins, flash upsets & tap-outs (+Rating).";
      case FinishStyle.dustyCheap:
        return "Ref bumps, foreign objects & Dusty finishes (++Heat).";
      case FinishStyle.interference:
        return "Surprise run-ins, betrayals & stable ambushes (+++Heat).";
      case FinishStyle.squash:
        return "Dominant showcase win (saves stamina, boosts winner).";
      case FinishStyle.callItInTheRing:
        return "Unpredictable epics, draws, double count-outs & botches.";
    }
  }

  /// Complete pool of 30 distinct match outcomes (6 per FinishStyle).
  static final List<MatchOutcome> allOutcomes = [
    // =========================================================================
    // 1. CLEAN FINISHES (6)
    // =========================================================================
    MatchOutcome(
      id: "clean_finisher",
      style: FinishStyle.clean,
      title: "Clean Finisher Pinfall",
      finishLabel: "Clean Finisher Pinfall",
      ratingDelta: 0.25,
      winnerPopDelta: 1,
      loserPopDelta: 0,
      rivalryHeatDelta: 15,
      commentary: (w, l, fin) =>
          "$w plants $l dead center with the $fin! ONE! TWO! THREE! Clean as a whistle!",
    ),
    MatchOutcome(
      id: "flash_rollup_upset",
      style: FinishStyle.clean,
      title: "Flash Roll-Up Upset",
      finishLabel: "Flash Roll-Up Upset",
      ratingDelta: 0.15,
      winnerPopDelta: 2,
      loserPopDelta: 0,
      rivalryHeatDelta: 25,
      flipsWinner: true,
      commentary: (w, l, fin) =>
          "OUT OF NOWHERE! $w hooks the inside cradle on $l—ONE! TWO! THREE! Huge flash upset!",
    ),
    MatchOutcome(
      id: "submission_upset",
      style: FinishStyle.clean,
      title: "Submission Tap-Out Upset",
      finishLabel: "Submission Upset",
      ratingDelta: 0.30,
      winnerPopDelta: 2,
      loserPopDelta: -1,
      rivalryHeatDelta: 20,
      extraStaminaDrain: 5,
      commentary: (w, l, fin) =>
          "$w wrenches the hold in deep! $l has nowhere to go—THEY TAP OUT!",
    ),
    MatchOutcome(
      id: "top_rope_showstopper",
      style: FinishStyle.clean,
      title: "Top-Rope Showstopper",
      finishLabel: "Top-Rope Finisher",
      ratingDelta: 0.35,
      winnerPopDelta: 1,
      loserPopDelta: 0,
      rivalryHeatDelta: 15,
      extraStaminaDrain: 6,
      commentary: (w, l, fin) =>
          "FROM THE HEAVENS! $w crashes onto $l off the top turnbuckle! The building just exploded!",
    ),
    MatchOutcome(
      id: "exhausting_counter_pin",
      style: FinishStyle.clean,
      title: "Counter-into-Counter Epic Pin",
      finishLabel: "Counter Sequence Pinfall",
      ratingDelta: 0.40,
      winnerPopDelta: 1,
      loserPopDelta: 1,
      rivalryHeatDelta: 20,
      extraStaminaDrain: 8,
      commentary: (w, l, fin) =>
          "Counter! Reversal! Counter again! $w traps $l's shoulders down for three in an instant classic!",
    ),
    MatchOutcome(
      id: "passing_the_torch",
      style: FinishStyle.clean,
      title: "Passing The Torch Clean Win",
      finishLabel: "Clean Pinfall (Torch Passed)",
      ratingDelta: 0.30,
      winnerPopDelta: 2,
      loserPopDelta: 0,
      rivalryHeatDelta: 10,
      commentary: (w, l, fin) =>
          "$w delivers the $fin and pins $l clean! After the bell, $l nods in respect—a new star is made!",
    ),

    // =========================================================================
    // 2. DUSTY / CHEAP FINISHES (6)
    // =========================================================================
    MatchOutcome(
      id: "ref_bump_foreign_object",
      style: FinishStyle.dustyCheap,
      title: "Ref Bump + Foreign Object",
      finishLabel: "Foreign Object KO",
      ratingDelta: -0.20,
      winnerPopDelta: 0,
      loserPopDelta: 0,
      rivalryHeatDelta: 35,
      commentary: (w, l, fin) =>
          "The ref is down! $w slips brass knuckles out of their boot and blasts $l right between the eyes!",
    ),
    MatchOutcome(
      id: "dusty_finish_reversed",
      style: FinishStyle.dustyCheap,
      title: "Dusty Finish Reversed",
      finishLabel: "Dusty Finish (DQ Reversal)",
      ratingDelta: -0.25,
      winnerPopDelta: 0,
      loserPopDelta: 1,
      rivalryHeatDelta: 40,
      flipsWinner: true,
      commentary: (w, l, fin) =>
          "WAIT A MINUTE! A second referee runs down and reverses the decision! Total riot in the stands!",
    ),
    MatchOutcome(
      id: "feet_on_ropes",
      style: FinishStyle.dustyCheap,
      title: "Feet on the Ropes Leverage Pin",
      finishLabel: "Leverage Pin (Ropes)",
      ratingDelta: -0.10,
      winnerPopDelta: 0,
      loserPopDelta: 0,
      rivalryHeatDelta: 28,
      commentary: (w, l, fin) =>
          "LOOK AT THE BOOTS! $w had both feet propped on the middle rope and the referee never saw it!",
    ),
    MatchOutcome(
      id: "low_blow_rollup",
      style: FinishStyle.dustyCheap,
      title: "Low Blow Behind Ref's Back",
      finishLabel: "Low Blow Steal",
      ratingDelta: -0.15,
      winnerPopDelta: 0,
      loserPopDelta: 0,
      rivalryHeatDelta: 32,
      commentary: (w, l, fin) =>
          "OH COME ON! While the official checks the corner, $w nails $l with a blatant low blow and steals the pin!",
    ),
    MatchOutcome(
      id: "handful_of_tights",
      style: FinishStyle.dustyCheap,
      title: "Handful of Tights Schoolboy",
      finishLabel: "Tights-Pulled Pinfall",
      ratingDelta: -0.05,
      winnerPopDelta: 1,
      loserPopDelta: 0,
      rivalryHeatDelta: 25,
      commentary: (w, l, fin) =>
          "$w grabs a fistful of $l's tights for extra leverage! Highway robbery right in front of the cameras!",
    ),
    MatchOutcome(
      id: "exposed_turnbuckle",
      style: FinishStyle.dustyCheap,
      title: "Exposed Turnbuckle Smash",
      finishLabel: "Exposed Steel Pinfall",
      ratingDelta: -0.10,
      winnerPopDelta: 0,
      loserPopDelta: 0,
      rivalryHeatDelta: 30,
      extraStaminaDrain: 4,
      commentary: (w, l, fin) =>
          "The pad was untied! $w whips $l face-first into the bare steel turnbuckle and hooks the leg!",
    ),

    // =========================================================================
    // 3. INTERFERENCE FINISHES (6)
    // =========================================================================
    MatchOutcome(
      id: "surprise_run_in",
      style: FinishStyle.interference,
      title: "Surprise Run-In Distraction",
      finishLabel: "Surprise Run-In",
      ratingDelta: -0.10,
      winnerPopDelta: 0,
      loserPopDelta: 0,
      rivalryHeatDelta: 35,
      commentary: (w, l, fin) =>
          "WHO IS THAT JUMPING THE BARRICADE?! $l turns around and walks straight into $w's $fin!",
    ),
    MatchOutcome(
      id: "manager_betrayal",
      style: FinishStyle.interference,
      title: "Manager Betrayal",
      finishLabel: "Manager Betrayal",
      ratingDelta: 0.15,
      winnerPopDelta: 1,
      loserPopDelta: 1,
      rivalryHeatDelta: 45,
      commentary: (w, l, fin) =>
          "BETRAYAL! $l's own cornerman just blasted them with a steel chair and handed the win to $w!",
    ),
    MatchOutcome(
      id: "stable_ambush",
      style: FinishStyle.interference,
      title: "Locker-Room Stable Ambush",
      finishLabel: "Stable Ambush",
      ratingDelta: -0.15,
      winnerPopDelta: 0,
      loserPopDelta: 0,
      rivalryHeatDelta: 38,
      extraStaminaDrain: 6,
      commentary: (w, l, fin) =>
          "It's a three-on-one mugging! $w's allies swarm the ring while the ref is distracted!",
    ),
    MatchOutcome(
      id: "title_belt_shot",
      style: FinishStyle.interference,
      title: "Ringside Title Belt Shot",
      finishLabel: "Belt Shot Interference",
      ratingDelta: -0.10,
      winnerPopDelta: 0,
      loserPopDelta: 0,
      rivalryHeatDelta: 35,
      commentary: (w, l, fin) =>
          "TEN POUNDS OF GOLD TO THE SKULL! A ringside rival slides the title belt in and $w capitalizes!",
    ),
    MatchOutcome(
      id: "lights_out_attacker",
      style: FinishStyle.interference,
      title: "Lights-Out Mystery Attacker",
      finishLabel: "Blackout Ambush",
      ratingDelta: 0.10,
      winnerPopDelta: 1,
      loserPopDelta: 0,
      rivalryHeatDelta: 40,
      commentary: (w, l, fin) =>
          "THE ARENA LIGHTS JUST WENT DEAD! When they flicker back on, $l is laid out cold and $w covers!",
    ),
    MatchOutcome(
      id: "ringside_brawl_spillover",
      style: FinishStyle.interference,
      title: "Ringside Brawl Spillover",
      finishLabel: "Chaos Interference",
      ratingDelta: -0.05,
      winnerPopDelta: 0,
      loserPopDelta: 0,
      rivalryHeatDelta: 30,
      commentary: (w, l, fin) =>
          "Two feuding stars spill out from backstage right onto the apron, costing $l the match!",
    ),

    // =========================================================================
    // 4. SQUASH FINISHES (6)
    // =========================================================================
    MatchOutcome(
      id: "sixty_second_squash",
      style: FinishStyle.squash,
      title: "60-Second Dominant Squash",
      finishLabel: "Dominant Squash",
      ratingDelta: -0.25,
      winnerPopDelta: 2,
      loserPopDelta: -2,
      rivalryHeatDelta: 10,
      extraStaminaDrain: -6,
      commentary: (w, l, fin) =>
          "Blink and you missed it! $w obliterates $l with the $fin in under a minute!",
    ),
    MatchOutcome(
      id: "powerbomb_symphony",
      style: FinishStyle.squash,
      title: "Powerbomb Symphony Stoppage",
      finishLabel: "Powerbomb Stoppage",
      ratingDelta: -0.10,
      winnerPopDelta: 2,
      loserPopDelta: -1,
      rivalryHeatDelta: 18,
      extraStaminaDrain: -4,
      commentary: (w, l, fin) =>
          "ONE! TWO! THREE CONSECUTIVE POWERBOMBS! $w puts a single boot on $l's chest for the three-count!",
    ),
    MatchOutcome(
      id: "referee_tko_mercy",
      style: FinishStyle.squash,
      title: "Referee TKO Mercy Stoppage",
      finishLabel: "Referee Stoppage (TKO)",
      ratingDelta: 0.05,
      winnerPopDelta: 2,
      loserPopDelta: -1,
      rivalryHeatDelta: 22,
      extraStaminaDrain: -3,
      commentary: (w, l, fin) =>
          "RING THE BELL! The referee waves it off—$l can no longer intelligently defend themselves against $w!",
    ),
    MatchOutcome(
      id: "submission_ragdoll",
      style: FinishStyle.squash,
      title: "Submission Ragdoll Tap",
      finishLabel: "Dominant Submission",
      ratingDelta: -0.05,
      winnerPopDelta: 2,
      loserPopDelta: -2,
      rivalryHeatDelta: 15,
      extraStaminaDrain: -5,
      commentary: (w, l, fin) =>
          "$w folds $l like a lawn chair in seconds! Instant frantic tap-out!",
    ),
    MatchOutcome(
      id: "one_hit_ko_lariat",
      style: FinishStyle.squash,
      title: "One-Hit Knockout Lariat",
      finishLabel: "Flash Knockout",
      ratingDelta: 0.0,
      winnerPopDelta: 2,
      loserPopDelta: -1,
      rivalryHeatDelta: 16,
      extraStaminaDrain: -6,
      commentary: (w, l, fin) =>
          "GOOD NIGHT! One thunderous strike from $w folds $l inside out—lights out immediately!",
    ),
    MatchOutcome(
      id: "ring_annihilation",
      style: FinishStyle.squash,
      title: "Complete Ring Annihilation",
      finishLabel: "Total Annihilation",
      ratingDelta: -0.15,
      winnerPopDelta: 2,
      loserPopDelta: -2,
      rivalryHeatDelta: 20,
      extraStaminaDrain: -5,
      commentary: (w, l, fin) =>
          "This isn't a match, it's a demolition! $w sends a terrifying message to the entire locker room!",
    ),

    // =========================================================================
    // 5. OPEN / CALL IT IN THE RING (6)
    // =========================================================================
    MatchOutcome(
      id: "time_limit_draw",
      style: FinishStyle.callItInTheRing,
      title: "Time-Limit Draw (Broadway)",
      finishLabel: "Time-Limit Draw",
      ratingDelta: 0.35,
      winnerPopDelta: 1,
      loserPopDelta: 1,
      rivalryHeatDelta: 30,
      extraStaminaDrain: 10,
      isDraw: true,
      commentary: (w, l, fin) =>
          "TIME LIMIT EXPIRED! Both competitors collapse in exhaustion as the crowd chants 'FIVE MORE MINUTES!'",
    ),
    MatchOutcome(
      id: "double_countout",
      style: FinishStyle.callItInTheRing,
      title: "Double Count-Out Brawl",
      finishLabel: "Double Count-Out",
      ratingDelta: -0.10,
      winnerPopDelta: 0,
      loserPopDelta: 0,
      rivalryHeatDelta: 35,
      extraStaminaDrain: 6,
      isDraw: true,
      commentary: (w, l, fin) =>
          "NINE... TEN! They don't even care about the count—they're brawling straight through the crowd!",
    ),
    MatchOutcome(
      id: "double_dq_chaos",
      style: FinishStyle.callItInTheRing,
      title: "Double Disqualification Chaos",
      finishLabel: "Double DQ",
      ratingDelta: -0.20,
      winnerPopDelta: 0,
      loserPopDelta: 0,
      rivalryHeatDelta: 35,
      extraStaminaDrain: 5,
      isDraw: true,
      commentary: (w, l, fin) =>
          "Chairs flying everywhere! The referee throws this one out as security floods the squared circle!",
    ),
    MatchOutcome(
      id: "botched_finisher_improv",
      style: FinishStyle.callItInTheRing,
      title: "Botched Finisher Improvised Pin",
      finishLabel: "Improvised Pinfall",
      ratingDelta: -0.35,
      winnerPopDelta: 0,
      loserPopDelta: 0,
      rivalryHeatDelta: 12,
      commentary: (w, l, fin) =>
          "Oof! Slip on the ropes during the $fin—$w scrambles to improvise a ragged pin to salvage the finish!",
    ),
    MatchOutcome(
      id: "small_package_upset",
      style: FinishStyle.callItInTheRing,
      title: "Sudden Small-Package Upset",
      finishLabel: "Small Package Upset",
      ratingDelta: 0.20,
      winnerPopDelta: 2,
      loserPopDelta: 0,
      rivalryHeatDelta: 25,
      flipsWinner: true,
      commentary: (w, l, fin) =>
          "SMALL PACKAGE OUT OF NOWHERE! $w catches $l completely off guard for a shocking three-count!",
    ),
    MatchOutcome(
      id: "double_down_ten_count",
      style: FinishStyle.callItInTheRing,
      title: "Double-Down Ten-Count Draw",
      finishLabel: "Double KO Draw",
      ratingDelta: 0.25,
      winnerPopDelta: 1,
      loserPopDelta: 1,
      rivalryHeatDelta: 30,
      extraStaminaDrain: 10,
      isDraw: true,
      commentary: (w, l, fin) =>
          "SIMULTANEOUS COLLISION! Neither competitor can beat the referee's ten-count—standing ovation!",
    ),
  ];

  static MatchOutcome pickOutcome(FinishStyle style, Random rng) {
    final matching = allOutcomes.where((o) => o.style == style).toList();
    return matching[rng.nextInt(matching.length)];
  }

  /// 18% Chaos Roll per match (within requested 15–20% range).
  /// Returns null on normal matches (~82%), or an unplanned ChaosRollEvent (~18%).
  static ChaosRollEvent? rollChaosEvent(Wrestler a, Wrestler b, Random rng) {
    if (rng.nextDouble() >= 0.18) return null;

    final int roll = rng.nextInt(6);
    switch (roll) {
      case 0:
        return ChaosRollEvent(
          title: "UNEXPECTED 5-STAR CHEMISTRY SPIKE",
          ratingDelta: 0.75,
          heatDelta: 20,
          winnerPopDelta: 2,
          loserPopDelta: 2,
          commentaryLine:
              "CHAOS ROLL: Magic in a bottle! ${a.name} and ${b.name} just clicked on another level—the arena is chanting 'THIS IS AWESOME!'",
          speaker: "VIC",
        );
      case 1:
        return ChaosRollEvent(
          title: "BOTCHED SPOT / INJURY SCARE",
          ratingDelta: -0.40,
          extraStaminaDrain: 14,
          injuryScareChance: 0.35,
          commentaryLine:
              "CHAOS ROLL: Nasty landing on the apron! The trainer is checking ${b.name} at ringside as the match scrambles to finish!",
          speaker: "CYRUS",
        );
      case 2:
        return ChaosRollEvent(
          title: "WRESTLER GOES OFF-SCRIPT (SHOOT)",
          ratingDelta: 0.30,
          heatDelta: 28,
          moraleDelta: -6,
          commentaryLine:
              "CHAOS ROLL: Wait—those strikes are stiff for real! ${a.name} just went completely off-script and the fans are glued to it!",
          speaker: "CYRUS",
        );
      case 3:
        final bool hotStars = (a.pop + b.pop) >= 130;
        return ChaosRollEvent(
          title: hotStars ? "ELECTRIC CROWD TAKEOVER" : "CROWD HIJACK",
          ratingDelta: hotStars ? 0.45 : -0.50,
          heatDelta: hotStars ? 15 : -5,
          commentaryLine: hotStars
              ? "CHAOS ROLL: The entire arena just rose to its feet singing along—unbelievable live energy!"
              : "CHAOS ROLL: Uh oh, section 104 is hijacking the match with beach balls and ironic chants!",
          speaker: "VIC",
        );
      case 4:
        final bool skilledImprov = a.style == WrestlingStyle.technician ||
            b.style == WrestlingStyle.technician ||
            a.style == WrestlingStyle.entertainer ||
            b.style == WrestlingStyle.entertainer;
        return ChaosRollEvent(
          title: "RING ROPE MALFUNCTION",
          ratingDelta: skilledImprov ? 0.25 : -0.30,
          commentaryLine: skilledImprov
              ? "CHAOS ROLL: The middle rope snapped! Pure pros—they improvised around it seamlessly and won the crowd over!"
              : "CHAOS ROLL: A turnbuckle buckle gave way mid-match, throwing off the pacing badly!",
          speaker: "VIC",
        );
      case 5:
      default:
        return ChaosRollEvent(
          title: "VIRAL BREAKOUT PERFORMANCE",
          ratingDelta: 0.40,
          winnerPopDelta: 3,
          heatDelta: 15,
          commentaryLine:
              "CHAOS ROLL: That wild sequence is ALREADY trending #1 worldwide! Massive star-making breakout moment!",
          speaker: "CYRUS",
        );
    }
  }
}
