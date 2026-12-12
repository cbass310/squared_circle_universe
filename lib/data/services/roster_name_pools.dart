import 'dart:math';
import '../models/wrestler.dart';

class GeneratedIdentity {
  final String fullName;
  final String firstName;
  final String lastName;
  final String nickname;
  final String archetypePool;

  const GeneratedIdentity({
    required this.fullName,
    required this.firstName,
    required this.lastName,
    required this.nickname,
    required this.archetypePool,
  });
}

/// Phase 3 Expanded, Deduplicated Roster Name Pools.
/// Contains 120+ unique first names, 120+ unique last names, and 66 ring nicknames
/// across 5 regional/archetype pools:
/// US Indie, Lucha Libre, Japanese Strong Style, UK Technical, and Old-School Bruiser.
class RosterNamePools {
  static const List<String> usIndieFirst = [
    "Ace", "Axel", "Blair", "Caleb", "Cassidy", "Chase", "Cody", "Cole",
    "Dakota", "Dane", "Dash", "Devon", "Dylan", "Grayson", "Hunter", "Jade",
    "Jett", "Johnny", "Jordan", "Kieran", "Kyle", "Lance", "Logan", "Maverick",
    "Rhea", "Roxy", "Scarlett", "Sloane", "Tessa", "Trent", "Valkyrie", "Zack",
  ];

  static const List<String> usIndieLast = [
    "Adams", "Banks", "Bishop", "Brooks", "Carter", "Castle", "Cross", "Daniels",
    "Decker", "Drake", "Falcon", "Gage", "Gamble", "Griffin", "Hayes", "Hendrix",
    "Knight", "Locke", "Lynch", "Maddox", "Mercer", "Monroe", "Morgan", "Page",
    "Pierce", "Rhodes", "Savage", "Storm", "Strong", "Vance", "Viper", "Wolf",
  ];

  static const List<String> luchaFirst = [
    "Aero", "Andrade", "Bandido", "Camila", "Ciclón", "Diego", "Drago", "Elena",
    "Esteban", "Fantasma", "Fénix", "Fuego", "Héctor", "Laredo", "Lucía", "Máscara",
    "Mateo", "Místico", "Penta", "Rafael", "Relámpago", "Rey", "Santiago", "Valeria",
  ];

  static const List<String> luchaLast = [
    "Bravo", "Castillo", "Cien", "Cruz", "Delgado", "Dorado", "Escobar", "Espectro",
    "Estrella", "Guerrero", "Halcón", "Lobo", "Mendoza", "Morales", "Mysterio", "Oscuro",
    "Plata", "Rápido", "Reyes", "Rojas", "Sol", "Sombra", "Tigre", "Tormenta",
  ];

  static const List<String> strongStyleFirst = [
    "Akira", "Aoi", "Asuka", "Daichi", "Hana", "Haruto", "Hiroshi", "Jin",
    "Kairi", "Kaito", "Kazuchika", "Kenji", "Kenta", "Kota", "Masato", "Mayu",
    "Mina", "Minoru", "Naomichi", "Ren", "Ryu", "Satoshi", "Shinji", "Tetsuya",
  ];

  static const List<String> strongStyleLast = [
    "Chono", "Fujimoto", "Goto", "Hayabusa", "Ibushi", "Ishii", "Kato", "Kobashi",
    "Kojima", "Kurosawa", "Liger", "Marufuji", "Misawa", "Mori", "Mutoh", "Nagata",
    "Naito", "Nakamura", "Okada", "Ono", "Saito", "Sasaki", "Shibata", "Tanahashi",
  ];

  static const List<String> ukTechnicalFirst = [
    "Alistair", "Astrid", "Becky", "Bram", "Callum", "Claudio", "Damian", "Fabian",
    "Finn", "Freya", "Gunther", "Henrik", "Ilja", "Katrin", "Ludwig", "Niamh",
    "Nigel", "Nikolai", "Pete", "Sabine", "Soren", "Tyler", "Viktor", "William",
  ];

