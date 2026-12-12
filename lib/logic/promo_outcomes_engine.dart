import 'dart:math';

enum PromoSegmentType {
  inRingCallOut,
  backstageAmbush,
  hypeVideoContract,
  openChallenge,
  heelFaceTurn,
}

class PromoOutcome {
  final String id;
  final PromoSegmentType type;
  final String title;
  final double ratingDelta;
  final int speakerPopDelta;
  final int rivalPopDelta;
  final int heatDelta;
  final bool flipsAlignment;
  final String Function(String speaker, String target) commentary;

  const PromoOutcome({
    required this.id,
    required this.type,
    required this.title,
    this.ratingDelta = 0.0,
    this.speakerPopDelta = 0,
    this.rivalPopDelta = 0,
    this.heatDelta = 15,
    this.flipsAlignment = false,
    required this.commentary,
  });
}

/// Phase 3 Promo Engine:
/// 5 distinct Promo Segment Types backed by 26 randomized flavor-rich outcomes.
class PromoOutcomesEngine {
  static String segmentLabel(PromoSegmentType type) {
    switch (type) {
      case PromoSegmentType.inRingCallOut:
        return "IN-RING CALL-OUT";
      case PromoSegmentType.backstageAmbush:
        return "BACKSTAGE AMBUSH";
      case PromoSegmentType.hypeVideoContract:
        return "HYPE VIDEO / CONTRACT SIGNING";
      case PromoSegmentType.openChallenge:
        return "OPEN CHALLENGE";
      case PromoSegmentType.heelFaceTurn:
        return "HEEL / FACE TURN";
    }
  }

  static String segmentSubtitle(PromoSegmentType type) {
    switch (type) {
      case PromoSegmentType.inRingCallOut:
        return "Live mic showdown in center ring (+Mic / +Heat).";
      case PromoSegmentType.backstageAmbush:
        return "Parking lot or locker-room attack (+++Feud Heat).";
      case PromoSegmentType.hypeVideoContract:
        return "Signature production package & table-flip tension.";
      case PromoSegmentType.openChallenge:
        return "Calls out the locker room to test their mettle (+Pop).";
      case PromoSegmentType.heelFaceTurn:
        return "Character swerve that flips alignment & shocks fans!";
    }
  }

