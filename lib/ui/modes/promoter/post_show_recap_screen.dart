import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants.dart';
import '../../../data/models/backstage_play.dart';
import '../../../data/models/match.dart';
import '../../../logic/game_state_provider.dart';
import 'report_screen.dart';
import 'promoter_home_screen.dart';
import '../../components/tv_watermark.dart';
import '../../components/demo_gate_widgets.dart';

class PostShowRecapScreen extends ConsumerStatefulWidget {
  final List<Match> completedCard;

  const PostShowRecapScreen({super.key, required this.completedCard});

  @override
  ConsumerState<PostShowRecapScreen> createState() =>
      _PostShowRecapScreenState();
}

class _PostShowRecapScreenState extends ConsumerState<PostShowRecapScreen> {
  final ScrollController _resultsScrollController = ScrollController();

  @override
  void dispose() {
    _resultsScrollController.dispose();
    super.dispose();
  }

  String _formatMatchup(Match match) {
    final participants = match.effectiveParticipants;
    if (participants.isNotEmpty) {
      final names = participants
          .map((w) => w.name.trim())
          .where((n) => n.isNotEmpty)
          .toList();
      if (names.length >= 2) return "${names[0]} vs ${names[1]}";
      if (names.length == 1) return names[0];
    }
    final win = match.winnerName.trim();
    final lose = match.loserName.trim();
    if (win.isEmpty || win == "Draw") {
      return lose.isNotEmpty ? lose.replaceAll(" & ", " vs ") : "Draw / No Contest";
    }
    if (lose.isNotEmpty && lose != "Unknown" && lose != "Draw") {
      return "$win vs $lose";
    }
    return win;
  }

  String _slotTag(int index, int total) {
    if (index == total - 1) return "MAIN EVENT";
    if (index == total - 2 && total >= 4) return "CO-MAIN";
    if (index == 0) return "OPENER";
    return "MATCH ${index + 1}";
  }

