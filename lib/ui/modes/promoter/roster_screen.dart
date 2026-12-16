import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/isar_compat.dart';

import '../../../core/constants.dart';
import '../../../logic/promoter_provider.dart';
import '../../../data/models/wrestler.dart';
import '../../components/wrestler_avatar.dart';
import 'contract_negotiation_dialog.dart';
import '../../../logic/game_state_provider.dart';

class RosterScreen extends ConsumerStatefulWidget {
  const RosterScreen({super.key});

  @override
  ConsumerState<RosterScreen> createState() => _RosterScreenState();
}

class _RosterScreenState extends ConsumerState<RosterScreen> {
  Wrestler? _selectedWrestler;
  int _selectedTabIndex = 0; 
  
  List<Wrestler> _rivalRoster = [];
  bool _isLoadingRivals = false;

  @override
  void initState() {
    super.initState();
    _fetchRivals();
  }

  Future<void> _fetchRivals() async {
    setState(() => _isLoadingRivals = true);
    final isar = Isar.getInstance();
    if (isar != null) {
      final rivals = await isar.wrestlers.filter().companyIdEqualTo(1).findAll();
      rivals.sort((a, b) => b.pop.compareTo(a.pop)); 
      if (mounted) setState(() => _rivalRoster = rivals);
    }
    if (mounted) setState(() => _isLoadingRivals = false);
  }

