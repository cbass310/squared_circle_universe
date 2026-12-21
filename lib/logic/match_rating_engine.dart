import 'dart:math';
import '../data/models/wrestler.dart';
import '../data/models/rivalry.dart';
import '../data/models/match.dart';

class StyleChemistryResult {
  final double multiplier;
  final String label;
  final String description;
  final int uiScore;

  const StyleChemistryResult({
    required this.multiplier,
    required this.label,
    required this.description,
    required this.uiScore,
  });
}

class MatchRatingEngine {
  /// Maps all v1.0 & v1.1 WrestlingStyle values onto the 7 canonical fighting styles:
  /// Powerhouse, High-Flyer, Technical, Brawler, Strong Style, Submission, Showman.
  static String canonicalStyle(WrestlingStyle style) {
    switch (style) {
      case WrestlingStyle.powerhouse:
      case WrestlingStyle.giant:
        return "Powerhouse";
      case WrestlingStyle.highFlyer:
      case WrestlingStyle.luchador:
        return "HighFlyer";
      case WrestlingStyle.technician:
        return "Technical";
      case WrestlingStyle.brawler:
      case WrestlingStyle.hardcore:
        return "Brawler";
      case WrestlingStyle.strongStyle:
        return "StrongStyle";
      case WrestlingStyle.submissionSpecialist:
        return "Submission";
      case WrestlingStyle.entertainer:
        return "Showman";
    }
  }

  /// Evaluates the full 7x7 Style-Clash Chemistry Matrix.
  /// Used by both MatchRatingEngine AND BookingScreen's live Chemistry Meter!
  static StyleChemistryResult evaluateStyleChemistry(
      WrestlingStyle s1, WrestlingStyle s2) {
    final String a1 = canonicalStyle(s1);
    final String a2 = canonicalStyle(s2);
    bool pair(String x, String y) =>
        (a1 == x && a2 == y) || (a1 == y && a2 == x);

    // --- TIER S: ICONIC CROWD & WORKRATE SYNERGIES ---
    if (pair("HighFlyer", "Powerhouse")) {
      return const StyleChemistryResult(
        multiplier: 1.26,
        label: "DAVID VS. GOLIATH",
        description: "High-Flyer vs. Powerhouse (+26% Crowd Spectacle Bonus)",
        uiScore: 95,
      );
    }
    if (pair("Technical", "StrongStyle")) {
      return const StyleChemistryResult(
        multiplier: 1.24,
        label: "WORKRATE MASTERPIECE",
        description: "Technical vs. Strong Style (+24% Workrate Bonus)",
        uiScore: 92,
      );
    }
    if (pair("Brawler", "Brawler")) {
      return const StyleChemistryResult(
        multiplier: 1.22,
        label: "HARDCORE WAR",
        description: "Brawler vs. Brawler (+22% Street-Fight Intensity Bonus)",
        uiScore: 88,
      );
    }
    if (pair("Technical", "Submission")) {
      return const StyleChemistryResult(
        multiplier: 1.22,
        label: "MAT CLINIC",
        description: "Technical vs. Submission (+22% Grappling Chess Match)",
        uiScore: 90,
      );
    }

    // --- TIER A: STRONG STYLE-CLASH BONUSES ---
    if (pair("StrongStyle", "StrongStyle")) {
      return const StyleChemistryResult(
        multiplier: 1.20,
        label: "KING'S ROAD BATTLE",
        description: "Strong Style vs. Strong Style (+20% Stiff Strike War)",
        uiScore: 86,
      );
    }
    if (pair("HighFlyer", "HighFlyer")) {
      return const StyleChemistryResult(
        multiplier: 1.18,
        label: "AERIAL SPECTACLE",
        description: "High-Flyer vs. High-Flyer (+18% Nonstop Speed Bonus)",
        uiScore: 84,
      );
    }
    if (pair("Technical", "Technical")) {
      return const StyleChemistryResult(
        multiplier: 1.18,
        label: "WRESTLING CLINIC",
        description: "Technical vs. Technical (+18% Pure Workrate Bonus)",
        uiScore: 84,
      );
    }
    if (pair("Showman", "Powerhouse")) {
      return const StyleChemistryResult(
        multiplier: 1.16,
        label: "BLOCKBUSTER MAIN EVENT",
        description: "Showman vs. Powerhouse (+16% Big-Fight Spectacle)",
        uiScore: 82,
      );
    }
    if (pair("StrongStyle", "Brawler")) {
      return const StyleChemistryResult(
        multiplier: 1.16,
        label: "PHYSICAL SLUGFEST",
        description: "Strong Style vs. Brawler (+16% Brutal Exchange Bonus)",
        uiScore: 82,
      );
    }
    if (pair("Submission", "HighFlyer")) {
      return const StyleChemistryResult(
        multiplier: 1.15,
        label: "SPEED VS. LEVERAGE",
        description: "Submission vs. High-Flyer (+15% Counter Dynamics)",
        uiScore: 80,
      );
    }
    if (pair("Showman", "Showman")) {
      return const StyleChemistryResult(
        multiplier: 1.14,
        label: "CROWD-WORK CLASSIC",
        description: "Showman vs. Showman (+14% Storytelling Drama)",
        uiScore: 78,
      );
    }
    if (pair("StrongStyle", "Powerhouse")) {
      return const StyleChemistryResult(
        multiplier: 1.14,
        label: "HEAVYWEIGHT COLLISION",
        description: "Strong Style vs. Powerhouse (+14% Big-Hitter Clash)",
        uiScore: 78,
      );
    }
    if (pair("Technical", "HighFlyer")) {
      return const StyleChemistryResult(
        multiplier: 1.14,
        label: "GROUND VS. AIR",
        description: "Technical vs. High-Flyer (+14% Tempo Contrast)",
        uiScore: 78,
      );
    }
    if (pair("Showman", "HighFlyer")) {
      return const StyleChemistryResult(
        multiplier: 1.10,
        label: "HIGHLIGHT REEL",
        description: "Showman vs. High-Flyer (+10% Entertainment Pop)",
        uiScore: 74,
      );
    }
    if (pair("Submission", "StrongStyle")) {
      return const StyleChemistryResult(
        multiplier: 1.12,
        label: "SHOOT-STYLE WAR",
        description: "Submission vs. Strong Style (+12% Hybrid MMA Realism)",
        uiScore: 76,
      );
    }
    if (pair("Submission", "Powerhouse")) {
      return const StyleChemistryResult(
        multiplier: 1.08,
        label: "CHOPPING DOWN THE GIANT",
        description: "Submission vs. Powerhouse (+8% Limb-Targeting Story)",
        uiScore: 70,
      );
    }

    // --- AWKWARD CLASHES (PENALTIES) ---
    if (pair("Powerhouse", "Powerhouse")) {
      return const StyleChemistryResult(
        multiplier: 0.82,
        label: "SLOW SLUGFEST",
        description: "Powerhouse vs. Powerhouse (-18% Sluggish Pacing Clash)",
        uiScore: 34,
      );
    }
    if (pair("Submission", "Brawler")) {
      return const StyleChemistryResult(
        multiplier: 0.88,
        label: "AWKWARD STYLE CLASH",
        description: "Submission vs. Brawler (-12% Conflicting Rhythms)",
        uiScore: 40,
      );
    }
    if (pair("Technical", "Brawler")) {
      return const StyleChemistryResult(
        multiplier: 0.91,
        label: "MIXED RHYTHMS",
        description: "Technical vs. Brawler (-9% Style Clash)",
        uiScore: 44,
      );
    }

    return const StyleChemistryResult(
      multiplier: 1.0,
      label: "SOLID MATCHUP",
      description: "Balanced styles with standard crowd dynamics",
      uiScore: 62,
    );
  }

