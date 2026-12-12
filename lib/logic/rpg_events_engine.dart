import 'dart:math';
import '../data/models/news_item.dart';
import '../data/models/wrestler.dart';

class CurveballChoiceSpec {
  final String key;
  final String label;
  final String subtitle;
  final int cashDelta; // positive = income/fine collected, negative = expense
  final int fanDelta;
  final int repDelta;
  final int moraleDelta; // applied to target wrestler or all active roster
  final bool affectsAllRoster;

  const CurveballChoiceSpec({
    required this.key,
    required this.label,
    required this.subtitle,
    this.cashDelta = 0,
    this.fanDelta = 0,
    this.repDelta = 0,
    this.moraleDelta = 0,
    this.affectsAllRoster = false,
  });
}

class RpgCurveballSpec {
  final String id;
  final String channel; // "EMAIL", "DIRT_SHEET", "SOCIAL"
  final String sender;
  final String Function(String starName, String promoName) subject;
  final String Function(String starName, String promoName, int scale) body;
  final List<CurveballChoiceSpec> Function(int scale)? choices;

  const RpgCurveballSpec({
    required this.id,
    required this.channel,
    required this.sender,
    required this.subject,
    required this.body,
    this.choices,
  });
}

/// Phase 3 Weekly RPG Curveball Engine:
/// 32 distinct randomized RPG events across Inbox (16 interactive), Dirt Sheet (8), and Social (8).
/// Every cash gain or expense resolves through GameNotifier.recordTransaction (Master Ledger).
class RpgEventsEngine {
  static final List<RpgCurveballSpec> interactiveInboxCurveballs = [
    RpgCurveballSpec(
      id: "backstage_beef",
      channel: "EMAIL",
      sender: "Locker Room Leader",
      subject: (s, p) => "Backstage Beef: $s Caught in Heated Argument",
      body: (s, p, sc) =>
          "$s and another roster regular got into a shouting match near Gorilla Position over ring time. The locker room is waiting to see how management handles it.",
      choices: (sc) => [
        CurveballChoiceSpec(
          key: "A",
          label: "FINE BOTH PARTIES (+\$${1800 * sc})",
          subtitle: "Logs fine revenue to Master Ledger • -6 Roster Morale",
          cashDelta: 1800 * sc,
          moraleDelta: -6,
          affectsAllRoster: true,
        ),
        CurveballChoiceSpec(
          key: "B",
          label: "MEDIATE & CATER DINNER (-\$$sc,000)".replaceAll("\$$sc,000", "\$${1200 * sc}"),
          subtitle: "Logs expense to Master Ledger • +10 Roster Morale",
          cashDelta: -(1200 * sc),
          moraleDelta: 10,
          affectsAllRoster: true,
        ),
      ],
    ),
    RpgCurveballSpec(
      id: "travel_delay",
      channel: "EMAIL",
      sender: "Travel Coordinator",
      subject: (s, p) => "TRAVEL CRISIS: $s's Flight Canceled!",
      body: (s, p, sc) =>
          "Severe weather grounded $s's commercial flight! Without an emergency charter, they'll arrive exhausted right before doors open.",
      choices: (sc) => [
        CurveballChoiceSpec(
          key: "A",
          label: "CHARTER PRIVATE FLIGHT (-\$${2200 * sc})",
          subtitle: "Master Ledger expense • +12 Morale & +1 Rep",
          cashDelta: -(2200 * sc),
          repDelta: 1,
          moraleDelta: 12,
        ),
        CurveballChoiceSpec(
          key: "B",
          label: "RE-BOOK BUDGET CONNECTING (-\$${400 * sc})",
          subtitle: "Master Ledger expense • -8 Morale",
          cashDelta: -(400 * sc),
          moraleDelta: -8,
        ),
      ],
    ),
    RpgCurveballSpec(
      id: "lost_ring_gear",
      channel: "EMAIL",
      sender: "Equipment Manager",
      subject: (s, p) => "Airline Lost $s's Ring Gear!",
      body: (s, p, sc) =>
          "Luggage mishap! $s's custom gear bag never arrived at the arena. A local seamstress can rush replacement trunks, or $s can wrestle gritty in street clothes.",
      choices: (sc) => [
        CurveballChoiceSpec(
          key: "A",
          label: "RUSH LOCAL TAILOR (-\$${1400 * sc})",
          subtitle: "Master Ledger expense • +10 Morale & +1 Rep",
          cashDelta: -(1400 * sc),
          repDelta: 1,
          moraleDelta: 10,
        ),
        CurveballChoiceSpec(
          key: "B",
          label: "WRESTLE IN STREET CLOTHES (FREE)",
          subtitle: "+${180 * sc} Cult Fans • -3 Morale",
          fanDelta: 180 * sc,
          moraleDelta: -3,
        ),
      ],
    ),
    RpgCurveballSpec(
      id: "viral_fan_clip",
      channel: "EMAIL",
      sender: "Digital Media Team",
      subject: (s, p) => "VIRAL CLIP: $s Highlight Hits 2M Views!",
      body: (s, p, sc) =>
          "A ringside fan's shaky phone clip of $s just went mega-viral! A sports network wants to license the clip immediately.",
      choices: (sc) => [
        CurveballChoiceSpec(
          key: "A",
          label: "SELL LICENSING RIGHTS (+\$${3000 * sc})",
          subtitle: "Master Ledger income • +${200 * sc} Fans",
          cashDelta: 3000 * sc,
          fanDelta: 200 * sc,
        ),
        CurveballChoiceSpec(
          key: "B",
          label: "KEEP EXCLUSIVE ON SCW CHANNELS",
          subtitle: "+3 Reputation • +${350 * sc} Fans",
          fanDelta: 350 * sc,
          repDelta: 3,
        ),
      ],
    ),
    RpgCurveballSpec(
      id: "sponsor_curveball",
      channel: "EMAIL",
      sender: "Ad Sales VP",
      subject: (s, p) => "Sponsor Curveball: Live Mid-Show Product Plug",
      body: (s, p, sc) =>
          "An energy drink brand is offering an instant one-night cash payout if $s cuts a cheesy commercial plug during next week's show.",
      choices: (sc) => [
        CurveballChoiceSpec(
          key: "A",
          label: "ACCEPT LIVE PLUG (+\$${3500 * sc})",
          subtitle: "Master Ledger income • -2 Rep & -5 Morale",
          cashDelta: 3500 * sc,
          repDelta: -2,
          moraleDelta: -5,
        ),
        CurveballChoiceSpec(
          key: "B",
          label: "PROTECT SHOW INTEGRITY",
          subtitle: "+2 Reputation • +5 Roster Morale",
          repDelta: 2,
          moraleDelta: 5,
          affectsAllRoster: true,
        ),
      ],
    ),
    RpgCurveballSpec(
      id: "clean_loss_pushback",
      channel: "EMAIL",
      sender: "Road Agent",
      subject: (s, p) => "Booking Pushback: $s Refusing Clean Loss",
      body: (s, p, sc) =>
          "$s cornered the agents backstage saying taking clean pins is hurting their aura. They want either a sweet performance bonus or protected booking.",
      choices: (sc) => [
        CurveballChoiceSpec(
          key: "A",
          label: "PAY PERFORMANCE BONUS (-\$${2000 * sc})",
          subtitle: "Master Ledger expense • +14 Morale",
          cashDelta: -(2000 * sc),
          moraleDelta: 14,
        ),
        CurveballChoiceSpec(
          key: "B",
          label: "FINE FOR UNPROFESSIONALISM (+\$${1500 * sc})",
          subtitle: "Master Ledger income • -15 Morale",
          cashDelta: 1500 * sc,
          moraleDelta: -15,
        ),
      ],
    ),
    RpgCurveballSpec(
      id: "athletic_commission_fine",
      channel: "EMAIL",
      sender: "State Athletic Commission",
      subject: (s, p) => "COMMISSION FINE: Unsanctioned Ringside Chaos",
      body: (s, p, sc) =>
          "State regulators cited $p for excessive ringside chair shots involving $s. Pay the fine quietly or turn it into an anti-authority storyline!",
      choices: (sc) => [
        CurveballChoiceSpec(
          key: "A",
          label: "PAY FINE PROMPTLY (-\$${2000 * sc})",
          subtitle: "Master Ledger expense • +2 Reputation",
          cashDelta: -(2000 * sc),
          repDelta: 2,
        ),
        CurveballChoiceSpec(
          key: "B",
          label: "TURN IT INTO A STORYLINE (-\$${1000 * sc})",
          subtitle: "Reduced legal fee • +${300 * sc} Edgy Fans, -2 Rep",
          cashDelta: -(1000 * sc),
          fanDelta: 300 * sc,
          repDelta: -2,
        ),
      ],
    ),
    RpgCurveballSpec(
      id: "merch_warehouse_surge",
      channel: "EMAIL",
      sender: "Merchandise Director",
      subject: (s, p) => "MERCH SURGE: $s T-Shirts Sold Out!",
      body: (s, p, sc) =>
          "Every $s shirt in the building sold out before intermission! We can pay rush overnight printing for a massive windfall or wait for normal restock.",
      choices: (sc) => [
        CurveballChoiceSpec(
          key: "A",
          label: "RUSH PRINT BATCH (NET +\$${3000 * sc})",
          subtitle: "Logs net merch surge to Master Ledger • +${150 * sc} Fans",
          cashDelta: 3000 * sc,
          fanDelta: 150 * sc,
        ),
        CurveballChoiceSpec(
          key: "B",
          label: "STANDARD RESTOCK (+\$${1000 * sc})",
          subtitle: "Safe steady payout logged to Master Ledger",
          cashDelta: 1000 * sc,
        ),
      ],
    ),
    RpgCurveballSpec(
      id: "arena_wifi_outage",
      channel: "EMAIL",
      sender: "Broadcast Truck",
      subject: (s, p) => "TECH ALERT: Arena Uplink Experiencing Drops",
      body: (s, p, sc) =>
          "The building's fiber feed is unstable ahead of next week's show. Renting a backup satellite truck protects broadcast quality.",
      choices: (sc) => [
        CurveballChoiceSpec(
          key: "A",
          label: "RENT SATELLITE BACKUP (-\$${1800 * sc})",
          subtitle: "Master Ledger expense • +2 Reputation",
          cashDelta: -(1800 * sc),
          repDelta: 2,
        ),
        CurveballChoiceSpec(
          key: "B",
          label: "CROSS FINGERS (FREE)",
          subtitle: "No cost • -2 Reputation risk",
          repDelta: -2,
        ),
      ],
    ),
    RpgCurveballSpec(
      id: "charity_hospital_visit",
      channel: "EMAIL",
      sender: "Community Relations",
      subject: (s, p) => "Charity Spotlight: Local Children's Hospital",
      body: (s, p, sc) =>
          "Local news wants to cover $s visiting the children's ward with replica title belts before the next show.",
      choices: (sc) => [
        CurveballChoiceSpec(
          key: "A",
          label: "SPONSOR FULL GIVEAWAY (-\$${1200 * sc})",
          subtitle: "Master Ledger expense • +4 Rep & +${300 * sc} Fans",
          cashDelta: -(1200 * sc),
          fanDelta: 300 * sc,
          repDelta: 4,
        ),
        CurveballChoiceSpec(
          key: "B",
          label: "SEND SIGNED MERCH (FREE)",
          subtitle: "+1 Reputation • +${100 * sc} Fans",
          fanDelta: 100 * sc,
          repDelta: 1,
        ),
      ],
    ),
    RpgCurveballSpec(
      id: "indie_crossover_buzz",
      channel: "EMAIL",
      sender: "Indie Partner Promoter",
      subject: (s, p) => "Crossover Offer: Loan $s for One Indie Night",
      body: (s, p, sc) =>
          "A friendly regional promotion wants $s for a non-televised dream match and will pay $p a hefty booking fee.",
      choices: (sc) => [
        CurveballChoiceSpec(
          key: "A",
          label: "APPROVE LOAN FEE (+\$${2800 * sc})",
          subtitle: "Master Ledger income • +${220 * sc} Fans",
          cashDelta: 2800 * sc,
          fanDelta: 220 * sc,
        ),
        CurveballChoiceSpec(
          key: "B",
          label: "KEEP EXCLUSIVE TO SCW",
          subtitle: "+1 Reputation • +6 Morale",
          repDelta: 1,
          moraleDelta: 6,
        ),
      ],
    ),
    RpgCurveballSpec(
      id: "sound_rig_failure",
      channel: "EMAIL",
      sender: "Production Crew",
      subject: (s, p) => "Arena PA Rig Blew an Amplifier!",
      body: (s, p, sc) =>
          "The venue's entrance music PA fried during soundcheck. We can rent an emergency mobile rig or run raw microphone acoustics.",
      choices: (sc) => [
        CurveballChoiceSpec(
          key: "A",
          label: "RENT MOBILE RIG (-\$${1500 * sc})",
          subtitle: "Master Ledger expense • +2 Reputation",
          cashDelta: -(1500 * sc),
          repDelta: 2,
        ),
        CurveballChoiceSpec(
          key: "B",
          label: "RUN GRITTY UNDERGROUND SOUND",
          subtitle: "+${140 * sc} Cult Fans • -1 Rep",
          fanDelta: 140 * sc,
          repDelta: -1,
        ),
      ],
    ),
    RpgCurveballSpec(
      id: "podcast_shoot_interview",
      channel: "EMAIL",
      sender: "PR Desk",
      subject: (s, p) => "Shoot Interview: $s Went Rogue on a Podcast!",
      body: (s, p, sc) =>
          "$s just spent 45 minutes roasting Empire Wrestling AND teasing backstage secrets on a massive wrestling podcast!",
      choices: (sc) => [
        CurveballChoiceSpec(
          key: "A",
          label: "LEAN INTO THE BUZZ (FREE)",
          subtitle: "+${350 * sc} Fans • -1 Rep",
          fanDelta: 350 * sc,
          repDelta: -1,
        ),
        CurveballChoiceSpec(
          key: "B",
          label: "ISSUE CONDUCT FINE (+\$${1500 * sc})",
          subtitle: "Master Ledger income • +1 Rep, -10 Morale",
          cashDelta: 1500 * sc,
          repDelta: 1,
          moraleDelta: -10,
        ),
      ],
    ),
    RpgCurveballSpec(
      id: "vip_ringside_celebrity",
      channel: "EMAIL",
      sender: "Talent Relations",
      subject: (s, p) => "VIP Ringside Guest Interested in Appearance",
      body: (s, p, sc) =>
          "A mainstream action star is in town and wants to sit front row for a viral confrontation with $s!",
      choices: (sc) => [
        CurveballChoiceSpec(
          key: "A",
          label: "PAY APPEARANCE FEE (-\$${2800 * sc})",
          subtitle: "Master Ledger expense • +${550 * sc} Fans & +3 Rep",
          cashDelta: -(2800 * sc),
          fanDelta: 550 * sc,
          repDelta: 3,
        ),
        CurveballChoiceSpec(
          key: "B",
          label: "COMP FREE RINGSIDE SEATS",
          subtitle: "+${150 * sc} Fans • +1 Rep",
          fanDelta: 150 * sc,
          repDelta: 1,
        ),
      ],
    ),
    RpgCurveballSpec(
      id: "catering_complaint",
      channel: "EMAIL",
      sender: "Locker Room Committee",
      subject: (s, p) => "Locker Room Grumbling Over Catering Quality",
      body: (s, p, sc) =>
          "Several wrestlers—led by $s—are complaining that backstage catering has been nothing but stale sandwiches all month.",
      choices: (sc) => [
        CurveballChoiceSpec(
          key: "A",
          label: "UPGRADE STEAK & PROTEIN BAR (-\$${1000 * sc})",
          subtitle: "Master Ledger expense • +10 All Roster Morale",
          cashDelta: -(1000 * sc),
          moraleDelta: 10,
          affectsAllRoster: true,
        ),
        CurveballChoiceSpec(
          key: "B",
          label: "KEEP CURRENT BUDGET (FREE)",
          subtitle: "No cost • -6 All Roster Morale",
          moraleDelta: -6,
          affectsAllRoster: true,
        ),
      ],
    ),
    RpgCurveballSpec(
      id: "documentary_crew",
      channel: "EMAIL",
      sender: "Streaming Producer",
      subject: (s, p) => "Docuseries Pitch: 'Noir Nights Behind the Curtain'",
      body: (s, p, sc) =>
          "An independent streaming studio wants to shadow $s and your locker room for a one-episode mini-documentary.",
      choices: (sc) => [
        CurveballChoiceSpec(
          key: "A",
          label: "SIGN LICENSING DEAL (+\$${4000 * sc})",
          subtitle: "Master Ledger income • +${250 * sc} Fans, -4 Morale",
          cashDelta: 4000 * sc,
          fanDelta: 250 * sc,
          moraleDelta: -4,
          affectsAllRoster: true,
        ),
        CurveballChoiceSpec(
          key: "B",
          label: "KEEP LOCKER ROOM PRIVATE",
          subtitle: "+5 All Roster Morale • +1 Rep",
          repDelta: 1,
          moraleDelta: 5,
          affectsAllRoster: true,
        ),
      ],
    ),
  ];