  void _selectWrestler(Wrestler w, bool isDesktop) {
    setState(() {
      _selectedWrestler = w;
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
                    child: _buildRightDetailPanelContent(), 
                  ),
                ),
              ],
            ),
          ),
        ),
      ).whenComplete(() {
        _clearSelection();
      });
    }
  }

  void _clearSelection() {
    setState(() {
      _selectedWrestler = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isDesktop = constraints.maxWidth >= kDesktopBreakpoint;

        if (isDesktop) {
          final double leftWidth = (constraints.maxWidth * 0.40).clamp(340.0, 480.0);
          return Scaffold(
            backgroundColor: const Color(0xFF121212),
            appBar: AppBar(
              title: const Text("ROSTER MANAGEMENT", style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.5, color: Colors.white)),
              backgroundColor: Colors.transparent,
              elevation: 0,
              leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.amber), onPressed: () => Navigator.pop(context)),
            ),
            body: Row(
              children: [
                SizedBox(width: leftWidth, child: _buildLeftListPanel(isDesktop)),
                Expanded(child: _buildRightDetailPanelContent()), 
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
                      Image.asset(
                        "assets/images/locker_room.png", 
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
                      SafeArea(
                        child: Align(
                          alignment: Alignment.topLeft,
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Row(
                              children: [
                                IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.amber, size: 20), onPressed: () => Navigator.pop(context)),
                                const Text("LOCKER ROOM", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
                              ],
                            ),
                          ),
                        ),
                      ),
                      if (_selectedWrestler != null)
                        _buildMobileHeroOverlay(),
                    ],
                  ),
                ),
                Expanded(
                  flex: 6,
                  child: Container(
                    color: Colors.black,
                    width: double.infinity,
                    child: _buildLeftListPanel(isDesktop),
                  ),
                ),
              ],
            ),
          );
        }
      }
    );
  }

  // ====================================================================
  // 📱 MOBILE SPECIFIC: HERO OVERLAY
  // ====================================================================
  Widget _buildMobileHeroOverlay() {
    final w = _selectedWrestler!;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.amber, width: 2), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 8)]),
                  child: _buildAvatar(w, 80),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(w.name.toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: 1.0)),
                      const SizedBox(height: 4),
                      Text("${w.styleDisplayName} • ${w.isHeel ? 'HEEL' : 'FACE'} • AGE ${w.age ?? 26}", style: const TextStyle(color: Colors.white54, fontSize: 11, fontWeight: FontWeight.bold)),
                      if (w.nickname != null && w.nickname!.isNotEmpty)
                        Text('"${w.nickname}"', style: const TextStyle(color: Colors.amber, fontSize: 10, fontStyle: FontStyle.italic)),
                      if (w.contractType == ContractType.specialAttraction) 
                        const Padding(padding: EdgeInsets.only(top: 4.0), child: Text("★ SPECIAL ATTRACTION (PPV ONLY)", style: TextStyle(color: Colors.amber, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.0))),
                      if (w.isRetiringSoon)
                        Padding(padding: const EdgeInsets.only(top: 4.0), child: Text("🏆 FAREWELL TOUR: ${w.retirementWeeksLeft} WKS LEFT", style: const TextStyle(color: Colors.amberAccent, fontSize: 10, fontWeight: FontWeight.w900))),
                      if (w.isVeteranPlateau)
                        const Padding(padding: EdgeInsets.only(top: 4.0), child: Text("⏳ VETERAN PLATEAU (SLOWER RECOVERY)", style: TextStyle(color: Colors.cyanAccent, fontSize: 9, fontWeight: FontWeight.bold))),
                      if (w.isHoldingOut) const Padding(padding: EdgeInsets.only(top: 4.0), child: Text("⚠ HOLDING OUT", style: TextStyle(color: Colors.redAccent, fontSize: 10, fontWeight: FontWeight.bold))),
                      if (w.isInjured) Padding(padding: const EdgeInsets.only(top: 4.0), child: Text("🚑 INJURED: ${w.injuryWeeks} WKS", style: const TextStyle(color: Colors.orangeAccent, fontSize: 10, fontWeight: FontWeight.bold))),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ----------------------------------------------------------------
  // LEFT PANEL (40%): THE LIST & TABS
  // ----------------------------------------------------------------
  Widget _buildLeftListPanel(bool isDesktop) {
    final rosterState = ref.watch(rosterProvider);

    return Container(
      decoration: BoxDecoration(
        color: isDesktop ? const Color(0xFF121212) : Colors.black,
        border: isDesktop ? const Border(right: BorderSide(color: Colors.white10, width: 2)) : null,
      ),
      child: Column(
        children: [
          Container(
            decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Colors.white10))),
            child: Row(
              children: [
                _buildTab(0, "ACTIVE", rosterState.roster.length.toString()),
                _buildTab(1, "REHAB", rosterState.injuredReserve.length.toString()),
                _buildTab(2, "AGENTS", rosterState.freeAgents.length.toString()),
                _buildTab(3, "RIVALS", _rivalRoster.length.toString()),
              ],
            ),
          ),
          Expanded(
            child: _selectedTabIndex == 0 
                ? _buildListView(rosterState.roster, rosterState.isLoading, isDesktop)
                : _selectedTabIndex == 1 
                  ? _buildListView(rosterState.injuredReserve, rosterState.isLoading, isDesktop)
                  : _selectedTabIndex == 2
                    ? _buildListView(rosterState.freeAgents, rosterState.isLoading, isDesktop)
                    : _buildListView(_rivalRoster, _isLoadingRivals, isDesktop),
          ),
        ],
      ),
    );
  }

  Widget _buildTab(int index, String title, String count) {
    bool isSelected = _selectedTabIndex == index;
    return Expanded(
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() {
            _selectedTabIndex = index;
            _clearSelection(); 
          });
          if (index == 3) _fetchRivals(); 
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: isSelected ? Colors.amber : Colors.transparent, width: 3)),
          ),
          child: Column(
            children: [
              Text(
                title,
                style: TextStyle(
                  color: isSelected ? Colors.amber : Colors.grey,
                  fontWeight: isSelected ? FontWeight.w900 : FontWeight.bold,
                  fontSize: 10,
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                count,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.white24,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar(Wrestler w, double size) {
    if (w.imageUrl != null && w.imageUrl!.isNotEmpty) {
      return Container(
        width: size, height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white24, width: 2),
          image: DecorationImage(image: NetworkImage(w.imageUrl!), fit: BoxFit.cover),
        ),
      );
    }
    return WrestlerAvatar(wrestler: w, size: size);
  }

  Widget _buildListView(List<Wrestler> wrestlers, bool isLoading, bool isDesktop) {
    if (isLoading) return const Center(child: CircularProgressIndicator(color: Colors.amber));
    if (wrestlers.isEmpty) return const Center(child: Text("No wrestlers found.", style: TextStyle(color: Colors.white54, fontWeight: FontWeight.bold)));

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: wrestlers.length,
      itemBuilder: (context, index) {
        final w = wrestlers[index];
        final isSelected = _selectedWrestler?.id == w.id;
        
        Color borderColor = Colors.white10;
        double borderWidth = 1.0;
        
        if (isSelected) {
          borderColor = Colors.amber;
          borderWidth = 2.0;
        } else if (w.contractType == ContractType.specialAttraction) {
          borderColor = Colors.amber.withOpacity(0.5); // Golden border for mega-stars
          borderWidth = 1.5;
        } else if (w.isHoldingOut) {
          borderColor = Colors.redAccent;
          borderWidth = 2.0;
        } else if (w.activePromise.isNotEmpty) {
          borderColor = Colors.purpleAccent; 
          borderWidth = 2.0;
        } else if (w.isInjured) {
          borderColor = Colors.orangeAccent;
          borderWidth = 2.0;
        }

        return GestureDetector(
          onTap: () => _selectWrestler(w, isDesktop),
          child: Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isSelected ? Colors.amber.withOpacity(0.05) : const Color(0xFF1A1A1A),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: borderColor, width: borderWidth),
            ),
            child: Row(
              children: [
                _buildAvatar(w, 50),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              w.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: (w.isChampion || w.isTVChampion) ? Colors.amber : Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                          ),
                          if (w.contractType == ContractType.specialAttraction) 
                            const Padding(padding: EdgeInsets.only(left: 4.0), child: Icon(Icons.star, color: Colors.amber, size: 12)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text("${w.styleDisplayName} • ${w.cardPosition.toUpperCase()}", maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white54, fontSize: 10)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(color: const Color(0xFF6200EE).withOpacity(0.2), borderRadius: BorderRadius.circular(8)),
                  child: Text("POP ${w.pop}", style: const TextStyle(color: Colors.purpleAccent, fontSize: 12, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ----------------------------------------------------------------
  // RIGHT PANEL (60%): THE LOCKER ROOM DETAILS & ATTRIBUTES
  // ----------------------------------------------------------------
  Widget _buildRightDetailPanelContent() {
    final bool isDesktop = MediaQuery.of(context).size.width >= kDesktopBreakpoint;

    if (_selectedWrestler == null) {
      return Container(
        width: double.infinity,
        height: double.infinity,
        color: Colors.black,
        padding: const EdgeInsets.all(24.0),
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.groups_rounded, size: 80, color: Colors.white10),
              SizedBox(height: 16),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  "SELECT A WRESTLER",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white30, fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 2.0),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final w = _selectedWrestler!;
    final notifier = ref.read(rosterProvider.notifier);
    final rosterState = ref.watch(rosterProvider);
    final gameState = ref.read(gameProvider);
    final currentWeek = (gameState.year * 48) + gameState.week;

    IconData moraleIcon = Icons.sentiment_satisfied_alt;
    Color moraleColor = Colors.greenAccent;
    if (w.morale < 40) { moraleIcon = Icons.sentiment_very_dissatisfied; moraleColor = Colors.redAccent; } 
    else if (w.morale < 75) { moraleIcon = Icons.sentiment_neutral; moraleColor = Colors.amber; }

    return Container(
      color: Colors.black,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isDesktop) ...[
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.amber, width: 2)),
                    child: _buildAvatar(w, 100),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(w.name.toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: 1.0)),
                        const SizedBox(height: 4),
                        Text("${w.styleDisplayName} • ${w.isHeel ? 'HEEL' : 'FACE'} • ${w.cardPosition.toUpperCase()}", style: const TextStyle(color: Colors.white54, fontSize: 12, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),
                        
                        if (w.contractType == ContractType.specialAttraction) 
                          Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(color: Colors.amber.withOpacity(0.2), borderRadius: BorderRadius.circular(4), border: Border.all(color: Colors.amber)),
                            child: const Text("★ SPECIAL ATTRACTION", style: TextStyle(color: Colors.amber, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.0)),
                          ),
                        if (w.isHoldingOut) const Text("⚠ HOLDING OUT (Morale Critical)", style: TextStyle(color: Colors.redAccent, fontSize: 12, fontWeight: FontWeight.bold)),
                        if (w.isInjured) Text("🚑 INJURED: ${w.injuryWeeks} WEEKS", style: const TextStyle(color: Colors.orangeAccent, fontSize: 12, fontWeight: FontWeight.bold)),
                        
                        if (w.activePromise == "TITLE_RUN") 
                          Container(
                            margin: const EdgeInsets.only(top: 8),
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(color: Colors.purpleAccent.withOpacity(0.2), borderRadius: BorderRadius.circular(4), border: Border.all(color: Colors.purpleAccent)),
                            child: Text("⏳ DEMANDS A TITLE (${w.promiseDeadline} WEEKS LEFT)", style: const TextStyle(color: Colors.purpleAccent, fontSize: 10, fontWeight: FontWeight.w900)),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
            ],

            const Text("ATTRIBUTES", style: TextStyle(color: Colors.white54, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 2.0)),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _buildAttributeBox("POPULARITY", w.pop.toString(), Colors.purpleAccent)),
                const SizedBox(width: 12),
                Expanded(child: _buildAttributeBox("STAMINA", "${w.stamina}%", w.stamina < 50 ? Colors.redAccent : Colors.greenAccent)),
                const SizedBox(width: 12),
                Expanded(child: _buildAttributeBox("MORALE", "${w.morale}%", moraleColor, icon: moraleIcon)),
              ],
            ),
            const SizedBox(height: 32),

            const Text("CONTRACT STATUS", style: TextStyle(color: Colors.white54, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 2.0)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: const Color(0xFF1A1A1A), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white10)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_selectedTabIndex == 0 || _selectedTabIndex == 1) ...[
                    Text("Wrestler is currently under a ${w.contractWeeks} week contract.", style: const TextStyle(color: Colors.white, fontSize: 14)),
                    const SizedBox(height: 4),
                    Text("Salary: \$${w.salary} / week", style: const TextStyle(color: Colors.greenAccent, fontSize: 14, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.amber, foregroundColor: Colors.black, padding: const EdgeInsets.symmetric(vertical: 16)),
                            icon: const Icon(Icons.monetization_on),
                            label: const FittedBox(fit: BoxFit.scaleDown, child: Text("RENEGOTIATE", style: TextStyle(fontWeight: FontWeight.bold))),
                            onPressed: () => showDialog(context: context, builder: (_) => ContractNegotiationDialog(wrestler: w)),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(foregroundColor: Colors.redAccent, side: const BorderSide(color: Colors.redAccent), padding: const EdgeInsets.symmetric(vertical: 16)),
                            icon: const Icon(Icons.person_remove),
                            label: const FittedBox(fit: BoxFit.scaleDown, child: Text("RELEASE", style: TextStyle(fontWeight: FontWeight.bold))),
                            onPressed: () => _confirmRelease(context, w, notifier, isDesktop),
                          ),
                        ),
                      ],
                    ),
                  ] 
                  else if (_selectedTabIndex == 2) ...[
                    const Text("Wrestler is currently a Free Agent.", style: TextStyle(color: Colors.white, fontSize: 14)),
                    const SizedBox(height: 4),
                    Text("Estimated Salary: \$${w.pop * 10} / wk", style: const TextStyle(color: Colors.white70, fontSize: 12)),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: currentWeek >= w.cooldownUntilWeek ? Colors.greenAccent : Colors.grey, 
                          foregroundColor: Colors.black, 
                          padding: const EdgeInsets.symmetric(vertical: 16)
                        ),
                        icon: Icon(currentWeek >= w.cooldownUntilWeek ? Icons.handshake : Icons.lock_clock),
                        label: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            currentWeek >= w.cooldownUntilWeek ? "ENTER NEGOTIATIONS" : "BIDDING WAR / COOLDOWN",
                            maxLines: 1,
                            style: const TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.0),
                          ),
                        ),
                        onPressed: () {
                          if (currentWeek < w.cooldownUntilWeek) {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("You cannot negotiate with this star yet. They are resting or entertaining massive rival offers!"), backgroundColor: Colors.redAccent));
                            return;
                          }
                          if (rosterState.roster.length >= 24) {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Roster Full (24/24)! Release someone first."), backgroundColor: Colors.redAccent));
                            return;
                          }
                          showDialog(
                            context: context, 
                            builder: (_) => ContractNegotiationDialog(wrestler: w)
                          );
                        },
                      ),
                    ),
                  ]
                  else if (_selectedTabIndex == 3) ...[
                    const Text("Wrestler is currently signed to a Rival Promotion.", style: TextStyle(color: Colors.white, fontSize: 14)),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(foregroundColor: Colors.redAccent, side: const BorderSide(color: Colors.redAccent), padding: const EdgeInsets.symmetric(vertical: 16)),
                        icon: const Icon(Icons.lock),
                        label: const FittedBox(fit: BoxFit.scaleDown, child: Text("UNDER EXCLUSIVE CONTRACT", maxLines: 1, style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.0))),
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Poaching mechanics unlock in V2!"), backgroundColor: Colors.redAccent));
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 32),

            if (_selectedTabIndex == 0 || _selectedTabIndex == 1) ...[
              const Text("MANAGEMENT & CREATIVE", style: TextStyle(color: Colors.white54, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 2.0)),
              const SizedBox(height: 12),
              
              if (_selectedTabIndex == 1)
                _buildActionTile("ACTIVATE TO ROSTER", "Move back to active competition.", Icons.local_hospital, Colors.blueAccent, () async {
                  if (rosterState.roster.length >= 24) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Roster Full (24/24)! Free up a slot first."), backgroundColor: Colors.red));
                    return;
                  }
                  await notifier.removeFromIR(w);
                  _clearSelection();
                  if (mounted && !isDesktop) Navigator.pop(context); 
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("${w.name} activated to main roster!"), backgroundColor: Colors.blueAccent));
                }),

              if (_selectedTabIndex == 0 && w.isInjured)
                _buildActionTile("MOVE TO REHAB (IR)", "Frees up an active slot.", Icons.warning, Colors.orangeAccent, () {
                  notifier.moveToIR(w);
                  _clearSelection();
                  if (mounted && !isDesktop) Navigator.pop(context); 
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("${w.name} moved to Injured Reserve."), backgroundColor: Colors.orangeAccent));
                }),

              _buildActionTile("💊 MEDICAL REHAB (\$5,000)", "Heals Fatigue & clears Injury.", Icons.healing, Colors.greenAccent, () async {
                final gs = ref.read(gameProvider);
                if (gs.cash < 5000) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Not enough cash for Medical Rehab!"), backgroundColor: Colors.redAccent));
                  return;
                }
                await notifier.trainingAction(w, "HEAL", 5000);
                setState(() {});
                if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Medical Rehab successful! Injury & stamina restored."), backgroundColor: Colors.greenAccent));
              }),
              
              _buildActionTile("💰 CASH BONUS (\$10,000)", "Fixes morale, updates market rate & ends holdouts.", Icons.attach_money, Colors.amber, () async {
                final gs = ref.read(gameProvider);
                if (gs.cash < 10000) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Not enough cash!"), backgroundColor: Colors.redAccent));
                  return;
                }
                await notifier.trainingAction(w, "BONUS", 10000);
                setState(() {});
                if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Bonus Paid! Morale restored & logged to Ledger."), backgroundColor: Colors.amber));
              }),
              
              // 🚨 THE FIX: Disable training if they are at MAX POTENTIAL (Unified cost with Performance Center)
              _buildActionTile(
                w.pop >= w.popPotential ? "MAX POTENTIAL REACHED" : "🎤 PROMO CLASS (\$1,000)", 
                w.pop >= w.popPotential ? "Cannot increase Popularity further." : "Popularity +1 (Synced with Performance Center).", 
                w.pop >= w.popPotential ? Icons.block : Icons.mic, 
                w.pop >= w.popPotential ? Colors.redAccent : Colors.purple, 
                () async {
                  if (w.pop >= w.popPotential) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("This wrestler has reached their maximum star power!"), backgroundColor: Colors.redAccent));
                    return;
                  }
                  final gs = ref.read(gameProvider);
                  if (gs.cash < 1000) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Not enough cash!"), backgroundColor: Colors.redAccent));
                    return;
                  }
                  await notifier.trainingAction(w, "POP", 1000);
                  setState(() {});
                  if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Promo Class Complete! Popularity increased."), backgroundColor: Colors.purple));
              }),

              if (_selectedTabIndex == 0 &&
                  w.contractType != ContractType.specialAttraction &&
                  (w.pop >= 75 || w.isVeteranPlateau))
                _buildActionTile(
                  "★ SPECIAL ATTRACTION DEAL",
                  "Limit veteran to PPVs & major specials (+3 POP, slows fatigue).",
                  Icons.star,
                  Colors.amber,
                  () async {
                    try {
                      await notifier.transitionToSpecialAttraction(w);
                      setState(() {});
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text("${w.name} transitioned to PPV-only Special Attraction!"),
                            backgroundColor: Colors.amber,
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
                ),

              _buildActionTile("TURN ${w.isHeel ? 'FACE' : 'HEEL'}", "Switch alignment instantly.", Icons.compare_arrows, Colors.white, () {
                notifier.turnHeelFace(w);
                setState(() {}); 
                if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Alignment successfully switched!"), backgroundColor: Colors.white, behavior: SnackBarBehavior.floating, margin: EdgeInsets.only(top: 50.0)));
              }),
              
              _buildActionTile("REPACKAGE STYLE", "Change wrestling style.", Icons.accessibility_new, Colors.cyan, () => _showStyleDialog(context, w, notifier)),
              _buildActionTile("RENAME WRESTLER", "Change their ring name.", Icons.edit, Colors.grey, () => _showRenameDialog(context, w, notifier)),
            ],
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // ----------------------------------------------------------------
  // HELPER WIDGETS & DIALOGS
  // ----------------------------------------------------------------

  Widget _buildAttributeBox(String label, String value, Color color, {IconData? icon}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 6),
      decoration: BoxDecoration(color: const Color(0xFF1E1E1E), borderRadius: BorderRadius.circular(12), border: Border.all(color: color.withOpacity(0.3))),
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[Icon(icon, color: color, size: 14), const SizedBox(width: 4)],
                Text(label, maxLines: 1, style: const TextStyle(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value, maxLines: 1, style: TextStyle(color: color, fontSize: 24, fontWeight: FontWeight.w900)),
          ),
        ],
      ),
    );
  }

  Widget _buildActionTile(String title, String subtitle, IconData icon, Color iconColor, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(color: const Color(0xFF1A1A1A), borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.white10)),
      child: ListTile(
        leading: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: iconColor.withOpacity(0.1), shape: BoxShape.circle), child: Icon(icon, color: iconColor, size: 20)),
        title: Text(title, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle, style: const TextStyle(color: Colors.white54, fontSize: 10)),
        trailing: const Icon(Icons.chevron_right, color: Colors.white24),
        onTap: onTap,
      ),
    );
  }

  void _confirmRelease(BuildContext context, Wrestler w, RosterNotifier notifier, bool isDesktop) {
    final int buyoutCost = (w.contractWeeks * w.salary) ~/ 2;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: const Text("RELEASE WRESTLER?", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: Text(
          "Are you sure you want to release ${w.name}?\n\nTo break the contract early, you must buy out 50% of their remaining balance.\n\nBuyout Cost: \$${buyoutCost.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}", 
          style: const TextStyle(color: Colors.white70)
        ),
        actions: [
          TextButton(child: const Text("Cancel", style: TextStyle(color: Colors.grey)), onPressed: () => Navigator.pop(ctx)),
          TextButton(
            child: const Text("PAY BUYOUT & RELEASE", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
            onPressed: () async {
              Navigator.pop(ctx);
              if (buyoutCost > 0) {
                ref.read(gameProvider.notifier).recordTransaction(
                  delta: -buyoutCost,
                  category: LedgerCategory.talentBonusAndBuyout,
                  note: "Contract Buyout: ${w.name}",
                  allowNegative: true,
                );
              }
              await notifier.releaseWrestler(w);
              _clearSelection();
              if (mounted) {
                if (!isDesktop) Navigator.pop(context); 
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("${w.name} released. \$$buyoutCost buyout paid & logged."), backgroundColor: Colors.red));
              }
            },
          ),
        ],
      ),
    );
  }

  void _showRenameDialog(BuildContext context, Wrestler w, RosterNotifier notifier) {
    final txtController = TextEditingController(text: w.name);
    showDialog(context: context, builder: (dialogContext) => AlertDialog(
      backgroundColor: const Color(0xFF1E1E1E),
      title: const Text("RENAME WRESTLER", style: TextStyle(color: Colors.white)),
      content: TextField(controller: txtController, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.amber)))),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text("CANCEL", style: TextStyle(color: Colors.amber))),
        TextButton(
          onPressed: () {
            if (txtController.text.isNotEmpty) {
              notifier.renameWrestler(w, txtController.text);
              setState(() {}); 
            }
            Navigator.pop(dialogContext); 
          }, 
          child: const Text("SAVE", style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold))
        ),
      ],
    ));
  }

  void _showStyleDialog(BuildContext context, Wrestler w, RosterNotifier notifier) {
    showModalBottomSheet(context: context, backgroundColor: const Color(0xFF1E1E1E), builder: (sheetContext) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("SELECT FIGHTING STYLE (7 ARCHETYPES)", style: TextStyle(color: Colors.amber, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
            const SizedBox(height: 16),
            _buildStyleOption(context, "POWERHOUSE (Strength & Dominance)", WrestlingStyle.powerhouse, notifier, w),
            _buildStyleOption(context, "HIGH-FLYER (Aerial & Speed)", WrestlingStyle.highFlyer, notifier, w),
            _buildStyleOption(context, "TECHNICAL (Chain Wrestling & Counters)", WrestlingStyle.technician, notifier, w),
            _buildStyleOption(context, "BRAWLER (Hardcore & Street Fight)", WrestlingStyle.brawler, notifier, w),
            _buildStyleOption(context, "STRONG STYLE (Stiff Strikes & Spirit)", WrestlingStyle.strongStyle, notifier, w),
            _buildStyleOption(context, "SUBMISSION SPECIALIST (Tap-Out Master)", WrestlingStyle.submissionSpecialist, notifier, w),
            _buildStyleOption(context, "SHOWMAN (Charisma & Crowd Work)", WrestlingStyle.entertainer, notifier, w),
          ],
        ),
      ),
    ));
  }

  Widget _buildStyleOption(BuildContext context, String label, WrestlingStyle style, RosterNotifier notifier, Wrestler w) {
    return ListTile(
      title: Text(label, style: const TextStyle(color: Colors.white)),
      leading: Icon(Icons.circle, color: style == w.style ? Colors.amber : Colors.grey, size: 10),
      onTap: () {
        notifier.repackageWrestler(w, style);
        setState(() {}); 
        Navigator.pop(context); 
      },
    );
  }
}