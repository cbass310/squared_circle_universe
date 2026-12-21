import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math'; 
import '../../widgets/wrestler_avatar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants.dart';
import '../../../logic/game_state_provider.dart';
import '../../../logic/promoter_provider.dart';
import '../../../logic/news_provider.dart';
import '../../../logic/rival_provider.dart';
import '../../../logic/sound_manager.dart'; 
import '../../../logic/social_feed_generator.dart';
import '../../../logic/settings_provider.dart';
import '../../../logic/match_rating_engine.dart';
import '../../../data/models/backstage_play.dart';
import '../../../data/models/match.dart';
import '../../../data/models/wrestler.dart';
import '../../../data/models/rivalry.dart' as db;
import '../../../data/models/sponsorship_deal.dart';
import 'booking_screen.dart'; 
import 'post_show_recap_screen.dart';
import 'season_recap_screen.dart'; 
import 'end_game_screen.dart'; 
import 'bankruptcy_screen.dart';
import '../../components/demo_gate_widgets.dart';

class BookingHubScreen extends ConsumerStatefulWidget {
  const BookingHubScreen({super.key});

  @override
  ConsumerState<BookingHubScreen> createState() => _BookingHubScreenState();
}

class _BookingHubScreenState extends ConsumerState<BookingHubScreen> {
  bool _hasPassedPreShow = false;
  bool _isAutoBooking = false; 

  @override
  Widget build(BuildContext context) {
    final gameState = ref.watch(gameProvider);
    final rosterState = ref.watch(rosterProvider);

    if (kDemoMode && gameState.week > kDemoMaxWeeks) {
      return _buildDemoLockedScreen(gameState);
    }

    if (gameState.isPPV && !_hasPassedPreShow && gameState.currentCard.isEmpty) {
      return _buildPreShowPanel(gameState, rosterState);
    }

    return _buildBookingInterface(gameState);
  }

