import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/isar_compat.dart';
import '../../../core/constants.dart';
import '../../../data/isar_service.dart';
import '../../../logic/game_state_provider.dart';
import '../../../data/models/financial_record.dart';

// --- IMPORT FOR THE WATERMARK ---
import '../../components/tv_watermark.dart';

final financialHistoryProvider = FutureProvider.autoDispose<List<FinancialRecord>>((ref) async {
  final isar = await IsarService.open();
  if (isar == null) return [];
  // Grab the last 12 weeks for a deeper history log
  return await isar.financialRecords.where().sortByYearDesc().thenByWeekDesc().limit(12).findAll();
});

class ReportScreen extends ConsumerStatefulWidget {
  const ReportScreen({super.key});

  @override
  ConsumerState<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends ConsumerState<ReportScreen> {
  FinancialRecord? _selectedRecord;

  void _selectRecord(FinancialRecord r, bool isDesktop) {
    setState(() {
      _selectedRecord = r;
    });

    if (!isDesktop) {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true, 
        backgroundColor: Colors.transparent, 
        builder: (context) => DraggableScrollableSheet(
          initialChildSize: 0.9, 
          minChildSize: 0.5,
          maxChildSize: 0.95,
          builder: (_, controller) => Container(
            decoration: const BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              border: Border(top: BorderSide(color: Colors.white24, width: 2)),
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
                    child: _buildDetailContent(), 
                  ),
                ),
              ],
            ),
          ),
        ),
      ).whenComplete(() {
        setState(() {
          _selectedRecord = null;
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final gameState = ref.watch(gameProvider);
    final historyAsync = ref.watch(financialHistoryProvider);
    
    // 🚨 SMART LAYOUT BUILDER 🚨
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isDesktop = constraints.maxWidth >= kDesktopBreakpoint;

        if (isDesktop) {
          // 💻 PC LAYOUT (Wide Side-by-Side)
          return Scaffold(
            backgroundColor: Colors.black,
            body: SafeArea(
              child: Row(
                children: [
                  Expanded(flex: 4, child: _buildLeftColumn(gameState, historyAsync, true)),
                  Expanded(
                    flex: 6, 
                    child: Container(
                      color: Colors.black,
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(40),
                        child: _selectedRecord == null ? const SizedBox.shrink() : _buildDetailContent(),
                      ),
                    )
                  ),
                ],
              ),
            ),
          );
        } else {
          // 📱 MOBILE LAYOUT (40/60 Vertical Split)
          return Scaffold(
            backgroundColor: Colors.black,
            body: Column(
              children: [
                // TOP 40%: The Cinematic Viewport
                Expanded(
                  flex: 4,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        "assets/images/office_background.png", 
                        fit: BoxFit.cover,
                        errorBuilder: (c, e, s) => Container(color: const Color(0xFF151515)),
                      ),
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
                      const TVWatermark(isMobile: true),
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
                                      Icon(Icons.attach_money, color: Colors.greenAccent, size: 24),
                                      SizedBox(width: 8),
                                      Text("FINANCIAL DEPARTMENT", style: TextStyle(color: Colors.greenAccent, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 2.0)),
                                    ],
                                  ),
                                  SizedBox(height: 4),
                                  Text("EXECUTIVE LEDGER", style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // BOTTOM 60%: The Scrollable Ledger
                Expanded(
                  flex: 6,
                  child: Container(
                    color: Colors.black,
                    width: double.infinity,
                    child: _buildLeftColumn(gameState, historyAsync, false),
                  ),
                ),
              ],
            ),
          );
        }
      }
    );
  }

  // ----------------------------------------------------------------
  // WIDGET: LEFT COLUMN (Summary & History List - Shared)
  // ----------------------------------------------------------------
  Widget _buildLeftColumn(GameState gameState, AsyncValue<List<FinancialRecord>> historyAsync, bool isDesktop) {
    return Container(
      decoration: BoxDecoration(
        color: isDesktop ? const Color(0xFF121212) : Colors.black,
        border: isDesktop ? const Border(right: BorderSide(color: Colors.white10, width: 2)) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // HEADER AREA (PC ONLY - Mobile uses the image overlay)
          if (isDesktop)
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.amber, size: 20),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 8),
                    const Text("EXECUTIVE LEDGER", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                  ],
                ),
              ),
            ),

          // THE DATA
          Expanded(
            child: historyAsync.when(
              loading: () => const Center(child: CircularProgressIndicator(color: Colors.amber)),
              error: (err, stack) => Center(child: Text("Error: $err", style: const TextStyle(color: Colors.red))),
              data: (records) {
                if (records.isEmpty) {
                  return _buildEmptyState(gameState);
                }

                // If on desktop and nothing selected, default to the most recent week
                if (isDesktop && _selectedRecord == null) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) setState(() => _selectedRecord = records.first);
                  });
                }

                return ListView(
                  padding: const EdgeInsets.only(bottom: 24),
                  children: [
                    _buildTopLineSummary(gameState, records),
                    if (gameState.pendingLedger.hasActivity)
                      _buildPendingWeekCard(gameState),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text("HISTORICAL LEDGER", style: TextStyle(color: Colors.white54, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                      ),
                    ),
                    ...records.map((r) {
                      final isSelected = _selectedRecord?.id == r.id;

                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: GestureDetector(
                          onTap: () => _selectRecord(r, isDesktop),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: isSelected ? Colors.amber.withOpacity(0.05) : const Color(0xFF1A1A1A),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: isSelected ? Colors.amber : Colors.white10, width: isSelected ? 2 : 1),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text("Year ${r.year}, Week ${r.week}", maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                                      const SizedBox(height: 4),
                                      Text(r.netProfit >= 0 ? "PROFIT" : "LOSS", style: TextStyle(color: r.netProfit >= 0 ? Colors.green : Colors.red, fontSize: 10, fontWeight: FontWeight.w900)),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(_formatCurrency(r.netProfit, showPlus: true), style: TextStyle(color: r.netProfit >= 0 ? Colors.greenAccent : Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 16)),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(GameState gameState) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(color: const Color(0xFF1E1E1E), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white10)),
            child: Column(
              children: [
                const Text("STARTING CAPITAL", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, letterSpacing: 1.0)),
                const SizedBox(height: 10),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(_formatCurrency(gameState.cash), style: const TextStyle(color: Colors.greenAccent, fontSize: 40, fontWeight: FontWeight.w900)),
                ),
              ],
            ),
          ),
          if (gameState.pendingLedger.hasActivity) ...[
            const SizedBox(height: 16),
            _buildPendingWeekCard(gameState),
          ],
          const SizedBox(height: 36),
          const Center(child: Text("No financial data yet.\nRun your first show to generate a ledger.", textAlign: TextAlign.center, style: TextStyle(color: Colors.white30, fontSize: 16))),
        ],
      ),
    );
  }

  Widget _buildTopLineSummary(GameState gameState, List<FinancialRecord> records) {
    int totalNet = 0;
    int count = records.length > 3 ? 3 : records.length;
    for (int i = 0; i < count; i++) {
      totalNet += records[i].netProfit;
    }
    int avgNet = totalNet ~/ count;
    
    String runwayText;
    Color runwayColor;
    if (avgNet >= 0) {
      runwayText = "RUNWAY: INFINITE (PROFITABLE)";
      runwayColor = Colors.greenAccent;
    } else {
      int weeksLeft = avgNet == 0 ? 999 : gameState.cash ~/ avgNet.abs();
      runwayText = "WARNING: BUDGET EXHAUSTED IN $weeksLeft WEEKS";
      runwayColor = Colors.redAccent;
    }

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF1E1E1E), Color(0xFF151515)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(12), 
        border: Border.all(color: Colors.white12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 10, offset: const Offset(0, 5))],
      ),
      child: Column(
        children: [
          const Text("TOTAL TREASURY", style: TextStyle(color: Colors.white54, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(_formatCurrency(gameState.cash), style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900, fontFamily: "Monospace")),
          ),
          const Padding(padding: EdgeInsets.symmetric(vertical: 16), child: Divider(color: Colors.white10, height: 1)),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(color: runwayColor.withOpacity(0.1), borderRadius: BorderRadius.circular(6), border: Border.all(color: runwayColor.withOpacity(0.3))),
            child: Text(runwayText, textAlign: TextAlign.center, style: TextStyle(color: runwayColor, fontWeight: FontWeight.w900, fontSize: 10, letterSpacing: 0.8)),
          ),
        ],
      ),
    );
  }

  Widget _buildPendingWeekCard(GameState gameState) {
    final p = gameState.pendingLedger;
    final int net = p.netDelta;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.amber.withOpacity(0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.amber.withOpacity(0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text("WEEK ${gameState.week} LIVE ACTIVITY", maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.amber, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
              ),
              const SizedBox(width: 8),
              Text(_formatCurrency(net, showPlus: true), style: TextStyle(color: net >= 0 ? Colors.greenAccent : Colors.redAccent, fontWeight: FontWeight.w900, fontSize: 13, fontFamily: "Monospace")),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              if (p.sponsorUpfrontIncome > 0) _buildLegend("Sponsor Upfront", Colors.purpleAccent, p.sponsorUpfrontIncome),
              if (p.eventIncome > 0) _buildLegend("Events (+)", Colors.cyanAccent, p.eventIncome),
              if (p.trainingAndScoutingCosts > 0) _buildLegend("Academy/Scout", Colors.blueAccent, p.trainingAndScoutingCosts),
              if (p.talentBonusAndBuyoutCosts > 0) _buildLegend("Bonuses/Buyouts", Colors.amber, p.talentBonusAndBuyoutCosts),
              if (p.capitalExpenditures > 0) _buildLegend("CapEx Upgrades", Colors.deepOrangeAccent, p.capitalExpenditures),
              if (p.eventExpenses > 0) _buildLegend("Events (-)", Colors.pinkAccent, p.eventExpenses),
            ],
          ),
        ],
      ),
    );
  }

  // ----------------------------------------------------------------
  // WIDGET: THE ACTUAL DETAIL CONTENT (CHARTS)
  // ----------------------------------------------------------------
  Widget _buildDetailContent() {
    final r = _selectedRecord!;
    
    final int sponsorUpfront = r.sponsorUpfrontIncome ?? 0;
    final int eventIn = r.eventIncome ?? 0;
    final int trainingScout = r.trainingAndScoutingCosts ?? 0;
    final int talentBonus = r.talentBonusAndBuyoutCosts ?? 0;
    final int capex = r.capitalExpenditures ?? 0;
    final int eventOut = r.eventExpenses ?? 0;

    final int calcTotalIncome = r.totalIncome;
    final int calcTotalExpenses = r.totalExpense;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.amber.withOpacity(0.1), shape: BoxShape.circle),
              child: const Icon(Icons.bar_chart_rounded, color: Colors.amber, size: 30),
            ),
            const SizedBox(width: 20),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("WEEKLY BREAKDOWN", style: TextStyle(color: Colors.amber, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 2.0)),
                Text("Year ${r.year} • Week ${r.week}", style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900)),
              ],
            ),
          ],
        ),
        const Padding(padding: EdgeInsets.symmetric(vertical: 24), child: Divider(color: Colors.white10, thickness: 2)),

        // INCOME BAR
        Row(
          children: [
            const Icon(Icons.arrow_circle_down_rounded, color: Colors.greenAccent, size: 20),
            const SizedBox(width: 8),
            const Text("TOTAL REVENUE", style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
            const Spacer(),
            Text("\$${_format(calcTotalIncome)}", style: const TextStyle(color: Colors.greenAccent, fontSize: 16, fontWeight: FontWeight.w900, fontFamily: "Monospace")),
          ],
        ),
        const SizedBox(height: 12),
        _buildStackedBar([
          _BarSegment(r.tvRevenue, Colors.blue),
          _BarSegment(r.ticketSales, Colors.green),
          _BarSegment(r.ppvRevenue, Colors.orange),
          _BarSegment(r.sponsorshipRevenue, Colors.purple),
          _BarSegment(r.merchandiseSales, Colors.yellow),
          _BarSegment(sponsorUpfront, Colors.purpleAccent),
          _BarSegment(eventIn, Colors.cyanAccent),
        ]),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12, runSpacing: 12,
          children: [
            _buildLegend("TV Deal", Colors.blue, r.tvRevenue),
            _buildLegend("Tickets", Colors.green, r.ticketSales),
            if (r.ppvRevenue > 0) _buildLegend("PPV Buys", Colors.orange, r.ppvRevenue),
            if (r.sponsorshipRevenue > 0) _buildLegend("Sponsors", Colors.purple, r.sponsorshipRevenue),
            if (sponsorUpfront > 0) _buildLegend("Sponsor Upfront", Colors.purpleAccent, sponsorUpfront),
            if (eventIn > 0) _buildLegend("Backstage Events", Colors.cyanAccent, eventIn),
            _buildLegend("Merch", Colors.yellow, r.merchandiseSales),
          ],
        ),
        
        const SizedBox(height: 40),

        // EXPENSE BAR
        Row(
          children: [
            const Icon(Icons.arrow_circle_up_rounded, color: Colors.redAccent, size: 20),
            const SizedBox(width: 8),
            const Text("TOTAL EXPENSES", style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
            const Spacer(),
            Text("\$${_format(calcTotalExpenses)}", style: const TextStyle(color: Colors.redAccent, fontSize: 16, fontWeight: FontWeight.w900, fontFamily: "Monospace")),
          ],
        ),
        const SizedBox(height: 12),
        _buildStackedBar([
          _BarSegment(r.rosterPayroll, Colors.redAccent),
          _BarSegment(r.productionCosts, Colors.orangeAccent),
          _BarSegment(r.logisticsCosts, Colors.brown),
          _BarSegment(r.facilityCosts, Colors.teal),
          _BarSegment(trainingScout, Colors.blueAccent),
          _BarSegment(talentBonus, Colors.amber),
          _BarSegment(capex, Colors.deepOrangeAccent),
          _BarSegment(eventOut, Colors.pinkAccent),
        ]),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12, runSpacing: 12,
          children: [
            _buildLegend("Payroll", Colors.redAccent, r.rosterPayroll),
            _buildLegend("Production", Colors.orangeAccent, r.productionCosts),
            _buildLegend("Venue Rent", Colors.brown, r.logisticsCosts),
            _buildLegend("Facilities", Colors.teal, r.facilityCosts),
            if (trainingScout > 0) _buildLegend("Academy/Scout", Colors.blueAccent, trainingScout),
            if (talentBonus > 0) _buildLegend("Bonuses/Buyouts", Colors.amber, talentBonus),
            if (capex > 0) _buildLegend("Upgrades/Deeds", Colors.deepOrangeAccent, capex),
            if (eventOut > 0) _buildLegend("Event Costs", Colors.pinkAccent, eventOut),
          ],
        ),
        const SizedBox(height: 40), // Bottom padding
      ],
    );
  }

  // --- CHART HELPERS ---
  Widget _buildStackedBar(List<_BarSegment> segments) {
    int total = segments.fold(0, (sum, seg) => sum + seg.amount);
    if (total == 0) return Container(height: 30, decoration: BoxDecoration(color: Colors.grey.shade900, borderRadius: BorderRadius.circular(8)));
    
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        height: 30,
        child: Row(
          children: segments.map((seg) {
            if (seg.amount <= 0) return const SizedBox.shrink();
            return Expanded(flex: seg.amount, child: Container(color: seg.color));
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildLegend(String label, Color color, int amount) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(6), border: Border.all(color: color.withOpacity(0.3))),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 8),
          Text("$label: ", style: const TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.bold)),
          Text("\$${_format(amount)}", style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }

  String _format(int number) => number.abs().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},');

  String _formatCurrency(int amount, {bool showPlus = false}) {
    final formatted = _format(amount);
    if (amount < 0) return "-\$$formatted";
    if (showPlus && amount > 0) return "+\$$formatted";
    return "\$$formatted";
  }
}

class _BarSegment {
  final int amount;
  final Color color;
  _BarSegment(this.amount, this.color);
}