  /// 26 distinct promo outcomes across all 5 promo types.
  static final List<PromoOutcome> allOutcomes = [
    // =========================================================================
    // 1. IN-RING CALL-OUT (6)
    // =========================================================================
    PromoOutcome(
      id: "viral_pipebomb",
      type: PromoSegmentType.inRingCallOut,
      title: "Viral Off-Script Pipebomb",
      ratingDelta: 0.70,
      speakerPopDelta: 3,
      heatDelta: 30,
      commentary: (s, t) =>
          "$s sits cross-legged on the stage and drops an all-time off-script pipebomb on $t! Social media is melting down!",
    ),
    PromoOutcome(
      id: "mic_failure_improv",
      type: PromoSegmentType.inRingCallOut,
      title: "Mic Failure Improvisation",
      ratingDelta: 0.35,
      speakerPopDelta: 2,
      heatDelta: 15,
      commentary: (s, t) =>
          "The microphone cut out! $s tosses it away and shouts raw at $t so loud the balcony erupts!",
    ),
    PromoOutcome(
      id: "crowd_what_rejection",
      type: PromoSegmentType.inRingCallOut,
      title: "Crowd Rejection ('WHAT?!' Chants)",
      ratingDelta: -0.55,
      speakerPopDelta: -1,
      heatDelta: 5,
      commentary: (s, t) =>
          "Brutal! The crowd hijacks $s's promo with relentless 'WHAT?!' chants—totally lost the room.",
    ),
    PromoOutcome(
      id: "titantron_hijack",
      type: PromoSegmentType.inRingCallOut,
      title: "Rival Titantron Hijack",
      ratingDelta: 0.40,
      speakerPopDelta: 1,
      rivalPopDelta: 2,
      heatDelta: 32,
      commentary: (s, t) =>
          "STATIC ON THE JUMBOTRON! $t hijacks the broadcast feed mid-sentence and mocks $s from the rafters!",
    ),
    PromoOutcome(
      id: "catchphrase_merch_boom",
      type: PromoSegmentType.inRingCallOut,
      title: "Instant Merch Catchphrase Born",
      ratingDelta: 0.45,
      speakerPopDelta: 2,
      heatDelta: 18,
      commentary: (s, t) =>
          "Print the T-shirts tonight! $s just coined a one-liner at $t's expense and the whole arena is chanting it!",
    ),
    PromoOutcome(
      id: "nose_to_nose_staredown",
      type: PromoSegmentType.inRingCallOut,
      title: "Electric Nose-to-Nose Staredown",
      ratingDelta: 0.30,
      speakerPopDelta: 1,
      rivalPopDelta: 1,
      heatDelta: 26,
      commentary: (s, t) =>
          "No words needed—$s and $t stand nose-to-nose while the crowd goes nuclear!",
    ),

    // =========================================================================
    // 2. BACKSTAGE AMBUSH (5)
    // =========================================================================
    PromoOutcome(
      id: "catering_table_crash",
      type: PromoSegmentType.backstageAmbush,
      title: "Catering Table Smash",
      ratingDelta: 0.35,
      speakerPopDelta: 1,
      heatDelta: 35,
      commentary: (s, t) =>
          "CHAOS IN THE BACK! $s blindsides $t straight through the backstage catering table!",
    ),
    PromoOutcome(
      id: "parking_lot_brawl",
      type: PromoSegmentType.backstageAmbush,
      title: "Parking Lot Windshield Ambush",
      ratingDelta: 0.50,
      speakerPopDelta: 1,
      rivalPopDelta: 1,
      heatDelta: 42,
      commentary: (s, t) =>
          "CAMERAS CATCH IT LIVE! $s slams $t onto a rental car hood in the parking lot—security can't pull them apart!",
    ),
    PromoOutcome(
      id: "interview_jump",
      type: PromoSegmentType.backstageAmbush,
      title: "Live Interview Hijack",
      ratingDelta: 0.25,
      heatDelta: 28,
      commentary: (s, t) =>
          "$t wasn't even finished answering the reporter's question before $s came flying in from off-camera!",
    ),
    PromoOutcome(
      id: "security_pull_apart",
      type: PromoSegmentType.backstageAmbush,
      title: "Ten-Guard Pull-Apart Brawl",
      ratingDelta: 0.40,
      speakerPopDelta: 1,
      rivalPopDelta: 1,
      heatDelta: 36,
      commentary: (s, t) =>
          "Half the locker room spills into the hallway trying to separate $s and $t! Absolute powder keg!",
    ),
    PromoOutcome(
      id: "ambush_backfires",
      type: PromoSegmentType.backstageAmbush,
      title: "Ambush Reversed!",
      ratingDelta: 0.20,
      rivalPopDelta: 2,
      heatDelta: 30,
      commentary: (s, t) =>
          "$t saw it coming in the mirror! They sidestep $s's ambush and send them crashing into a road case!",
    ),

    // =========================================================================
    // 3. HYPE VIDEO / CONTRACT SIGNING (5)
    // =========================================================================
    PromoOutcome(
      id: "table_flip_signing",
      type: PromoSegmentType.hypeVideoContract,
      title: "Classic Contract Table Flip",
      ratingDelta: 0.45,
      speakerPopDelta: 1,
      rivalPopDelta: 1,
      heatDelta: 35,
      commentary: (s, t) =>
          "The ink is barely dry! $s signs the dotted line and flips the mahogany table straight onto $t!",
    ),
    PromoOutcome(
      id: "cinematic_noir_vignette",
      type: PromoSegmentType.hypeVideoContract,
      title: "Award-Worthy Noir Video Package",
      ratingDelta: 0.55,
      speakerPopDelta: 2,
      rivalPopDelta: 1,
      heatDelta: 28,
      commentary: (s, t) =>
          "Chills! That gritty black-and-white hype package made $s vs $t feel like a heavyweight prizefight!",
    ),
    PromoOutcome(
      id: "pen_stab_contract_chaos",
      type: PromoSegmentType.hypeVideoContract,
      title: "Signed In Blood Stipulation",
      ratingDelta: 0.40,
      heatDelta: 38,
      commentary: (s, t) =>
          "$s rips up the standard clause and demands a no-holds-barred war with $t!",
    ),
    PromoOutcome(
      id: "production_glitches",
      type: PromoSegmentType.hypeVideoContract,
      title: "Botched Video Cue Recovery",
      ratingDelta: -0.30,
      heatDelta: 10,
      commentary: (s, t) =>
          "The truck rolled the wrong graphic on the screen! Awkward silence before $s finally recovers on the mic.",
    ),
    PromoOutcome(
      id: "staredown_through_table",
      type: PromoSegmentType.hypeVideoContract,
      title: "Powerbomb Through Contract Table",
      ratingDelta: 0.50,
      speakerPopDelta: 2,
      heatDelta: 40,
      commentary: (s, t) =>
          "TIMBER!! $s drives $t straight through the contract signing table—splinters everywhere!",
    ),

    // =========================================================================
    // 4. OPEN CHALLENGE (5)
    // =========================================================================
    PromoOutcome(
      id: "crowd_roars_fighting_champ",
      type: PromoSegmentType.openChallenge,
      title: "Fighting Spirit Ovation",
      ratingDelta: 0.45,
      speakerPopDelta: 2,
      heatDelta: 20,
      commentary: (s, t) =>
          "$s throws down an open challenge to ANYBODY in the back—and $t storms out to answer the call!",
    ),
    PromoOutcome(
      id: "cocky_baited_refusal",
      type: PromoSegmentType.openChallenge,
      title: "Cocky Bait-and-Switch",
      ratingDelta: 0.25,
      heatDelta: 30,
      commentary: (s, t) =>
          "Nuclear heat! $s issues an open challenge, waits for $t to run down, then rolls out laughing!",
    ),
    PromoOutcome(
      id: "surprise_underdog_stepup",
      type: PromoSegmentType.openChallenge,
      title: "Underdog Steals the Spotlight",
      ratingDelta: 0.40,
      rivalPopDelta: 3,
      heatDelta: 24,
      commentary: (s, t) =>
          "The fans erupt as $t marches down to stare down $s—instant star-making confrontation!",
    ),
    PromoOutcome(
      id: "cold_open_challenge",
      type: PromoSegmentType.openChallenge,
      title: "Lukewarm Challenge Response",
      ratingDelta: -0.25,
      heatDelta: 10,
      commentary: (s, t) =>
          "The open challenge dragged on a bit too long before $t finally made their entrance.",
    ),
    PromoOutcome(
      id: "instant_brawl_challenge",
      type: PromoSegmentType.openChallenge,
      title: "Challenge Turns Into Instant Brawl",
      ratingDelta: 0.35,
      speakerPopDelta: 1,
      rivalPopDelta: 1,
      heatDelta: 32,
      commentary: (s, t) =>
          "$t didn't even grab a microphone—they sprinted straight into the ring and swung on $s!",
    ),

    // =========================================================================
    // 5. HEEL / FACE TURN (5)
    // =========================================================================
    PromoOutcome(
      id: "shocking_betrayal_turn",
      type: PromoSegmentType.heelFaceTurn,
      title: "Shocking Steel-Chair Swerve Turn",
      ratingDelta: 0.65,
      speakerPopDelta: 3,
      rivalPopDelta: 1,
      heatDelta: 45,
      flipsAlignment: true,
      commentary: (s, t) =>
          "NO! NOT LIKE THIS! $s just turned their back on everything they stood for and floored $t! The fans are stunned!",
    ),
    PromoOutcome(
      id: "redemption_save_turn",
      type: PromoSegmentType.heelFaceTurn,
      title: "Heroic Redemption Turn",
      ratingDelta: 0.55,
      speakerPopDelta: 2,
      heatDelta: 30,
      flipsAlignment: true,
      commentary: (s, t) =>
          "THE ROOF JUST BLEW OFF! $s makes an emotional alignment shift and confronts $t to thunderous cheers!",
    ),
    PromoOutcome(
      id: "scathing_fan_betrayal",
      type: PromoSegmentType.heelFaceTurn,
      title: "Scathing 'You People' Turn",
      ratingDelta: 0.40,
      speakerPopDelta: 2,
      heatDelta: 32,
      flipsAlignment: true,
      commentary: (s, t) =>
          "$s blames the fans for turning on them, embraces a brand-new persona, and puts $t on notice!",
    ),
    PromoOutcome(
      id: "flat_swerve_turn",
      type: PromoSegmentType.heelFaceTurn,
      title: "Confusing Swerve Turn",
      ratingDelta: -0.30,
      heatDelta: 15,
      flipsAlignment: true,
      commentary: (s, t) =>
          "The alignment switch caught fans off guard—not everyone bought the motivation, though $t looks furious!",
    ),
    PromoOutcome(
      id: "handshake_double_cross",
      type: PromoSegmentType.heelFaceTurn,
      title: "Handshake Double-Cross",
      ratingDelta: 0.50,
      speakerPopDelta: 2,
      rivalPopDelta: 1,
      heatDelta: 40,
      flipsAlignment: true,
      commentary: (s, t) =>
          "They shook hands... AND THEN $s PULLED $t RIGHT INTO A FINISHER! Classic pro-wrestling double-cross!",
    ),
  ];

  static PromoOutcome pickOutcome(PromoSegmentType type, Random rng) {
    final matching = allOutcomes.where((o) => o.type == type).toList();
    return matching[rng.nextInt(matching.length)];
  }
}