  static const List<String> ukTechnicalLast = [
    "Balor", "Bate", "Bauer", "Becker", "Blackwood", "Castagnoli", "Crowley", "Dragunov",
    "Dunne", "Gallagher", "Harrow", "Kaiser", "Kestrel", "Kowalski", "Lindqvist", "MacLeod",
    "McGuinness", "Novak", "Ospreay", "Regal", "Richter", "Sabre", "Sinclair", "Thorne",
  ];

  static const List<String> oldSchoolBruiserFirst = [
    "Baron", "Boone", "Bret", "Brutus", "Buck", "Butch", "Clay", "Colt",
    "Dallas", "Deacon", "Duke", "Dusty", "Gordy", "Gunner", "Hank", "Harley",
    "Mack", "Otis", "Rex", "Rocco", "Ryker", "Sarge", "Tex", "Titus",
  ];

  static const List<String> oldSchoolBruiserLast = [
    "Anderson", "Atlas", "Black", "Bolt", "Bones", "Cage", "Cannon", "Danger",
    "Fury", "Graves", "Grimm", "Gunn", "Hammer", "Hart", "Havoc", "Irons",
    "Justice", "Mayhem", "Nash", "Outlaw", "Payne", "Power", "Rage", "Steele",
  ];

  /// 66 distinct comic-book noir & pro-wrestling ring nicknames
  static const List<String> nicknames = [
    "The Apex", "The Architect", "The Midnight Rider", "The Iron Horse",
    "The Velvet Hammer", "The Silver Fox", "The Blackout", "The Ring General",
    "The Showstopper", "The King of Strong Style", "The Aerial Assassin", "The Bruiserweight",
    "The Last Outlaw", "The Velvet Viper", "The Human Wrecking Ball", "The Technical Wizard",
    "The Neon Ghost", "The Heavyweight Menace", "The Lone Wolf", "The Concrete Cowboy",
    "The Submission Machine", "The Wildcard", "The Phantom Striker", "The Street King",
    "The Cold-Blooded", "The Golden Boy", "The Prodigy", "The Pitbull",
    "The Enforcer", "The High-Voltage", "The Crimson Mask", "The Thunderclap",
    "The Velvet Nightmare", "The Ironclad", "The Backbone", "The Sovereign",
    "The Untouchable", "The Switchblade", "The Knockout Artist", "The Executioner",
    "The Demolition Man", "The Showtime", "The Mat Tactician", "The Renegade",
    "The Maverick", "The Brawler from Nowhere", "The Kingpin", "The Juggernaut",
    "The Ace of Spades", "The Dark Horse", "The Stormbringer", "The Viper Strike",
    "The Bone Collector", "The Heartbreaker", "The Sky King", "The Silent Assassin",
    "The Crown Jewel", "The Brass Knuckle", "The Diamond Cutter", "The Powerhouse",
    "The Rainmaker", "The Black Swan", "The Steel Curtain", "The Main Event",
    "The Relentless", "The Legend Killer",
  ];

  static const List<WrestlingStyle> sevenCanonicalStyles = [
    WrestlingStyle.powerhouse,
    WrestlingStyle.highFlyer,
    WrestlingStyle.technician,
    WrestlingStyle.brawler,
    WrestlingStyle.strongStyle,
    WrestlingStyle.submissionSpecialist,
    WrestlingStyle.entertainer, // Displayed as SHOWMAN
  ];

  /// Maps a scouting region to its primary name pool archetype.
  static String poolForRegion(String region, Random rng) {
    switch (region) {
      case "South America":
        return "Lucha Libre";
      case "Asia":
        return "Japanese Strong Style";
      case "Europe":
        return "UK Technical";
      case "North America":
      default:
        return rng.nextBool() ? "US Indie" : "Old-School Bruiser";
    }
  }

  static (List<String>, List<String>) _listsForPool(String pool) {
    switch (pool) {
      case "Lucha Libre":
        return (luchaFirst, luchaLast);
      case "Japanese Strong Style":
        return (strongStyleFirst, strongStyleLast);
      case "UK Technical":
        return (ukTechnicalFirst, ukTechnicalLast);
      case "Old-School Bruiser":
        return (oldSchoolBruiserFirst, oldSchoolBruiserLast);
      case "US Indie":
      default:
        return (usIndieFirst, usIndieLast);
    }
  }