  Widget _buildDemoLockedScreen(GameState gameState) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFF121214),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFFFD740), width: 2),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0xFFFFD740),
                    offset: Offset(4, 4),
                    blurRadius: 0,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.lock, color: Color(0xFFFFD740), size: 42),
                  const SizedBox(height: 12),
                  const Text(
                    "4-WEEK DEMO COMPLETE",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.8,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "Week 5 and beyond are unlocked in the full edition of Squared Circle Tycoon. View your 4-week summary and get the full game at 10% off.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.emoji_events, color: Colors.black),
                      label: const FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          "VIEW SUMMARY & GET FULL GAME",
                          style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.2,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFFD740),
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      onPressed: () {
                        HapticFeedback.heavyImpact();
                        showDemoCompleteModal(
                          context,
                          gameState,
                          isGateTriggered: true,
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ========================================================================
  // 🎙️ THE DYNAMIC PRE-SHOW DESK PANEL (RESPONSIVE)
  // ========================================================================
  Widget _buildPreShowPanel(dynamic gameState, dynamic rosterState) {
    SponsorshipDeal? eventSponsor;
    try {
      final matchingSponsors = gameState.activeSponsors.where((s) => s.slotTarget == RealEstateSlot.eventName);
      if (matchingSponsors.isNotEmpty) {
        eventSponsor = matchingSponsors.first;
      }
    } catch (_) {}

    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isDesktop = constraints.maxWidth >= kDesktopBreakpoint;

        if (isDesktop) {
          return Scaffold(
            backgroundColor: Colors.black,
            body: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset("assets/images/preshow_desk.png", fit: BoxFit.cover, errorBuilder: (c, e, s) => Container(color: const Color(0xFF121212))),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(begin: Alignment.centerLeft, end: Alignment.centerRight, colors: [Colors.black.withOpacity(0.95), Colors.black.withOpacity(0.8), Colors.transparent], stops: const [0.0, 0.4, 1.0]),
                  ),
                ),
                Row(
                  children: [
                    Expanded(flex: 4, child: _buildPreShowLeftColumn(gameState, eventSponsor, isDesktop)),
                    Expanded(
                      flex: 6,
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.only(right: 32.0, top: 40.0, bottom: 32.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: _buildExpertQuotes(gameState, rosterState), 
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        } else {
          return Scaffold(
            backgroundColor: Colors.black,
            body: Column(
              children: [
                Expanded(
                  flex: 4,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset("assets/images/preshow_desk.png", fit: BoxFit.cover, errorBuilder: (c, e, s) => Container(color: const Color(0xFF121212))),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.black.withOpacity(0.3), Colors.black], stops: const [0.5, 1.0]),
                        ),
                      ),
                      SafeArea(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text("KICKOFF SHOW", style: TextStyle(color: Colors.redAccent, fontSize: 14, fontWeight: FontWeight.w900, letterSpacing: 2.0)),
                              Text(gameState.nextPPVName.toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: 1.0)),
                              if (eventSponsor != null)
                                Padding(padding: const EdgeInsets.only(top: 4.0), child: Text("Presented by ${eventSponsor.sponsorName}", style: const TextStyle(color: Colors.amber, fontSize: 12, fontStyle: FontStyle.italic))),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 6,
                  child: Container(
                    color: Colors.black,
                    width: double.infinity,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildPreShowEnterButton(gameState, context),
                          const SizedBox(height: 24),
                          ..._buildExpertQuotes(gameState, rosterState), 
                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        }
      }
    );
  }

  Widget _buildPreShowLeftColumn(dynamic gameState, SponsorshipDeal? eventSponsor, bool isDesktop) {
    return LayoutBuilder(
      builder: (context, box) {
        return SingleChildScrollView(
          padding: EdgeInsets.all(isDesktop ? 28.0 : 16.0),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: (box.maxHeight - (isDesktop ? 56 : 32)).clamp(0, double.infinity)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("KICKOFF SHOW", style: TextStyle(color: Colors.redAccent, fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 3.0)),
                    const SizedBox(height: 8),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(gameState.nextPPVName.toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
                    ),
                    if (eventSponsor != null)
                      Padding(padding: const EdgeInsets.only(top: 8.0), child: Text("Presented by ${eventSponsor.sponsorName}", style: const TextStyle(color: Colors.amber, fontSize: 16, fontStyle: FontStyle.italic))),
                    const SizedBox(height: 28),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: Colors.white.withOpacity(0.05), border: const Border(left: BorderSide(color: Colors.amber, width: 4))),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("THE STAKES TONIGHT:", style: TextStyle(color: Colors.white54, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 2.0)),
                          SizedBox(height: 8),
                          Text("Premium Live Event", style: TextStyle(color: Colors.amber, fontSize: 20, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                _buildPreShowEnterButton(gameState, context),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPreShowEnterButton(dynamic gameState, BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 65,
      child: ElevatedButton.icon(
        icon: const Icon(Icons.edit_document, color: Colors.black, size: 24),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.amber, 
          foregroundColor: Colors.black, 
          elevation: 10,
          shadowColor: Colors.amber.withOpacity(0.5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))
        ),
        label: const FittedBox(fit: BoxFit.scaleDown, child: Text("ENTER BOOKING HUB", maxLines: 1, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1.5))),
        onPressed: () {
          HapticFeedback.heavyImpact();
          bool missingTv = false;
          bool missingSponsors = false;

          try {
            if (!gameState.isPPV) {
              try { missingTv = gameState.activeTvDeals.isEmpty; } catch (_) {
                try { missingTv = gameState.tvDeals.isEmpty; } catch (_) {
                  try { missingTv = gameState.activeTvDeal == null; } catch (_) { missingTv = false; }
                }
              }
            }
          } catch (_) {}
          try { missingSponsors = gameState.activeSponsors.isEmpty; } catch (_) {}

          if (missingTv || missingSponsors) {
            _showMissingInfrastructureWarning(context, missingTv, missingSponsors);
          } else {
            setState(() { _hasPassedPreShow = true; });
          }
        },
      ),
    );
  }

  List<Widget> _buildExpertQuotes(dynamic gameState, dynamic rosterState) {
    final rng = Random();

    String venueName = gameState.currentVenueDetails['name'] ?? "arena";
    String hostQuote = "Welcome to the ${gameState.nextPPVName} Kickoff! The crowd here at the $venueName is filling in, and anticipation is at an all-time high. Gentlemen, what are we expecting tonight?";

    dynamic topFeud;
    if (rosterState.activeRivalries.isNotEmpty) {
      final sortedFeuds = List<dynamic>.from(rosterState.activeRivalries);
      sortedFeuds.sort((dynamic a, dynamic b) => (b.heat as num).compareTo(a.heat as num));
      topFeud = sortedFeuds.first;
    }
    String deltaQuote;
    if (topFeud != null && topFeud.heat >= 40) {
      deltaQuote = "The build to ${topFeud.wrestlerA.name} vs ${topFeud.wrestlerB.name} has been mechanically sound. It absolutely has to headline tonight, and if the psychology holds up, we are looking at 5 stars.";
    } else {
      deltaQuote = "To be honest, the storylines coming into this event are a bit cold. The promoter is going to have to rely on pure in-ring workrate to justify the pay-per-view price.";
    }

    List<String> smarkQuotes = [
      "Look, I paid good money for these seats. If they don't deliver a clean finish tonight, me and the boys in section 104 are hijacking this show!",
      "If I see one more meaningless draw on this card, I'm canceling my streaming subscription. Give the fans what they want!",
    ];
    if (gameState.venueLevel == 4) {
      smarkQuotes.add("I can't believe they booked a stadium this big. The acoustics are terrible for chants. Better be a good show.");
    }
    if (gameState.cash < 20000) {
      smarkQuotes.add("Rumor on Reddit is management is bouncing checks. They better go all out tonight before the company folds.");
    }
    String smarkQuote = smarkQuotes[rng.nextInt(smarkQuotes.length)];

    List<String> kingQuotes = [
      "SHUCKY DUCKY QUACK QUACK! The electricity in this building is off the charts! It's time to book some magic, boss!",
      "I just walked out of the locker room, and let me tell you, these athletes are ready for WAR tonight! Awwww yeah!",
      "It's Pay-Per-View time! The lights are bright, the stakes are high, and reputations are on the line!"
    ];
    String kingQuote = kingQuotes[rng.nextInt(kingQuotes.length)];

    return [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        margin: const EdgeInsets.only(bottom: 24),
        decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(4)),
        child: const Text("THE EXPERTS PREDICT:", style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 2.0)),
      ),
      _buildExpertAvatarQuote("assets/images/host.png", "Sarah Styles", "Host", hostQuote, Colors.blueAccent),
      _buildExpertAvatarQuote("assets/images/delta.png", "Dave Delta", "Analyst", deltaQuote, Colors.greenAccent),
      _buildExpertAvatarQuote("assets/images/smirk.png", "The NY Smark", "Superfan", smarkQuote, Colors.redAccent),
      _buildExpertAvatarQuote("assets/images/king_t.png", "King T", "Legend", kingQuote, Colors.amber),
    ];
  }

  // ========================================================================
  // 📝 THE MATCH BOOKING INTERFACE (RESPONSIVE)
  // ========================================================================
  Widget _buildBookingInterface(dynamic gameState) {
    String venueBackground;
    switch (gameState.venueLevel) {
      case 4: venueBackground = "assets/images/venue_stadium.png"; break;
      case 3: venueBackground = "assets/images/venue_arena.png"; break;
      case 2: venueBackground = "assets/images/venue_civic.png"; break;
      case 1: 
      default: venueBackground = "assets/images/venue_gym.png"; 
    }

    final int targetSlots = gameState.targetCardSize;
    final bool isCardFull = gameState.currentCard.length >= targetSlots;

    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isDesktop = constraints.maxWidth >= kDesktopBreakpoint;

        if (isDesktop) {
          return Scaffold(
            backgroundColor: Colors.black,
            body: Row(
              children: [
                Expanded(flex: 4, child: Container(decoration: const BoxDecoration(color: Colors.black, border: Border(right: BorderSide(color: Colors.white10))), child: _buildMatchList(gameState, isCardFull, isDesktop))),
                Expanded(
                  flex: 6,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(venueBackground, fit: BoxFit.cover, errorBuilder: (c, e, s) => Container(color: Colors.grey[900])),
                      Container(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.centerLeft, end: Alignment.centerRight, colors: [Colors.black.withOpacity(0.9), Colors.transparent], stops: const [0.0, 0.4]))),
                      if (isCardFull) _buildLiveBroadcastBanner(true),
                    ],
                  ),
                ),
              ],
            ),
          );
        } else {
          return Scaffold(
            backgroundColor: Colors.black,
            body: Column(
              children: [
                Expanded(
                  flex: 4,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(venueBackground, fit: BoxFit.cover, errorBuilder: (c, e, s) => Container(color: Colors.grey[900])),
                      Container(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.black.withOpacity(0.3), Colors.black], stops: const [0.5, 1.0]))),
                      
                      const SafeArea(
                        child: Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.tv, color: Colors.amber, size: 20),
                                  SizedBox(width: 8),
                                  Text("LIVE EVENT CONTROLS", style: TextStyle(color: Colors.amber, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 2.0)),
                                ],
                              ),
                              SizedBox(height: 4),
                              Text("BROADCAST HUB", style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
                            ],
                          ),
                        ),
                      ),
                      if (isCardFull) _buildLiveBroadcastBanner(false),
                    ],
                  ),
                ),
                Expanded(
                  flex: 6,
                  child: Container(
                    color: Colors.black,
                    width: double.infinity,
                    child: _buildMatchList(gameState, isCardFull, isDesktop),
                  ),
                ),
              ],
            ),
          );
        }
      }
    );
  }

  List<String> _cardSlotLabels(bool isPPV) {
    if (isPPV) {
      return const [
        "KICKOFF OPENER",
        "UNDERCARD BOUT 1",
        "UNDERCARD BOUT 2",
        "FEATURED CONTEST",
        "GRUDGE SHOWCASE",
        "CO-MAIN EVENT",
        "MAIN EVENT",
      ];
    }
    return const [
      "OPENING CONTEST",
      "UNDERCARD BOUT",
      "MID-CARD SHOWCASE",
      "CO-MAIN EVENT",
      "MAIN EVENT",
    ];
  }

  // 🚨 ASSISTANT GM: AUTO-FILL OPEN SLOTS (5-Match TV / 7-Match PPV) 🚨
  Future<void> _autoFillOpenSlots() async {
    if (_isAutoBooking) return;
    setState(() => _isAutoBooking = true);

    HapticFeedback.lightImpact();
    final gameState = ref.read(gameProvider);
    final rosterState = ref.read(rosterProvider);
    final gameNotifier = ref.read(gameProvider.notifier);
    final difficulty = ref.read(settingsProvider).difficulty;

    final int targetSlots = gameState.targetCardSize;
    final int existingCount = gameState.currentCard.length;
    if (existingCount >= targetSlots) {
      setState(() => _isAutoBooking = false);
      return;
    }

    // 1. Filter healthy, available roster talent (no injured, IR, holding-out, or retired workers;
    //    Special Attractions save themselves for PPVs unless fallback is needed)
    final List<Wrestler> allHealthy = List<Wrestler>.from(
      rosterState.roster.where(
        (w) => w.companyId == 0 && !w.isOnIR && !w.isInjured && !w.isHoldingOut && !(w.isRetired ?? false),
      ),
    );
    final List<Wrestler> tvEligible = allHealthy.where((w) => w.contractType != ContractType.specialAttraction).toList();
    final List<Wrestler> availablePool =
        (!gameState.isPPV && tvEligible.length >= 2) ? tvEligible : allHealthy;

    if (availablePool.length < 2) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Not enough healthy, available wrestlers to Auto-Fill! (Need at least 2)"),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
      setState(() => _isAutoBooking = false);
      return;
    }

    bool loaderVisible = false;
    if (mounted) {
      loaderVisible = true;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => const Center(child: CircularProgressIndicator(color: Colors.amber)),
      );
    }

    try {
      // Track wrestlers already booked in manual slots so we prioritize fresh unbooked talent
      final Set<String> usedNames = {};
      for (final m in gameState.currentCard) {
        for (final w in m.effectiveParticipants) {
          usedNames.add(w.name);
        }
        if (m.winnerName.isNotEmpty && m.winnerName != "Draw") usedNames.add(m.winnerName);
        if (m.loserName.isNotEmpty && m.loserName != "Unknown" && m.loserName != "Draw") {
          usedNames.add(m.loserName);
        }
      }

      final Set<String> bookedTitleSet = gameState.bookedTitles.where((t) => t.isNotEmpty).toSet();

      final List<db.Rivalry> engineRivalries = rosterState.activeRivalries
          .map(
            (r) => db.Rivalry(
              wrestler1Name: r.wrestlerA.name,
              wrestler2Name: r.wrestlerB.name,
              heat: r.heat,
              status: db.RivalryStatus.active,
            ),
          )
          .toList();

      final sortedFeuds = List<UIRivalry>.from(rosterState.activeRivalries)
        ..sort((a, b) => b.heat.compareTo(a.heat));

      final rng = Random();
      int filledCount = 0;

      for (int slotIndex = existingCount; slotIndex < targetSlots; slotIndex++) {
        await Future.delayed(const Duration(milliseconds: 110));

        final bool isMainEvent = slotIndex == targetSlots - 1;
        final bool isCoMain = slotIndex == targetSlots - 2;

        List<Wrestler> unbooked = availablePool.where((w) => !usedNames.contains(w.name)).toList();

        Wrestler? p1;
        Wrestler? p2;

        // Prioritize hot active rivalry for Main Event / Grudge Showcase if both are available
        if ((isMainEvent || (gameState.isPPV && slotIndex == targetSlots - 3)) && sortedFeuds.isNotEmpty) {
          for (final feud in sortedFeuds) {
            final a = unbooked.where((w) => w.name == feud.wrestlerA.name).firstOrNull;
            final b = unbooked.where((w) => w.name == feud.wrestlerB.name).firstOrNull;
            if (a != null && b != null) {
              p1 = a;
              p2 = b;
              break;
            }
          }
        }

        if (p1 == null || p2 == null) {
          // Choose candidate pool: prefer unbooked healthy wrestlers; if fewer than 2 left, fall back to freshest healthy roster
          List<Wrestler> candidates = unbooked.length >= 2
              ? List<Wrestler>.from(unbooked)
              : List<Wrestler>.from(availablePool);

          if (isMainEvent) {
            candidates.sort((a, b) => b.pop.compareTo(a.pop));
          } else if (isCoMain) {
            candidates.sort((a, b) {
              if (a.isTVChampion != b.isTVChampion) return a.isTVChampion ? -1 : 1;
              return b.pop.compareTo(a.pop);
            });
          } else {
            // Undercard: prioritize neglected / high-stamina talent so the whole roster stays active
            candidates.sort((a, b) {
              final unbookedCmp = (b.weeksUnbooked ?? 0).compareTo(a.weeksUnbooked ?? 0);
              if (unbookedCmp != 0) return unbookedCmp;
              return b.stamina.compareTo(a.stamina);
            });
          }

          p1 = candidates.first;
          // Prefer opposite alignment (Face vs Heel) for better crowd psychology
          final oppositePool = candidates.where((w) => w.id != p1!.id && w.isHeel != p1.isHeel).toList();
          if (oppositePool.isNotEmpty) {
            p2 = oppositePool.first;
          } else {
            p2 = candidates.firstWhere((w) => w.id != p1!.id);
          }
        }

        usedNames.add(p1.name);
        usedNames.add(p2.name);

        MatchType type = MatchType.standard;
        if (gameState.isPPV && (isMainEvent || isCoMain) && rng.nextDouble() < 0.45) {
          final ppvStips = [MatchType.cage, MatchType.ladder, MatchType.hardcore, MatchType.submission];
          type = ppvStips[rng.nextInt(ppvStips.length)];
        } else if (rng.nextDouble() < 0.25) {
          final tvStips = [MatchType.hardcore, MatchType.submission];
          type = tvStips[rng.nextInt(tvStips.length)];
        }

        // Stage championship on Main Event / Co-Main if a champ is involved and title isn't already on the card
        String titleToStage = "";
        if ((isMainEvent || isCoMain) &&
            (p1.isChampion || p2.isChampion) &&
            !bookedTitleSet.contains("World Heavyweight")) {
          titleToStage = "World Heavyweight";
          bookedTitleSet.add(titleToStage);
        } else if ((isMainEvent || isCoMain) &&
            (p1.isTVChampion || p2.isTVChampion) &&
            !bookedTitleSet.contains("Television Title")) {
          titleToStage = "Television Title";
          bookedTitleSet.add(titleToStage);
        }

        double rating = MatchRatingEngine.calculateMatchRating(
          wrestlerA: p1,
          wrestlerB: p2,
          activeRivalries: engineRivalries,
          venueLevel: gameState.venueLevel,
          currentFans: gameState.fans,
          matchType: type,
          isTitleMatch: titleToStage.isNotEmpty,
          difficulty: difficulty,
        );

        final double minFloor = difficulty == "EASY" ? 1.5 : 0.5;
        rating = double.parse(rating.clamp(minFloor, 5.0).toStringAsFixed(1));

        // Calculate winner weighted by pop + ring skill + slight RNG
        final double p1Score = p1.pop + (p1.ringSkill * 0.5) + rng.nextInt(20);
        final double p2Score = p2.pop + (p2.ringSkill * 0.5) + rng.nextInt(20);
        final Wrestler simWinner = p1Score >= p2Score ? p1 : p2;
        final Wrestler simLoser = simWinner.id == p1.id ? p2 : p1;

        String finishType = "Pinfall";
        if (type == MatchType.submission) finishType = "Submission";
        if (type == MatchType.ladder) finishType = "Ladder Retrieval";
        if (type == MatchType.cage) finishType = "Cage Escape";
        if (type == MatchType.hardcore) finishType = rng.nextBool() ? "KO" : "Pinfall";

        final completedMatch = Match()
          ..type = type
          ..rating = rating
          ..winnerName = simWinner.name
          ..loserName = simLoser.name
          ..finishType = finishType
          ..duration = 10 + rng.nextInt(6);

        completedMatch.wrestlers.addAll([p1, p2]);
        completedMatch.inMemoryParticipants.addAll([p1, p2]);

        await ref.read(rosterProvider.notifier).addMatchInteraction(p1.name, p2.name);
        gameNotifier.stageTitleMatch(titleToStage);
        gameNotifier.addMatchToCard(completedMatch);
        filledCount++;
      }

      if (mounted && loaderVisible) {
        Navigator.pop(context);
        loaderVisible = false;
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Assistant GM auto-filled $filledCount open ${filledCount == 1 ? 'slot' : 'slots'}!"),
            backgroundColor: Colors.amber,
          ),
        );
      }
    } catch (e) {
      if (mounted && loaderVisible) {
        Navigator.pop(context);
        loaderVisible = false;
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Auto-Fill failed: $e"),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isAutoBooking = false);
      }
    }
  }

  bool _hasCoMainOvershadowWarning(GameState gameState) {
    if (gameState.currentCard.length < 4) return false;
    final coMain = gameState.currentCard[gameState.currentCard.length - 2];
    final mainEvent = gameState.currentCard.last;
    final coP = coMain.effectiveParticipants;
    final mainP = mainEvent.effectiveParticipants;
    if (coP.length < 2 || mainP.length < 2) return false;
    final int coPop = coP[0].pop + coP[1].pop;
    final int mainPop = mainP[0].pop + mainP[1].pop;
    return coPop > mainPop;
  }

  Widget _buildRivalCounterPlayBanner(GameState gameState) {
    final play = gameState.activeRivalCounterPlay;
    if (play == null) return const SizedBox.shrink();
    final headline = gameState.rivalCounterPlayHeadline ??
        BackstagePlayCatalog.rivalCounterPlayHeadline(play);
    final hint = BackstagePlayCatalog.rivalCounterPlayCounterHint(play);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFEF5350), width: 2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33EF5350),
            offset: Offset(2, 2),
            blurRadius: 0,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.newspaper_rounded, color: Color(0xFFEF5350), size: 15),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  "DIRT SHEET BREAKING NEWS",
                  style: TextStyle(
                    color: Color(0xFFEF5350),
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.3,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            headline,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w900,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            hint,
            style: const TextStyle(
              color: Color(0xFFFFD740),
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPacingWarningBanner() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFD740).withOpacity(0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFFFD740), width: 1.5),
      ),
      child: const Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: Color(0xFFFFD740), size: 18),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              "PACING WARNING: Co-Main star power exceeds your Main Event (-15% Show Pacing penalty).",
              style: TextStyle(
                color: Color(0xFFFFD740),
                fontSize: 11,
                fontWeight: FontWeight.w900,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openBackstageBriefcase(BuildContext context) {
    HapticFeedback.selectionClick();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _BackstageBriefcaseSheet(),
    );
  }

  Widget _buildBackstagePlayButton(GameState gameState) {
    final activePlay = gameState.activePlayThisWeek;
    final int count = gameState.briefcasePlays.length;

    if (activePlay != null) {
      final spec = BackstagePlayCatalog.forType(activePlay);
      final Color accent =
          spec.isDirty ? const Color(0xFFEF5350) : const Color(0xFF26A69A);
      return OutlinedButton.icon(
        icon: Icon(Icons.bolt_rounded, color: accent, size: 18),
        label: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            "ARMED: ${spec.title.toUpperCase()}",
            maxLines: 1,
            style: TextStyle(
              color: accent,
              fontWeight: FontWeight.w900,
              fontSize: 11,
              letterSpacing: 0.6,
            ),
          ),
        ),
        style: OutlinedButton.styleFrom(
          backgroundColor: accent.withOpacity(0.12),
          side: BorderSide(color: accent, width: 1.8),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        onPressed: () => _openBackstageBriefcase(context),
      );
    }

    return OutlinedButton.icon(
      icon: const Icon(Icons.work_outline_rounded, color: Color(0xFFFFD740), size: 18),
      label: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          "PLAY A CARD ($count/3)",
          maxLines: 1,
          style: const TextStyle(
            color: Color(0xFFFFD740),
            fontWeight: FontWeight.w900,
            fontSize: 12,
            letterSpacing: 0.8,
          ),
        ),
      ),
      style: OutlinedButton.styleFrom(
        backgroundColor: const Color(0xFF1E1E1E),
        side: const BorderSide(color: Color(0xFFFFD740), width: 1.8),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      onPressed: () => _openBackstageBriefcase(context),
    );
  }

  Widget _buildMatchList(GameState gameState, bool isCardFull, bool isDesktop) {
    final List<String> slotLabels = _cardSlotLabels(gameState.isPPV == true);
    final int targetSlots = slotLabels.length;
    final int bookedCount = gameState.currentCard.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isDesktop)
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24.0, 20.0, 24.0, 14.0),
              child: Row(
                children: [
                  const Icon(Icons.tv, color: Colors.amber),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        gameState.isPPV ? "${gameState.nextPPVName.toUpperCase()} (PPV)" : "BROADCAST HUB",
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1.5),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.only(left: 16.0, right: 16.0, top: isDesktop ? 0 : 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (gameState.activeRivalCounterPlay != null)
                  _buildRivalCounterPlayBanner(gameState),
                if (_hasCoMainOvershadowWarning(gameState))
                  _buildPacingWarningBanner(),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        "OFFICIAL CARD ($bookedCount/$targetSlots)",
                        style: TextStyle(color: Colors.amber[700], fontWeight: FontWeight.bold, letterSpacing: 1.0, fontSize: 11),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (!isCardFull)
                      TextButton.icon(
                        icon: const Icon(Icons.auto_awesome, color: Colors.amber, size: 14),
                        label: const Text(
                          "AUTO-FILL OPEN SLOTS",
                          maxLines: 1,
                          style: TextStyle(color: Colors.amber, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 0.5),
                        ),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          backgroundColor: Colors.amber.withOpacity(0.12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                            side: const BorderSide(color: Colors.amber),
                          ),
                        ),
                        onPressed: _isAutoBooking ? null : _autoFillOpenSlots,
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                ...List.generate(targetSlots, (i) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10.0),
                    child: _buildMatchSlot(context, gameState, i + 1, slotLabels[i], i),
                  );
                }),
                const SizedBox(height: 16),
                if (isCardFull)
                  Row(
                    children: [
                      Expanded(flex: 5, child: _buildBackstagePlayButton(gameState)),
                      const SizedBox(width: 10),
                      Expanded(flex: 5, child: _buildGoLiveButton(gameState)),
                    ],
                  )
                else
                  SizedBox(
                    width: double.infinity,
                    child: _buildBackstagePlayButton(gameState),
                  ),
                const SizedBox(height: 40), 
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLiveBroadcastBanner(bool isDesktop) {
    return SafeArea(
      child: Align(
        alignment: isDesktop ? Alignment.bottomRight : Alignment.topLeft,
        child: Padding(
          padding: isDesktop ? const EdgeInsets.all(40.0) : const EdgeInsets.only(top: 16.0, left: 16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: isDesktop ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.videocam, size: 24, color: Colors.redAccent),
                  SizedBox(width: 8),
                  Text("READY TO AIR", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.redAccent, letterSpacing: 1.5)),
                ],
              ),
              const SizedBox(height: 4),
              Text("LIVE BROADCAST", style: TextStyle(fontSize: isDesktop ? 28 : 20, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 1.5)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGoLiveButton(GameState gameState) {
    return ElevatedButton.icon(
      icon: const Icon(Icons.videocam, color: Colors.white, size: 18),
      label: const FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          "GO LIVE!",
          maxLines: 1,
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: Colors.white, letterSpacing: 0.8),
        ),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.red[800], 
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      onPressed: () => _executeShow(gameState),
    );
  }

  Future<void> _executeShow(GameState gameState) async {
    if (kDemoMode && gameState.week > kDemoMaxWeeks) {
      if (context.mounted) {
        showDemoCompleteModal(
          context,
          ref.read(gameProvider),
          isGateTriggered: true,
        );
      }
      return;
    }
    HapticFeedback.heavyImpact();
    ref.read(soundProvider).playSound("bell.mp3");

    if (!context.mounted) return;
    
    final rosterState = ref.read(rosterProvider);
    final notifier = ref.read(gameProvider.notifier);
    final rosterNotifier = ref.read(rosterProvider.notifier);
    final currentGameState = ref.read(gameProvider);
    
    bool isSeasonFinale = currentGameState.week == 52;
    bool isCareerFinale = currentGameState.year == 3 && currentGameState.week == 52; 
    
    final completedCardToPass = List<Match>.from(currentGameState.currentCard); 
    final socialFeed = SocialFeedGenerator.generateLivingFeed(currentGameState.currentCard, currentGameState);

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => _buildSocialFeedDialog(context, socialFeed),
    );
    
    if (!context.mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => const Center(child: CircularProgressIndicator(color: Colors.redAccent)),
    );

    try {
      // 🚨 NEW ORGANIC FEUD LOGIC TRIGGERED HERE 🚨
      await rosterNotifier.evaluateShowForNewFeuds(completedCardToPass);

      // Wave 2 Exact Order: prepareWeeklyShow BEFORE processWeek, runAIPoachAndSignings AFTER processWeek
      await ref.read(rivalProvider.notifier).prepareWeeklyShow(
        backroomTampering:
            currentGameState.activePlayThisWeek == BackstagePlayType.backroomTampering,
      );
      await ref.read(newsProvider.notifier).generateWeeklyNews(completedCardToPass, rosterState.roster);
      
      await notifier.processWeek(rosterState.roster);

      await ref.read(rivalProvider.notifier).runAIPoachAndSignings(
        poachAggressionBoostWeeks:
            ref.read(gameProvider).rivalPoachAggressionBoostWeeks,
      );
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context);
        if (kDemoMode && e.toString().contains("DEMO_LIMIT_REACHED")) {
          showDemoCompleteModal(
            context,
            ref.read(gameProvider),
            isGateTriggered: true,
          );
          return;
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Show execution stopped: $e"), backgroundColor: Colors.redAccent),
        );
      }
      return;
    }
    
    final updatedGameState = ref.read(gameProvider);

    if (context.mounted) {
      Navigator.pop(context); 

      if (updatedGameState.cash < 0) {
        await Navigator.pushAndRemoveUntil(
            context, 
            MaterialPageRoute(builder: (_) => const BankruptcyScreen()), 
            (route) => false 
        );
        return; 
      } 
      else if (isCareerFinale) {
        await Navigator.push(context, MaterialPageRoute(builder: (_) => const EndGameScreen()));
      } else if (isSeasonFinale) {
        await Navigator.push(context, MaterialPageRoute(builder: (_) => const SeasonRecapScreen()));
      } else {
        await Navigator.push(context, MaterialPageRoute(builder: (_) => PostShowRecapScreen(completedCard: completedCardToPass)));
      }

      if (mounted) {
        setState(() { _hasPassedPreShow = false; });
      }
    }
  }

  Widget _buildMatchSlot(BuildContext context, GameState gameState, int index, String label, int listIndex) {
    Match? bookedMatch;
    if (gameState.currentCard.length > listIndex) bookedMatch = gameState.currentCard[listIndex];
    bool isBooked = bookedMatch != null;
    
    String matchTitle = "EMPTY SLOT";
    String statusText = "Tap to book segment";
    Color titleColor = Colors.white24;
    final List<Wrestler> participants =
        bookedMatch != null ? bookedMatch.effectiveParticipants : const [];

    if (isBooked) {
      if (bookedMatch.rating > 0) {
          matchTitle = bookedMatch.winnerName.isNotEmpty ? "Winner: ${bookedMatch.winnerName}" : "Draw / No Contest";
          statusText = "${bookedMatch.rating} Stars";
          titleColor = Colors.greenAccent; 
      } else if (participants.isNotEmpty) {
         try {
            String p1 = participants[0].name;
            String p2 = participants.length > 1 ? participants[1].name : "???";
            matchTitle = "$p1 vs $p2";
            statusText = "${bookedMatch.type.name.toUpperCase()} MATCH";
            titleColor = Colors.white;
         } catch (e) {
            matchTitle = "Error Loading Names";
            titleColor = Colors.red;
         }
      } 
    }

    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        if (!isBooked) Navigator.push(context, MaterialPageRoute(builder: (_) => BookingScreen(segmentLabel: label)));
      },
      child: Container(
        height: 90, padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: const Color(0xFF1E1E1E), borderRadius: BorderRadius.circular(8), border: Border.all(color: isBooked ? const Color(0xFFFFD740) : Colors.white10)),
        child: Row(
          children: [
            CircleAvatar(radius: 14, backgroundColor: isBooked ? const Color(0xFFFFD740) : Colors.grey[800], child: Text("$index", style: const TextStyle(color: Colors.black, fontSize: 12, fontWeight: FontWeight.bold))),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(label, style: const TextStyle(color: Colors.grey, fontSize: 10, letterSpacing: 1.0)),
                  const SizedBox(height: 4),
                  if (isBooked && participants.isNotEmpty)
                    Row(
                      children: [
                        ...participants.take(2).map((w) => Padding(padding: const EdgeInsets.only(right: 6.0), child: WrestlerAvatar(wrestler: w, radius: 12))),
                        Expanded(child: Text(matchTitle, style: TextStyle(color: titleColor, fontWeight: FontWeight.bold, fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis)),
                      ],
                    )
                  else
                    Text(matchTitle, style: TextStyle(color: titleColor, fontWeight: FontWeight.bold, fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text(statusText, style: const TextStyle(color: Colors.amber, fontSize: 12)),
                ],
              ),
            ),
            if (!isBooked) const Icon(Icons.add, color: Colors.blueAccent) else const Icon(Icons.check_circle, color: Colors.green),
          ],
        ),
      ),
    );
  }

  void _showMissingInfrastructureWarning(BuildContext context, bool missingTv, bool missingSponsors) {
    String warningMessage = "You are about to run a show with massive infrastructure gaps. This will result in heavy financial losses!\n\n";
    if (missingTv) warningMessage += "• NO ACTIVE TV DEAL: You will not receive any broadcast revenue.\n";
    if (missingSponsors) warningMessage += "• NO ACTIVE SPONSORS: You are leaving thousands of dollars in ad revenue on the table.";

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: Colors.redAccent, width: 2)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.redAccent, size: 28),
            SizedBox(width: 10),
            Expanded(
              child: Text("WARNING: REVENUE LOSS", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 0.8)),
            ),
          ],
        ),
        content: Text(warningMessage, style: const TextStyle(color: Colors.white70, height: 1.5)),
        actions: [
          TextButton(child: const Text("GO FIX IT", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), onPressed: () => Navigator.pop(ctx)),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent.withOpacity(0.2), foregroundColor: Colors.redAccent, elevation: 0),
            child: const Text("PROCEED ANYWAY", style: TextStyle(fontWeight: FontWeight.bold)),
            onPressed: () { Navigator.pop(ctx); setState(() { _hasPassedPreShow = true; }); },
          ),
        ],
      ),
    );
  }

  Widget _buildExpertAvatarQuote(String imagePath, String name, String role, String quote, Color brandColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(role.toUpperCase(), style: const TextStyle(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.0)),
                    const SizedBox(width: 8),
                    Text(name.toUpperCase(), style: TextStyle(color: brandColor, fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: 1.0)),
                  ],
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.85),
                    border: Border.all(color: brandColor.withOpacity(0.3), width: 1.5),
                    borderRadius: const BorderRadius.only(topLeft: Radius.circular(16), bottomLeft: Radius.circular(16), bottomRight: Radius.circular(16)),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 10, offset: const Offset(0, 5))],
                  ),
                  child: Text('"$quote"', style: const TextStyle(color: Colors.white, fontStyle: FontStyle.italic, height: 1.5, fontSize: 13), textAlign: TextAlign.right),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Container(
            width: 50, height: 50,
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: brandColor, width: 2), color: const Color(0xFF1E1E1E), boxShadow: [BoxShadow(color: brandColor.withOpacity(0.3), blurRadius: 10)]),
            child: ClipOval(
              child: Image.asset(imagePath, fit: BoxFit.cover, alignment: const Alignment(0.0, -0.6), errorBuilder: (c, e, s) => Center(child: Text(name[0], style: TextStyle(color: brandColor, fontWeight: FontWeight.w900, fontSize: 20)))),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSocialFeedDialog(BuildContext context, List<String> feed) {
    return AlertDialog(
      backgroundColor: const Color(0xFF121212),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: Colors.white10)),
      title: const Row(children: [Icon(Icons.tag, color: Colors.blueAccent), SizedBox(width: 10), Expanded(child: Text("SOCIAL FEED REACTION", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)))]),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView.builder(
          shrinkWrap: true, itemCount: feed.length,
          itemBuilder: (ctx, i) => Container(margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: const Color(0xFF1E1E1E), borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.white12)), child: Text(feed[i], style: const TextStyle(color: Colors.white70, height: 1.4))),
        ),
      ),
      actions: [SizedBox(width: double.infinity, child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.amber, foregroundColor: Colors.black, padding: const EdgeInsets.symmetric(vertical: 16)), onPressed: () => Navigator.pop(context), child: const Text("VIEW OFFICIAL RESULTS", style: TextStyle(fontWeight: FontWeight.bold))))]
    );
  }
}

