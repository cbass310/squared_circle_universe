import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/isar_compat.dart';
import '../../../core/constants.dart';
import '../../../data/isar_service.dart';
import '../../../logic/game_state_provider.dart';
import '../../../logic/promoter_provider.dart';
import '../../../logic/match_rating_engine.dart';
import '../../../data/models/wrestler.dart';
import '../../../data/models/show_history.dart';
import '../../../data/models/rivalry.dart';
import '../../../data/models/milestone.dart';
import '../../../data/models/yearly_archive.dart';
import '../../components/wrestler_avatar.dart';
import '../../components/tv_watermark.dart';

final liveRivalriesProvider = StreamProvider<List<Rivalry>>((ref) async* {
  final isar = await IsarService.open();
  if (isar == null) {
    yield [];
    return;
  }
  yield* isar.rivalrys
      .filter()
      .statusEqualTo(RivalryStatus.active)
      .sortByHeatDesc()
      .watch(fireImmediately: true);
});

final liveHistoryProvider = StreamProvider<List<ShowHistory>>((ref) async* {
  final isar = await IsarService.open();
  if (isar == null) {
    yield [];
    return;
  }
  yield* isar.showHistorys.where().sortByWeekDesc().watch(fireImmediately: true);
});

final liveLegacyProvider = StreamProvider<List<YearlyArchive>>((ref) async* {
  final isar = await IsarService.open();
  if (isar == null) {
    yield [];
    return;
  }
  yield* isar.yearlyArchives
      .where()
      .sortByYearDesc()
      .watch(fireImmediately: true);
});

final liveMilestonesProvider = StreamProvider<List<Milestone>>((ref) async* {
  final isar = await IsarService.open();
  if (isar == null) {
    yield [];
    return;
  }
  yield* isar.milestones.where().watch(fireImmediately: true);
});

class RivalryScreen extends ConsumerWidget {
  const RivalryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameState = ref.watch(gameProvider);
    final rosterState = ref.watch(rosterProvider);