  /// 8 Dirt Sheet flavor curveballs
  static final List<RpgCurveballSpec> dirtSheetCurveballs = [
    RpgCurveballSpec(
      id: "ds_clique_rumor",
      channel: "DIRT_SHEET",
      sender: "The Observer Wire",
      subject: (s, p) => "Backstage Clique Forming Around $s?",
      body: (s, p, sc) =>
          "Sources inside $p say $s has become the unofficial voice of the locker room. Agents note morale swings sharply depending on how top stars are booked.",
    ),
    RpgCurveballSpec(
      id: "ds_ppv_odds",
      channel: "DIRT_SHEET",
      sender: "Vegas Ring Line",
      subject: (s, p) => "Early Betting Odds Spike for $p's Next PPV",
      body: (s, p, sc) =>
          "Oddsmakers have $s as a heavy favorite heading into the next Pay-Per-View cycle, with smart money watching closely for a Dusty finish or surprise swerve.",
    ),
    RpgCurveballSpec(
      id: "ds_rival_scout",
      channel: "DIRT_SHEET",
      sender: "Wrestling Insider",
      subject: (s, p) => "Empire Wrestling Scout Spotted in the Crowd!",
      body: (s, p, sc) =>
          "Eyewitnesses confirm an Empire Wrestling talent scout sat in the back row taking notes on $s and your SCW Academy prospects.",
    ),
    RpgCurveballSpec(
      id: "ds_workrate_praise",
      channel: "DIRT_SHEET",
      sender: "Meltz Newsletter",
      subject: (s, p) => "Style-Clash Booking Paying Off for $p",
      body: (s, p, sc) =>
          "Critics are raving about $p's style-clash matchmaking lately—pairing contrasting styles like High-Flyers vs. Powerhouses has noticeably lifted crowd reactions.",
    ),
    RpgCurveballSpec(
      id: "ds_merch_boom",
      channel: "DIRT_SHEET",
      sender: "Pro Wrestling Biz",
      subject: (s, p) => "Industry Merch Index Up 14% This Quarter",
      body: (s, p, sc) =>
          "Analysts report live-event merchandise spending is surging nationwide, with $s's signature tees among the hottest indie sellers.",
    ),
    RpgCurveballSpec(
      id: "ds_network_execs",
      channel: "DIRT_SHEET",
      sender: "TV Ratings Watch",
      subject: (s, p) => "Broadcast Execs Watching Main-Event Quarter Hours",
      body: (s, p, sc) =>
          "Network executives are closely monitoring main-event star ratings across both $p and Empire Wrestling as contract negotiations heat up.",
    ),
    RpgCurveballSpec(
      id: "ds_free_agent_buzz",
      channel: "DIRT_SHEET",
      sender: "The Insider",
      subject: (s, p) => "Free Agents Eyeing $p's Locker Room Culture",
      body: (s, p, sc) =>
          "Word travels fast on the indies: several unsigned veterans say $p is becoming a premier destination for career revivals.",
    ),
    RpgCurveballSpec(
      id: "ds_veteran_praise",
      channel: "DIRT_SHEET",
      sender: "Legends Podcast",
      subject: (s, p) => "Hall of Famer Praises $s's Ring Psychology",
      body: (s, p, sc) =>
          "On this week's Legends Podcast, multiple former world champions singled out $s for selling like a classic territory headliner.",
    ),
  ];

