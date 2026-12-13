import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; 
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants.dart';
import '../../../logic/game_state_provider.dart';
import '../../../data/models/sponsorship_deal.dart';

// --- IMPORT FOR THE WATERMARK ---
import '../../components/tv_watermark.dart';

class SponsorshipScreen extends ConsumerStatefulWidget {
  const SponsorshipScreen({super.key});

  @override
  ConsumerState<SponsorshipScreen> createState() => _SponsorshipScreenState();
}

class _SponsorshipScreenState extends ConsumerState<SponsorshipScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gameState = ref.watch(gameProvider);
    final notifier = ref.read(gameProvider.notifier);

    // 🚨 SMART LAYOUT BUILDER 🚨
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isDesktop = constraints.maxWidth >= kDesktopBreakpoint;

        if (isDesktop) {
          // 💻 PC & TABLET LAYOUT (Wide Side-by-Side)
          return Scaffold(
            backgroundColor: Colors.black,
            body: SafeArea(
              child: Row(
                children: [
                  Expanded(flex: 4, child: _buildDashboard(gameState, notifier, true)),
                  Expanded(flex: 6, child: _buildArtworkPane(isMobile: false)),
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
                                icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.tealAccent, size: 20),
                                onPressed: () => Navigator.pop(context),
                                padding: EdgeInsets.zero,
                                alignment: Alignment.topLeft,
                              ),
                              const Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(Icons.handshake_rounded, color: Colors.tealAccent, size: 24),
                                      SizedBox(width: 8),
                                      Text("BUSINESS DEALS", style: TextStyle(color: Colors.tealAccent, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 2.0)),
                                    ],
                                  ),
                                  SizedBox(height: 4),
                                  Text("CORPORATE PARTNERS", style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900, letterSpacing: 1.0)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // BOTTOM 60%: The Dashboard Data
                Expanded(
                  flex: 6,
                  child: Container(
                    color: Colors.black,
                    width: double.infinity,
                    child: _buildDashboard(gameState, notifier, false),
                  ),
                ),
              ],
            ),
          );
        }
      }
    );
  }

  // =====================================================================
  // --- THE DASHBOARD (Shared by Desktop & Mobile)
  // =====================================================================
  Widget _buildDashboard(GameState gameState, GameNotifier notifier, bool isDesktop) {
    return Container(
      decoration: BoxDecoration(
        color: isDesktop ? const Color(0xFF121212) : Colors.black,
        border: isDesktop ? const Border(right: BorderSide(color: Colors.white10, width: 2)) : null,
      ),
      child: Column(
        children: [
          // HEADER (PC/TABLET ONLY - Mobile uses the image overlay)
          if (isDesktop)
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Row(
                  children: [
                    IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.amber, size: 20), onPressed: () => Navigator.pop(context)),
                    const SizedBox(width: 8),
                    const Text("CORPORATE PARTNERS", style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 1.5)),
                  ],
                ),
              ),
            ),
          
          // --- TABS ---
          Container(
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: isDesktop ? Colors.black : Colors.white10, width: isDesktop ? 3 : 1)), 
              color: isDesktop ? const Color(0xFF121212) : Colors.black,
            ),
            child: TabBar(
              dividerColor: Colors.transparent, 
              controller: _tabController,
              indicatorColor: Colors.tealAccent,
              indicatorWeight: 3,
              labelColor: Colors.tealAccent,
              unselectedLabelColor: Colors.white54,
              labelStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 11, letterSpacing: 1.5),
              tabs: const [
                Tab(text: "RING INVENTORY"),
                Tab(text: "OPEN MARKET"),
              ],
            ),
          ),
          
          // --- TAB CONTENT ---
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildInventoryTab(gameState),
                _buildMarketTab(gameState, notifier),
              ],
            ),
          ),
        ],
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
          alignment: Alignment.center,
          errorBuilder: (c, e, s) => Container(color: const Color(0xFF0A0A0A)),
        ),
        // 🛠️ THE FIX: Only render the dark gradient and the watermark if on PC/Tablet!
        if (!isMobile) ...[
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
          const TVWatermark(isMobile: false),
        ]
      ],
    );
  }

  // =====================================================================
  // --- TAB 1: INVENTORY
  // =====================================================================
  Widget _buildInventoryTab(GameState gameState) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          margin: const EdgeInsets.only(bottom: 24),
          decoration: BoxDecoration(color: Colors.greenAccent.withOpacity(0.05), borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.greenAccent.withOpacity(0.3))),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline, color: Colors.greenAccent, size: 20),
              SizedBox(width: 12),
              Expanded(child: Text("Sell physical space on your broadcast to corporate partners. Upgrade your Home Venue to unlock premium real estate!", style: TextStyle(color: Colors.white70, fontSize: 11, height: 1.5))),
            ],
          ),
        ),
        
        _buildRealEstateSlot(
          title: "TURNBUCKLE PADS",
          slot: RealEstateSlot.turnbuckle,
          isUnlocked: true, 
          gameState: gameState,
        ),
        
        _buildRealEstateSlot(
          title: "RING CANVAS",
          slot: RealEstateSlot.canvas,
          isUnlocked: gameState.venueLevel >= 2, 
          unlockRequirement: "REQUIRES LEVEL 2 VENUE (CIVIC CENTER)",
          gameState: gameState,
        ),

        _buildRealEstateSlot(
          title: "EVENT NAMING RIGHTS",
          slot: RealEstateSlot.eventName,
          isUnlocked: gameState.venueLevel >= 3, 
          unlockRequirement: "REQUIRES LEVEL 3 VENUE (ARENA)",
          gameState: gameState,
        ),

        _buildRealEstateSlot(
          title: "TITANTRON BRANDING",
          slot: RealEstateSlot.titantron,
          isUnlocked: gameState.venueLevel >= 4, 
          unlockRequirement: "REQUIRES LEVEL 4 VENUE (STADIUM)",
          gameState: gameState,
        ),
        const SizedBox(height: 40), // Bottom padding
      ],
    );
  }

  Widget _buildRealEstateSlot({required String title, required RealEstateSlot slot, required bool isUnlocked, String? unlockRequirement, required GameState gameState}) {
    final activeDeal = gameState.activeSponsors.where((s) => s.slotTarget == slot).firstOrNull;
    if (!isUnlocked) return _buildLockedSlot(title, unlockRequirement!);
    if (activeDeal == null) return _buildEmptySlot(title);
    return _buildOccupiedSlot(title, activeDeal);
  }

  Widget _buildLockedSlot(String title, String requirement) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: const Color(0xFF151515), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white10, width: 1)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.lock, color: Colors.white24, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white30, fontSize: 14, fontWeight: FontWeight.w900, letterSpacing: 1.0)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(requirement, style: const TextStyle(color: Colors.redAccent, fontSize: 10, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildEmptySlot(String title) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: const Color(0xFF1E1E1E), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white10, width: 1)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w900, letterSpacing: 1.0)),
          const SizedBox(height: 8),
          const Text("AVAILABLE REAL ESTATE", style: TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold, fontSize: 10, letterSpacing: 1.0)),
          const SizedBox(height: 4),
          const Text("Check the Open Market tab to sign a partner.", style: TextStyle(color: Colors.white54, fontSize: 11)),
        ],
      ),
    );
  }

  Widget _buildOccupiedSlot(String title, SponsorshipDeal deal) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(color: const Color(0xFF1E1E1E), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.greenAccent.withOpacity(0.5), width: 1)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(color: Colors.greenAccent.withOpacity(0.15), borderRadius: const BorderRadius.only(topLeft: Radius.circular(11), topRight: Radius.circular(11))),
            child: Text("$title - SOLD", style: const TextStyle(color: Colors.greenAccent, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(child: Text(deal.sponsorName.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900))),
                    const SizedBox(width: 8),
                    _buildArchetypeBadge(deal.archetype),
                  ],
                ),
                const SizedBox(height: 4),
                Text("${deal.weeksLeft} WEEKS REMAINING", style: const TextStyle(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.0)),
                const Divider(color: Colors.white10, height: 30, thickness: 1),
                
                _buildDealDetailRow("WEEKLY PAYOUT", "\$${deal.weeklyPayout}", Colors.greenAccent),
                if (deal.archetype == SponsorArchetype.performance)
                  _buildDealDetailRow("PERFORMANCE BONUS (${deal.performanceBonusThreshold}⭐)", "+\$${deal.performanceBonusAmount}", Colors.amber),
                if (deal.archetype == SponsorArchetype.consistency)
                  const Padding(
                    padding: EdgeInsets.only(top: 8.0),
                    child: Text("WARNING: Contract voids if show rating drops below 2.5 Stars.", style: TextStyle(color: Colors.redAccent, fontSize: 10, fontStyle: FontStyle.italic)),
                  ),
              ],
            ),
          )
        ],
      ),
    );
  }

  // =====================================================================
  // --- TAB 2: MARKET
  // =====================================================================
  Widget _buildMarketTab(GameState gameState, GameNotifier notifier) {
    if (gameState.availableOffers.isEmpty) {
      return const Center(child: Text("No corporate sponsors are currently bidding.", style: TextStyle(color: Colors.white54, fontWeight: FontWeight.bold)));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: gameState.availableOffers.length,
      itemBuilder: (context, index) {
        final deal = gameState.availableOffers[index];
        
        bool hasVenueLevel = true;
        if (deal.slotTarget == RealEstateSlot.canvas && gameState.venueLevel < 2) hasVenueLevel = false;
        if (deal.slotTarget == RealEstateSlot.eventName && gameState.venueLevel < 3) hasVenueLevel = false;
        if (deal.slotTarget == RealEstateSlot.titantron && gameState.venueLevel < 4) hasVenueLevel = false; 

        bool slotTaken = gameState.activeSponsors.any((s) => s.slotTarget == deal.slotTarget);

        return _buildOfferCard(deal, notifier, hasVenueLevel, slotTaken);
      },
    );
  }

  Widget _buildOfferCard(SponsorshipDeal deal, GameNotifier notifier, bool hasVenueLevel, bool slotTaken) {
    bool canSign = hasVenueLevel && !slotTaken;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: const Color(0xFF1E1E1E), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white10, width: 1)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: Text(deal.sponsorName.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 1.0))),
              const SizedBox(width: 8),
              _buildArchetypeBadge(deal.archetype),
            ],
          ),
          const SizedBox(height: 8),
          Text("TARGET REAL ESTATE: ${_getSlotName(deal.slotTarget).toUpperCase()}", style: const TextStyle(color: Colors.greenAccent, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.0)),
          const SizedBox(height: 8),
          Text(deal.description, style: const TextStyle(color: Colors.white70, fontSize: 11, height: 1.4)),
          const Divider(color: Colors.white10, height: 30, thickness: 1),
          
          if (deal.upfrontBonus > 0) _buildDealDetailRow("SIGNING BONUS (UPFRONT)", "\$${deal.upfrontBonus}", Colors.greenAccent),
          _buildDealDetailRow("WEEKLY BASE PAY", "\$${deal.weeklyPayout}", Colors.white),
          if (deal.archetype == SponsorArchetype.performance) _buildDealDetailRow("MAIN EVENT BONUS (${deal.performanceBonusThreshold}⭐)", "+\$${deal.performanceBonusAmount}", Colors.greenAccent),
          
          const SizedBox(height: 20),
          
          if (!hasVenueLevel)
            Container(width: double.infinity, padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.redAccent.withOpacity(0.1), borderRadius: BorderRadius.circular(6)), child: const Center(child: Text("VENUE LEVEL TOO LOW", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 1.0))))
          else if (slotTaken)
            Container(width: double.infinity, padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(6)), child: const Center(child: Text("SLOT ALREADY SOLD", style: TextStyle(color: Colors.white54, fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 1.0))))
          else
            SizedBox(
              width: double.infinity,
              // 🛠️ THE FIX: Removed the strict height constraint and added a FittedBox
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.greenAccent, 
                  foregroundColor: Colors.black, 
                  padding: const EdgeInsets.symmetric(vertical: 16), // Let the padding dictate the height naturally
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6))
                ),
                onPressed: () {
                  HapticFeedback.lightImpact();
                  notifier.signSponsor(deal);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Signed ${deal.sponsorName}!"), backgroundColor: Colors.green));
                },
                child: const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text("SIGN CONTRACT", style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.0, fontSize: 12))
                ),
              ),
            )
        ],
      ),
    );
  }

  // --- HELPERS ---
  Widget _buildDealDetailRow(String label, String value, Color valueColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          Expanded(
            child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.8)),
          ),
          const SizedBox(width: 8),
          Text(value, style: TextStyle(color: valueColor, fontWeight: FontWeight.w900, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildArchetypeBadge(SponsorArchetype type) {
    Color bg;
    String label;
    if (type == SponsorArchetype.consistency) { bg = Colors.blueAccent; label = "CONSISTENCY"; }
    else if (type == SponsorArchetype.performance) { bg = Colors.orangeAccent; label = "PERFORMANCE"; }
    else { bg = Colors.greenAccent; label = "UPFRONT CASH"; }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: bg.withOpacity(0.15), borderRadius: BorderRadius.circular(4), border: Border.all(color: bg, width: 1.5)),
      child: Text(label, style: TextStyle(color: bg, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1.0)),
    );
  }

  String _getSlotName(RealEstateSlot slot) {
    if (slot == RealEstateSlot.turnbuckle) return "Turnbuckle Pads";
    if (slot == RealEstateSlot.canvas) return "Ring Canvas";
    if (slot == RealEstateSlot.eventName) return "Event Naming Rights";
    return "Titantron Branding"; 
  }
}