    return DefaultTabController(
      length: 4,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final bool isDesktop = constraints.maxWidth >= kDesktopBreakpoint;

          if (isDesktop) {
            final double leftPanelWidth =
                (constraints.maxWidth * 0.42).clamp(380.0, 520.0);
            return Scaffold(
              backgroundColor: Colors.black,
              body: SafeArea(
                child: Row(
                  children: [
                    SizedBox(
                      width: leftPanelWidth,
                      child: _buildDashboard(
                          context, gameState, rosterState, ref, true),
                    ),
                    Expanded(
                      child: _buildArtworkPane(gameState, isMobile: false),
                    ),
                  ],
                ),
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
                                Colors.black.withOpacity(0.4),
                                Colors.black
                              ],
                              stops: const [0.45, 1.0],
                            ),
                          ),
                        ),
                        SafeArea(
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                IconButton(
                                  icon: const Icon(
                                      Icons.arrow_back_ios_new_rounded,
                                      color: Colors.amber,
                                      size: 20),
                                  onPressed: () => Navigator.pop(context),
                                  padding: EdgeInsets.zero,
                                  alignment: Alignment.topLeft,
                                ),
                                const Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(Icons.lightbulb,
                                            color: Colors.amber, size: 22),
                                        SizedBox(width: 8),
                                        Text(
                                          "WRITER'S ROOM",
                                          style: TextStyle(
                                            color: Colors.amber,
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                            letterSpacing: 2.0,
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      "CREATIVE HUB",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 26,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 1.5,
                                      ),
                                    ),
                                  ],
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
                      child: _buildDashboard(
                          context, gameState, rosterState, ref, false),
                    ),
                  ),
                ],
              ),
            );
          }
        },
      ),
    );
  }

  Widget _buildDashboard(BuildContext context, GameState gameState,
      RosterState rosterState, WidgetRef ref, bool isDesktop) {
    return Container(
      decoration: BoxDecoration(
        color: isDesktop ? const Color(0xFF121212) : Colors.black,
        border: isDesktop
            ? const Border(right: BorderSide(color: Colors.white10, width: 2))
            : null,
      ),
      child: Column(
        children: [
          if (isDesktop)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded,
                        color: Colors.amber, size: 20),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "CREATIVE HUB",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Container(
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: isDesktop ? Colors.black : Colors.white10,
                  width: isDesktop ? 3 : 1,
                ),
              ),
              color: isDesktop ? const Color(0xFF121212) : Colors.black,
            ),
            child: const TabBar(
              dividerColor: Colors.transparent,
              indicatorColor: Colors.amber,
              indicatorWeight: 3,
              labelColor: Colors.amber,
              unselectedLabelColor: Colors.white54,
              labelPadding: EdgeInsets.symmetric(horizontal: 4),
              labelStyle: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 10,
                letterSpacing: 1.0,
              ),
              tabs: [
                Tab(child: FittedBox(fit: BoxFit.scaleDown, child: Text("RIVALRIES"))),
                Tab(child: FittedBox(fit: BoxFit.scaleDown, child: Text("HISTORY"))),
                Tab(child: FittedBox(fit: BoxFit.scaleDown, child: Text("LEGACY"))),
                Tab(child: FittedBox(fit: BoxFit.scaleDown, child: Text("ASSISTANT GM"))),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                _buildRivalriesTab(context, ref, rosterState.roster),
                _buildHistoryTab(ref),
                _buildLegacyTab(ref, rosterState),
                _buildAssistantGMTab(context, ref, gameState, rosterState),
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
          "assets/images/gorilla_position.png",
          fit: BoxFit.cover,
          alignment: Alignment.centerRight,
          errorBuilder: (c, e, s) => Container(color: const Color(0xFF0A0A0A)),
        ),
        if (!isMobile)
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Colors.black.withOpacity(0.92),
                  Colors.black.withOpacity(0.35),
                  Colors.black.withOpacity(0.75),
                ],
                stops: const [0.0, 0.5, 1.0],
              ),
            ),
          ),
        TVWatermark(isMobile: isMobile),
      ],
    );
  }

  // =====================================================================
  // --- TAB 1: RIVALRIES (Live Start, Escalate & Conclude)
  // =====================================================================
  Widget _buildRivalriesTab(
      BuildContext context, WidgetRef ref, List<Wrestler> roster) {
    final rivalriesAsync = ref.watch(liveRivalriesProvider);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.local_fire_department,
                  color: Colors.black, size: 18),
              label: const Text(
                "IGNITE NEW RIVALRY",
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.2,
                  fontSize: 12,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: roster.length < 2
                  ? null
                  : () => _showStartRivalryDialog(context, ref, roster),
            ),
          ),
        ),
        Expanded(
          child: rivalriesAsync.when(
            loading: () => const Center(
                child: CircularProgressIndicator(color: Colors.amber)),
            error: (err, stack) => Center(
              child: Text("Error loading rivalries: $err",
                  style: const TextStyle(color: Colors.redAccent)),
            ),
            data: (feuds) {
              final visibleFeuds = feuds.where((f) {
                return roster.any((w) => w.name == f.wrestler1Name) &&
                    roster.any((w) => w.name == f.wrestler2Name);
              }).toList();

              if (visibleFeuds.isEmpty) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.people_outline,
                            size: 56, color: Colors.white24),
                        SizedBox(height: 14),
                        Text(
                          "THE WHITEBOARD IS EMPTY",
                          style: TextStyle(
                            color: Colors.white54,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          "Tap 'IGNITE NEW RIVALRY' above or book matches/promos to spark feuds automatically.",
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white38, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 32),
                itemCount: visibleFeuds.length,
                itemBuilder: (context, index) {
                  final feud = visibleFeuds[index];
                  final w1 =
                      roster.firstWhere((w) => w.name == feud.wrestler1Name);
                  final w2 =
                      roster.firstWhere((w) => w.name == feud.wrestler2Name);
                  return _buildFeudCard(context, ref, w1, w2, feud);
                },
              );
            },
          ),
        ),
      ],
    );
  }

  void _showStartRivalryDialog(
      BuildContext context, WidgetRef ref, List<Wrestler> roster) {
    final sorted = List<Wrestler>.from(roster)
      ..sort((a, b) => b.pop.compareTo(a.pop));
    Wrestler selectedA = sorted.first;
    Wrestler selectedB = sorted.firstWhere(
      (w) => w.id != selectedA.id && w.isHeel != selectedA.isHeel,
      orElse: () => sorted[1],
    );

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (dialogCtx, setDialogState) {
          final chem = MatchRatingEngine.evaluateStyleChemistry(
              selectedA.style, selectedB.style);
          return AlertDialog(
            backgroundColor: const Color(0xFF1A1A1A),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: Colors.amber, width: 1.5),
            ),
            title: const Row(
              children: [
                Icon(Icons.local_fire_department, color: Colors.amber),
                SizedBox(width: 8),
                Text(
                  "IGNITE RIVALRY",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("COMPETITOR A",
                      style: TextStyle(
                          color: Colors.white54,
                          fontSize: 10,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<int>(
                    isExpanded: true,
                    value: selectedA.id,
                    dropdownColor: const Color(0xFF222222),
                    decoration: const InputDecoration(
                      filled: true,
                      fillColor: Colors.black,
                      border: OutlineInputBorder(),
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    items: sorted
                        .where((w) => w.id != selectedB.id)
                        .map((w) => DropdownMenuItem(
                              value: w.id,
                              child: Text(
                                "${w.name} (${w.isHeel ? 'HEEL' : 'FACE'} • ${w.pop} POP)",
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 12),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ))
                        .toList(),
                    onChanged: (id) {
                      if (id != null) {
                        setDialogState(() {
                          selectedA = sorted.firstWhere((w) => w.id == id);
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 14),
                  const Text("COMPETITOR B",
                      style: TextStyle(
                          color: Colors.white54,
                          fontSize: 10,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<int>(
                    isExpanded: true,
                    value: selectedB.id,
                    dropdownColor: const Color(0xFF222222),
                    decoration: const InputDecoration(
                      filled: true,
                      fillColor: Colors.black,
                      border: OutlineInputBorder(),
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    items: sorted
                        .where((w) => w.id != selectedA.id)
                        .map((w) => DropdownMenuItem(
                              value: w.id,
                              child: Text(
                                "${w.name} (${w.isHeel ? 'HEEL' : 'FACE'} • ${w.pop} POP)",
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 12),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ))
                        .toList(),
                    onChanged: (id) {
                      if (id != null) {
                        setDialogState(() {
                          selectedB = sorted.firstWhere((w) => w.id == id);
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.black45,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.white12),
                    ),
                    child: Text(
                      "STYLE CLASH: ${chem.label}\n${chem.description}",
                      style: const TextStyle(
                        color: Colors.cyanAccent,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text("CANCEL",
                    style: TextStyle(color: Colors.white54)),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber,
                  foregroundColor: Colors.black,
                ),
                onPressed: () async {
                  HapticFeedback.heavyImpact();
                  await ref
                      .read(rosterProvider.notifier)
                      .startManualRivalry(selectedA.name, selectedB.name);
                  if (ctx.mounted) Navigator.pop(ctx);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                            "Rivalry ignited: ${selectedA.name} vs ${selectedB.name}!"),
                        backgroundColor: Colors.amber,
                      ),
                    );
                  }
                },
                child: const Text("START FEUD",
                    style: TextStyle(fontWeight: FontWeight.w900)),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildFeudCard(BuildContext context, WidgetRef ref, Wrestler w1,
      Wrestler w2, Rivalry feud) {
    Color heatColor = Colors.blueAccent;
    String status = "Cold";
    IconData statusIcon = Icons.ac_unit;

    if (feud.heat > 30) {
      heatColor = Colors.orangeAccent;
      status = "Heating Up";
      statusIcon = Icons.whatshot;
    }
    if (feud.heat > 60) {
      heatColor = Colors.redAccent;
      status = "Red Hot";
      statusIcon = Icons.local_fire_department;
    }
    if (feud.heat > 90) {
      heatColor = Colors.purpleAccent;
      status = "LEGENDARY";
      statusIcon = Icons.flash_on;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: heatColor.withOpacity(0.55), width: 1.5),
        boxShadow: [
          BoxShadow(
              color: heatColor.withOpacity(0.1),
              blurRadius: 12,
              offset: const Offset(0, 4))
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      WrestlerAvatar(wrestler: w1, size: 54),
                      const SizedBox(height: 6),
                      Text(
                        w1.name.toUpperCase(),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 11),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 88,
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  decoration: const BoxDecoration(
                    border: Border.symmetric(
                        vertical: BorderSide(color: Colors.white10)),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(statusIcon, color: heatColor, size: 22),
                      const SizedBox(height: 2),
                      Text("${feud.heat}",
                          style: TextStyle(
                              color: heatColor,
                              fontSize: 22,
                              fontWeight: FontWeight.w900)),
                      Text(status.toUpperCase(),
                          style: TextStyle(
                              color: heatColor,
                              fontSize: 8,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                            color: Colors.black45,
                            borderRadius: BorderRadius.circular(4)),
                        child: Text("WK ${feud.durationWeeks}",
                            style: const TextStyle(
                                color: Colors.white54,
                                fontSize: 9,
                                fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      WrestlerAvatar(wrestler: w2, size: 54),
                      const SizedBox(height: 6),
                      Text(
                        w2.name.toUpperCase(),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: const BoxDecoration(
              color: Colors.black26,
              border: Border(top: BorderSide(color: Colors.white10)),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(11)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.campaign, size: 14),
                    label: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text("ESCALATE (+15 HEAT • \$500)",
                          style: TextStyle(
                              fontSize: 10, fontWeight: FontWeight.w900)),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.amber,
                      side: BorderSide(color: Colors.amber.withOpacity(0.6)),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 6),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: feud.heat >= 100
                        ? null
                        : () async {
                            try {
                              HapticFeedback.mediumImpact();
                              await ref
                                  .read(rosterProvider.notifier)
                                  .escalateRivalry(feud.id, cost: 500);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                        "Rivalry escalated (+15 Heat)! \$500 logged in Master Ledger."),
                                    backgroundColor: Colors.amber,
                                  ),
                                );
                              }
                            } catch (e) {
                              if (context.mounted) {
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
                  ),
                ),
                const SizedBox(width: 8),
                TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white54,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: () async {
                    await ref
                        .read(rosterProvider.notifier)
                        .concludeRivalry(feud.id);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Rivalry concluded."),
                          backgroundColor: Colors.blueGrey,
                        ),
                      );
                    }
                  },
                  child: const Text("END",
                      style:
                          TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =====================================================================
  // --- TAB 2: HISTORY
  // =====================================================================
  Widget _buildHistoryTab(WidgetRef ref) {
    final historyAsync = ref.watch(liveHistoryProvider);

    return historyAsync.when(
      loading: () =>
          const Center(child: CircularProgressIndicator(color: Colors.amber)),
      error: (err, stack) => const Center(
          child: Text("Error loading archive.",
              style: TextStyle(color: Colors.red))),
      data: (history) {
        if (history.isEmpty) {
          return const Center(
            child: Text("No shows aired yet. Book Week 1 to start your archive!",
                style: TextStyle(color: Colors.white54, fontSize: 12)),
          );
        }

        final topHistory = history.take(12).toList();

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: topHistory.length,
          itemBuilder: (context, index) {
            final entry = topHistory[index];
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF1A1A1A),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.white12),
              ),
              child: Theme(
                data: Theme.of(context)
                    .copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  iconColor: Colors.amber,
                  collapsedIconColor: Colors.white54,
                  title: Row(
                    children: [
                      const Icon(Icons.live_tv,
                          color: Colors.white54, size: 18),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          "YR ${entry.year} WK ${entry.week} - ${entry.showName.toUpperCase()}",
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.star, color: Colors.amber, size: 14),
                      const SizedBox(width: 4),
                      Text("${entry.avgRating}",
                          style: const TextStyle(
                              color: Colors.amber,
                              fontWeight: FontWeight.w900,
                              fontSize: 14)),
                    ],
                  ),
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: const BoxDecoration(
                        color: Colors.black26,
                        border: Border(top: BorderSide(color: Colors.white10)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("SHOW ARCHIVE DATA",
                              style: TextStyle(
                                  color: Colors.white30,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.0)),
                          const SizedBox(height: 12),
                          if (entry.highlights.isEmpty)
                            _buildArchivedMatchRow(
                                "N/A", "No segment data found for this week."),
                          ...entry.highlights.map((highlightStr) {
                            List<String> parts = highlightStr.split(':');
                            String slot =
                                parts.length > 1 ? parts[0].trim() : "MATCH";
                            String desc = parts.length > 1
                                ? parts.sublist(1).join(':').trim()
                                : highlightStr;
                            return _buildArchivedMatchRow(slot, desc);
                          }),
                        ],
                      ),
                    )
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildArchivedMatchRow(String slot, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(slot.toUpperCase(),
                style: const TextStyle(
                    color: Colors.amber,
                    fontSize: 9,
                    fontWeight: FontWeight.bold)),
          ),
          Expanded(
            child: Text(description,
                style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                    fontStyle: FontStyle.italic)),
          ),
        ],
      ),
    );
  }

  // =====================================================================
  // --- TAB 3: LEGACY (Live Title History, Top-Rated Shows, Milestones & Archives)
  // =====================================================================
  Widget _buildLegacyTab(WidgetRef ref, RosterState rosterState) {
    final legacyAsync = ref.watch(liveLegacyProvider);
    final historyAsync = ref.watch(liveHistoryProvider);
    final milestonesAsync = ref.watch(liveMilestonesProvider);

    final Wrestler? worldChamp =
        rosterState.roster.where((w) => w.isChampion).firstOrNull;
    final Wrestler? tvChamp =
        rosterState.roster.where((w) => w.isTVChampion).firstOrNull;
    final shows = historyAsync.valueOrNull ?? const <ShowHistory>[];
    final topShows = List<ShowHistory>.from(shows)
      ..sort((a, b) => b.avgRating.compareTo(a.avgRating));
    final milestones = milestonesAsync.valueOrNull ?? const <Milestone>[];
    final unlockedMilestones = milestones.where((m) => m.isUnlocked).toList();
    final archives = legacyAsync.valueOrNull ?? const <YearlyArchive>[];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
      children: [
        // 1. CHAMPIONSHIP LINEAGE
        _buildLegacySectionTitle("CHAMPIONSHIP LINEAGE", Icons.emoji_events),
        Container(
          padding: const EdgeInsets.all(14),
          margin: const EdgeInsets.only(bottom: 18),
          decoration: BoxDecoration(
            color: const Color(0xFF1E1E1E),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.amber.withOpacity(0.45)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildLegacyStatRow(
                "World Heavyweight Champion",
                worldChamp?.name ?? "VACANT",
                valueColor: Colors.amber,
              ),
              const SizedBox(height: 8),
              _buildLegacyStatRow(
                "Television Champion",
                tvChamp?.name ?? "VACANT",
                valueColor: Colors.cyanAccent,
              ),
              if (rosterState.titleHistory.isNotEmpty) ...[
                const Divider(color: Colors.white10, height: 22),
                const Text("RECENT TITLE REIGNS",
                    style: TextStyle(
                        color: Colors.white38,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2)),
                const SizedBox(height: 8),
                ...rosterState.titleHistory.reversed.take(6).map(
                      (t) => Padding(
                        padding: const EdgeInsets.only(bottom: 6.0),
                        child: _buildLegacyStatRow(
                          t.beltName,
                          "${t.championName} (${t.reignWeeks} wk${t.reignWeeks == 1 ? '' : 's'})",
                        ),
                      ),
                    ),
              ],
            ],
          ),
        ),

        // 2. TOP-RATED SHOWS & MATCHES
        _buildLegacySectionTitle("TOP-RATED SHOWS & BOUTS", Icons.star),
        Container(
          padding: const EdgeInsets.all(14),
          margin: const EdgeInsets.only(bottom: 18),
          decoration: BoxDecoration(
            color: const Color(0xFF1E1E1E),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.white12),
          ),
          child: topShows.isEmpty
              ? const Text(
                  "Air your first show to begin tracking Hall-of-Fame ratings and Match of the Year contenders.",
                  style: TextStyle(color: Colors.white54, fontSize: 11),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: topShows.take(5).map((s) {
                    final String highlight =
                        s.highlights.isNotEmpty ? s.highlights.last : "";
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLegacyStatRow(
                            "Y${s.year} W${s.week} • ${s.showName}",
                            "${s.avgRating.toStringAsFixed(1)} ★",
                            valueColor: Colors.amber,
                          ),
                          if (highlight.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 2.0),
                              child: Text(
                                highlight,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    color: Colors.white54,
                                    fontSize: 10,
                                    fontStyle: FontStyle.italic),
                              ),
                            ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
        ),

        // 3. CAREER MILESTONES
        _buildLegacySectionTitle(
          "CAREER MILESTONES (${unlockedMilestones.length}/${milestones.length})",
          Icons.workspace_premium,
        ),
        Container(
          padding: const EdgeInsets.all(14),
          margin: const EdgeInsets.only(bottom: 18),
          decoration: BoxDecoration(
            color: const Color(0xFF1E1E1E),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.white12),
          ),
          child: unlockedMilestones.isEmpty
              ? const Text(
                  "No milestones unlocked yet. Sign a TV deal, lock in a Sponsor, or run your Week 1 broadcast!",
                  style: TextStyle(color: Colors.white54, fontSize: 11),
                )
              : Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: unlockedMilestones.take(12).map((m) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.amber.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: Colors.amber.withOpacity(0.6)),
                      ),
                      child: Text(
                        "🏆 ${m.title}",
                        style: const TextStyle(
                          color: Colors.amber,
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    );
                  }).toList(),
                ),
        ),

        // 4. YEARLY SEASON ARCHIVES
        _buildLegacySectionTitle("SEASON ARCHIVES", Icons.museum),
        if (archives.isEmpty)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A1A),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white10),
            ),
            child: const Text(
              "Complete Week 52 to enshrine your Year 1 Ratings War record, Annual Profit, and Wrestler of the Year.",
              style: TextStyle(color: Colors.white54, fontSize: 11),
            ),
          )
        else
          ...archives.map((archive) {
            final formattedProfitAbs = archive.totalProfit
                .abs()
                .toString()
                .replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
                    (Match m) => '${m[1]},');
            final formattedProfit = archive.totalProfit < 0
                ? "-\$$formattedProfitAbs"
                : "\$$formattedProfitAbs";
            final bool wonWar = archive.wins > archive.losses;
            final Color warColor =
                wonWar ? Colors.greenAccent : Colors.redAccent;
            final String warText =
                wonWar ? "RATINGS WAR VICTOR" : "RATINGS WAR DEFEAT";

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E1E),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text("YEAR ${archive.year} ARCHIVE",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: Colors.amber,
                                fontWeight: FontWeight.w900,
                                fontSize: 14,
                                letterSpacing: 1.0)),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        flex: 0,
                        child: Text(warText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                color: warColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 10)),
                      ),
                    ],
                  ),
                  const Divider(color: Colors.white10, height: 20),
                  _buildLegacyStatRow("Season Record",
                      "${archive.wins} W - ${archive.losses} L - ${archive.draws} D"),
                  const SizedBox(height: 6),
                  _buildLegacyStatRow("Annual Profit", formattedProfit),
                  const SizedBox(height: 6),
                  _buildLegacyStatRow(
                      "Wrestler of the Year", archive.wrestlerOfTheYear),
                  const SizedBox(height: 6),
                  _buildLegacyStatRow("Event of the Year",
                      "${archive.bestShowName} (⭐ ${archive.bestShowRating.toStringAsFixed(1)})"),
                ],
              ),
            );
          }),
      ],
    );
  }

  Widget _buildLegacySectionTitle(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          Icon(icon, color: Colors.amber, size: 15),
          const SizedBox(width: 6),
          Text(
            title,
            style: const TextStyle(
              color: Colors.amber,
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegacyStatRow(String label, String value,
      {Color valueColor = Colors.white}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
                color: Colors.white60,
                fontSize: 11,
                fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.right,
            style: TextStyle(
                color: valueColor, fontSize: 11, fontWeight: FontWeight.w900),
          ),
        ),
      ],
    );
  }

  // =====================================================================
  // --- TAB 4: ASSISTANT GM (Full 5-Match TV / 7-Match PPV Projection!)
  // =====================================================================
  Widget _buildAssistantGMTab(BuildContext context, WidgetRef ref,
      GameState gameState, RosterState rosterState) {
    final bool isPPV = gameState.isPPV;
    final List<String> slotLabels = isPPV
        ? const [
            "MAIN EVENT",
            "CO-MAIN EVENT",
            "GRUDGE SHOWCASE",
            "FEATURED CONTEST",
            "UNDERCARD BOUT 2",
            "UNDERCARD BOUT 1",
            "KICKOFF OPENER",
          ]
        : const [
            "MAIN EVENT",
            "CO-MAIN EVENT",
            "MID-CARD SHOWCASE",
            "UNDERCARD BOUT",
            "OPENING CONTEST",
          ];

    final liveFeuds = ref.watch(liveRivalriesProvider).valueOrNull ?? const <Rivalry>[];

    final List<Wrestler> activeRoster = List<Wrestler>.from(
      rosterState.roster.where(
        (w) =>
            w.companyId == 0 &&
            !w.isInjured &&
            !w.isOnIR &&
            !w.isHoldingOut &&
            !(w.isRetired ?? false) &&
            (isPPV || w.contractType != ContractType.specialAttraction),
      ),
    )..sort((a, b) => b.pop.compareTo(a.pop));

    final Set<int> projectedIds = {};
    final List<({String slot, String match, String reason, Color color})>
        projectedSlots = [];

    for (int i = 0; i < slotLabels.length; i++) {
      final String slotName = slotLabels[i];
      Wrestler? p1;
      Wrestler? p2;
      String reason = "Style-clash chemistry showcase.";
      Color accent = i == 0
          ? Colors.amber
          : (i == 1
              ? Colors.cyanAccent
              : (i == slotLabels.length - 1
                  ? Colors.redAccent
                  : Colors.greenAccent));

      // Use active feuds for top slots when available
      if (i < 2 && liveFeuds.isNotEmpty) {
        for (final feud in liveFeuds) {
          final a = activeRoster
              .where((w) =>
                  w.name == feud.wrestler1Name && !projectedIds.contains(w.id))
              .firstOrNull;
          final b = activeRoster
              .where((w) =>
                  w.name == feud.wrestler2Name && !projectedIds.contains(w.id))
              .firstOrNull;
          if (a != null && b != null) {
            p1 = a;
            p2 = b;
            reason = "Active Rivalry (${feud.heat} Heat) — ready to draw big!";
            break;
          }
        }
      }

      // Smart automatic top-star Main Event & card projection (NEVER shows "N/A - Start a Feud First!")
      if (p1 == null || p2 == null) {
        final remaining =
            activeRoster.where((w) => !projectedIds.contains(w.id)).toList();
        final pool = remaining.length >= 2 ? remaining : activeRoster;

        if (pool.length >= 2) {
          if (i == 0) {
            p1 = pool.firstWhere((w) => w.isChampion, orElse: () => pool.first);
            p2 = pool.firstWhere(
              (w) => w.id != p1!.id && w.isHeel != p1.isHeel,
              orElse: () => pool.firstWhere((w) => w.id != p1!.id),
            );
            final chem =
                MatchRatingEngine.evaluateStyleChemistry(p1.style, p2.style);
            reason = p1.isChampion
                ? "World Title Headliner • ${chem.label}"
                : "Top-Star Dream Main Event • ${chem.label}";
          } else if (i == 1) {
            p1 = pool.firstWhere((w) => w.isTVChampion,
                orElse: () => pool.first);
            p2 = pool.firstWhere(
              (w) => w.id != p1!.id && w.isHeel != p1.isHeel,
              orElse: () => pool.firstWhere((w) => w.id != p1!.id),
            );
            final chem =
                MatchRatingEngine.evaluateStyleChemistry(p1.style, p2.style);
            reason = p1.isTVChampion
                ? "Television Title Co-Main • ${chem.label}"
                : "Upper-Card Showcase • ${chem.label}";
          } else {
            p1 = pool.first;
            p2 = pool.firstWhere(
              (w) => w.id != p1!.id && w.isHeel != p1.isHeel,
              orElse: () => pool.firstWhere((w) => w.id != p1!.id),
            );
            final chem =
                MatchRatingEngine.evaluateStyleChemistry(p1.style, p2.style);
            reason = i == slotLabels.length - 1
                ? "Hot Crowd Opener • ${chem.label}"
                : "${p1.styleDisplayName} vs ${p2.styleDisplayName} • ${chem.label}";
          }
        }
      }

      if (p1 != null && p2 != null) {
        projectedIds.add(p1.id);
        projectedIds.add(p2.id);
        projectedSlots.add((
          slot: slotName,
          match: "${p1.name} vs ${p2.name}",
          reason: reason,
          color: accent,
        ));
      } else {
        projectedSlots.add((
          slot: slotName,
          match: "Sign more healthy wrestlers to fill slot",
          reason: "Roster below required healthy competitors.",
          color: Colors.white38,
        ));
      }
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.blueAccent.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.blueAccent.withOpacity(0.5)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.smart_toy, color: Colors.blueAccent, size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "ASSISTANT GM PROJECTION (${slotLabels.length}-MATCH ${isPPV ? 'PPV' : 'TV'} CARD)",
                        style: const TextStyle(
                            color: Colors.blueAccent,
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.0),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Optimized for your active roster (${activeRoster.length} ready), rivalries, and 7-Style Chemistry Matrix.",
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 11, height: 1.4),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          ...projectedSlots.map((s) => _buildDraftBoardSlot(
                slotName: s.slot,
                logicReason: s.reason,
                matchText: s.match,
                color: s.color,
              )),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.check_circle, color: Colors.black),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber,
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
              label: const Text("CLOSE & GO BOOK",
                  style: TextStyle(
                      fontWeight: FontWeight.w900, letterSpacing: 1.0)),
              onPressed: () {
                HapticFeedback.selectionClick();
                Navigator.pop(context);
              },
            ),
          ),
          const SizedBox(height: 36),
        ],
      ),
    );
  }

  Widget _buildDraftBoardSlot(
      {required String slotName,
      required String logicReason,
      required String matchText,
      required Color color}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(8),
        border: Border(left: BorderSide(color: color.withOpacity(0.85), width: 4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(slotName,
                  style: TextStyle(
                      color: color,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.4)),
              Icon(Icons.auto_awesome, color: color.withOpacity(0.35), size: 14),
            ],
          ),
          const SizedBox(height: 6),
          Text(matchText,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(logicReason,
              style: const TextStyle(
                  color: Colors.white54,
                  fontSize: 10,
                  fontStyle: FontStyle.italic)),
        ],
      ),
    );
  }
}
