import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;
import '../../core/constants.dart';

// --- LOGIC IMPORTS ---
import '../../logic/promoter_provider.dart';
import '../../logic/roster_importer.dart';
import '../../logic/game_state_provider.dart'; 
import '../../logic/auth_provider.dart'; // 🚨 NEW IMPORT ADDED HERE!

// --- SCREEN IMPORTS ---
import '../modes/promoter/promoter_home_screen.dart';
import '../modes/promoter/welcome_letter_screen.dart'; 
import 'show_history_screen.dart';
import '../modes/leaderboard/leaderboard_screen.dart';
import '../modes/network/player_pick_sheet_screen.dart'; 
import '../modes/network/commissioner_dashboard_screen.dart';
import 'community_rosters_screen.dart';
import 'settings_screen.dart'; 

// --- WIDGET IMPORTS ---
import '../components/global_network_button.dart'; 

class HubScreen extends ConsumerStatefulWidget {
  const HubScreen({super.key});

  @override
  ConsumerState<HubScreen> createState() => _HubScreenState();
}

class _HubScreenState extends ConsumerState<HubScreen> {
  // 🚨 YOUR SECRET ADMIN LIST 🚨
  final List<String> adminEmails = const [
    'test@test.com', 
    'your_real_email@gmail.com', 
  ];

