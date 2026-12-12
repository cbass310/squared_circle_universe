import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants.dart';
import '../../../logic/promoter_provider.dart';
import '../../../logic/game_state_provider.dart';
import '../../../data/models/wrestler.dart';
import '../../components/wrestler_avatar.dart';
import '../../components/tv_watermark.dart';

class DevelopmentScreen extends ConsumerStatefulWidget {
  const DevelopmentScreen({super.key});

  @override
  ConsumerState<DevelopmentScreen> createState() => _DevelopmentScreenState();
}

class _DevelopmentScreenState extends ConsumerState<DevelopmentScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  Wrestler? _selectedA;
  Wrestler? _selectedB;
  bool _isMentorMode = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  String _formatMoney(int value) {
    return value.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]},',
        );
  }

  String _getPotentialGrade(int potential) {
    if (potential >= 92) return "A+";
    if (potential >= 86) return "A";
    if (potential >= 78) return "B";
    if (potential >= 70) return "C";
    if (potential >= 60) return "D";
    return "F";
  }

  int _getAcademyUpgradeCost(int currentLevel) {
    if (currentLevel == 1) return 25000;
    if (currentLevel == 2) return 100000;
    if (currentLevel == 3) return 250000;
    return 0;
  }

  String _getAcademyTierName(int level) {
    switch (level) {
      case 4:
        return "GLOBAL FLAGSHIP ACADEMY";
      case 3:
        return "PRO PERFORMANCE CENTER";
      case 2:
        return "REGIONAL DOJO";
      case 1:
      default:
        return "BACKYARD TRAINING RING";
    }
  }

  String _getAcademyTierPerks(int level) {
    switch (level) {
      case 4:
        return "Upkeep \$15,000/wk • Up to 12 trainees/wk • Poach Protection (6-wk window) • +5 Prospect Ceilings • Mentor Clinic & Elite Growth (+4)";
      case 3:
        return "Upkeep \$7,500/wk • 6 trainees/wk • Specialized Coaches (Promo, Technical, Brawler, High-Flyer) • Conditioning & Pro Sparring";
      case 2:
        return "Upkeep \$3,000/wk • 4 trainees/wk • Faster Stat Growth (+3) • 2 Injury Rehab Slots (2x Recovery) • Gimmick Refresh";
      case 1:
      default:
        return "Upkeep \$1,000/wk • 2 trainees/wk • Basic Drills (+2) & Sparring";
    }
  }

  String _coachLabel(String? coachKey) {
    switch (coachKey) {
      case "PROMO":
        return "PROMO COACH (+2 Mic / +1 Pop)";
      case "TECHNICAL":
        return "TECHNICAL COACH (+2 Ring / Conditioning)";
      case "BRAWLER":
        return "BRAWLER COACH (+2 Ring / +1 Pop)";
      case "HIGH_FLYER":
        return "HIGH-FLYER COACH (+2 Ring / +10 Stamina)";
      default:
        return "NO COACH ASSIGNED";
    }
  }

  @override
  Widget build(BuildContext context) {
    final rosterState = ref.watch(rosterProvider);
    final gameState = ref.watch(gameProvider);

    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isDesktop = constraints.maxWidth >= kDesktopBreakpoint;

        if (isDesktop) {
          return Scaffold(
            backgroundColor: Colors.black,
            body: Row(
              children: [
                Expanded(
                  flex: 5,
                  child: _buildDashboard(gameState, rosterState, true),
                ),
                Expanded(
                  flex: 5,
                  child: _buildArtworkPane(gameState, isMobile: false),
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
                  flex: 3,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      _buildArtworkPane(gameState, isMobile: true),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withOpacity(0.25),
                              Colors.black,
                            ],
                            stops: const [0.4, 1.0],
                          ),
                        ),
                      ),
                      SafeArea(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.school,
                                      color: Colors.blueAccent, size: 20),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      "LVL ${gameState.techAcademy} • ${_getAcademyTierName(gameState.techAcademy)}",
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.blueAccent,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 1.4,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              const FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  "SCW ACADEMY",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 26,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 1.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 7,
                  child: Container(
                    color: Colors.black,
                    width: double.infinity,
                    child: _buildDashboard(gameState, rosterState, false),
                  ),
                ),
              ],
            ),
          );
        }
      },
    );
  }

  Widget _buildDashboard(
      GameState gameState, RosterState rosterState, bool isDesktop) {
    final int readyCount =
        rosterState.academyProspects.where((p) => p.isMainRosterReady).length;

    return Container(
      decoration: BoxDecoration(
        color: isDesktop ? const Color(0xFF121212) : Colors.black,
        border: isDesktop
            ? const Border(right: BorderSide(color: Colors.white10, width: 1))
            : null,
      ),
      child: Column(
        children: [
          if (isDesktop)
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
                child: Row(
                  children: [
                    const Icon(Icons.school, color: Colors.blueAccent, size: 26),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "SCW ACADEMY",
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ),
                    ),
                    if (readyCount > 0)
                      Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.greenAccent.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                              color: Colors.greenAccent.withOpacity(0.6)),
                        ),
                        child: Text(
                          "$readyCount READY",
                          style: const TextStyle(
                            color: Colors.greenAccent,
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.blueAccent.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                            color: Colors.blueAccent.withOpacity(0.5)),
                      ),
                      child: Text(
                        "LVL ${gameState.techAcademy}/4",
                        style: const TextStyle(
                          color: Colors.blueAccent,
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Container(
            color: Colors.black,
            child: TabBar(
              dividerColor: Colors.transparent,
              controller: _tabController,
              indicatorColor: Colors.blueAccent,
              indicatorWeight: 3,
              labelColor: Colors.blueAccent,
              unselectedLabelColor: Colors.white54,
              labelPadding: const EdgeInsets.symmetric(horizontal: 4),
              labelStyle: const TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 10,
                letterSpacing: 1.1,
              ),
              tabs: const [
                Tab(child: FittedBox(fit: BoxFit.scaleDown, child: Text("FACILITY"))),
                Tab(child: FittedBox(fit: BoxFit.scaleDown, child: Text("SCOUTING"))),
                Tab(child: FittedBox(fit: BoxFit.scaleDown, child: Text("TRAINING"))),
                Tab(child: FittedBox(fit: BoxFit.scaleDown, child: Text("SPARRING"))),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildFacilityAndProspectsTab(gameState, rosterState),
                _buildScoutingTab(gameState, rosterState),
                _buildTrainingTab(rosterState, gameState),
                _buildSparringTab(rosterState, gameState),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildArtworkPane(GameState gameState, {required bool isMobile}) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          "assets/images/gym_background.png",
          fit: BoxFit.cover,
          alignment: isMobile ? const Alignment(0.0, -0.25) : Alignment.center,
          errorBuilder: (c, e, s) => Container(color: const Color(0xFF151515)),
        ),
        if (!isMobile)
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Colors.black.withOpacity(0.82),
                  Colors.black.withOpacity(0.28),
                  Colors.transparent,
                ],
                stops: const [0.0, 0.35, 1.0],
              ),
            ),
          ),
        if (!isMobile)
          Positioned(
            left: 24,
            bottom: 24,
            right: 24,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.78),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.blueAccent.withOpacity(0.4)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "LVL ${gameState.techAcademy}: ${_getAcademyTierName(gameState.techAcademy)}",
                    style: const TextStyle(
                      color: Colors.amber,
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Weekly Upkeep: \$${_formatMoney(gameState.academyWeeklyUpkeep)} • Slots: ${gameState.trainedThisWeekNames.length}/${gameState.maxWeeklyTrainees} • Poach Window: ${gameState.prospectPoachWindowWeeks} wks",
                    style: const TextStyle(color: Colors.white70, fontSize: 11),
                  ),
                  if (gameState.techAcademy >= 3) ...[
                    const SizedBox(height: 4),
                    Text(
                      "Active Coach: ${_coachLabel(gameState.activeAcademyCoach)}",
                      style: const TextStyle(
                        color: Colors.cyanAccent,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        TVWatermark(isMobile: isMobile),
      ],
    );
  }

  // =========================================================================
  // TAB 1: FACILITY TIERS (L1-L4), COACHES (L3+), REHAB (L2+) & PROSPECTS
  // =========================================================================
  Widget _buildFacilityAndProspectsTab(
      GameState gameState, RosterState rosterState) {
    final int level = gameState.techAcademy;
    final int upgradeCost = _getAcademyUpgradeCost(level);
    final bool isMaxed = level >= 4;
    final bool isVenueCapped = level >= gameState.venueLevel;
    final bool canUpgrade =
        !isMaxed && !isVenueCapped && gameState.cash >= upgradeCost;

    final List<Wrestler> injuredTalent = [
      ...rosterState.roster,
      ...rosterState.injuredReserve,
    ].where((w) => w.isInjured).toList();
    final int usedRehabSlots =
        injuredTalent.where((w) => w.isInRehabSlot ?? false).length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
      children: [
        // 1. FACILITY TIER UPGRADE CARD
        Container(
          padding: const EdgeInsets.all(14),
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                const Color(0xFF1E1E1E),
                Colors.blueAccent.withOpacity(0.12),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.blueAccent.withOpacity(0.5)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.fitness_center,
                      color: Colors.blueAccent, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "LVL $level: ${_getAcademyTierName(level)}",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                _getAcademyTierPerks(level),
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 11,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 12),
              if (isMaxed)
                const Row(
                  children: [
                    Icon(Icons.verified, color: Colors.greenAccent, size: 16),
                    SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        "GLOBAL FLAGSHIP ACADEMY MAXED • POACH PROTECTION ACTIVE",
                        style: TextStyle(
                          color: Colors.greenAccent,
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                  ],
                )
              else if (isVenueCapped)
                Text(
                  "UPGRADE HOME VENUE TO TIER ${level + 1} TO UNLOCK ${_getAcademyTierName(level + 1)}",
                  style: const TextStyle(
                    color: Colors.redAccent,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                )
              else
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "NEXT: ${_getAcademyTierName(level + 1)}",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            "COST: \$${_formatMoney(upgradeCost)}",
                            style: TextStyle(
                              color: canUpgrade ? Colors.amber : Colors.redAccent,
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            canUpgrade ? Colors.amber : Colors.grey.shade800,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                      ),
                      onPressed: canUpgrade
                          ? () {
                              HapticFeedback.heavyImpact();
                              ref
                                  .read(gameProvider.notifier)
                                  .buyTechUpgrade("ACADEMY", upgradeCost);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                      "Upgraded to Level ${level + 1}: ${_getAcademyTierName(level + 1)}! Logged in Master Ledger."),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            }
                          : null,
                      child: Text(
                        "UPGRADE",
                        style: TextStyle(
                          color: canUpgrade ? Colors.black : Colors.grey,
                          fontWeight: FontWeight.w900,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),

        // 2. LEVEL 3+ SPECIALIZED COACHES (2x2 Responsive Grid — Zero Overflow!)
        _buildSectionHeader(
          "SPECIALIZED COACHES (LVL 3+)",
          level >= 3 ? "ACTIVE" : "LOCKED",
          level >= 3 ? Colors.cyanAccent : Colors.white38,
        ),
        const SizedBox(height: 8),
        _buildSpecializedCoachGrid(gameState),
        const SizedBox(height: 18),

        // 3. LEVEL 2+ INJURY REHAB BAY
        _buildSectionHeader(
          "INJURY REHAB BAY (LVL 2+)",
          level >= 2 ? "$usedRehabSlots/${gameState.maxRehabSlots} SLOTS" : "LOCKED",
          level >= 2 ? Colors.greenAccent : Colors.white38,
        ),
        const SizedBox(height: 8),
        _buildInjuryRehabCard(gameState, injuredTalent),
        const SizedBox(height: 18),

        // 4. ENROLLED ACADEMY PROSPECTS & MAIN ROSTER CALL-UPS
        _buildSectionHeader(
          "ACADEMY PROSPECTS (${rosterState.academyProspects.length}/8)",
          "POACH WINDOW: ${gameState.prospectPoachWindowWeeks} WKS",
          level >= 4 ? Colors.amber : Colors.white54,
        ),
        const SizedBox(height: 8),
        if (rosterState.academyProspects.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A1A),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white10),
            ),
            child: const Text(
              "No prospects currently enrolled. Visit the SCOUTING tab to discover regional talent and enroll them into the SCW Academy!",
              style: TextStyle(color: Colors.white54, fontSize: 12, height: 1.4),
            ),
          )
        else
          ...rosterState.academyProspects
              .map((p) => _buildProspectCard(p, gameState, rosterState)),
      ],
    );
  }

  Widget _buildSectionHeader(String title, String trailing, Color trailingColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.4,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          trailing,
          style: TextStyle(
            color: trailingColor,
            fontSize: 10,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.8,
          ),
        ),
      ],
    );
  }

  Widget _buildSpecializedCoachGrid(GameState gameState) {
    final bool unlocked = gameState.techAcademy >= 3;
    const coaches = [
      (key: "PROMO", title: "PROMO", perk: "+2 Mic / +1 Pop", icon: Icons.mic, color: Colors.purpleAccent),
      (key: "TECHNICAL", title: "TECHNICAL", perk: "+2 Ring / Cond.", icon: Icons.precision_manufacturing, color: Colors.cyanAccent),
      (key: "BRAWLER", title: "BRAWLER", perk: "+2 Ring / +1 Pop", icon: Icons.sports_mma, color: Colors.orangeAccent),
      (key: "HIGH_FLYER", title: "HIGH-FLYER", perk: "+2 Ring / +10 Sta", icon: Icons.air, color: Colors.greenAccent),
    ];

    return Column(
      children: [
        for (int row = 0; row < 2; row++)
          Padding(
            padding: EdgeInsets.only(bottom: row == 0 ? 8.0 : 0.0),
            child: Row(
              children: [
                for (int col = 0; col < 2; col++) ...[
                  if (col == 1) const SizedBox(width: 8),
                  Expanded(
                    child: Builder(
                      builder: (context) {
                        final c = coaches[row * 2 + col];
                        final bool isSelected =
                            unlocked && gameState.activeAcademyCoach == c.key;
                        return InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () {
                            HapticFeedback.selectionClick();
                            if (!unlocked) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                      "Upgrade to Level 3 (Pro Performance Center) to unlock Specialized Coaches!"),
                                  backgroundColor: Colors.blueGrey,
                                ),
                              );
                              return;
                            }
                            ref.read(gameProvider.notifier).setAcademyCoach(c.key);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text("${c.title} Coach assigned (${c.perk})!"),
                                backgroundColor: const Color(0xFF1E3A2F),
                              ),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? c.color.withOpacity(0.16)
                                  : const Color(0xFF1A1A1A),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isSelected
                                    ? c.color
                                    : (unlocked ? Colors.white12 : Colors.white10),
                                width: isSelected ? 1.5 : 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  unlocked ? c.icon : Icons.lock,
                                  color: unlocked
                                      ? (isSelected ? c.color : Colors.white54)
                                      : Colors.white24,
                                  size: 18,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        c.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: unlocked
                                              ? (isSelected ? c.color : Colors.white)
                                              : Colors.white38,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                      Text(
                                        c.perk,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white54,
                                          fontSize: 9,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildInjuryRehabCard(GameState gameState, List<Wrestler> injured) {
    final bool unlocked = gameState.techAcademy >= 2;
    if (!unlocked) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFF181818),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.white10),
        ),
        child: const Row(
          children: [
            Icon(Icons.lock, color: Colors.white30, size: 18),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                "Upgrade to Level 2 (Regional Dojo) to unlock 2 Injury Rehab slots for 2x injury recovery speed.",
                style: TextStyle(color: Colors.white54, fontSize: 11),
              ),
            ),
          ],
        ),
      );
    }

    if (injured.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFF181818),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.greenAccent.withOpacity(0.25)),
        ),
        child: const Row(
          children: [
            Icon(Icons.health_and_safety, color: Colors.greenAccent, size: 18),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                "Rehab Bay clear — no injured main-roster wrestlers right now.",
                style: TextStyle(color: Colors.white70, fontSize: 11),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: injured.map((w) {
        final bool inRehab = w.isInRehabSlot ?? false;
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFF1E1E1E),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: inRehab
                  ? Colors.greenAccent.withOpacity(0.6)
                  : Colors.orangeAccent.withOpacity(0.35),
            ),
          ),
          child: Row(
            children: [
              WrestlerAvatar(wrestler: w, size: 36),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      w.name.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      "INJURED: ${w.injuryWeeks} wks left${inRehab ? ' • 2x REHAB ACTIVE' : ''}",
                      style: TextStyle(
                        color: inRehab ? Colors.greenAccent : Colors.orangeAccent,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: inRehab ? Colors.white70 : Colors.greenAccent,
                  side: BorderSide(
                      color: inRehab ? Colors.white24 : Colors.greenAccent),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: () async {
                  try {
                    await ref.read(rosterProvider.notifier).toggleRehabSlot(w);
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(e.toString().replaceAll("Exception: ", "")),
                          backgroundColor: Colors.redAccent,
                        ),
                      );
                    }
                  }
                },
                child: Text(
                  inRehab ? "REMOVE" : "ASSIGN",
                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildProspectCard(
      Wrestler p, GameState gameState, RosterState rosterState) {
    final bool ready = p.isMainRosterReady;
    final int weeksLeft =
        (gameState.prospectPoachWindowWeeks - (p.academyReadyWeeks ?? 0))
            .clamp(0, gameState.prospectPoachWindowWeeks);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: ready ? Colors.greenAccent.withOpacity(0.7) : Colors.white10,
          width: ready ? 1.5 : 1,
        ),
      ),
      child: Row(
        children: [
          WrestlerAvatar(wrestler: p, size: 42),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        p.name.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    if (ready)
                      Container(
                        margin: const EdgeInsets.only(left: 6),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.greenAccent.withOpacity(0.18),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: Colors.greenAccent),
                        ),
                        child: const Text(
                          "READY",
                          style: TextStyle(
                            color: Colors.greenAccent,
                            fontSize: 8,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 3),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "OVR ${p.overallRating} • POP ${p.pop}/${p.popPotential} • RING ${p.ringSkill} • MIC ${p.micSkill} • AGE ${p.age ?? 21}",
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (ready)
                  Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Text(
                      weeksLeft == 0
                          ? "RIVAL BID IMMINENT! Call up now or check Inbox."
                          : "MAIN ROSTER READY • Rival poach window: $weeksLeft wk${weeksLeft == 1 ? '' : 's'}",
                      style: TextStyle(
                        color: weeksLeft <= 1 ? Colors.redAccent : Colors.amber,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: ready ? Colors.greenAccent : Colors.blueAccent.withOpacity(0.22),
              foregroundColor: ready ? Colors.black : Colors.blueAccent,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: BorderSide(
                    color: ready ? Colors.greenAccent : Colors.blueAccent),
              ),
              elevation: 0,
            ),
            onPressed: () async {
              HapticFeedback.mediumImpact();
              try {
                await ref.read(rosterProvider.notifier).callUpProspect(p);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("${p.name} called up to the Main Roster!"),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(e.toString().replaceAll("Exception: ", "")),
                      backgroundColor: Colors.redAccent,
                    ),
                  );
                }
              }
            },
            child: const Text(
              "CALL UP",
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // TAB 2: GLOBAL REGIONAL SCOUTING (L1 -> L4)
  // =========================================================================
  Widget _buildScoutingTab(GameState gameState, RosterState rosterState) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
      children: [
        const Text(
          "GLOBAL SCOUTING NETWORK",
          style: TextStyle(
            color: Colors.white54,
            fontSize: 10,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 12),
        _buildRegionCard(
          gameState: gameState,
          name: "North America",
          specialty: "Balanced Indies & Brawlers",
          requiredLevel: 1,
          cost: 500,
          venueName: "Gym",
          imagePath: "assets/images/scout_usa.png",
        ),
        _buildRegionCard(
          gameState: gameState,
          name: "South America",
          specialty: "Luchadors & High-Flyers",
          requiredLevel: 2,
          cost: 1000,
          venueName: "Civic Center",
          imagePath: "assets/images/scout_mexico.png",
        ),
        _buildRegionCard(
          gameState: gameState,
          name: "Asia",
          specialty: "Strong Style & Technicians",
          requiredLevel: 3,
          cost: 2500,
          venueName: "State Arena",
          imagePath: "assets/images/scout_japan.png",
        ),
        _buildRegionCard(
          gameState: gameState,
          name: "Europe",
          specialty: "Elite Technical & Powerhouses",
          requiredLevel: 4,
          cost: 5000,
          venueName: "Global Stadium",
          imagePath: "assets/images/scout_uk.png",
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.blueAccent.withOpacity(0.06),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.blueAccent.withOpacity(0.3)),
          ),
          child: Row(
            children: [
              const Icon(Icons.public, color: Colors.blueAccent, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  "Enroll scouted prospects into the SCW Academy (\$1,000 stipend) to develop them without taking a Main Roster spot. Level 4 Flagship Academy raises all prospect stat ceilings (+5) and doubles rival poach protection.",
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                    height: 1.45,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRegionCard({
    required GameState gameState,
    required String name,
    required String specialty,
    required int requiredLevel,
    required int cost,
    required String venueName,
    required String imagePath,
  }) {
    final bool isLockedByVenue = gameState.venueLevel < requiredLevel;
    final int scoutCount = gameState.scoutingLimits[name] ?? 0;
    final bool isDepleted = scoutCount >= 5;
    final bool isCardDisabled = isLockedByVenue || isDepleted;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      height: 88,
      decoration: BoxDecoration(
        color: isCardDisabled ? const Color(0xFF151515) : const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isCardDisabled
              ? Colors.white10
              : Colors.blueAccent.withOpacity(0.35),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(11),
              bottomLeft: Radius.circular(11),
            ),
            child: SizedBox(
              width: 104,
              height: 88,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ColorFiltered(
                    colorFilter: isCardDisabled
                        ? const ColorFilter.mode(
                            Colors.grey, BlendMode.saturation)
                        : const ColorFilter.mode(
                            Colors.transparent, BlendMode.multiply),
                    child: Image.asset(
                      imagePath,
                      fit: BoxFit.cover,
                      alignment: Alignment.center,
                      errorBuilder: (c, e, s) => Container(
                        color: const Color(0xFF1A1A1A),
                        child: const Icon(Icons.public,
                            color: Colors.blueAccent, size: 28),
                      ),
                    ),
                  ),
                  if (isCardDisabled)
                    Container(
                      color: Colors.black.withOpacity(0.65),
                      child: Icon(
                        isDepleted ? Icons.check_circle_outline : Icons.lock,
                        color: Colors.white60,
                        size: 24,
                      ),
                    ),
                  Positioned(
                    top: 6,
                    left: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.75),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: Colors.white24),
                      ),
                      child: Text(
                        "TIER $requiredLevel",
                        style: const TextStyle(
                          color: Colors.amber,
                          fontSize: 8,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    name.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: isCardDisabled ? Colors.white38 : Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    specialty,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white54, fontSize: 10),
                  ),
                  const SizedBox(height: 4),
                  if (isDepleted)
                    const Text(
                      "REGION DEPLETED (5/5)",
                      style: TextStyle(
                        color: Colors.redAccent,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  else if (isLockedByVenue)
                    Text(
                      "REQUIRES: ${venueName.toUpperCase()}",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.redAccent,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  else
                    Text(
                      "COST: \$$cost  •  $scoutCount/5",
                      style: const TextStyle(
                        color: Colors.greenAccent,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (!isCardDisabled)
            Padding(
              padding: const EdgeInsets.only(right: 10.0),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent.withOpacity(0.18),
                  foregroundColor: Colors.blueAccent,
                  side: BorderSide(color: Colors.blueAccent.withOpacity(0.6)),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  elevation: 0,
                ),
                onPressed: () => _runScoutingLogic(name, cost, gameState),
                child: const Text(
                  "SCOUT",
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.0,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _runScoutingLogic(
      String regionName, int cost, GameState gameState) async {
    HapticFeedback.heavyImpact();
    if (gameState.cash < cost) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Insufficient funds!"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => const Center(
        child: CircularProgressIndicator(color: Colors.blueAccent),
      ),
    );

    Wrestler? newlyScoutedWrestler;
    String? errorMsg;
    try {
      newlyScoutedWrestler = await ref
          .read(rosterProvider.notifier)
          .scoutRegion(regionName, cost);
      await Future.delayed(const Duration(milliseconds: 500));
    } catch (e) {
      errorMsg = e.toString().replaceAll("Exception: ", "");
    }

    if (mounted) Navigator.pop(context);
    if (!mounted) return;

    if (errorMsg != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorMsg), backgroundColor: Colors.redAccent),
      );
      return;
    }

    if (newlyScoutedWrestler != null) {
      final w = newlyScoutedWrestler;
      final String potentialGrade = _getPotentialGrade(w.popPotential);

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          backgroundColor: const Color(0xFF1E1E1E),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: Colors.blueAccent, width: 2),
          ),
          title: Column(
            children: [
              WrestlerAvatar(wrestler: w, size: 70),
              const SizedBox(height: 10),
              const Text(
                "NEW PROSPECT FOUND!",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Scouts in $regionName discovered:",
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
              const SizedBox(height: 8),
              Text(
                w.name.toUpperCase(),
                style: const TextStyle(
                  color: Colors.amber,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                "${w.style.name.toUpperCase()} • ${w.isHeel ? 'HEEL' : 'FACE'} • AGE ${w.age ?? 21}",
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.cyanAccent,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 4,
                children: [
                  Text("OVR: ${w.overallRating}",
                      style: const TextStyle(
                          color: Colors.amber,
                          fontSize: 11,
                          fontWeight: FontWeight.w900)),
                  Text("POP: ${w.pop}",
                      style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                          fontWeight: FontWeight.bold)),
                  Text("RING: ${w.ringSkill}",
                      style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                          fontWeight: FontWeight.bold)),
                  Text("MIC: ${w.micSkill}",
                      style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                          fontWeight: FontWeight.bold)),
                  Text(
                    "POTENTIAL: $potentialGrade (${w.popPotential})",
                    style: const TextStyle(
                      color: Colors.greenAccent,
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Text(
                "Enroll them in the SCW Academy (\$1,000 stipend), sign directly to Main Roster, or release to Free Agency.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white54,
                  fontStyle: FontStyle.italic,
                  fontSize: 11,
                ),
              ),
            ],
          ),
          actions: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ElevatedButton.icon(
                  icon: const Icon(Icons.school, size: 16),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () async {
                    try {
                      await ref
                          .read(rosterProvider.notifier)
                          .enrollInAcademy(w, stipendCost: 1000);
                      if (mounted) {
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                                "${w.name} enrolled in SCW Academy! (\$1,000 logged in Master Ledger)"),
                            backgroundColor: Colors.blueAccent,
                          ),
                        );
                      }
                    } catch (e) {
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content:
                                Text(e.toString().replaceAll("Exception: ", "")),
                            backgroundColor: Colors.redAccent,
                          ),
                        );
                      }
                    }
                  },
                  label: const Text(
                    "ENROLL IN ACADEMY (\$1,000)",
                    style: TextStyle(fontWeight: FontWeight.w900, fontSize: 11),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.greenAccent,
                          side: const BorderSide(color: Colors.greenAccent),
                        ),
                        onPressed: () async {
                          try {
                            await ref
                                .read(rosterProvider.notifier)
                                .hireWrestler(w);
                            if (mounted) {
                              Navigator.pop(ctx);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content:
                                      Text("${w.name} signed to Main Roster!"),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            }
                          } catch (e) {
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(e
                                      .toString()
                                      .replaceAll("Exception: ", "")),
                                  backgroundColor: Colors.redAccent,
                                ),
                              );
                            }
                          }
                        },
                        child: const FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text("MAIN ROSTER",
                              style: TextStyle(
                                  fontWeight: FontWeight.w900, fontSize: 11)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextButton(
                        onPressed: () {
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text("${w.name} entered Free Agency."),
                              backgroundColor: Colors.grey,
                            ),
                          );
                        },
                        child: const Text(
                          "FREE AGENCY",
                          style: TextStyle(
                              color: Colors.grey,
                              fontWeight: FontWeight.bold,
                              fontSize: 11),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      );
    }
  }

  // =========================================================================
  // TAB 3: PERFORMANCE CENTER & ROSTER TRAINING (Fixed Level 3 & 4 Grids!)
  // =========================================================================
  Widget _buildTrainingTab(RosterState state, GameState gameState) {
    final int used = gameState.trainedThisWeekNames.length;
    final int maxSlots = gameState.maxWeeklyTrainees;
    final bool weeklyCapReached = used >= maxSlots;

    final List<Wrestler> trainableTalent = [
      ...state.academyProspects,
      ...state.roster,
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
      children: [
        // Weekly capacity & Coach status banner
        Container(
          padding: const EdgeInsets.all(12),
          margin: const EdgeInsets.only(bottom: 14),
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A1A),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: weeklyCapReached
                  ? Colors.redAccent.withOpacity(0.5)
                  : Colors.blueAccent.withOpacity(0.4),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "WEEKLY TRAINING SLOTS",
                    style: TextStyle(
                      color: Colors.white54,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.2,
                    ),
                  ),
                  Text(
                    "$used / $maxSlots USED",
                    style: TextStyle(
                      color: weeklyCapReached
                          ? Colors.redAccent
                          : Colors.blueAccent,
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: (used / maxSlots).clamp(0.0, 1.0),
                  backgroundColor: Colors.white10,
                  color: weeklyCapReached ? Colors.redAccent : Colors.blueAccent,
                  minHeight: 6,
                ),
              ),
              if (gameState.techAcademy >= 3) ...[
                const SizedBox(height: 8),
                Text(
                  "COACH: ${_coachLabel(gameState.activeAcademyCoach)}",
                  style: const TextStyle(
                    color: Colors.cyanAccent,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ],
          ),
        ),

        ...trainableTalent.map((wrestler) {
          final bool trainedThisWeek =
              gameState.trainedThisWeekNames.contains(wrestler.name);
          final bool isProspect = wrestler.isInAcademy ?? false;
          final bool isPlateau = wrestler.isVeteranPlateau;

          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E1E),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isProspect
                    ? Colors.blueAccent.withOpacity(0.45)
                    : (trainedThisWeek
                        ? Colors.greenAccent.withOpacity(0.35)
                        : Colors.white10),
                width: 1,
              ),
            ),
            child: Theme(
              data:
                  Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                iconColor: Colors.blueAccent,
                collapsedIconColor: Colors.white54,
                leading: WrestlerAvatar(wrestler: wrestler, size: 42),
                title: Row(
                  children: [
                    Expanded(
                      child: Text(
                        wrestler.name.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                    if (isProspect)
                      _buildMiniPill("ACADEMY", Colors.blueAccent),
                    if (isPlateau)
                      _buildMiniPill("VETERAN", Colors.amber),
                    if (trainedThisWeek)
                      _buildMiniPill("DONE", Colors.greenAccent),
                  ],
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 4.0),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(
                      children: [
                        Text(
                          "POP ${wrestler.pop}/${wrestler.popPotential}",
                          style: const TextStyle(
                              color: Colors.orangeAccent,
                              fontSize: 10,
                              fontWeight: FontWeight.bold),
                        ),
                        const Text(" • ",
                            style:
                                TextStyle(color: Colors.white24, fontSize: 10)),
                        Text(
                          "RING ${wrestler.ringSkill}",
                          style: const TextStyle(
                              color: Colors.greenAccent,
                              fontSize: 10,
                              fontWeight: FontWeight.bold),
                        ),
                        const Text(" • ",
                            style:
                                TextStyle(color: Colors.white24, fontSize: 10)),
                        Text(
                          "MIC ${wrestler.micSkill}",
                          style: const TextStyle(
                              color: Colors.purpleAccent,
                              fontSize: 10,
                              fontWeight: FontWeight.bold),
                        ),
                        const Text(" • ",
                            style:
                                TextStyle(color: Colors.white24, fontSize: 10)),
                        Text(
                          "STM ${wrestler.stamina}%",
                          style: TextStyle(
                            color: wrestler.stamina < 30
                                ? Colors.redAccent
                                : Colors.cyanAccent,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: const BoxDecoration(
                      color: Colors.black26,
                      border: Border(
                        top: BorderSide(color: Colors.white10, width: 1),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (isPlateau)
                          const Padding(
                            padding: EdgeInsets.only(bottom: 8.0),
                            child: Text(
                              "VETERAN PLATEAU: High career mileage slows stat gains in training.",
                              style: TextStyle(
                                color: Colors.amber,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        Row(
                          children: [
                            _buildTrainButton(wrestler, "MIC SKILL", 500,
                                Colors.purpleAccent, gameState),
                            _buildTrainButton(wrestler, "POPULARITY", 1000,
                                Colors.orangeAccent, gameState),
                            _buildTrainButton(wrestler, "RING SKILL", 750,
                                Colors.greenAccent, gameState),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            _buildTrainButton(
                              wrestler,
                              "GIMMICK",
                              750,
                              Colors.cyanAccent,
                              gameState,
                              requiredAcademyLevel: 2,
                            ),
                            _buildTrainButton(
                              wrestler,
                              "CONDITIONING",
                              1200,
                              Colors.tealAccent,
                              gameState,
                              requiredAcademyLevel: 3,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildMiniPill(String label, Color color) {
    return Container(
      margin: const EdgeInsets.only(left: 5),
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.18),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withOpacity(0.6)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 8,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }

  Widget _buildTrainButton(
    Wrestler w,
    String type,
    int cost,
    Color defaultColor,
    GameState gameState, {
    int requiredAcademyLevel = 1,
  }) {
    final bool isLocked = gameState.techAcademy < requiredAcademyLevel;
    final bool trainedThisWeek =
        gameState.trainedThisWeekNames.contains(w.name);
    final bool slotsFull = !trainedThisWeek &&
        gameState.trainedThisWeekNames.length >= gameState.maxWeeklyTrainees;

    bool isMaxed = false;
    if (type == "POPULARITY" && w.pop >= w.popPotential) isMaxed = true;
    if (type == "RING SKILL" && w.ringSkill >= 100) isMaxed = true;
    if (type == "MIC SKILL" && w.micSkill >= 100) isMaxed = true;

    final Color buttonColor = isLocked
        ? Colors.grey
        : (isMaxed
            ? Colors.redAccent
            : ((trainedThisWeek || slotsFull) ? Colors.white38 : defaultColor));

    final String buttonText = isLocked
        ? "LVL $requiredAcademyLevel"
        : (isMaxed
            ? "MAXED"
            : (trainedThisWeek ? "DONE" : (slotsFull ? "CAP" : "\$$cost")));

    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3.0),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: buttonColor.withOpacity(0.12),
            foregroundColor: buttonColor,
            side: BorderSide(color: buttonColor.withOpacity(0.5)),
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            elevation: 0,
          ),
          onPressed: isLocked
              ? () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                          "Upgrade Academy to Level $requiredAcademyLevel to unlock $type!"),
                      backgroundColor: Colors.blueGrey,
                    ),
                  );
                }
              : isMaxed
                  ? () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                              "${w.name} reached their maximum potential for $type!"),
                          backgroundColor: Colors.redAccent,
                        ),
                      );
                    }
                  : trainedThisWeek
                      ? () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                  "${w.name} already completed a session this week!"),
                              backgroundColor: Colors.orangeAccent,
                            ),
                          );
                        }
                      : slotsFull
                          ? () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                      "Weekly trainee cap reached (${gameState.maxWeeklyTrainees}/${gameState.maxWeeklyTrainees}). Upgrade Academy for more slots!"),
                                  backgroundColor: Colors.orangeAccent,
                                ),
                              );
                            }
                          : () => _runTrainingLogic(
                              w, type, cost, gameState, buttonColor),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  type,
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  buttonText,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: (isMaxed || isLocked) ? buttonColor : Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _runTrainingLogic(Wrestler w, String type, int cost, GameState gameState,
      Color color) async {
    if (gameState.cash < cost) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Insufficient Funds!"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    HapticFeedback.lightImpact();

    try {
      await ref.read(rosterProvider.notifier).trainingAction(w, type, cost);

      if (mounted) {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: const Color(0xFF1E1E1E),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: color, width: 2),
            ),
            title: Row(
              children: [
                Icon(Icons.fitness_center, color: color),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    "TRAINING COMPLETE",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            content: Text(
              "${w.name} completed $type training! Expense (\$$cost) logged to the Master Ledger.",
              style: const TextStyle(color: Colors.white70),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(
                  "AWESOME",
                  style: TextStyle(color: color, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll("Exception: ", "")),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // =========================================================================
  // TAB 4: SPARRING & LEVEL 4 MENTOR CLINIC (Zero Column Misalignment!)
  // =========================================================================
  Widget _buildSparringTab(RosterState state, GameState gameState) {
    final bool canUseMentor = gameState.techAcademy >= 4;
    final List<Wrestler> combinedPool = [
      ...state.academyProspects,
      ...state.roster,
    ];
    final bool canStart = _selectedA != null &&
        _selectedB != null &&
        _selectedA!.id != _selectedB!.id;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.sports_mma, size: 15),
                  label: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text("SPARRING",
                        style: TextStyle(
                            fontSize: 10, fontWeight: FontWeight.w900)),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor:
                        !_isMentorMode ? Colors.redAccent : Colors.white54,
                    side: BorderSide(
                        color: !_isMentorMode
                            ? Colors.redAccent
                            : Colors.white12),
                    backgroundColor: !_isMentorMode
                        ? Colors.redAccent.withOpacity(0.12)
                        : Colors.transparent,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                  onPressed: () => setState(() {
                    _isMentorMode = false;
                    _selectedA = null;
                    _selectedB = null;
                  }),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  icon:
                      Icon(canUseMentor ? Icons.school : Icons.lock, size: 15),
                  label: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text("MENTOR CLINIC (L4)",
                        style: TextStyle(
                            fontSize: 10, fontWeight: FontWeight.w900)),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _isMentorMode
                        ? Colors.amber
                        : (canUseMentor ? Colors.white70 : Colors.white30),
                    side: BorderSide(
                        color: _isMentorMode ? Colors.amber : Colors.white12),
                    backgroundColor: _isMentorMode
                        ? Colors.amber.withOpacity(0.12)
                        : Colors.transparent,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                  onPressed: canUseMentor
                      ? () => setState(() {
                            _isMentorMode = true;
                            _selectedA = null;
                            _selectedB = null;
                          })
                      : () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                  "Upgrade to Level 4 (Global Flagship Academy) to unlock Veteran Mentor Clinics!"),
                              backgroundColor: Colors.blueGrey,
                            ),
                          );
                        },
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: (_isMentorMode ? Colors.amber : Colors.redAccent)
                  .withOpacity(0.06),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                  color: (_isMentorMode ? Colors.amber : Colors.redAccent)
                      .withOpacity(0.35)),
            ),
            child: Text(
              _isMentorMode
                  ? "Pair a Veteran Mentor (Left) with an Academy Prospect or Trainee (Right) for \$2,500: +4 Ring, +3 Mic & 30% chance of +3 Max Potential!"
                  : "Select 2 healthy wrestlers or prospects (30%+ Stamina) to spar for +${gameState.techAcademy >= 3 ? 3 : 2} Ring Skill (-${gameState.techAcademy >= 3 ? 20 : 25}% Stamina).",
              style: const TextStyle(color: Colors.white70, fontSize: 10),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _buildSparringList(combinedPool, gameState, true),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6.0),
                  child: Center(
                    child: Text(
                      _isMentorMode ? "→" : "VS",
                      style: const TextStyle(
                        color: Colors.white38,
                        fontWeight: FontWeight.w900,
                        fontStyle: FontStyle.italic,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: _buildSparringList(combinedPool, gameState, false),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              icon: Icon(_isMentorMode ? Icons.school : Icons.flash_on,
                  size: 18),
              label: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  _isMentorMode
                      ? "RUN MENTOR CLINIC (\$2,500)"
                      : "START SPARRING SESSION",
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.0,
                    fontSize: 12,
                  ),
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: canStart
                    ? (_isMentorMode ? Colors.amber : Colors.redAccent)
                    : const Color(0xFF1A1A1A),
                foregroundColor: canStart
                    ? (_isMentorMode ? Colors.black : Colors.white)
                    : Colors.white30,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: canStart ? _runSparringOrMentorHook : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSparringList(
      List<Wrestler> pool, GameState gameState, bool isSideA) {
    final Wrestler? selected = isSideA ? _selectedA : _selectedB;
    final Color activeColor = isSideA ? Colors.blueAccent : Colors.amber;
    final String header = _isMentorMode
        ? (isSideA ? "MENTOR" : "TRAINEE")
        : (isSideA ? "CORNER A" : "CORNER B");

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: activeColor.withOpacity(0.18),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
          ),
          child: Text(
            header,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: activeColor,
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.4,
            ),
          ),
        ),
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E1E),
              borderRadius:
                  const BorderRadius.vertical(bottom: Radius.circular(8)),
              border: Border.all(color: Colors.white10, width: 1),
            ),
            child: ListView.builder(
              padding: const EdgeInsets.all(6),
              itemCount: pool.length,
              itemBuilder: (context, index) {
                final w = pool[index];
                final isSelected = selected?.id == w.id;
                final bool exhausted =
                    !_isMentorMode && (w.isInjured || w.stamina < 30);
                final bool alreadyTrained =
                    gameState.trainedThisWeekNames.contains(w.name);
                final bool isProspect = w.isInAcademy ?? false;

                return GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() {
                      if (isSideA) {
                        _selectedA = w;
                      } else {
                        _selectedB = w;
                      }
                    });
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 4),
                    padding:
                        const EdgeInsets.symmetric(vertical: 7, horizontal: 6),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? activeColor.withOpacity(0.2)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: isSelected ? activeColor : Colors.transparent,
                      ),
                    ),
                    child: Row(
                      children: [
                        WrestlerAvatar(wrestler: w, size: 28),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "${isProspect ? '[AC] ' : ''}${w.name.toUpperCase()}",
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: exhausted
                                      ? Colors.white30
                                      : (isSelected
                                          ? activeColor
                                          : Colors.white),
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                w.isInjured
                                    ? "INJURED"
                                    : (alreadyTrained
                                        ? "DONE • R:${w.ringSkill}"
                                        : "R:${w.ringSkill} • S:${w.stamina}%"),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: w.isInjured || exhausted
                                      ? Colors.redAccent
                                      : Colors.white54,
                                  fontSize: 8,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _runSparringOrMentorHook() async {
    HapticFeedback.heavyImpact();
    try {
      final String result = _isMentorMode
          ? await ref
              .read(rosterProvider.notifier)
              .runMentorSession(_selectedA!, _selectedB!, 2500)
          : await ref
              .read(rosterProvider.notifier)
              .runPracticeMatch(_selectedA!, _selectedB!);

      if (mounted) {
        final Color accent = _isMentorMode ? Colors.amber : Colors.redAccent;
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: const Color(0xFF1E1E1E),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: accent, width: 2),
            ),
            title: Row(
              children: [
                Icon(_isMentorMode ? Icons.school : Icons.sports_mma,
                    color: accent),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _isMentorMode ? "MENTOR CLINIC COMPLETE" : "SPARRING COMPLETE",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            content: Text(result, style: const TextStyle(color: Colors.white70)),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  setState(() {
                    _selectedA = null;
                    _selectedB = null;
                  });
                },
                child: Text(
                  "EXCELLENT",
                  style: TextStyle(color: accent, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll("Exception: ", "")),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }
}