  Widget _buildRatingBreakdownCard(GameState gameState) {
    final double pacingDeltaPct = ((gameState.lastShowPacingMod - 1.0) * 100);
    final String pacingText = pacingDeltaPct == 0
        ? "x1.00 (Neutral)"
        : "x${gameState.lastShowPacingMod.toStringAsFixed(2)} (${pacingDeltaPct > 0 ? '+' : ''}${pacingDeltaPct.round()}%)";
    final Color pacingColor = pacingDeltaPct > 0
        ? const Color(0xFF26A69A)
        : (pacingDeltaPct < 0 ? const Color(0xFFEF5350) : Colors.white70);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFFFD740).withOpacity(0.35), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.analytics_outlined, color: Color(0xFFFFD740), size: 15),
              SizedBox(width: 6),
              Text(
                "RATING BREAKDOWN",
                style: TextStyle(
                  color: Color(0xFFFFD740),
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildBreakdownChip(
                label: "RAW AVG",
                value: "${gameState.lastShowRawAverage.toStringAsFixed(2)}★",
                color: Colors.white,
              ),
              _buildBreakdownChip(
                label: "PACING",
                value: pacingText,
                color: pacingColor,
              ),
              _buildBreakdownChip(
                label: "PROD BONUS",
                value: "+${gameState.lastShowProductionBonus.toStringAsFixed(1)}★",
                color: const Color(0xFF26A69A),
              ),
              if (gameState.lastShowFalloutBonusUsed > 0)
                _buildBreakdownChip(
                  label: "FALLOUT",
                  value: "+${gameState.lastShowFalloutBonusUsed.toStringAsFixed(2)}★",
                  color: const Color(0xFFFFD740),
                ),
              if (gameState.lastShowBackstagePlayNote != null &&
                  gameState.lastShowBackstagePlayNote!.isNotEmpty)
                _buildBreakdownChip(
                  label: "BACKSTAGE",
                  value: gameState.lastShowBackstagePlayNote!,
                  color: const Color(0xFF26A69A),
                ),
              if (gameState.lastShowRivalCounterPlayNote != null &&
                  gameState.lastShowRivalCounterPlayNote!.isNotEmpty)
                _buildBreakdownChip(
                  label: "COUNTER-PLAY",
                  value: gameState.lastShowRivalCounterPlayNote!,
                  color: const Color(0xFFEF5350),
                ),
            ],
          ),
          if (gameState.lastShowPacingNotes.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              gameState.lastShowPacingNotes.join(" • "),
              style: const TextStyle(
                color: Colors.white60,
                fontSize: 10,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
          if (gameState.lastShowWasBroadcastCapped) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFFFD740).withOpacity(0.14),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFFFD740)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.warning_amber_rounded, color: Color(0xFFFFD740), size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      "Capped at ${gameState.lastShowBroadcastCapValue.toStringAsFixed(1)}★ — Upgrade Broadcast Tech",
                      style: const TextStyle(
                        color: Color(0xFFFFD740),
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBreakdownChip({
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              color: color.withOpacity(0.8),
              fontSize: 8,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNewBriefcasePlayCard(GameState gameState) {
    final play = gameState.lastEarnedBriefcasePlay;
    if (play == null) return const SizedBox.shrink();
    final spec = BackstagePlayCatalog.forType(play);
    final Color alignmentColor =
        spec.isDirty ? const Color(0xFFEF5350) : const Color(0xFF26A69A);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFFFD740), width: 2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33FFD740),
            offset: Offset(2, 2),
            blurRadius: 0,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.work_outline_rounded, color: Color(0xFFFFD740), size: 16),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  "NEW BRIEFCASE PLAY ACQUIRED",
                  style: TextStyle(
                    color: Color(0xFFFFD740),
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: alignmentColor.withOpacity(0.16),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: alignmentColor),
                ),
                child: Text(
                  spec.isDirty ? "DIRTY" : "CLEAN",
                  style: TextStyle(
                    color: alignmentColor,
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          if (gameState.lastEarnedBriefcaseReason != null &&
              gameState.lastEarnedBriefcaseReason!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              gameState.lastEarnedBriefcaseReason!,
              style: const TextStyle(
                color: Colors.white54,
                fontSize: 9,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.8,
              ),
            ),
          ],
          const SizedBox(height: 6),
          Text(
            spec.title.toUpperCase(),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            spec.shortEffect,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 11,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final gameState = ref.watch(gameProvider);
    final lastLedger = gameState.ledger.isNotEmpty ? gameState.ledger.first : null;

    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isDesktop = constraints.maxWidth >= kDesktopBreakpoint;

        if (isDesktop) {
          final Widget desktopBody = SafeArea(
            top: !kDemoMode,
            child: Row(
              children: [
                Expanded(
                  flex: 5,
                  child: _buildDashboard(
                      context, gameState, widget.completedCard, lastLedger, true),
                ),
                Expanded(
                  flex: 5,
                  child: _buildArtworkPane(isMobile: false),
                ),
              ],
            ),
          );
          return Scaffold(
            backgroundColor: Colors.black,
            body: kDemoMode
                ? Column(
                    children: [
                      const DemoModeBanner(),
                      Expanded(child: desktopBody),
                    ],
                  )
                : desktopBody,
          );
        } else {
          return Scaffold(
            backgroundColor: Colors.black,
            body: Column(
              children: [
                if (kDemoMode) const DemoModeBanner(),
                Expanded(
                  flex: 3,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      _buildArtworkPane(isMobile: true),
                      const SafeArea(
                        top: !kDemoMode,
                        child: Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("POST-SHOW",
                                  style: TextStyle(
                                      color: Colors.amber,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 2.0)),
                              SizedBox(height: 4),
                              Text("WEEKLY GM RECAP",
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 24,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 1.5)),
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
                        context, gameState, widget.completedCard, lastLedger, false),
                  ),
                ),
              ],
            ),
          );
        }
      },
    );
  }

  Widget _buildDashboard(BuildContext context, GameState gameState,
      List<Match> completedCard, dynamic lastLedger, bool isDesktop) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF121212),
        border: isDesktop
            ? const Border(right: BorderSide(color: Colors.white10, width: 2))
            : const Border(top: BorderSide(color: Colors.white10, width: 2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isDesktop)
            const SafeArea(
              bottom: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 18, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("WEEKLY GM RECAP",
                        style: TextStyle(
                            color: Colors.amber,
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.5)),
                    Text("Squared Circle Wrestling",
                        style: TextStyle(
                            color: Colors.grey,
                            fontSize: 11,
                            letterSpacing: 2.0)),
                  ],
                ),
              ),
            ),
          if (isDesktop) Container(height: 1, color: Colors.white10),

          // RATINGS WAR PANEL (Compact so all 5-7 matches have plenty of scroll room)
          if (lastLedger != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1E1E),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: lastLedger.warResult == "VICTORY"
                        ? Colors.greenAccent
                        : (lastLedger.warResult == "DEFEAT"
                            ? Colors.redAccent
                            : Colors.grey),
                    width: 2,
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("SCW RATING",
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold)),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text("${lastLedger.showRating} ⭐",
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Column(
                        children: [
                          Text(
                            lastLedger.warResult,
                            style: TextStyle(
                              color: lastLedger.warResult == "VICTORY"
                                  ? Colors.greenAccent
                                  : (lastLedger.warResult == "DEFEAT"
                                      ? Colors.redAccent
                                      : Colors.grey),
                              fontWeight: FontWeight.w900,
                              fontSize: 14,
                              letterSpacing: 1.0,
                            ),
                          ),
                          Icon(
                            lastLedger.warResult == "VICTORY"
                                ? Icons.arrow_upward
                                : (lastLedger.warResult == "DEFEAT"
                                    ? Icons.arrow_downward
                                    : Icons.drag_handle),
                            color: lastLedger.warResult == "VICTORY"
                                ? Colors.greenAccent
                                : (lastLedger.warResult == "DEFEAT"
                                    ? Colors.redAccent
                                    : Colors.grey),
                            size: 18,
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text("RIVAL RATING",
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold)),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: Text("${lastLedger.rivalRating} ⭐",
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

          const SizedBox(height: 12),

          // SCROLLABLE RECAP FEED: Rating Breakdown + New Briefcase Play + Match Results
          // Placed inside the scrollable ListView so compact 600px viewports never overflow!
          Expanded(
            child: Scrollbar(
              controller: _resultsScrollController,
              thumbVisibility: true,
              child: ListView(
                controller: _resultsScrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                children: [
                  _buildRatingBreakdownCard(gameState),
                  if (gameState.lastEarnedBriefcasePlay != null)
                    _buildNewBriefcasePlayCard(gameState),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(0, 6, 0, 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            "OFFICIAL MATCH RESULTS (${completedCard.length})",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white54,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Flexible(
                          flex: 0,
                          child: Text(
                            "SCROLL TO VIEW ALL",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white30,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  ...List.generate(completedCard.length, (index) {
                    final match = completedCard[index];
                    final String matchup = _formatMatchup(match);
                    final String slot = _slotTag(index, completedCard.length);
                    final bool isDraw =
                        match.winnerName.isEmpty || match.winnerName == "Draw";

                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1A1A1A),
                        borderRadius: BorderRadius.circular(8),
                        border: Border(
                          left: BorderSide(
                            color: match.rating >= 4.0
                                ? Colors.amber
                                : Colors.blueAccent,
                            width: 4,
                          ),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                slot,
                                style: TextStyle(
                                  color: index == completedCard.length - 1
                                      ? Colors.amber
                                      : Colors.white38,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1.2,
                                ),
                              ),
                              Text(
                                "${match.rating.toStringAsFixed(1)} ⭐",
                                style: TextStyle(
                                  color: match.rating >= 4.0
                                      ? Colors.amber
                                      : Colors.white,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            matchup,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            isDraw
                                ? "Result: ${match.finishType}"
                                : "Winner: ${match.winnerName} (${match.finishType})",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.greenAccent,
                              fontSize: 11,
                            ),
                          ),
                          if (match.chaosEventNote != null &&
                              match.chaosEventNote!.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 4.0),
                              child: Text(
                                "⚡ ${match.chaosEventNote}",
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.cyanAccent,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),

          // PINNED BOTTOM CTA (Never overlaps or clips match results!)
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
            decoration: const BoxDecoration(
              color: Color(0xFF121212),
              border: Border(top: BorderSide(color: Colors.white10)),
            ),
            child: SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: () {
                  HapticFeedback.heavyImpact();
                  if (kDemoMode && gameState.week > kDemoMaxWeeks) {
                    showDemoCompleteModal(
                      context,
                      gameState,
                      isGateTriggered: true,
                      onReturnToOffice: () {
                        if (!context.mounted) return;
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const PromoterHomeScreen()),
                          (route) => route.isFirst,
                        );
                      },
                    );
                    return;
                  }
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const PromoterHomeScreen()),
                    (route) => route.isFirst,
                  );
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ReportScreen()),
                  );
                },
                child: const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    "FINALIZE FINANCES & ADVANCE",
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.0,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildArtworkPane({required bool isMobile}) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          "assets/images/office_bg.png",
          fit: BoxFit.cover,
          alignment: Alignment.center,
          errorBuilder: (c, e, s) => Container(
            color: Colors.grey[900],
            child: const Center(
                child: Icon(Icons.desk, size: 100, color: Colors.white10)),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: isMobile ? Alignment.topCenter : Alignment.centerLeft,
              end: isMobile ? Alignment.bottomCenter : Alignment.centerRight,
              colors: [
                Colors.black.withOpacity(0.9),
                Colors.black.withOpacity(0.4),
                if (!isMobile) Colors.black.withOpacity(0.8) else Colors.transparent
              ],
              stops: isMobile ? const [0.0, 0.6, 1.0] : const [0.0, 0.4, 1.0],
            ),
          ),
        ),
        if (!isMobile) const TVWatermark(isMobile: false),
      ],
    );
  }
}