  @override
  Widget build(BuildContext context) {
    final gameState = ref.watch(gameProvider);
    
    // A save file only exists if the player has advanced past week 1, 
    // moved to a new year, or has generated financial ledger history.
    final bool hasSaveFile = gameState.week > 1 || gameState.year > 1 || gameState.ledger.isNotEmpty;
    
    // 🚨 LIVE VIDEO FEED: Watch the Riverpod provider!
    final authState = ref.watch(authStateProvider);
    final bool isLoggedIn = isSupabaseInitialized && authState == AuthState.authenticated;
    final user = isSupabaseInitialized ? Supabase.instance.client.auth.currentUser : null;

    // LAYOUT BUILDER ADAPTS TO PHONE VS TABLET/DESKTOP
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isDesktop = constraints.maxWidth >= kDesktopBreakpoint;
        final bool isCompactHeight = constraints.maxHeight < kCompactDesktopHeight;

        return Scaffold(
          backgroundColor: Colors.black,
          body: Stack(
            children: [
              // 1. DYNAMIC LAYOUT
              isDesktop 
                  ? Row(children: [_buildDesktopMenu(hasSaveFile, isLoggedIn, user, gameState, isCompactHeight), _buildHeroImage(true)])
                  : _buildMobileLayout(hasSaveFile, isLoggedIn, user, gameState),
                  
              // 2. THE GLOBAL NETWORK PROFILE BUTTON
              Positioned(
                top: isDesktop ? (isCompactHeight ? 20 : 32) : 50, 
                right: isDesktop ? 32 : 20,
                child: const GlobalNetworkButton(), 
              ),
            ],
          ),
        );
      }
    );
  }

  // ====================================================================
  // MOBILE LAYOUT
  // ====================================================================
  Widget _buildMobileLayout(bool hasSaveFile, bool isLoggedIn, User? user, dynamic gameState) {
    return Stack(
      children: [
        Positioned.fill(
          child: Image.asset(
            "assets/images/imagepromoter.png",
            fit: BoxFit.cover,
            errorBuilder: (c, e, s) => Container(color: const Color(0xFF101010)),
          ),
        ),
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.black.withOpacity(0.3), Colors.black.withOpacity(0.95)],
                stops: const [0.0, 0.8],
              ),
            ),
          ),
        ),
        SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: _buildMenuButtons(hasSaveFile, isLoggedIn, user, false, gameState, false),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ====================================================================
  // DESKTOP/TABLET LAYOUT
  // ====================================================================
  Widget _buildDesktopMenu(bool hasSaveFile, bool isLoggedIn, User? user, dynamic gameState, bool isCompactHeight) {
    return Expanded(
      flex: 4, 
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.black,
          border: Border(right: BorderSide(color: Colors.white10)),
        ),
        child: Scrollbar(
          thumbVisibility: false,
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: 28.0,
                vertical: isCompactHeight ? 16.0 : 28.0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: _buildMenuButtons(hasSaveFile, isLoggedIn, user, true, gameState, isCompactHeight),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ====================================================================
  // THE REUSABLE MENU ITEMS
  // ====================================================================
  List<Widget> _buildMenuButtons(bool hasSaveFile, bool isLoggedIn, User? user, bool isDesktop, dynamic gameState, bool isCompactHeight) {
    final double logoHeight = isDesktop ? (isCompactHeight ? 105 : 150) : 120;
    final double btnGap = isDesktop ? (isCompactHeight ? 10 : 14) : 14;

    return [
      Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: isCompactHeight ? 4 : 8),
          child: ShaderMask(
            shaderCallback: (Rect bounds) {
              return const RadialGradient(
                center: Alignment.center,
                radius: 0.72,
                colors: [
                  Colors.white,
                  Colors.white,
                  Color(0xBBFFFFFF),
                  Colors.transparent,
                ],
                stops: [0.0, 0.56, 0.80, 1.0],
              ).createShader(bounds);
            },
            blendMode: BlendMode.dstIn,
            child: ShaderMask(
              shaderCallback: (Rect bounds) {
                return const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.white,
                    Colors.white,
                    Colors.transparent,
                  ],
                  stops: [0.0, 0.14, 0.86, 1.0],
                ).createShader(bounds);
              },
              blendMode: BlendMode.dstIn,
              child: Image.asset(
                "assets/images/imagelogo.png", 
                height: logoHeight, 
                fit: BoxFit.contain,
                errorBuilder: (c, e, s) => Icon(Icons.sports_mma, size: isDesktop ? 80 : 72, color: Colors.amber),
              ),
            ),
          ),
        ),
      ),
      SizedBox(height: isCompactHeight ? 10 : (isDesktop ? 18 : 14)), 

      const Text("SELECT MODE", style: TextStyle(color: Colors.white54, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 2.0)),
      SizedBox(height: isCompactHeight ? 10 : 14),

      // 1. PROMOTER MODE
      _buildMenuButton(
        icon: Icons.business_center_rounded,
        title: "PROMOTER MODE",
        subtitle: hasSaveFile ? "Continue Year ${gameState.year}" : "Build your empire. Manage your roster.",
        baseColor: Colors.amber,
        compact: isCompactHeight,
        onTap: () => _showCareerOptions(hasSaveFile),
      ),
      SizedBox(height: btnGap),

      // 2. GLOBAL NETWORK
      _buildMenuButton(
        icon: Icons.public,
        title: "GLOBAL NETWORK",
        subtitle: "Predict real-world PPVs & earn rewards.",
        baseColor: Colors.cyanAccent,
        compact: isCompactHeight,
        onTap: () {
          if (!isSupabaseInitialized) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  kDemoMode
                      ? "Global Network is available in the full edition!"
                      : "Online Network is currently unavailable.",
                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
                ),
                backgroundColor: Colors.amber,
              ),
            );
            return;
          }
          if (isLoggedIn) {
            if (adminEmails.contains(user!.email)) {
              _showNetworkOptions(); 
            } else {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const PlayerPickSheetScreen(leagueId: 'global')));
            }
          } else {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Connect your profile in the top right to access the network!", style: TextStyle(fontWeight: FontWeight.bold)), backgroundColor: Colors.cyanAccent));
          }
        },
      ),
      SizedBox(height: btnGap),

      // 3. GLOBAL LEADERBOARDS
      _buildMenuButton(
        icon: Icons.leaderboard_rounded,
        title: "HALL OF FAME",
        subtitle: "See where you rank in the world.",
        baseColor: Colors.purpleAccent,
        compact: isCompactHeight,
        onTap: () {
          if (!isSupabaseInitialized) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  kDemoMode
                      ? "Global Hall of Fame is available in the full edition!"
                      : "Online Leaderboards are currently unavailable.",
                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
                ),
                backgroundColor: Colors.amber,
              ),
            );
            return;
          }
          Navigator.push(context, MaterialPageRoute(builder: (_) => const LeaderboardScreen()));
        },
      ),
      SizedBox(height: btnGap),

      // 4. SETTINGS & LOCALIZATION 
      _buildMenuButton(
        icon: Icons.settings,
        title: "SETTINGS",
        subtitle: "Game Preferences.",
        baseColor: Colors.grey,
        compact: isCompactHeight,
        onTap: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()));
        },
      ),

      SizedBox(height: isCompactHeight ? 14 : 24),
      const Center(child: Text("v1.1.0 RELEASE", style: TextStyle(color: Colors.white24, fontSize: 10, letterSpacing: 2.0))),
    ];
  }

  // ====================================================================
  // WIDGET: RIGHT HERO IMAGE 
  // ====================================================================
  Widget _buildHeroImage(bool isDesktop) {
    return Expanded(
      flex: 6,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            "assets/images/imagepromoter.png",
            fit: BoxFit.cover,
            errorBuilder: (c, e, s) => Container(color: const Color(0xFF101010)),
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [Colors.black, Colors.black.withOpacity(0.4), Colors.transparent],
                stops: const [0.0, 0.4, 1.0],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuButton({required IconData icon, required String title, required String subtitle, required Color baseColor, required VoidCallback onTap, bool compact = false}) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: LinearGradient(
          colors: [const Color(0xFF1A1A1A), baseColor.withOpacity(0.05)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        border: Border.all(color: baseColor.withOpacity(0.3), width: 1),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 8, offset: const Offset(0, 4))],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          hoverColor: baseColor.withOpacity(0.1),
          splashColor: baseColor.withOpacity(0.2),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: compact ? 14 : 16, vertical: compact ? 12 : 14),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(compact ? 10 : 11),
                  decoration: BoxDecoration(
                    color: baseColor.withOpacity(0.15),
                    shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: baseColor.withOpacity(0.2), blurRadius: 10)],
                  ),
                  child: Icon(icon, color: baseColor, size: compact ? 22 : 24),
                ),
                SizedBox(width: compact ? 12 : 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.white, fontSize: compact ? 14 : 15, fontWeight: FontWeight.w900, letterSpacing: 1.0)),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        maxLines: 2,
                        softWrap: true,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: compact ? 11 : 12, fontWeight: FontWeight.w500, height: 1.25),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Icon(Icons.chevron_right_rounded, color: baseColor.withOpacity(0.5), size: compact ? 20 : 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ====================================================================
  // THE BOTTOM SHEET ENGINE
  // ====================================================================
  void _openBottomSheet(BuildContext context, String title, List<Widget> children, Color accentColor) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Color(0xFF1E1E1E),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            boxShadow: [BoxShadow(color: Colors.black87, blurRadius: 15, spreadRadius: 5)],
          ),
          child: SafeArea( 
            child: Column(
              mainAxisSize: MainAxisSize.min, 
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Colors.white12, width: 1))),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: accentColor, letterSpacing: 1.2)),
                      ),
                      IconButton(icon: const Icon(Icons.close, color: Colors.white54), onPressed: () => Navigator.pop(context)),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(children: children),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showNetworkOptions() {
    _openBottomSheet(context, "ADMIN CONTROL", [
      _buildBottomSheetButton("PLAY AS USER", Icons.sports_esports, Colors.cyanAccent, () {
        Navigator.pop(context);
        Navigator.push(context, MaterialPageRoute(builder: (_) => const PlayerPickSheetScreen(leagueId: 'global')));
      }),
      const SizedBox(height: 12),
      _buildBottomSheetButton("COMMISSIONER DESK", Icons.admin_panel_settings, Colors.purpleAccent, () {
        Navigator.pop(context);
        Navigator.push(context, MaterialPageRoute(builder: (_) => const CommissionerDashboardScreen(leagueId: 'global')));
      }),
    ], Colors.redAccent);
  }

  void _showCareerOptions(bool hasSaveFile) {
    List<Widget> options = [];
    
    if (hasSaveFile) {
      options.add(_buildBottomSheetButton("CONTINUE CAREER", Icons.play_arrow_rounded, Colors.greenAccent, () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (_) => const PromoterHomeScreen())); }));
      options.add(const SizedBox(height: 12));
      options.add(_buildBottomSheetButton("VIEW ARCHIVES", Icons.history_rounded, Colors.amberAccent, () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (_) => const ShowHistoryScreen())); }));
      options.add(const SizedBox(height: 12));
    }
    
    options.add(_buildBottomSheetButton("NEW CAREER", Icons.add_circle_outline_rounded, Colors.blueAccent, () { 
      Navigator.pop(context); 
      if (hasSaveFile) {
        _confirmNewGame(); 
      } else {
        _startFreshGame();
      }
    }));
    
    options.add(const SizedBox(height: 12));
    options.add(_buildBottomSheetButton("COMMUNITY MODS", Icons.cloud_download, Colors.cyanAccent, () {
      Navigator.pop(context);
      if (!isSupabaseInitialized) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              kDemoMode
                  ? "Community Mods are available in the full edition!"
                  : "Online Community Mods are currently unavailable.",
              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
            ),
            backgroundColor: Colors.amber,
          ),
        );
        return;
      }
      Navigator.push(context, MaterialPageRoute(builder: (_) => const CommunityRostersScreen()));
    }));
    options.add(const SizedBox(height: 12));
    options.add(_buildBottomSheetButton("IMPORT LOCAL FILE", Icons.folder, Colors.purpleAccent, () async { Navigator.pop(context); final importer = RosterImporter(ref, context); await importer.pickAndImport(); }));

    _openBottomSheet(context, "CAREER OPTIONS", options, Colors.white);
  }

  Widget _buildBottomSheetButton(String text, IconData icon, Color baseColor, VoidCallback onTap) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: LinearGradient(colors: [const Color(0xFF1A1A1A), baseColor.withOpacity(0.1)], begin: Alignment.centerLeft, end: Alignment.centerRight),
        border: Border.all(color: baseColor.withOpacity(0.4), width: 1),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
            child: Row(
              children: [
                Icon(icon, color: baseColor, size: 20),
                const SizedBox(width: 16),
                Expanded(child: Text(text, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13, letterSpacing: 1.0))),
                Icon(Icons.chevron_right_rounded, color: baseColor.withOpacity(0.5), size: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _startFreshGame() async {
    HapticFeedback.heavyImpact();
    bool spinnerOpen = true;

    showDialog(
      context: context,
      barrierDismissible: false,
      useRootNavigator: true,
      builder: (ctx) => const Center(child: CircularProgressIndicator(color: Colors.amber)),
    );

    void closeSpinner() {
      if (spinnerOpen && mounted) {
        spinnerOpen = false;
        Navigator.of(context, rootNavigator: true).pop();
      }
    }

    try {
      await Future(() async {
        await ref.read(rosterProvider.notifier).factoryReset(resetGameState: true);
      }).timeout(const Duration(seconds: 20));

      closeSpinner();
      if (mounted) {
        Navigator.push(context, MaterialPageRoute(builder: (_) => const WelcomeLetterScreen()));
      }
    } catch (e) {
      closeSpinner();
      if (mounted) {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: const Color(0xFF1E1E1E),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: const BorderSide(color: Colors.redAccent, width: 2),
            ),
            title: const Row(
              children: [
                Icon(Icons.error_outline, color: Colors.redAccent),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    "CAREER INITIALIZATION FAILED",
                    style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w900, letterSpacing: 1.0),
                  ),
                ),
              ],
            ),
            content: Text(
              "Could not initialize local save database.\n\nDetails: ${e.toString().replaceAll('Exception: ', '')}",
              style: const TextStyle(color: Colors.white70, fontSize: 12, height: 1.5),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text("CLOSE", style: TextStyle(color: Colors.white54, fontWeight: FontWeight.bold)),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.amber, foregroundColor: Colors.black),
                onPressed: () {
                  Navigator.pop(ctx);
                  _startFreshGame();
                },
                child: const Text("RETRY", style: TextStyle(fontWeight: FontWeight.w900)),
              ),
            ],
          ),
        );
      }
    } finally {
      closeSpinner();
    }
  }

  void _confirmNewGame() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: const Text("Start New Career?", style: TextStyle(color: Colors.white)),
        content: const Text("This will delete your current progress and generate a new roster.\n\nAre you sure?", style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(child: const Text("Cancel"), onPressed: () => Navigator.pop(ctx)),
          TextButton(
            child: const Text("START NEW GAME", style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)), 
            onPressed: () { 
              Navigator.pop(ctx); 
              _startFreshGame(); 
            }
          ),
        ],
      ),
    );
  }
}