  /// Calculates the final star rating for a match (0.5 to 5.0 Stars)
  /// based on the 7-Style Chemistry Matrix, Rivalry Heat, Atmosphere, Stipulations,
  /// Title Stakes, Farewell Tour & Difficulty.
  static double calculateMatchRating({
    required Wrestler wrestlerA,
    required Wrestler wrestlerB,
    required List<Rivalry> activeRivalries,
    required int venueLevel,
    required int currentFans,
    MatchType matchType = MatchType.standard,
    bool isTitleMatch = false,
    String difficulty = "NORMAL",
  }) {
    // 1. BASE SKILL: Average of Ring Skill and Popularity (Showmen also leverage Mic Skill)
    double waSkill = wrestlerA.style == WrestlingStyle.entertainer
        ? (wrestlerA.ringSkill * 0.4 +
            wrestlerA.pop * 0.4 +
            wrestlerA.micSkill * 0.2)
        : (wrestlerA.ringSkill + wrestlerA.pop) / 2;
    double wbSkill = wrestlerB.style == WrestlingStyle.entertainer
        ? (wrestlerB.ringSkill * 0.4 +
            wrestlerB.pop * 0.4 +
            wrestlerB.micSkill * 0.2)
        : (wrestlerB.ringSkill + wrestlerB.pop) / 2;
    double baseSkill = (waSkill + wbSkill) / 2; // Range: 0 - 100

    // 2. CHEMISTRY MODIFIER: Full 7x7 Style-Clash Matrix
    final chemistry =
        evaluateStyleChemistry(wrestlerA.style, wrestlerB.style);
    double chemistryModifier = chemistry.multiplier;

    // 3. HEAT MULTIPLIER: Check if they are in an active rivalry
    double heatMultiplier = 1.0;
    final rivalry =
        _findActiveRivalry(wrestlerA.name, wrestlerB.name, activeRivalries);
    if (rivalry != null) {
      heatMultiplier = 1.0 + (rivalry.heat / 100.0);
    }

    // 4. ATMOSPHERE MODIFIER: Venue Capacity vs Tickets Sold (1..4 indexing + Difficulty)
    double atmosphereModifier =
        _getAtmosphereModifier(venueLevel, currentFans, difficulty);

    // --- THE MASTER FORMULA ---
    double finalScore =
        (baseSkill * chemistryModifier) * heatMultiplier * atmosphereModifier;

    // --- CONVERT TO STAR RATING (Max 5.0) ---
    double starRating = (finalScore / 100.0) * 5.0;

    // Single Source of Truth: Base Stipulation + Style/Stipulation Synergy
    starRating += getBaseStipulationBonus(matchType);
    starRating +=
        getStipulationSynergy(wrestlerA.style, wrestlerB.style, matchType);

    // Standardized Championship Bonus (+0.45★)
    if (isTitleMatch) {
      starRating += 0.45;
    }

    // Farewell Tour Bonus (+0.50★)
    if (wrestlerA.isRetiringSoon || wrestlerB.isRetiringSoon) {
      starRating += 0.50;
    }

    // GLOBAL CROWD PSYCHOLOGY (ALIGNMENT PENALTIES)
    if (wrestlerA.isHeel && wrestlerB.isHeel) {
      starRating -= difficulty == "EASY" ? 0.6 : 1.0;
    } else if (!wrestlerA.isHeel && !wrestlerB.isHeel) {
      starRating -= difficulty == "EASY" ? 0.25 : 0.5;
    }

    // DIFFICULTY CROWD EXPECTATIONS & FORGIVING FLOOR
    double ratingFloor = 0.5;
    switch (difficulty) {
      case "EASY":
        starRating += 0.30;
        ratingFloor = 1.5;
        break;
      case "HARD":
        starRating -= 0.25;
        break;
      case "TYCOON":
        starRating -= 0.40;
        break;
      case "NORMAL":
      default:
        break;
    }

    // Apply RNG variance (+/- 0.25 stars)
    final rng = Random();
    double variance = (rng.nextDouble() * 0.5) - 0.25;
    starRating += variance;

    if (starRating > 5.0) starRating = 5.0;
    if (starRating < ratingFloor) starRating = ratingFloor;

    return double.parse(starRating.toStringAsFixed(1));
  }

