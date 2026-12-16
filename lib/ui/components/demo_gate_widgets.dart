import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants.dart';
import '../../logic/game_state_provider.dart';

/// Slim top banner shown only when [kDemoMode] is true.
/// Displays "DEMO • WEEK X/4" alongside a "BUY FULL (10% OFF)" button.
class DemoModeBanner extends ConsumerWidget {
  const DemoModeBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!kDemoMode) return const SizedBox.shrink();

    final gameState = ref.watch(gameProvider);
    final int displayWeek = gameState.week.clamp(1, kDemoMaxWeeks);
    final bool isComplete = gameState.week > kDemoMaxWeeks;

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Color(0xFF141108),
        border: Border(
          bottom: BorderSide(color: Color(0xFFFFD740), width: 1.5),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: isComplete ? Colors.redAccent : const Color(0xFFFFD740),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: (isComplete
                              ? Colors.redAccent
                              : const Color(0xFFFFD740))
                          .withValues(alpha: 0.7),
                      blurRadius: 6,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  "DEMO • WEEK $displayWeek/$kDemoMaxWeeks",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.4,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                height: 28,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFFD740),
                    foregroundColor: Colors.black,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    showDemoCompleteModal(
                      context,
                      gameState,
                      isGateTriggered: isComplete,
                    );
                  },
                  child: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      "BUY FULL (10% OFF)",
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Opens the Comic-Noir "DEMO COMPLETE" modal with the player's 4-week summary
/// and storefront links to Steam, itch.io, and Apple App Store.
Future<void> showDemoCompleteModal(
  BuildContext context,
  GameState gameState, {
  bool isGateTriggered = true,
  VoidCallback? onReturnToOffice,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: !isGateTriggered,
    barrierColor: Colors.black.withValues(alpha: 0.86),
    builder: (ctx) => _DemoCompleteDialog(
      gameState: gameState,
      isGateTriggered: isGateTriggered,
      onReturnToOffice: onReturnToOffice,
    ),
  );
}

class _DemoCompleteDialog extends StatelessWidget {
  final GameState gameState;
  final bool isGateTriggered;
  final VoidCallback? onReturnToOffice;

  const _DemoCompleteDialog({
    required this.gameState,
    required this.isGateTriggered,
    this.onReturnToOffice,
  });

  String _formatCurrency(int amount) {
    final bool neg = amount < 0;
    final int abs = amount.abs();
    final String formatted = abs >= 1000000
        ? "${(abs / 1000000).toStringAsFixed(2)}M"
        : abs.toString().replaceAllMapped(
              RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
              (m) => '${m[1]},',
            );
    return "${neg ? '-' : ''}\$$formatted";
  }

