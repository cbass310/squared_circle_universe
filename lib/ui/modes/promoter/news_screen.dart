import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/isar_compat.dart'; 
import '../../../core/constants.dart';
import '../../../data/isar_service.dart';
import '../../../data/models/news_item.dart';
import '../../../logic/game_state_provider.dart';
import '../../../logic/rpg_events_engine.dart';

// --- IMPORT FOR THE WATERMARK ---
import '../../components/tv_watermark.dart';

// 🚨 THE FIX: Direct Database Pipeline via race-free IsarService!
final liveNewsProvider = StreamProvider<List<NewsItem>>((ref) async* {
  final isar = await IsarService.open();
  if (isar == null) {
    yield [];
    return;
  }
  
  yield* isar.newsItems.where().sortByTimestampDesc().watch(fireImmediately: true);
});

class NewsScreen extends ConsumerStatefulWidget {
  const NewsScreen({super.key});

  @override
  ConsumerState<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends ConsumerState<NewsScreen> {
  int _selectedTabIndex = 0;
  int? _selectedMessageId;
  bool _isResolvingAction = false;

  bool _hasPendingDecision(NewsItem msg) {
    final type = msg.eventType;
    if (type == null || type.isEmpty || type == "TV_CANCELED") return false;
    return msg.resolvedAction == null || msg.resolvedAction!.isEmpty;
  }

  Future<void> _handleEmailChoice(NewsItem msg, String choiceKey, BuildContext feedbackContext) async {
    if (_isResolvingAction) return;
    setState(() => _isResolvingAction = true);
    HapticFeedback.mediumImpact();

    try {
      final result = await ref.read(gameProvider.notifier).resolveEmailAction(msg, choiceKey);
      if (!mounted) return;
      if (result == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Not enough cash in the treasury for that response!"),
            backgroundColor: Colors.redAccent,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result),
            backgroundColor: const Color(0xFF1E3A2F),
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
    } finally {
      if (mounted) setState(() => _isResolvingAction = false);
    }
  }

  Future<void> _deleteMessage(int id) async {
    HapticFeedback.heavyImpact();
    
    final isar = Isar.getInstance();
    if (isar != null) {
      await isar.writeTxn(() async {
        await isar.newsItems.delete(id);
      });
    }
  }

  void _openMessage(NewsItem msg, bool isDesktop) {
    HapticFeedback.selectionClick();
    
    // Mark as read instantly in the DB
    if (!msg.isRead) {
      final isar = Isar.getInstance();
      if (isar != null) {
        isar.writeTxn(() async {
          msg.isRead = true;
          await isar.newsItems.put(msg);
        });
      }
    }
    
    if (isDesktop) {
      setState(() => _selectedMessageId = msg.id);
    } else {
      setState(() => _selectedMessageId = msg.id);
      showModalBottomSheet(
        context: context,
        isScrollControlled: true, 
        backgroundColor: Colors.transparent, 
        builder: (bottomSheetContext) => Consumer(
          builder: (ctx, sheetRef, _) {
            final liveItems = sheetRef.watch(liveNewsProvider).valueOrNull ?? const <NewsItem>[];
            final liveMsg = liveItems.where((m) => m.id == msg.id).firstOrNull ?? msg;
            return DraggableScrollableSheet(
              initialChildSize: 0.85, 
              minChildSize: 0.5,
              maxChildSize: 0.95,
              builder: (_, controller) => Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF151515),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                  border: Border(top: BorderSide(color: _getCategoryColor(liveMsg.type), width: 2)),
                ),
                child: Column(
                  children: [
                    Container(
                      margin: const EdgeInsets.symmetric(vertical: 12),
                      height: 4, width: 40,
                      decoration: BoxDecoration(color: Colors.white30, borderRadius: BorderRadius.circular(2)),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        controller: controller,
                        padding: const EdgeInsets.all(24),
                        child: _buildMessageContent(liveMsg, bottomSheetContext, isDesktop: false), 
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ).whenComplete(() {
        if (mounted) setState(() => _selectedMessageId = null);
      });
    }
  }

  String _formatSenderName(String raw) {
    final trimmed = raw.trim();
    if (trimmed == "TheInsider") return "THE INSIDER";
    if (trimmed == "WrestlingObserver") return "WRESTLING OBSERVER";
    return trimmed.toUpperCase();
  }

  Color _getCategoryColor(String type) {
    switch (type) {
      case "EMAIL": return Colors.blueAccent;
      case "DIRT_SHEET": return Colors.redAccent;
      case "SOCIAL": return Colors.purpleAccent;
      default: return Colors.orangeAccent;
    }
  }

  IconData _getCategoryIcon(String type) {
    switch (type) {
      case "EMAIL": return Icons.email;
      case "DIRT_SHEET": return Icons.newspaper;
      case "SOCIAL": return Icons.tag;
      default: return Icons.message;
    }
  }

  @override
  Widget build(BuildContext context) {
    // 🚨 THE FIX: Watch the live Isar stream!
    final newsAsync = ref.watch(liveNewsProvider);

    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isDesktop = constraints.maxWidth >= kDesktopBreakpoint;

        return newsAsync.when(
          loading: () => const Scaffold(backgroundColor: Colors.black, body: Center(child: CircularProgressIndicator(color: Colors.amber))),
          error: (err, stack) => Scaffold(backgroundColor: Colors.black, body: Center(child: Text("Error: $err", style: const TextStyle(color: Colors.red)))),
          data: (allMessages) {
            
            // 🚨 THE FIX: Map the live database records to the correct tabs
            List<NewsItem> filteredMessages = [];
            if (_selectedTabIndex == 0) filteredMessages = allMessages.where((m) => m.type == "EMAIL").toList();
            if (_selectedTabIndex == 1) filteredMessages = allMessages.where((m) => m.type == "DIRT_SHEET").toList();
            if (_selectedTabIndex == 2) filteredMessages = allMessages.where((m) => m.type == "SOCIAL").toList();

            final NewsItem? selectedMessage = _selectedMessageId == null
                ? null
                : allMessages.where((m) => m.id == _selectedMessageId).firstOrNull;

            if (isDesktop) {
              return Scaffold(
                backgroundColor: Colors.black,
                body: SafeArea(
                  child: Row(
                    children: [
                      Expanded(flex: 4, child: _buildDashboard(filteredMessages, isDesktop)),
                      Expanded(
                        flex: 6, 
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            _buildArtworkPane(isMobile: false),
                            if (selectedMessage != null)
                              Container(
                                color: Colors.black.withOpacity(0.92),
                                child: SingleChildScrollView(
                                  padding: const EdgeInsets.all(36.0),
                                  child: _buildMessageContent(selectedMessage, context, isDesktop: true),
                                ),
                              ),
                          ],
                        ),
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
                      flex: 4,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          _buildArtworkPane(isMobile: true),
                          Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [Colors.black.withOpacity(0.4), Colors.black],
                                stops: const [0.5, 1.0],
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
                                    icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.amber, size: 20), 
                                    onPressed: () => Navigator.pop(context),
                                    padding: EdgeInsets.zero,
                                    alignment: Alignment.topLeft,
                                  ),
                                  const Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Icon(Icons.cell_tower_rounded, color: Colors.orangeAccent, size: 24),
                                          SizedBox(width: 8),
                                          Text("GLOBAL NETWORK", style: TextStyle(color: Colors.orangeAccent, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 2.0)),
                                        ],
                                      ),
                                      SizedBox(height: 4),
                                      Text("COMMUNICATIONS", style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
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
                      flex: 6,
                      child: Container(
                        color: Colors.black,
                        width: double.infinity,
                        child: _buildDashboard(filteredMessages, false),
                      ),
                    ),
                  ],
                ),
              );
            }
          }
        );
      }
    );
  }

  // =====================================================================
  // --- THE DASHBOARD INBOX (Shared by Desktop & Mobile)
  // =====================================================================
  Widget _buildDashboard(List<NewsItem> messages, bool isDesktop) {
    return Container(
      decoration: BoxDecoration(
        color: isDesktop ? const Color(0xFF121212) : Colors.black,
        border: isDesktop ? const Border(right: BorderSide(color: Colors.white10, width: 2)) : null,
      ),
      child: Column(
        children: [
          if (isDesktop)
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.orangeAccent, size: 20),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 8),
                    const Text("COMMUNICATIONS", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                  ],
                ),
              ),
            ),
          
          // TABS
          Container(
            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: isDesktop ? Colors.black : Colors.white10, width: isDesktop ? 3 : 1))),
            child: Row(
              children: [
                _buildTab(0, "INBOX"),
                _buildTab(1, "DIRT SHEET"),
                _buildTab(2, "SOCIAL"),
              ],
            ),
          ),
          
          const SizedBox(height: 8), 

          // INBOX LIST
          Expanded(
            child: messages.isEmpty
                ? const Center(child: Text("No new messages in this folder.", style: TextStyle(color: Colors.white54)))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final msg = messages[index];
                      final isSelected = _selectedMessageId == msg.id;
                      final bool needsDecision = _hasPendingDecision(msg);

                      Color msgColor = _getCategoryColor(msg.type);

                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: isSelected ? msgColor.withOpacity(0.08) : const Color(0xFF1A1A1A),
                          borderRadius: BorderRadius.circular(12),
                          border: isSelected 
                            ? Border.all(color: msgColor, width: 2)
                            : Border.all(color: needsDecision ? Colors.amber.withOpacity(0.55) : Colors.white10, width: 1),
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () => _openMessage(msg, isDesktop),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(color: msgColor.withOpacity(0.15), shape: BoxShape.circle),
                                    child: Icon(_getCategoryIcon(msg.type), color: msgColor, size: 20),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Flexible(
                                              child: Text(
                                                _formatSenderName(msg.sender),
                                                style: TextStyle(color: msg.isRead ? Colors.white54 : msgColor, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.0),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            if (needsDecision) ...[
                                              const SizedBox(width: 8),
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: Colors.amber.withOpacity(0.18),
                                                  borderRadius: BorderRadius.circular(4),
                                                  border: Border.all(color: Colors.amber, width: 1),
                                                ),
                                                child: const Text(
                                                  "ACTION",
                                                  style: TextStyle(color: Colors.amber, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 0.8),
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          msg.subject,
                                          style: TextStyle(color: msg.isRead ? Colors.white70 : Colors.white, fontSize: 14, fontWeight: msg.isRead ? FontWeight.normal : FontWeight.w800),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (!msg.isRead)
                                    Container(
                                      margin: const EdgeInsets.only(left: 8, right: 12), 
                                      width: 10, 
                                      height: 10, 
                                      decoration: BoxDecoration(color: msgColor, shape: BoxShape.circle)
                                    ),
                                  
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, color: Colors.white24, size: 22),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                    onPressed: () {
                                      _deleteMessage(msg.id);
                                      if (_selectedMessageId == msg.id) {
                                        setState(() => _selectedMessageId = null);
                                      }
                                    },
                                  )
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildTab(int index, String title) {
    bool isSelected = _selectedTabIndex == index;
    return Expanded(
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() {
            _selectedTabIndex = index;
            _selectedMessageId = null; 
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: isSelected ? Colors.orangeAccent : Colors.transparent, width: 3))),
          child: Center(
            child: Text(title, style: TextStyle(color: isSelected ? Colors.orangeAccent : Colors.grey, fontWeight: isSelected ? FontWeight.w900 : FontWeight.bold, fontSize: 11, letterSpacing: 1.5)),
          ),
        ),
      ),
    );
  }

  // =====================================================================
  // --- ARTWORK PANE (Shared)
  // =====================================================================
  Widget _buildArtworkPane({required bool isMobile}) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          "assets/images/office_background.png", 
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
                colors: [Colors.black.withOpacity(0.95), Colors.black.withOpacity(0.4), Colors.black.withOpacity(0.8)],
                stops: const [0.0, 0.5, 1.0],
              ),
            ),
          ),
        TVWatermark(isMobile: isMobile),
      ],
    );
  }

  // =====================================================================
  // --- THE MESSAGE CONTENT (Displayed in PC Right Pane or Mobile Modal)
  // =====================================================================
  Widget _buildMessageContent(NewsItem msg, BuildContext localContext, {required bool isDesktop}) {
    Color msgColor = _getCategoryColor(msg.type);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: msgColor.withOpacity(0.1), shape: BoxShape.circle), child: Icon(_getCategoryIcon(msg.type), color: msgColor, size: 30)),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(msg.subject, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900, height: 1.2)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text("From: ", style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12, fontWeight: FontWeight.bold)),
                      Flexible(
                        child: Text(
                          _formatSenderName(msg.sender),
                          style: TextStyle(color: msgColor, fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 1.0),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        const Padding(padding: EdgeInsets.symmetric(vertical: 24), child: Divider(color: Colors.white10, thickness: 2)),
        Text(msg.body, style: const TextStyle(color: Colors.white70, fontSize: 15, height: 1.6, letterSpacing: 0.5)),

        // --- INTERACTIVE RPG RESPONSE PANEL ---
        if (msg.resolvedAction != null && msg.resolvedAction!.isNotEmpty) ...[
          const SizedBox(height: 28),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.greenAccent.withOpacity(0.08),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.greenAccent.withOpacity(0.6), width: 1.5),
            ),
            child: Row(
              children: [
                const Icon(Icons.check_circle_outline, color: Colors.greenAccent, size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "DECISION LOGGED",
                        style: TextStyle(color: Colors.greenAccent, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.5),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        msg.resolvedAction!,
                        style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ] else if (_hasPendingDecision(msg)) ...[
          const SizedBox(height: 28),
          _buildInteractiveActions(msg, localContext),
        ],

        const SizedBox(height: 32),

        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            icon: const Icon(Icons.delete_forever_rounded, color: Colors.redAccent),
            label: const Text("DELETE MESSAGE", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, letterSpacing: 1.0)),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              side: const BorderSide(color: Colors.redAccent, width: 2),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              backgroundColor: Colors.redAccent.withOpacity(0.05),
            ),
            onPressed: () {
              _deleteMessage(msg.id);
              setState(() => _selectedMessageId = null);
              if (!isDesktop) {
                Navigator.pop(localContext);
              }
            },
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildInteractiveActions(NewsItem msg, BuildContext localContext) {
    final String type = msg.eventType ?? "";
    final int cost = msg.proposedCashAmount ?? 2000;
    final int halfCost = (cost ~/ 2).clamp(500, cost);
    final int currentCash = ref.watch(gameProvider).cash;

    List<Widget> buttons = [];

    if (type == "UNBOOKED_DEMAND") {
      buttons = [
        _buildActionButton(
          icon: Icons.trending_up,
          label: "PROMISE TV PUSH",
          subtitle: "Book within 2 weeks (+12 Morale)",
          accent: const Color(0xFFFFD740),
          onPressed: () => _handleEmailChoice(msg, "PROMISE_PUSH", localContext),
        ),
        _buildActionButton(
          icon: Icons.payments_outlined,
          label: "PAY QUIET BONUS (\$$cost)",
          subtitle: currentCash >= cost
              ? "+20 Morale • Logged in Master Ledger"
              : "Insufficient funds (Cash: \$$currentCash)",
          accent: Colors.cyanAccent,
          enabled: currentCash >= cost,
          onPressed: () => _handleEmailChoice(msg, "PAY_BONUS", localContext),
        ),
        _buildActionButton(
          icon: Icons.do_not_disturb_alt,
          label: "TELL THEM TO WAIT",
          subtitle: "No cost (-15 Morale)",
          accent: Colors.redAccent,
          onPressed: () => _handleEmailChoice(msg, "TELL_WAIT", localContext),
        ),
      ];
    } else if (type == "TITLE_SHOT_REQUEST") {
      buttons = [
        _buildActionButton(
          icon: Icons.emoji_events,
          label: "PROMISE TITLE SHOT",
          subtitle: "Deliver gold within 4 weeks (+15 Morale)",
          accent: const Color(0xFFFFD740),
          onPressed: () => _handleEmailChoice(msg, "PROMISE_TITLE", localContext),
        ),
        _buildActionButton(
          icon: Icons.payments_outlined,
          label: "PAY MAIN-EVENT BONUS (\$$cost)",
          subtitle: currentCash >= cost
              ? "+12 Morale • Logged in Master Ledger"
              : "Insufficient funds (Cash: \$$currentCash)",
          accent: Colors.cyanAccent,
          enabled: currentCash >= cost,
          onPressed: () => _handleEmailChoice(msg, "PAY_BONUS", localContext),
        ),
        _buildActionButton(
          icon: Icons.gavel,
          label: "TELL THEM TO EARN IT",
          subtitle: "No cost (-12 Morale)",
          accent: Colors.redAccent,
          onPressed: () => _handleEmailChoice(msg, "TELL_WAIT", localContext),
        ),
      ];
    } else if (type == "BONUS_DEMAND") {
      buttons = [
        _buildActionButton(
          icon: Icons.payments,
          label: "PAY FULL BONUS (\$$cost)",
          subtitle: currentCash >= cost
              ? "+20 Morale & clears holdout • Master Ledger"
              : "Insufficient funds (Cash: \$$currentCash)",
          accent: const Color(0xFFFFD740),
          enabled: currentCash >= cost,
          onPressed: () => _handleEmailChoice(msg, "PAY_BONUS", localContext),
        ),
        _buildActionButton(
          icon: Icons.handshake,
          label: "OFFER MERCH CUT (\$$halfCost)",
          subtitle: currentCash >= halfCost
              ? "+10 Morale • Master Ledger"
              : "Insufficient funds (Cash: \$$currentCash)",
          accent: Colors.cyanAccent,
          enabled: currentCash >= halfCost,
          onPressed: () => _handleEmailChoice(msg, "OFFER_HALF", localContext),
        ),
        _buildActionButton(
          icon: Icons.close,
          label: "DENY REQUEST",
          subtitle: "No cost (-18 Morale, risk of holdout)",
          accent: Colors.redAccent,
          onPressed: () => _handleEmailChoice(msg, "TELL_WAIT", localContext),
        ),
      ];
    } else if (type == "PROSPECT_POACH") {
      buttons = [
        _buildActionButton(
          icon: Icons.upgrade,
          label: "CALL UP TO MAIN ROSTER",
          subtitle: "Promotes prospect to active roster & adds salary to Master Ledger",
          accent: Colors.greenAccent,
          onPressed: () => _handleEmailChoice(msg, "CALL_UP", localContext),
        ),
        _buildActionButton(
          icon: Icons.monetization_on_outlined,
          label: "LET RIVAL SIGN (+\$$cost BUYOUT)",
          subtitle: "Removes from Academy & logs +\$$cost buyout fee to Master Ledger",
          accent: const Color(0xFFFFD740),
          onPressed: () => _handleEmailChoice(msg, "LET_RIVAL_SIGN", localContext),
        ),
      ];
    } else if (type == "VETERAN_RETIREMENT") {
      buttons = [
        _buildActionButton(
          icon: Icons.celebration,
          label: "APPROVE FAREWELL TOUR",
          subtitle: "Book a Farewell Match before retirement (+0.5★ match bonus, frees payroll)",
          accent: const Color(0xFFFFD740),
          onPressed: () => _handleEmailChoice(msg, "FAREWELL_TOUR", localContext),
        ),
        _buildActionButton(
          icon: Icons.star_outline,
          label: "OFFER SPECIAL ATTRACTION (\$$cost)",
          subtitle: currentCash >= cost
              ? "Converts to PPV-only legend deal • Logged in Master Ledger"
              : "Insufficient funds (Cash: \$$currentCash)",
          accent: Colors.cyanAccent,
          enabled: currentCash >= cost,
          onPressed: () => _handleEmailChoice(msg, "SPECIAL_ATTRACTION_EXT", localContext),
        ),
      ];
    } else if (type == "RPG_CURVEBALL") {
      final int venueLevel = ref.watch(gameProvider).venueLevel;
      final spec = RpgEventsEngine.findInteractiveById(msg.curveballId);
      final choices = spec?.choices?.call(venueLevel) ?? const <CurveballChoiceSpec>[];
      buttons = choices.map((c) {
        final bool affordable = c.cashDelta >= 0 || currentCash >= -c.cashDelta;
        final Color accent = c.cashDelta > 0
            ? Colors.greenAccent
            : (c.cashDelta < 0 ? const Color(0xFFFFD740) : Colors.cyanAccent);
        return _buildActionButton(
          icon: c.cashDelta > 0
              ? Icons.monetization_on_outlined
              : (c.cashDelta < 0 ? Icons.payments_outlined : Icons.bolt),
          label: c.label,
          subtitle: affordable
              ? c.subtitle
              : "Insufficient funds (Cash: \$$currentCash)",
          accent: accent,
          enabled: affordable,
          onPressed: () => _handleEmailChoice(msg, c.key, localContext),
        );
      }).toList();
    } else if (type == "BOARD_WARNING" || type == "TV_WARNING") {
      buttons = [
        _buildActionButton(
          icon: Icons.campaign,
          label: "EMERGENCY PROMO BLITZ (\$$cost)",
          subtitle: currentCash >= cost
              ? "Boost Fans & +2 Rep • Master Ledger"
              : "Insufficient funds (Cash: \$$currentCash)",
          accent: const Color(0xFFFFD740),
          enabled: currentCash >= cost,
          onPressed: () => _handleEmailChoice(msg, "PROMO_BLITZ", localContext),
        ),
        _buildActionButton(
          icon: Icons.groups,
          label: "LOCKER-ROOM PEP TALK (FREE)",
          subtitle: "+4 Morale across active roster",
          accent: Colors.cyanAccent,
          onPressed: () => _handleEmailChoice(msg, "HOLD_MEETING", localContext),
        ),
        _buildActionButton(
          icon: Icons.check,
          label: "STAY THE COURSE",
          subtitle: "Acknowledge warning (No cost)",
          accent: Colors.white54,
          onPressed: () => _handleEmailChoice(msg, "STAY_COURSE", localContext),
        ),
      ];
    }

    if (buttons.isEmpty) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF181818),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.amber.withOpacity(0.45), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.bolt, color: Colors.amber, size: 18),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  "PROMOTER RESPONSE REQUIRED",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Colors.amber, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.2),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...buttons,
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required String subtitle,
    required Color accent,
    required VoidCallback onPressed,
    bool enabled = true,
  }) {
    final bool canTap = enabled && !_isResolvingAction;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10.0),
      child: Material(
        color: canTap ? accent.withOpacity(0.10) : Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: canTap ? onPressed : null,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: canTap ? accent.withOpacity(0.75) : Colors.white12,
                width: 1.5,
              ),
            ),
            child: Row(
              children: [
                Icon(icon, color: canTap ? accent : Colors.white24, size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: TextStyle(
                          color: canTap ? Colors.white : Colors.white38,
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: TextStyle(
                          color: canTap ? Colors.white60 : Colors.white24,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: canTap ? accent : Colors.white24, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}