  static double getBaseStipulationBonus(MatchType type) {
    switch (type) {
      case MatchType.cage:
      case MatchType.ladder:
        return 0.25;
      case MatchType.hardcore:
      case MatchType.submission:
        return 0.15;
      default:
        return 0.0;
    }
  }

  static double getStipulationSynergy(
      WrestlingStyle s1, WrestlingStyle s2, MatchType type) {
    final c1 = canonicalStyle(s1);
    final c2 = canonicalStyle(s2);
    bool has(String c) => c1 == c || c2 == c;

    switch (type) {
      case MatchType.ladder:
        return has("HighFlyer") ? 0.35 : 0.0;
      case MatchType.hardcore:
      case MatchType.cage:
        return (has("Brawler") || has("StrongStyle")) ? 0.35 : 0.0;
      case MatchType.submission:
        return has("Submission")
            ? 0.40
            : (has("Technical") ? 0.30 : 0.0);
      default:
        return 0.0;
    }
  }

  static double _getAtmosphereModifier(
      int venueLevel, int currentFans, String difficulty) {
    int capacity;
    switch (venueLevel) {
      case 4:
        capacity = 60000;
        break;
      case 3:
        capacity = 15000;
        break;
      case 2:
        capacity = 2500;
        break;
      case 1:
      default:
        capacity = 500;
        break;
    }

    double fillPercentage = currentFans / capacity;

    double sparseThreshold = 0.35;
    double sparsePenalty = 0.80;
    double selloutBonus = 1.20;

    switch (difficulty) {
      case "EASY":
        sparseThreshold = 0.25;
        sparsePenalty = 0.90;
        selloutBonus = 1.22;
        break;
      case "HARD":
        sparseThreshold = 0.45;
        sparsePenalty = 0.75;
        selloutBonus = 1.15;
        break;
      case "TYCOON":
        sparseThreshold = 0.50;
        sparsePenalty = 0.70;
        selloutBonus = 1.12;
        break;
      case "NORMAL":
      default:
        break;
    }

    if (fillPercentage >= 1.0) {
      return selloutBonus;
    } else if (fillPercentage < sparseThreshold) {
      return sparsePenalty;
    }

    return 1.0;
  }

  static Rivalry? _findActiveRivalry(
      String nameA, String nameB, List<Rivalry> rivalries) {
    try {
      return rivalries.firstWhere(
        (r) =>
            r.status == RivalryStatus.active &&
            ((r.wrestler1Name == nameA && r.wrestler2Name == nameB) ||
                (r.wrestler1Name == nameB && r.wrestler2Name == nameA)),
      );
    } catch (e) {
      return null;
    }
  }
}