class _BackstageBriefcaseSheet extends ConsumerStatefulWidget {
  const _BackstageBriefcaseSheet();

  @override
  ConsumerState<_BackstageBriefcaseSheet> createState() =>
      _BackstageBriefcaseSheetState();
}

class _BackstageBriefcaseSheetState
    extends ConsumerState<_BackstageBriefcaseSheet> {
  BackstagePlayCategory? _selectedCategory; // null = ALL
  int? _selectedPromoMatchIndex;
  final Set<int> _selectedIceBathIds = {};
  int? _selectedHoldoutId;
  bool _isActivating = false;

  String _formatMoney(int value) {
    return value.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
  }

  String? _disabledReason(
    BackstagePlaySpec spec,
    GameState gameState,
    List<int> promoIndices,
    List<Wrestler> activeRoster,
    List<Wrestler> holdouts,
  ) {
    if (gameState.activePlayThisWeek != null) {
      return "ALREADY ARMED THIS WEEK";
    }
    if (spec.isPpvCycleLimited &&
        gameState.lastPpvCycleHeavyPlayUsed == gameState.currentPpvCycle) {
      return "PPV-CYCLE LOCKED (1 PER 4 WKS)";
    }
    if (spec.cost > gameState.cash) {
      return "INSUFFICIENT FUNDS (\$${_formatMoney(spec.cost)})";
    }
    if (spec.requiresPromoSlot) {
      if (promoIndices.isEmpty) {
        return "NO PROMO SLOT BOOKED";
      }
      if (_selectedPromoMatchIndex == null ||
          !promoIndices.contains(_selectedPromoMatchIndex)) {
        return "SELECT A PROMO SLOT";
      }
    }
    if (spec.requiresRosterTargets) {
      if (activeRoster.isEmpty) {
        return "NO ACTIVE ROSTER STARS";
      }
      if (_selectedIceBathIds.isEmpty) {
        return "SELECT 1–3 STARS";
      }
    }
    if (spec.requiresHoldoutTarget) {
      if (holdouts.isEmpty) {
        return "NO ACTIVE HOLDOUTS";
      }
      if (_selectedHoldoutId == null ||
          !holdouts.any((w) => w.id == _selectedHoldoutId)) {
        return "SELECT 1 HOLDOUT STAR";
      }
    }
    return null;
  }

  Future<void> _activate(BackstagePlaySpec spec) async {
    if (_isActivating) return;
    setState(() => _isActivating = true);
    HapticFeedback.heavyImpact();

    List<int> targetIds = const [];
    if (spec.requiresRosterTargets) {
      targetIds = _selectedIceBathIds.toList();
    } else if (spec.requiresHoldoutTarget && _selectedHoldoutId != null) {
      targetIds = [_selectedHoldoutId!];
    }

    final result = await ref.read(gameProvider.notifier).activateBackstagePlay(
          spec.type,
          targetMatchIndex:
              spec.requiresPromoSlot ? _selectedPromoMatchIndex : null,
          targetWrestlerIds: targetIds,
        );

    if (!mounted) return;
    setState(() => _isActivating = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result.message),
        backgroundColor:
            result.ok ? const Color(0xFF26A69A) : const Color(0xFFEF5350),
      ),
    );
    if (result.ok) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final gameState = ref.watch(gameProvider);
    final rosterState = ref.watch(rosterProvider);

    final activeRoster = rosterState.roster
        .where((w) => w.companyId == 0 && !w.isOnIR && !(w.isRetired ?? false))
        .toList()
      ..sort((a, b) => a.stamina.compareTo(b.stamina));
    final holdouts = activeRoster.where((w) => w.isHoldingOut).toList();

    final List<int> promoIndices = [];
    for (int i = 0; i < gameState.currentCard.length; i++) {
      if (gameState.currentCard[i].type == MatchType.promo) {
        promoIndices.add(i);
      }
    }
    if (promoIndices.isNotEmpty &&
        (_selectedPromoMatchIndex == null ||
            !promoIndices.contains(_selectedPromoMatchIndex))) {
      _selectedPromoMatchIndex = promoIndices.first;
    }
    if (holdouts.isNotEmpty &&
        (_selectedHoldoutId == null ||
            !holdouts.any((w) => w.id == _selectedHoldoutId))) {
      _selectedHoldoutId = holdouts.first.id;
    }

    // Group owned plays preserving briefcase order + counts
    final Map<BackstagePlayType, int> ownedCounts = {};
    for (final p in gameState.briefcasePlays) {
      ownedCounts[p] = (ownedCounts[p] ?? 0) + 1;
    }
    final filteredOwned = ownedCounts.keys.where((type) {
      if (_selectedCategory == null) return true;
      return BackstagePlayCatalog.forType(type).category == _selectedCategory;
    }).toList();

    return DraggableScrollableSheet(
      initialChildSize: 0.78,
      minChildSize: 0.45,
      maxChildSize: 0.94,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Color(0xFF121212),
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            border: Border(
              top: BorderSide(color: Color(0xFFFFD740), width: 2),
              left: BorderSide(color: Color(0xFFFFD740), width: 1),
              right: BorderSide(color: Color(0xFFFFD740), width: 1),
            ),
          ),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 14, 14, 10),
                child: Row(
                  children: [
                    const Icon(Icons.work_outline_rounded,
                        color: Color(0xFFFFD740), size: 22),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "BACKSTAGE BRIEFCASE (${gameState.briefcasePlays.length}/3)",
                            style: const TextStyle(
                              color: Color(0xFFFFD740),
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.3,
                            ),
                          ),
                          Text(
                            "Cash: \$${_formatMoney(gameState.cash)} • Win Streak: ${gameState.ratingsWarWinStreak}/3",
                            style: const TextStyle(
                              color: Colors.white60,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white54),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),

              // Active armed play status strip
              if (gameState.activePlayThisWeek != null)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF26A69A).withOpacity(0.14),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFF26A69A)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.bolt_rounded,
                          color: Color(0xFF26A69A), size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          "ARMED THIS WEEK: ${BackstagePlayCatalog.forType(gameState.activePlayThisWeek!).title.toUpperCase()}",
                          style: const TextStyle(
                            color: Color(0xFF26A69A),
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.7,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              // Category Filter Pills
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    _buildCategoryPill(null, "ALL"),
                    const SizedBox(width: 8),
                    _buildCategoryPill(
                        BackstagePlayCategory.sabotage, "SABOTAGE"),
                    const SizedBox(width: 8),
                    _buildCategoryPill(
                        BackstagePlayCategory.showBooster, "SHOW BOOSTER"),
                    const SizedBox(width: 8),
                    _buildCategoryPill(
                        BackstagePlayCategory.lockerRoom, "LOCKER ROOM"),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              const Divider(color: Colors.white12, height: 1),

              Expanded(
                child: filteredOwned.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.work_off_outlined,
                                  color: Colors.white24, size: 42),
                              const SizedBox(height: 10),
                              Text(
                                gameState.briefcasePlays.isEmpty
                                    ? "BRIEFCASE EMPTY"
                                    : "NO PLAYS IN THIS CATEGORY",
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1.2,
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                "Earn new Backstage Plays at the end of every PPV week (every 4 weeks) or by hitting a 3-week Ratings War win streak.",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    color: Colors.white54,
                                    fontSize: 11,
                                    height: 1.4),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.builder(
                        controller: scrollController,
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                        itemCount: filteredOwned.length,
                        itemBuilder: (context, index) {
                          final type = filteredOwned[index];
                          final spec = BackstagePlayCatalog.forType(type);
                          final int copies = ownedCounts[type] ?? 1;
                          return _buildPlayCard(
                            spec: spec,
                            copies: copies,
                            gameState: gameState,
                            promoIndices: promoIndices,
                            activeRoster: activeRoster,
                            holdouts: holdouts,
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCategoryPill(BackstagePlayCategory? category, String label) {
    final bool selected = _selectedCategory == category;
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          color: selected ? Colors.black : Colors.white70,
          fontSize: 10,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.8,
        ),
      ),
      selected: selected,
      selectedColor: const Color(0xFFFFD740),
      backgroundColor: const Color(0xFF1E1E1E),
      side: BorderSide(
        color: selected ? const Color(0xFFFFD740) : Colors.white12,
      ),
      onSelected: (_) {
        HapticFeedback.selectionClick();
        setState(() => _selectedCategory = category);
      },
    );
  }

  Widget _buildPlayCard({
    required BackstagePlaySpec spec,
    required int copies,
    required GameState gameState,
    required List<int> promoIndices,
    required List<Wrestler> activeRoster,
    required List<Wrestler> holdouts,
  }) {
    final Color alignmentColor =
        spec.isDirty ? const Color(0xFFEF5350) : const Color(0xFF26A69A);
    final bool isPpvLocked = spec.isPpvCycleLimited &&
        gameState.lastPpvCycleHeavyPlayUsed == gameState.currentPpvCycle;
    final String? disabledReason = _disabledReason(
      spec,
      gameState,
      promoIndices,
      activeRoster,
      holdouts,
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: disabledReason == null
              ? const Color(0xFFFFD740).withOpacity(0.65)
              : Colors.white12,
          width: 1.6,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  copies > 1
                      ? "${spec.title.toUpperCase()} (x$copies)"
                      : spec.title.toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFD740).withOpacity(0.14),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: const Color(0xFFFFD740)),
                ),
                child: Text(
                  spec.cost == 0 ? "FREE" : "\$${_formatMoney(spec.cost)}",
                  style: const TextStyle(
                    color: Color(0xFFFFD740),
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    fontFamily: "Monospace",
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _miniPill(
                BackstagePlayCatalog.categoryLabel(spec.category),
                Colors.white70,
              ),
              _miniPill(
                spec.isDirty ? "DIRTY" : "CLEAN",
                alignmentColor,
              ),
              if (spec.isPpvCycleLimited)
                _miniPill(
                  isPpvLocked ? "PPV-CYCLE LOCKED" : "1/PPV CYCLE",
                  isPpvLocked
                      ? const Color(0xFFEF5350)
                      : const Color(0xFFFFD740),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            spec.shortEffect,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            "Risk: ${spec.riskNote}",
            style: TextStyle(
              color: spec.isDirty ? const Color(0xFFEF5350) : Colors.white60,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            spec.flavorLine,
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 10,
              fontStyle: FontStyle.italic,
            ),
          ),

          // Inline Promo Slot Picker
          if (spec.requiresPromoSlot) ...[
            const SizedBox(height: 10),
            const Text(
              "TARGET PROMO SEGMENT:",
              style: TextStyle(
                color: Color(0xFFFFD740),
                fontSize: 9,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.9,
              ),
            ),
            const SizedBox(height: 6),
            if (promoIndices.isEmpty)
              const Text(
                "Book a Promo segment on your card first to arm Off-Script Shoot Promo.",
                style: TextStyle(color: Color(0xFFEF5350), fontSize: 10),
              )
            else
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: promoIndices.map((slotIdx) {
                  final m = gameState.currentCard[slotIdx];
                  final selected = _selectedPromoMatchIndex == slotIdx;
                  final label =
                      "Slot ${slotIdx + 1}: ${m.winnerName.isNotEmpty ? m.winnerName : 'Promo'}";
                  return ChoiceChip(
                    label: Text(
                      label,
                      style: TextStyle(
                        color: selected ? Colors.black : Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    selected: selected,
                    selectedColor: const Color(0xFFFFD740),
                    backgroundColor: const Color(0xFF121212),
                    onSelected: (_) =>
                        setState(() => _selectedPromoMatchIndex = slotIdx),
                  );
                }).toList(),
              ),
          ],

          // Inline Roster Picker (1–3 stars for Ice Baths)
          if (spec.requiresRosterTargets) ...[
            const SizedBox(height: 10),
            Text(
              "SELECT 1–3 ROSTER STARS (${_selectedIceBathIds.length}/3 SELECTED):",
              style: const TextStyle(
                color: Color(0xFF26A69A),
                fontSize: 9,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.9,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: activeRoster.take(12).map((w) {
                final selected = _selectedIceBathIds.contains(w.id);
                return FilterChip(
                  label: Text(
                    "${w.name} (${w.stamina}% STA)",
                    style: TextStyle(
                      color: selected ? Colors.black : Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  selected: selected,
                  selectedColor: const Color(0xFF26A69A),
                  backgroundColor: const Color(0xFF121212),
                  checkmarkColor: Colors.black,
                  onSelected: (checked) {
                    setState(() {
                      if (checked) {
                        if (_selectedIceBathIds.length < spec.maxTargets) {
                          _selectedIceBathIds.add(w.id);
                        }
                      } else {
                        _selectedIceBathIds.remove(w.id);
                      }
                    });
                  },
                );
              }).toList(),
            ),
          ],

          // Inline Holdout Picker (1 holdout star for Under-the-Table Envelope)
          if (spec.requiresHoldoutTarget) ...[
            const SizedBox(height: 10),
            const Text(
              "TARGET HOLDOUT STAR:",
              style: TextStyle(
                color: Color(0xFFEF5350),
                fontSize: 9,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.9,
              ),
            ),
            const SizedBox(height: 6),
            if (holdouts.isEmpty)
              const Text(
                "No wrestlers are currently holding out.",
                style: TextStyle(color: Colors.white54, fontSize: 10),
              )
            else
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: holdouts.map((w) {
                  final selected = _selectedHoldoutId == w.id;
                  return ChoiceChip(
                    label: Text(
                      "${w.name} (POP ${w.pop})",
                      style: TextStyle(
                        color: selected ? Colors.black : Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    selected: selected,
                    selectedColor: const Color(0xFFEF5350),
                    backgroundColor: const Color(0xFF121212),
                    onSelected: (_) =>
                        setState(() => _selectedHoldoutId = w.id),
                  );
                }).toList(),
              ),
          ],

          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: disabledReason == null
                    ? const Color(0xFFFFD740)
                    : Colors.white10,
                foregroundColor:
                    disabledReason == null ? Colors.black : Colors.white38,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              onPressed: (disabledReason == null && !_isActivating)
                  ? () => _activate(spec)
                  : null,
              child: Text(
                disabledReason ??
                    (spec.isImmediateLockerRoom
                        ? "EXECUTE NOW"
                        : "ARM FOR THIS SHOW"),
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 11,
                  letterSpacing: 1.0,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniPill(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.14),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withOpacity(0.6)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 9,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}