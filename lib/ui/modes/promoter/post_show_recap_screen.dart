import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants.dart';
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
    if (match.wrestlers.isNotEmpty) {
      final names = match.wrestlers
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

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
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

          // SCROLLABLE OFFICIAL MATCH RESULTS (Handles 5 TV / 7 PPV matches cleanly!)
          Expanded(
            child: Scrollbar(
              controller: _resultsScrollController,
              thumbVisibility: true,
              child: ListView.builder(
                controller: _resultsScrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                itemCount: completedCard.length,
                itemBuilder: (context, index) {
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
                },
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