  /// 8 Social Feed flavor curveballs
  static final List<RpgCurveballSpec> socialCurveballs = [
    RpgCurveballSpec(
      id: "soc_fan_sign",
      channel: "SOCIAL",
      sender: "@FrontRowNoir",
      subject: (s, p) => "Trending: Best Fan Sign of the Night!",
      body: (s, p, sc) =>
          "Someone in Section 104 brought a neon sign for $s that literally got caught on hard-cam three times. Give that fan free tickets! 🔥",
    ),
    RpgCurveballSpec(
      id: "soc_fancam",
      channel: "SOCIAL",
      sender: "@RingsideReels",
      subject: (s, p) => "Viral Fan-Cam of $s Entrance",
      body: (s, p, sc) =>
          "The pop $s got walking through the curtain tonight shook the rafters. You can't fake that atmosphere! 🎥⚡",
    ),
    RpgCurveballSpec(
      id: "soc_fantasy_booking",
      channel: "SOCIAL",
      sender: "@BookerOfTheYear",
      subject: (s, p) => "Thread: Fantasy Booking $p's Next PPV",
      body: (s, p, sc) =>
          "Unpopular opinion: put $s in a Cage or Ladder match at the next PPV and watch the roof blow completely off the building.",
    ),
    RpgCurveballSpec(
      id: "soc_cosplay",
      channel: "SOCIAL",
      sender: "@SquaredCircleCrew",
      subject: (s, p) => "Full Row of $s Cosplayers Tonight!",
      body: (s, p, sc) =>
          "There are literally ten fans dressed like $s in the front row tonight. $p really has lightning in a bottle right now.",
    ),
    RpgCurveballSpec(
      id: "soc_theme_remix",
      channel: "SOCIAL",
      sender: "@RingMusicDaily",
      subject: (s, p) => "$s's Entrance Theme Remix Trending!",
      body: (s, p, sc) =>
          "Whoever produced $s's noir synth entrance theme deserves a raise—it's been stuck in my head all week! 🎧🔥",
    ),
    RpgCurveballSpec(
      id: "soc_bump_meme",
      channel: "SOCIAL",
      sender: "@WrestleMemesHQ",
      subject: (s, p) => "1M Views on That Wild Bump Meme",
      body: (s, p, sc) =>
          "That clip of $s selling the finish has already turned into the #1 reaction GIF on my timeline today. 😂💥",
    ),
    RpgCurveballSpec(
      id: "soc_finisher_debate",
      channel: "SOCIAL",
      sender: "@MatClassicPod",
      subject: (s, p) => "Poll: Most Protected Finisher in $p?",
      body: (s, p, sc) =>
          "68% of voters picked $s's finisher as the deadliest move on the roster. Nobody kicks out when they hit it clean!",
    ),
    RpgCurveballSpec(
      id: "soc_roadtrip",
      channel: "SOCIAL",
      sender: "@Section104Ultras",
      subject: (s, p) => "Road Trip Convoy Locked In for Next Week!",
      body: (s, p, sc) =>
          "Six carloads of fans driving 3 hours to catch $p live next week! Don't disappoint us, Boss! 🚗🏆",
    ),
  ];