  String _formatCount(int n) {
    return n.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]},',
        );
  }

  Future<void> _openStoreUrl(BuildContext context, String url) async {
    HapticFeedback.lightImpact();
    final uri = Uri.parse(url);
    final launched = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
      webOnlyWindowName: '_blank',
    );
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Could not open link: $url"),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isFinished = isGateTriggered || gameState.week > kDemoMaxWeeks;
    final entries = gameState.ledger;
    final int showsAired = entries.length.clamp(0, kDemoMaxWeeks);
    final double bestRating = entries.isEmpty
        ? 0.0
        : entries
            .map((e) => e.showRating)
            .reduce((a, b) => a > b ? a : b);
    final double avgRating = entries.isEmpty
        ? 0.0
        : entries.fold<double>(0.0, (sum, e) => sum + e.showRating) /
            entries.length;
    final int totalNetProfit =
        entries.fold<int>(0, (sum, e) => sum + e.profit);

    // Week 4 PPV entry if completed
    FinancialEntry? week4Entry;
    for (final e in entries) {
      if (e.week == kDemoMaxWeeks) {
        week4Entry = e;
        break;
      }
    }

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF0E0E10),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: const Color(0xFFFFD740), width: 2.5),
            boxShadow: const [
              BoxShadow(
                color: Color(0xFFFFD740),
                offset: Offset(5, 5),
                blurRadius: 0,
              ),
            ],
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // COMIC-NOIR HEADER STRIP
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
                  decoration: const BoxDecoration(
                    color: Color(0xFF1A160B),
                    border: Border(
                      bottom: BorderSide(color: Color(0xFFFFD740), width: 2),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFD740),
                              borderRadius: BorderRadius.circular(2),
                            ),
                            child: Text(
                              isFinished
                                  ? "4-WEEK BROWSER DEMO"
                                  : "FULL EDITION • 10% OFF",
                              style: const TextStyle(
                                color: Colors.black,
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ),
                          const Spacer(),
                          const Icon(
                            Icons.bolt,
                            color: Color(0xFFFFD740),
                            size: 20,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          isFinished ? "DEMO COMPLETE" : "BUY FULL EDITION",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2.0,
                            height: 1.05,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        isFinished
                            ? "You booked ${gameState.promotionName} all the way through the Month 1 PPV! Unlock the full game to continue into Week 5, 3 full seasons, championship wars, and permanent saves."
                            : "Ready to run the full 52-week territory war? Upgrade to the full edition of Squared Circle Tycoon with offline saves, multi-year careers, and community rosters.",
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // 4-WEEK RUN SUMMARY CARD
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFF17171A),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: Colors.white12, width: 1.5),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Expanded(
                                  child: Text(
                                    "4-WEEK PROMOTER SUMMARY",
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: Color(0xFFFFD740),
                                      fontSize: 10,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 1.4,
                                    ),
                                  ),
                                ),
                                Text(
                                  "$showsAired/$kDemoMaxWeeks SHOWS",
                                  style: const TextStyle(
                                    color: Colors.white54,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1.0,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: _SummaryStat(
                                    label: "TREASURY",
                                    value: _formatCurrency(gameState.cash),
                                    valueColor: gameState.cash >= 0
                                        ? Colors.greenAccent
                                        : Colors.redAccent,
                                  ),
                                ),
                                Container(
                                  width: 1,
                                  height: 30,
                                  color: Colors.white10,
                                ),
                                Expanded(
                                  child: _SummaryStat(
                                    label: "FANBASE",
                                    value: _formatCount(gameState.fans),
                                    valueColor: Colors.cyanAccent,
                                  ),
                                ),
                                Container(
                                  width: 1,
                                  height: 30,
                                  color: Colors.white10,
                                ),
                                Expanded(
                                  child: _SummaryStat(
                                    label: "REPUTATION",
                                    value: "${gameState.reputation}",
                                    valueColor: const Color(0xFFFFD740),
                                  ),
                                ),
                              ],
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 10),
                              child: Divider(color: Colors.white10, height: 1),
                            ),
                            Row(
                              children: [
                                Expanded(
                                  child: _SummaryStat(
                                    label: "RATINGS WAR",
                                    value:
                                        "${gameState.playerWins}W-${gameState.rivalWins}L-${gameState.draws}D",
                                    valueColor: Colors.white,
                                  ),
                                ),
                                Container(
                                  width: 1,
                                  height: 30,
                                  color: Colors.white10,
                                ),
                                Expanded(
                                  child: _SummaryStat(
                                    label: "BEST / AVG",
                                    value: entries.isEmpty
                                        ? "—"
                                        : "${bestRating.toStringAsFixed(1)} / ${avgRating.toStringAsFixed(1)} ⭐",
                                    valueColor: const Color(0xFFFFD740),
                                  ),
                                ),
                                Container(
                                  width: 1,
                                  height: 30,
                                  color: Colors.white10,
                                ),
                                Expanded(
                                  child: _SummaryStat(
                                    label: "NET P&L",
                                    value:
                                        "${totalNetProfit >= 0 ? '+' : ''}${_formatCurrency(totalNetProfit)}",
                                    valueColor: totalNetProfit >= 0
                                        ? Colors.greenAccent
                                        : Colors.redAccent,
                                  ),
                                ),
                              ],
                            ),
                            if (week4Entry != null) ...[
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.amber.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(
                                    color: Colors.amber.withValues(alpha: 0.35),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.emoji_events,
                                      color: Color(0xFFFFD740),
                                      size: 16,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        "WEEK 4 PPV: ${gameState.ppvNames.first.toUpperCase()} • ${week4Entry.showRating.toStringAsFixed(1)} ⭐ (${week4Entry.warResult})",
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.amberAccent,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w900,
                                          letterSpacing: 0.8,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),

                      const SizedBox(height: 18),

                      const Text(
                        "GET THE FULL GAME",
                        style: TextStyle(
                          color: Colors.white60,
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.6,
                        ),
                      ),
                      const SizedBox(height: 10),

                      // STORE BUTTON 1: ITCH.IO (WINDOWS & ANDROID) — HIGHLIGHTED
                      _StoreLinkButton(
                        icon: Icons.storefront,
                        title: "ITCH.IO (WINDOWS & ANDROID)",
                        subtitle: "Direct Download • 10% OFF Launch Offer",
                        accentColor: const Color(0xFFFFD740),
                        highlighted: true,
                        onTap: () => _openStoreUrl(context, kItchStoreUrl),
                      ),
                      const SizedBox(height: 10),

                      // STORE BUTTON 2: STEAM (PC)
                      _StoreLinkButton(
                        icon: Icons.sports_esports,
                        title: "STEAM (PC)",
                        subtitle: "Windows Desktop Edition",
                        accentColor: Colors.cyanAccent,
                        onTap: () => _openStoreUrl(context, kSteamStoreUrl),
                      ),
                      const SizedBox(height: 10),

                      // STORE BUTTON 3: APPLE APP STORE (iOS)
                      _StoreLinkButton(
                        icon: Icons.phone_iphone,
                        title: "APPLE APP STORE (iOS)",
                        subtitle: "iPhone & iPad Edition",
                        accentColor: Colors.white,
                        onTap: () => _openStoreUrl(context, kAppStoreUrl),
                      ),

                      const SizedBox(height: 14),

                      // FOOTER DISMISS BUTTON
                      SizedBox(
                        height: 40,
                        child: TextButton(
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.white54,
                          ),
                          onPressed: () {
                            Navigator.of(context).pop();
                            if (isFinished && onReturnToOffice != null) {
                              onReturnToOffice!();
                            }
                          },
                          child: Text(
                            isFinished
                                ? (onReturnToOffice != null
                                    ? "REVIEW OFFICE & STATS"
                                    : "CLOSE")
                                : "CONTINUE DEMO",
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SummaryStat extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;

  const _SummaryStat({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white38,
              fontSize: 9,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.9,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              maxLines: 1,
              style: TextStyle(
                color: valueColor,
                fontSize: 14,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StoreLinkButton extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color accentColor;
  final bool highlighted;
  final VoidCallback onTap;

  const _StoreLinkButton({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accentColor,
    this.highlighted = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color bgColor =
        highlighted ? const Color(0xFFFFD740) : const Color(0xFF1A1A1E);
    final Color fgColor = highlighted ? Colors.black : Colors.white;
    final Color subColor = highlighted ? Colors.black87 : Colors.white60;
    final Color borderColor =
        highlighted ? const Color(0xFFFFD740) : accentColor.withValues(alpha: 0.45);

    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(5),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(5),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: borderColor, width: 1.5),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: highlighted ? Colors.black : accentColor,
                size: 22,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: fgColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.9,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: subColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.open_in_new,
                color: highlighted ? Colors.black87 : Colors.white54,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
