import '../isar_compat.dart';

part 'wrestler.g.dart'; // REQUIRED FOR ISAR

enum WrestlingStyle {
  brawler,
  technician,
  highFlyer,
  powerhouse,
  giant,
  luchador,
  entertainer,
  hardcore,
  // v1.1 Phase 3 appended styles (preserving exact v1.0 ordinal compatibility!)
  strongStyle,
  submissionSpecialist,
}

// 🚨 NEW: Track if they are a Standard worker or a Special Attraction
enum ContractType {
  standard,
  specialAttraction,
  partTime
}

@collection
class Wrestler {
  Id id = Isar.autoIncrement;

  late String name;
  
  @enumerated
  late WrestlingStyle style;

  // --- CORE STATS ---
  int pop = 50;
  int ringSkill = 50;
  int micSkill = 50;
  int stamina = 100;
  int condition = 100;
  int morale = 100;
  int gimmickStaleness = 0;

  // 🚨 NEW: The hard cap to prevent players from buying their way to 99
  int popPotential = 85; 

  // 🚨 NEW: Tracks ring time for organic growth
  int matchesWorked = 0; 

  // --- STATUS ---
  bool isHeel = false;
  bool isChampion = false;
  bool isTVChampion = false;
  String cardPosition = "Opener"; 
  int companyId = -1; // -1 = Free Agent, 0 = Player, 1 = Rival
  
  String? imagePath; // Kept for local generic default assets
  String? imageUrl;  // 🖼️ NEW: Stores the web link from the JSON mod!

  // --- INJURY & REHAB SYSTEM ---
  bool isInjured = false;
  int injuryWeeks = 0;
  bool isOnIR = false; 

  // --- SCOUTING & DEVELOPMENT ---
  int potentialSkill = 80;   
  bool isScouted = true;     
  bool isRookie = false;     

  // =========================================================
  // --- NEW UNIVERSAL CONTRACT ENGINE ---
  // =========================================================
  
  @enumerated
  ContractType contractType = ContractType.standard; // 🚨 NEW: Defaults to standard

  int salary = 500;            
  int upfrontBonus = 0;        
  int contractWeeks = 12;      

  // 🚨 NEW: The 8-week lockout timer for Mega-Stars entering Free Agency
  int cooldownUntilWeek = 0; 
  int holdoutCooldownUntilWeek = 0;
  int bonusEmailCooldownUntilWeek = 0;

  bool hasCreativeControl = false; 
  bool isHoldingOut = false;       
  int contractedPop = 50;          

  int greed = 50;         
  int loyalty = 50;       
  int desireToWin = 50;

    // --- THE PROMISES SYSTEM ---
  String activePromise = ""; // e.g., "TITLE_RUN", "PAY_RAISE"
  int promiseDeadline = 0;   // Weeks left to fulfill it

  // --- v1.1 NULLABLE EXPANSION FIELDS (Backward-Compatible) ---
  String? finisherName;
  String? region;
  int? winStreak;
  int? lossStreak;
  int? weeksUnbooked;

  // --- v1.1 PHASE 2: ACADEMY & VETERAN LIFECYCLE (Nullable for v1.0 Saves) ---
  bool? isInAcademy;
  int? academyReadyWeeks;
  bool? isInRehabSlot;
  int? age;
  int? careerMileage;
  int? retirementWeeksLeft;
  bool? isRetired;

  // --- v1.1 PHASE 3: ROSTER DEPTH & NICKNAME (Nullable for v1.0 Saves) ---
  String? nickname;

  @ignore
  String get styleDisplayName {
    switch (style) {
      case WrestlingStyle.powerhouse:
      case WrestlingStyle.giant:
        return "POWERHOUSE";
      case WrestlingStyle.highFlyer:
      case WrestlingStyle.luchador:
        return "HIGH-FLYER";
      case WrestlingStyle.technician:
        return "TECHNICAL";
      case WrestlingStyle.brawler:
      case WrestlingStyle.hardcore:
        return "BRAWLER";
      case WrestlingStyle.strongStyle:
        return "STRONG STYLE";
      case WrestlingStyle.submissionSpecialist:
        return "SUBMISSION";
      case WrestlingStyle.entertainer:
        return "SHOWMAN";
    }
  }

  @ignore
  int get overallRating => ((pop + ringSkill + micSkill) / 3).round();

  @ignore
  bool get isMainRosterReady => (isInAcademy ?? false) && overallRating >= 70;

  @ignore
  bool get isVeteranPlateau => (age ?? 26) >= 36 || (careerMileage ?? 0) >= 60;

  @ignore
  bool get isRetiringSoon => (retirementWeeksLeft ?? 0) > 0 && !(isRetired ?? false);
}