  /// Generates a strictly deduplicated wrestler identity where NEITHER the first name
  /// NOR the last name collides with any existing active wrestler in [usedFirstNames]/[usedLastNames].
  static GeneratedIdentity generateUniqueIdentity({
    required String region,
    required Set<String> usedFirstNames,
    required Set<String> usedLastNames,
    required Set<String> usedFullNames,
    required Random rng,
  }) {
    final String primaryPool = poolForRegion(region, rng);
    final allPools = [
      primaryPool,
      "US Indie",
      "Lucha Libre",
      "Japanese Strong Style",
      "UK Technical",
      "Old-School Bruiser",
    ];

    String? chosenFirst;
    String? chosenLast;
    String chosenPool = primaryPool;

    for (final pool in allPools) {
      final (firsts, lasts) = _listsForPool(pool);
      final availFirsts =
          firsts.where((f) => !usedFirstNames.contains(f.toLowerCase())).toList();
      final availLasts =
          lasts.where((l) => !usedLastNames.contains(l.toLowerCase())).toList();

      if (availFirsts.isNotEmpty && availLasts.isNotEmpty) {
        availFirsts.shuffle(rng);
        availLasts.shuffle(rng);
        chosenFirst = availFirsts.first;
        chosenLast = availLasts.first;
        chosenPool = pool;
        break;
      }
    }

    // Ultra-rare fallback if all 122+ first or last names are exhausted across a huge universe
    if (chosenFirst == null || chosenLast == null) {
      final allFirsts = [
        ...usIndieFirst,
        ...luchaFirst,
        ...strongStyleFirst,
        ...ukTechnicalFirst,
        ...oldSchoolBruiserFirst,
      ]..shuffle(rng);
      final allLasts = [
        ...usIndieLast,
        ...luchaLast,
        ...strongStyleLast,
        ...ukTechnicalLast,
        ...oldSchoolBruiserLast,
      ]..shuffle(rng);

      chosenFirst = allFirsts.firstWhere(
        (f) => !usedFirstNames.contains(f.toLowerCase()),
        orElse: () => "${allFirsts.first}${rng.nextInt(9) + 1}",
      );
      chosenLast = allLasts.firstWhere(
        (l) => !usedLastNames.contains(l.toLowerCase()),
        orElse: () => "${allLasts.first}-${rng.nextInt(90) + 10}",
      );
    }

    String full = "$chosenFirst $chosenLast";
    if (usedFullNames.contains(full.toLowerCase())) {
      full = "$chosenFirst $chosenLast Jr.";
    }

    usedFirstNames.add(chosenFirst.toLowerCase());
    usedLastNames.add(chosenLast.toLowerCase());
    usedFullNames.add(full.toLowerCase());

    final String nick = nicknames[rng.nextInt(nicknames.length)];
    return GeneratedIdentity(
      fullName: full,
      firstName: chosenFirst,
      lastName: chosenLast,
      nickname: nick,
      archetypePool: chosenPool,
    );
  }

  /// Picks one of the 7 canonical fighting styles weighted by regional archetype.
  static WrestlingStyle pickStyleForRegion(String region, Random rng) {
    final double roll = rng.nextDouble();
    switch (region) {
      case "South America":
        if (roll < 0.50) return WrestlingStyle.highFlyer;
        if (roll < 0.72) return WrestlingStyle.technician;
        if (roll < 0.88) return WrestlingStyle.entertainer;
        return WrestlingStyle.brawler;
      case "Asia":
        if (roll < 0.42) return WrestlingStyle.strongStyle;
        if (roll < 0.68) return WrestlingStyle.technician;
        if (roll < 0.85) return WrestlingStyle.submissionSpecialist;
        return WrestlingStyle.highFlyer;
      case "Europe":
        if (roll < 0.38) return WrestlingStyle.technician;
        if (roll < 0.65) return WrestlingStyle.submissionSpecialist;
        if (roll < 0.85) return WrestlingStyle.powerhouse;
        return WrestlingStyle.strongStyle;
      case "North America":
      default:
        return sevenCanonicalStyles[rng.nextInt(sevenCanonicalStyles.length)];
    }
  }
}