  static RpgCurveballSpec? findInteractiveById(String? id) {
    if (id == null || id.isEmpty) return null;
    for (final spec in interactiveInboxCurveballs) {
      if (spec.id == id) return spec;
    }
    return null;
  }

  /// Generates 1 interactive Inbox curveball + 1 flavor Dirt Sheet / Social curveball each week.
  static List<NewsItem> generateWeeklyCurveballs({
    required List<Wrestler> playerRoster,
    required String promotionName,
    required int venueLevel,
    required Random rng,
  }) {
    final List<NewsItem> items = [];
    final String starName = playerRoster.isNotEmpty
        ? playerRoster[rng.nextInt(playerRoster.length)].name
        : "your top star";

    // 1. Interactive Inbox RPG Curveball (16-event pool)
    final inboxSpec =
        interactiveInboxCurveballs[rng.nextInt(interactiveInboxCurveballs.length)];
    final choices = inboxSpec.choices?.call(venueLevel) ?? const [];
    final int primaryAmount =
        choices.isNotEmpty ? choices.first.cashDelta.abs() : 1500 * venueLevel;

    items.add(
      NewsItem()
        ..sender = inboxSpec.sender
        ..subject = inboxSpec.subject(starName, promotionName)
        ..body = inboxSpec.body(starName, promotionName, venueLevel)
        ..timestamp = DateTime.now()
        ..isRead = false
        ..actionRequired = true
        ..type = "EMAIL"
        ..eventType = "RPG_CURVEBALL"
        ..curveballId = inboxSpec.id
        ..targetWrestlerName = starName
        ..proposedCashAmount = primaryAmount,
    );

    // 2. Flavor Dirt Sheet OR Social Curveball (16-event pool)
    final bool pickDirtSheet = rng.nextBool();
    final flavorPool = pickDirtSheet ? dirtSheetCurveballs : socialCurveballs;
    final flavorSpec = flavorPool[rng.nextInt(flavorPool.length)];

    items.add(
      NewsItem()
        ..sender = flavorSpec.sender
        ..subject = flavorSpec.subject(starName, promotionName)
        ..body = flavorSpec.body(starName, promotionName, venueLevel)
        ..timestamp = DateTime.now()
        ..isRead = false
        ..actionRequired = false
        ..type = flavorSpec.channel,
    );

    return items;
  }
}
