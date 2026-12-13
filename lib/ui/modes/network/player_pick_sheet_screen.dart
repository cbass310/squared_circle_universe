import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/constants.dart';
import '../leaderboard/leaderboard_screen.dart';
import '../../components/tv_watermark.dart';

class PlayerPickSheetScreen extends StatefulWidget {
  final String leagueId;
  const PlayerPickSheetScreen({super.key, required this.leagueId});

  @override
  State<PlayerPickSheetScreen> createState() => _PlayerPickSheetScreenState();
}

class _PlayerPickSheetScreenState extends State<PlayerPickSheetScreen> {
  static const Color _cyanAccent = Color(0xFF18FFFF);
  static const Color _goldAccent = Color(0xFFFFD740);
  static const String _disclaimerText =
      'Independent fan prediction game. Not affiliated with any wrestling promotion.';

  final _supabase = Supabase.instance.client;

  bool _isLoadingEvents = true;
  bool _isLoadingCard = false;
  bool _isSubmitting = false;
  String? _loadError;

  List<Map<String, dynamic>> _events = [];
  Map<String, dynamic>? _activeEvent;
  List<Map<String, dynamic>> _matches = [];
  bool _usingLegacyQuestions = false;

  final Map<String, String> _selectedAnswers = {};
  final Map<String, String> _savedAnswers = {};

  String _formatSupabaseError(Object error) {
    if (error is PostgrestException) {
      return 'PostgrestException(code=${error.code}, message=${error.message}, details=${error.details}, hint=${error.hint})';
    }
    return error.toString();
  }

  String _extractEventDateRaw(Map<String, dynamic> event) {
    final candidate = event['lock_time'] ??
        event['lock_date'] ??
        event['event_date'] ??
        event['created_at'];
    return (candidate ?? '').toString().trim();
  }

  int _parseNumericId(dynamic rawId) {
    if (rawId is int) return rawId;
    return int.tryParse(rawId?.toString() ?? '') ?? 0;
  }

  @override
  void initState() {
    super.initState();
    _loadEvents();
  }

  // =====================================================================
  // --- BRAND-SAFE HELPERS, FORMATTING & STATUS RESOLUTION
  // =====================================================================

  String _brandSafeEventTitle(Map<String, dynamic> event) {
    final raw =
        (event['event_name'] ?? event['title'] ?? event['name'] ?? 'LIVE CARD')
            .toString()
            .trim();
    if (raw.isEmpty) return 'LIVE CARD';
    final cleaned = raw
        .replaceFirst(
          RegExp(r'^\s*(WWE|AEW|TNA|WWF|NJPW|ROH)\s*[:\-–—]?\s*',
              caseSensitive: false),
          '',
        )
        .trim();
    return (cleaned.isEmpty ? raw : cleaned).toUpperCase();
  }

  Color _promotionDotColor(dynamic rawColor) {
    final key = (rawColor ?? '').toString().trim().toLowerCase();
    switch (key) {
      case 'red':
        return const Color(0xFFFF3B30);
      case 'gold':
      case 'yellow':
      case 'amber':
        return _goldAccent;
      case 'silver':
      case 'blue':
      default:
        return const Color(0xFF90CAF9);
    }
  }

  String _resolveEventStatus(Map<String, dynamic> event) {
    final rawStatus = (event['status'] ?? '').toString().trim().toUpperCase();
    if (rawStatus == 'RESULTS FINAL' ||
        rawStatus == 'RESULTS_FINAL' ||
        rawStatus == 'FINAL' ||
        rawStatus == 'GRADED' ||
        event['is_graded'] == true) {
      return 'RESULTS FINAL';
    }
    if (rawStatus == 'LOCKED' || rawStatus == 'CLOSED') {
      return 'LOCKED';
    }
    if (rawStatus == 'OPEN') {
      return 'OPEN';
    }

    final lockRaw = _extractEventDateRaw(event);
    final lockDt = DateTime.tryParse(lockRaw);
    if (lockDt != null && DateTime.now().isAfter(lockDt)) {
      return 'LOCKED';
    }
    return 'OPEN';
  }

  String _formatLockTime(Map<String, dynamic> event) {
    final raw = _extractEventDateRaw(event);
    if (raw.isEmpty) return '';
    final parsed = DateTime.tryParse(raw);
    if (parsed == null) return raw.split('T').first;
    final local = parsed.toLocal();
    return DateFormat('MMM d, y • h:mm a').format(local).toUpperCase();
  }

  bool _isSameWrestler(String a, String b) {
    final na = a.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
    final nb = b.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
    if (na.isEmpty || nb.isEmpty) return false;
    return na == nb;
  }

  bool _matchesPickValue({
    required String pickValue,
    required String wrestlerName,
    required bool isSlotA,
  }) {
    if (pickValue.trim().isEmpty || wrestlerName.trim().isEmpty) return false;
    if (_isSameWrestler(pickValue, wrestlerName)) return true;
    final normalized = pickValue.trim().toLowerCase();
    if (isSlotA && (normalized == 'wrestler_a' || normalized == 'a')) {
      return true;
    }
    if (!isSlotA && (normalized == 'wrestler_b' || normalized == 'b')) {
      return true;
    }
    return false;
  }

  int _parsePoints(dynamic rawPoints) {
    if (rawPoints is int) return rawPoints;
    return int.tryParse(rawPoints?.toString() ?? '') ?? 2;
  }

  bool get _hasUnsavedChanges {
    if (_matches.isEmpty) return false;
    for (final m in _matches) {
      final mId = (m['id'] ?? '').toString();
      if (mId.isEmpty) continue;
      final current = (_selectedAnswers[mId] ?? '').trim();
      final saved = (_savedAnswers[mId] ?? '').trim();
      if (current != saved) return true;
    }
    return false;
  }

  int get _pickedMatchCount {
    int count = 0;
    for (final m in _matches) {
      final mId = (m['id'] ?? '').toString();
      if (mId.isNotEmpty && (_selectedAnswers[mId] ?? '').trim().isNotEmpty) {
        count++;
      }
    }
    return count;
  }

  // =====================================================================
  // --- LIVE SUPABASE QUERIES (pickem_events, pickem_matches, pickem_picks)
  // =====================================================================

  Future<List<Map<String, dynamic>>> _fetchEventsSafe() async {
    // Try safe id DESC ordering first (never fails on lock_time vs lock_date vs event_date schema differences)
    try {
      final rows = await _supabase
          .from('pickem_events')
          .select()
          .order('id', ascending: false)
          .limit(30);
      return rows
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    } catch (e) {
      debugPrint(
        "pickem_events order(id) failed, falling back to unordered select: ${_formatSupabaseError(e)}",
      );
      final rows = await _supabase.from('pickem_events').select().limit(30);
      return rows
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }
  }

  Future<void> _loadEvents({dynamic keepSelectedEventId}) async {
    if (mounted) {
      setState(() {
        _isLoadingEvents = true;
        _loadError = null;
      });
    }

    try {
      final loadedEvents = await _fetchEventsSafe();

      // Sort by newest date column available (lock_time / lock_date / event_date / created_at), fallback to id DESC
      loadedEvents.sort((a, b) {
        final da = DateTime.tryParse(_extractEventDateRaw(a));
        final db = DateTime.tryParse(_extractEventDateRaw(b));
        if (da != null && db != null) {
          final cmp = db.compareTo(da);
          if (cmp != 0) return cmp;
        } else if (da != null) {
          return -1;
        } else if (db != null) {
          return 1;
        }
        return _parseNumericId(b['id']).compareTo(_parseNumericId(a['id']));
      });

      if (loadedEvents.isEmpty) {
        if (mounted) {
          setState(() {
            _events = [];
            _activeEvent = null;
            _matches = [];
            _isLoadingEvents = false;
          });
        }
        return;
      }

      Map<String, dynamic> targetEvent = loadedEvents.first;
      if (keepSelectedEventId != null) {
        for (final e in loadedEvents) {
          if (e['id'] == keepSelectedEventId) {
            targetEvent = e;
            break;
          }
        }
      }

      if (mounted) {
        setState(() {
          _events = loadedEvents;
          _activeEvent = targetEvent;
          _isLoadingEvents = false;
        });
      }

      await _loadEventMatches(targetEvent);
    } catch (e, st) {
      debugPrint(
        "Error loading pickem_events: ${_formatSupabaseError(e)}\n$st",
      );
      if (mounted) {
        setState(() {
          _loadError = "Unable to load Pick 'Em events. Tap retry to reconnect.";
          _isLoadingEvents = false;
        });
      }
    }
  }

  Map<String, dynamic> _normalizeLegacyQuestionRow(
    Map<String, dynamic> q,
    int index,
  ) {
    final rawText = (q['question_text'] ?? '').toString().trim();
    String wrestlerA = (q['wrestler_a'] ?? q['competitor_a'] ?? '').toString().trim();
    String wrestlerB = (q['wrestler_b'] ?? q['competitor_b'] ?? '').toString().trim();
    String matchTitle = (q['match_title'] ?? '').toString().trim();

    if (wrestlerA.isEmpty || wrestlerB.isEmpty) {
      String body = rawText;
      final vsPattern = RegExp(r'\s+vs\.?\s+', caseSensitive: false);
      final colonIdx = rawText.indexOf(':');
      if (colonIdx != -1 && vsPattern.hasMatch(rawText.substring(colonIdx + 1))) {
        if (matchTitle.isEmpty) {
          matchTitle = rawText.substring(0, colonIdx).trim();
        }
        body = rawText.substring(colonIdx + 1).trim();
      }
      if (vsPattern.hasMatch(body)) {
        final parts = body
            .split(vsPattern)
            .map((s) => s.trim())
            .where((s) => s.isNotEmpty)
            .toList();
        if (parts.length >= 2) {
          wrestlerA = parts[0];
          wrestlerB = parts[1];
        }
      }
    }

    if (matchTitle.isEmpty) {
      matchTitle = rawText.isNotEmpty ? rawText : 'MATCH ${index + 1}';
    }

    return {
      ...q,
      'match_title': matchTitle,
      'wrestler_a': wrestlerA,
      'wrestler_b': wrestlerB,
      'winner': q['winner'] ?? q['correct_answer'],
      'points': q['points'] ?? 2,
      'sort_order': q['sort_order'] ?? index,
    };
  }

  Future<void> _loadEventMatches(Map<String, dynamic> event) async {
    final dynamic eventId = event['id'];
    if (eventId == null) {
      if (mounted) {
        setState(() {
          _activeEvent = event;
          _matches = [];
          _isLoadingCard = false;
        });
      }
      return;
    }

    if (mounted) {
      setState(() {
        _activeEvent = event;
        _isLoadingCard = true;
        _loadError = null;
      });
    }

    try {
      List<Map<String, dynamic>> loadedMatches = [];
      bool usingLegacyQuestions = false;

      // 1. Primary: fetch from pickem_matches (with safe ordering fallbacks)
      try {
        dynamic rawMatches;
        try {
          rawMatches = await _supabase
              .from('pickem_matches')
              .select()
              .eq('event_id', eventId)
              .order('sort_order', ascending: true);
        } catch (orderErr) {
          debugPrint(
            "pickem_matches order(sort_order) failed, falling back to id: ${_formatSupabaseError(orderErr)}",
          );
          try {
            rawMatches = await _supabase
                .from('pickem_matches')
                .select()
                .eq('event_id', eventId)
                .order('id', ascending: true);
          } catch (idErr) {
            debugPrint(
              "pickem_matches order(id) failed, falling back to unordered select: ${_formatSupabaseError(idErr)}",
            );
            rawMatches = await _supabase
                .from('pickem_matches')
                .select()
                .eq('event_id', eventId);
          }
        }

        if (rawMatches is List) {
          loadedMatches = rawMatches
              .whereType<Map>()
              .map((m) => Map<String, dynamic>.from(m))
              .toList();
          loadedMatches.sort((a, b) {
            final sa = int.tryParse((a['sort_order'] ?? '').toString());
            final sb = int.tryParse((b['sort_order'] ?? '').toString());
            if (sa != null && sb != null && sa != sb) return sa.compareTo(sb);
            return _parseNumericId(a['id']).compareTo(_parseNumericId(b['id']));
          });
        }
      } catch (e) {
        debugPrint(
          "Error loading pickem_matches for event $eventId: ${_formatSupabaseError(e)}",
        );
      }

      // 2. Fallback: if pickem_matches returned empty or doesn't exist for a legacy v1.0 event, check pickem_questions
      if (loadedMatches.isEmpty) {
        try {
          final rawQuestions = await _supabase
              .from('pickem_questions')
              .select()
              .eq('event_id', eventId)
              .order('id', ascending: true);
          final legacyList = rawQuestions
              .whereType<Map>()
              .map((q) => Map<String, dynamic>.from(q))
              .toList();
          if (legacyList.isNotEmpty) {
            usingLegacyQuestions = true;
            loadedMatches = [
              for (int i = 0; i < legacyList.length; i++)
                _normalizeLegacyQuestionRow(legacyList[i], i),
            ];
          }
        } catch (e) {
          debugPrint(
            "Legacy pickem_questions fallback skipped for event $eventId: ${_formatSupabaseError(e)}",
          );
        }
      }

      final List<dynamic> itemIds = loadedMatches
          .map((m) => m['id'])
          .where((id) => id != null)
          .toList();

      final Map<String, String> userSelections = {};
      final user = _supabase.auth.currentUser;

      if (user != null && itemIds.isNotEmpty) {
        final String fkCol = usingLegacyQuestions ? 'question_id' : 'match_id';
        try {
          final userPicks = await _supabase
              .from('pickem_picks')
              .select()
              .inFilter(fkCol, itemIds)
              .eq('user_id', user.id);

          for (final rawRow in userPicks) {
            final row = Map<String, dynamic>.from(rawRow);
            final idVal = (row[fkCol] ?? row['match_id'] ?? row['question_id'])
                ?.toString();
            final pickVal = (row['selected_winner'] ?? row['user_answer'] ?? '')
                .toString()
                .trim();
            if (idVal != null && idVal.isNotEmpty && pickVal.isNotEmpty) {
              userSelections[idVal] = pickVal;
            }
          }
        } catch (e) {
          debugPrint(
            "Error loading pickem_picks ($fkCol) for event $eventId: ${_formatSupabaseError(e)}",
          );
        }
      }

      if (!mounted) return;
      if (_activeEvent?['id'] != eventId) return;

      _selectedAnswers
        ..clear()
        ..addAll(userSelections);
      _savedAnswers
        ..clear()
        ..addAll(userSelections);

      setState(() {
        _matches = loadedMatches;
        _usingLegacyQuestions = usingLegacyQuestions;
        _isLoadingCard = false;
      });
    } catch (e, st) {
      debugPrint(
        "Unexpected error loading match card for event $eventId: ${_formatSupabaseError(e)}\n$st",
      );
      if (mounted) {
        setState(() {
          _matches = [];
          _loadError = "Unable to load match card for this event.";
          _isLoadingCard = false;
        });
      }
    }
  }

  Future<void> _upsertPicks() async {
    if (_activeEvent == null || _isSubmitting) return;
    final status = _resolveEventStatus(_activeEvent!);
    if (status != 'OPEN') return;

    final user = _supabase.auth.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Sign in to the Global Network to save your picks.",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    HapticFeedback.heavyImpact();

    final List<Map<String, dynamic>> pickedRows = [];
    for (final m in _matches) {
      final mId = m['id'].toString();
      final selected = (_selectedAnswers[mId] ?? '').trim();
      if (selected.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              "Select a winner for every match before saving your card!",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            backgroundColor: Colors.redAccent,
          ),
        );
        return;
      }
      if (_usingLegacyQuestions) {
        pickedRows.add({
          'user_id': user.id,
          'question_id': m['id'],
          'user_answer': selected,
        });
      } else {
        pickedRows.add({
          'user_id': user.id,
          'match_id': m['id'],
          'selected_winner': selected,
        });
      }
    }

    setState(() => _isSubmitting = true);

    try {
      await _writePicksWithFallback(
        userId: user.id,
        eventId: _activeEvent!['id'],
        rows: pickedRows,
        fkCol: _usingLegacyQuestions ? 'question_id' : 'match_id',
      );

      // Register player on Pick 'Em leaderboard if missing (non-fatal)
      try {
        final existingScore = await _supabase
            .from('pickem_scores')
            .select('user_id')
            .eq('user_id', user.id)
            .maybeSingle();

        if (existingScore == null) {
          await _supabase.from('pickem_scores').insert({
            'user_id': user.id,
            'player_name': user.email?.split('@')[0].toUpperCase() ?? 'PLAYER',
            'score': 0,
          });
        }
      } catch (e) {
        debugPrint("pickem_scores registration skipped: $e");
      }

      if (mounted) {
        final bool wasUpdate = _savedAnswers.isNotEmpty;
        setState(() {
          _savedAnswers
            ..clear()
            ..addAll(_selectedAnswers);
          _isSubmitting = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              wasUpdate ? "Picks Updated!" : "Picks Saved!",
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            backgroundColor: _cyanAccent,
          ),
        );
      }
    } catch (e) {
      debugPrint("Error upserting pickem_picks: ${_formatSupabaseError(e)}");
      if (mounted) {
        setState(() => _isSubmitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error saving picks: ${_formatSupabaseError(e)}"),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  Future<void> _writePicksWithFallback({
    required String userId,
    required dynamic eventId,
    required List<Map<String, dynamic>> rows,
    required String fkCol,
  }) async {
    final String conflictTarget = 'user_id,$fkCol';
    try {
      await _supabase
          .from('pickem_picks')
          .upsert(rows, onConflict: conflictTarget);
      return;
    } on PostgrestException catch (e) {
      debugPrint("pickem_picks upsert fallback triggered: ${_formatSupabaseError(e)}");
      final msg = '${e.message} ${e.details ?? ''}'.toLowerCase();

      // If schema requires event_id NOT NULL on pickem_picks, retry with event_id
      if (msg.contains('event_id')) {
        final rowsWithEvent = rows
            .map((r) => {...r, 'event_id': eventId})
            .toList();
        try {
          await _supabase
              .from('pickem_picks')
              .upsert(rowsWithEvent, onConflict: conflictTarget);
          return;
        } on PostgrestException {
          final itemIds = rows.map((r) => r[fkCol]).toList();
          await _supabase
              .from('pickem_picks')
              .delete()
              .eq('user_id', userId)
              .inFilter(fkCol, itemIds);
          await _supabase.from('pickem_picks').insert(rowsWithEvent);
          return;
        }
      }

      // If table lacks a composite unique constraint, replace cleanly
      if (e.code == '42P10' || msg.contains('on conflict')) {
        final itemIds = rows.map((r) => r[fkCol]).toList();
        await _supabase
            .from('pickem_picks')
            .delete()
            .eq('user_id', userId)
            .inFilter(fkCol, itemIds);
        await _supabase.from('pickem_picks').insert(rows);
        return;
      }

      rethrow;
    }
  }

  // =====================================================================
  // --- LAYOUT
  // =====================================================================

  @override
  Widget build(BuildContext context) {
    if (_isLoadingEvents) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator(color: _cyanAccent)),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isDesktop = constraints.maxWidth >= kDesktopBreakpoint;

        if (isDesktop) {
          final double panelWidth =
              (constraints.maxWidth * 0.48).clamp(400.0, 620.0);
          return Scaffold(
            backgroundColor: Colors.black,
            body: SafeArea(
              child: Row(
                children: [
                  SizedBox(width: panelWidth, child: _buildDashboard(true)),
                  Expanded(child: _buildArtworkPane(isMobile: false)),
                ],
              ),
            ),
          );
        }

        return Scaffold(
          backgroundColor: Colors.black,
          body: Column(
            children: [
              Expanded(
                flex: 32,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _buildArtworkPane(isMobile: true),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withOpacity(0.35),
                            Colors.black,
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
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                IconButton(
                                  icon: const Icon(
                                    Icons.arrow_back_ios_new_rounded,
                                    color: _cyanAccent,
                                    size: 20,
                                  ),
                                  onPressed: () => Navigator.pop(context),
                                  padding: EdgeInsets.zero,
                                  alignment: Alignment.topLeft,
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.refresh_rounded,
                                    color: Colors.white70,
                                    size: 20,
                                  ),
                                  tooltip: 'Refresh Cards',
                                  onPressed: () => _loadEvents(
                                    keepSelectedEventId: _activeEvent?['id'],
                                  ),
                                ),
                              ],
                            ),
                            const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(Icons.online_prediction,
                                        color: _cyanAccent, size: 20),
                                    SizedBox(width: 8),
                                    Text(
                                      "GLOBAL NETWORK",
                                      style: TextStyle(
                                        color: _cyanAccent,
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 2.0,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 2),
                                Text(
                                  "PICK 'EM CARD",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 24,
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
                flex: 68,
                child: Container(
                  color: Colors.black,
                  width: double.infinity,
                  child: _buildDashboard(false),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // =====================================================================
  // --- DASHBOARD PANEL
  // =====================================================================

  Widget _buildDashboard(bool isDesktop) {
    return Container(
      decoration: BoxDecoration(
        color: isDesktop ? const Color(0xFF121212) : Colors.black,
        border: isDesktop
            ? const Border(right: BorderSide(color: Colors.white10, width: 2))
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isDesktop)
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 16, 14),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: _cyanAccent,
                        size: 20,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "GLOBAL NETWORK",
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: _cyanAccent,
                              letterSpacing: 2.0,
                            ),
                          ),
                          Text(
                            "PICK 'EM CARD",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.refresh_rounded,
                        color: Colors.white60,
                        size: 20,
                      ),
                      tooltip: 'Refresh Cards',
                      onPressed: () => _loadEvents(
                        keepSelectedEventId: _activeEvent?['id'],
                      ),
                    ),
                  ],
                ),
              ),
            ),

          if (isDesktop) Container(height: 1, color: Colors.white10),

          // HORIZONTAL EVENT SWITCHER PILL BAR
          if (_events.isNotEmpty) _buildEventSwitcherBar(),

          Expanded(
            child: _loadError != null && _activeEvent == null
                ? _buildErrorState(_loadError!)
                : _activeEvent == null
                    ? _buildEmptyState()
                    : _buildActiveEventContent(),
          ),
        ],
      ),
    );
  }

  Widget _buildPromotionDot(dynamic rawColor, {double size = 10}) {
    final Color dotColor = _promotionDotColor(rawColor);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: dotColor,
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white.withOpacity(0.55),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: dotColor.withOpacity(0.85),
            blurRadius: size * 0.9,
            spreadRadius: 1,
          ),
        ],
      ),
    );
  }

  Widget _buildEventSwitcherBar() {
    return Container(
      height: 54,
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Color(0xFF0B0B0B),
        border: Border(bottom: BorderSide(color: Colors.white10, width: 1)),
      ),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        itemCount: _events.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final event = _events[index];
          final bool isSelected = _activeEvent?['id'] == event['id'];
          final String status = _resolveEventStatus(event);
          final Color dotColor = _promotionDotColor(event['promotion_color']);

          return Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: isSelected
                  ? null
                  : () {
                      HapticFeedback.selectionClick();
                      _loadEventMatches(event);
                    },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: isSelected
                      ? dotColor.withOpacity(0.16)
                      : const Color(0xFF1A1A1A),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected ? _cyanAccent : Colors.white12,
                    width: isSelected ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildPromotionDot(event['promotion_color'], size: 9),
                    const SizedBox(width: 8),
                    Text(
                      _brandSafeEventTitle(event),
                      style: TextStyle(
                        color: isSelected ? Colors.white : Colors.white70,
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.8,
                      ),
                    ),
                    if (status == 'RESULTS FINAL') ...[
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.verified_rounded,
                        size: 13,
                        color: Colors.purpleAccent,
                      ),
                    ] else if (status == 'LOCKED') ...[
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.lock_rounded,
                        size: 12,
                        color: Colors.amberAccent,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatusPill(String status) {
    Color accent;
    IconData icon;
    switch (status) {
      case 'OPEN':
        accent = Colors.greenAccent;
        icon = Icons.lock_open_rounded;
        break;
      case 'LOCKED':
        accent = Colors.amberAccent;
        icon = Icons.lock_clock_rounded;
        break;
      default:
        accent = Colors.purpleAccent;
        icon = Icons.verified_rounded;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: accent.withOpacity(0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accent, width: 1.2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: accent, size: 13),
          const SizedBox(width: 6),
          Text(
            status,
            style: TextStyle(
              color: accent,
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveEventContent() {
    final event = _activeEvent!;
    final String status = _resolveEventStatus(event);
    final bool canEdit = status == 'OPEN';
    final String lockLabel = _formatLockTime(event);

    // Live head-to-head tally across graded matches
    int gradedCount = 0;
    int playerPoints = 0;
    int aiPoints = 0;
    int maxPoints = 0;
    for (final m in _matches) {
      final winner = (m['winner'] ?? m['correct_answer'] ?? '').toString().trim();
      if (winner.isNotEmpty) {
        gradedCount++;
        final pts = _parsePoints(m['points']);
        maxPoints += pts;
        final mId = (m['id'] ?? '').toString();
        final pPick = (_selectedAnswers[mId] ?? '').trim();
        final aiPick = (m['ai_pick'] ?? '').toString().trim();
        final wrestlerA = (m['wrestler_a'] ?? '').toString().trim();
        final wrestlerB = (m['wrestler_b'] ?? '').toString().trim();

        final bool aWon = _matchesPickValue(
          pickValue: winner,
          wrestlerName: wrestlerA,
          isSlotA: true,
        );
        final bool bWon = _matchesPickValue(
          pickValue: winner,
          wrestlerName: wrestlerB,
          isSlotA: false,
        );

        final bool playerWon = _isSameWrestler(pPick, winner) ||
            (aWon &&
                _matchesPickValue(
                  pickValue: pPick,
                  wrestlerName: wrestlerA,
                  isSlotA: true,
                )) ||
            (bWon &&
                _matchesPickValue(
                  pickValue: pPick,
                  wrestlerName: wrestlerB,
                  isSlotA: false,
                ));

        final bool aiWon = _isSameWrestler(aiPick, winner) ||
            (aWon &&
                _matchesPickValue(
                  pickValue: aiPick,
                  wrestlerName: wrestlerA,
                  isSlotA: true,
                )) ||
            (bWon &&
                _matchesPickValue(
                  pickValue: aiPick,
                  wrestlerName: wrestlerB,
                  isSlotA: false,
                ));

        if (playerWon) playerPoints += pts;
        if (aiWon) aiPoints += pts;
      }
    }

    return Column(
      children: [
        // EVENT HEADER WITH PROMOTION DOT, STATUS PILL & LOCK TIME
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: Colors.white10, width: 1)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 10,
                runSpacing: 8,
                children: [
                  _buildStatusPill(status),
                  if (lockLabel.isNotEmpty)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          status == 'RESULTS FINAL'
                              ? Icons.event_available
                              : Icons.timer_outlined,
                          color: status == 'OPEN'
                              ? Colors.redAccent
                              : Colors.white54,
                          size: 14,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          status == 'RESULTS FINAL'
                              ? lockLabel
                              : "LOCKS: $lockLabel",
                          style: TextStyle(
                            color: status == 'OPEN'
                                ? Colors.redAccent
                                : Colors.white54,
                            fontWeight: FontWeight.bold,
                            fontSize: 10,
                            letterSpacing: 0.7,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _buildPromotionDot(event['promotion_color'], size: 13),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _brandSafeEventTitle(event),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.0,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              if (gradedCount > 0) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1A1A),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: playerPoints >= aiPoints
                          ? Colors.greenAccent.withOpacity(0.5)
                          : _cyanAccent.withOpacity(0.4),
                    ),
                  ),
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    runSpacing: 6,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.person_rounded,
                              color: _goldAccent, size: 15),
                          const SizedBox(width: 5),
                          Text(
                            "YOU: $playerPoints / $maxPoints PTS",
                            style: const TextStyle(
                              color: _goldAccent,
                              fontWeight: FontWeight.w900,
                              fontSize: 11,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.memory_rounded,
                              color: _cyanAccent, size: 15),
                          const SizedBox(width: 5),
                          Text(
                            "TERMINAL AI: $aiPoints PTS",
                            style: const TextStyle(
                              color: _cyanAccent,
                              fontWeight: FontWeight.w900,
                              fontSize: 11,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ] else if (status == 'OPEN' && _savedAnswers.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: (_hasUnsavedChanges ? _goldAccent : _cyanAccent)
                        .withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: _hasUnsavedChanges ? _goldAccent : _cyanAccent,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _hasUnsavedChanges
                            ? Icons.edit_note_rounded
                            : Icons.check_circle_outline_rounded,
                        color: _hasUnsavedChanges ? _goldAccent : _cyanAccent,
                        size: 14,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          _hasUnsavedChanges
                              ? "UNSAVED CHANGES — TAP UPDATE PICKS"
                              : "PICKS SAVED • EDITABLE UNTIL LOCK",
                          style: TextStyle(
                            color: _hasUnsavedChanges ? _goldAccent : _cyanAccent,
                            fontWeight: FontWeight.w900,
                            fontSize: 10,
                            letterSpacing: 0.7,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ] else if (status == 'LOCKED') ...[
                const SizedBox(height: 12),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: Colors.amberAccent.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: Colors.amberAccent),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.lock_clock_rounded,
                          color: Colors.amberAccent, size: 14),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          _savedAnswers.isNotEmpty
                              ? "PICKS LOCKED IN — AWAITING RESULTS"
                              : "CARD LOCKED — AWAITING RESULTS",
                          style: const TextStyle(
                            color: Colors.amberAccent,
                            fontWeight: FontWeight.w900,
                            fontSize: 10,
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

        // MATCH CARDS LIST
        Expanded(
          child: _isLoadingCard
              ? const Center(
                  child: CircularProgressIndicator(color: _cyanAccent),
                )
              : _loadError != null
                  ? _buildErrorState(_loadError!)
                  : _matches.isEmpty
                      ? const Center(
                          child: Text(
                            "NO MATCHES POSTED FOR THIS CARD YET.",
                            style: TextStyle(
                              color: Colors.white54,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2,
                            ),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                          itemCount: _matches.length,
                          itemBuilder: (context, index) => _buildMatchCard(
                            _matches[index],
                            index: index,
                            canEdit: canEdit,
                            eventStatus: status,
                          ),
                        ),
        ),

        // FOOTER ACTIONS + BRAND-SAFE DISCLAIMER
        Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
          decoration: const BoxDecoration(
            color: Color(0xFF121212),
            border: Border(top: BorderSide(color: Colors.white10, width: 1)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (canEdit && _matches.isNotEmpty) ...[
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          (_savedAnswers.isNotEmpty && !_hasUnsavedChanges)
                              ? _cyanAccent.withOpacity(0.22)
                              : _cyanAccent,
                      foregroundColor:
                          (_savedAnswers.isNotEmpty && !_hasUnsavedChanges)
                              ? _cyanAccent
                              : Colors.black,
                      side: (_savedAnswers.isNotEmpty && !_hasUnsavedChanges)
                          ? const BorderSide(color: _cyanAccent, width: 1.5)
                          : BorderSide.none,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      elevation: 0,
                    ),
                    icon: _isSubmitting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.black,
                            ),
                          )
                        : Icon(
                            _savedAnswers.isEmpty
                                ? Icons.check_circle_outline
                                : _hasUnsavedChanges
                                    ? Icons.save_rounded
                                    : Icons.verified_outlined,
                          ),
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        _isSubmitting
                            ? "SAVING PICKS..."
                            : _savedAnswers.isEmpty
                                ? "LOCK IN PICKS ($_pickedMatchCount/${_matches.length})"
                                : _hasUnsavedChanges
                                    ? "UPDATE PICKS"
                                    : "PICKS SAVED",
                        maxLines: 1,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                    onPressed: _isSubmitting ? null : _upsertPicks,
                  ),
                ),
                const SizedBox(height: 10),
              ],
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.leaderboard,
                      color: Colors.purpleAccent, size: 19),
                  label: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      "VIEW GLOBAL LEADERBOARD",
                      maxLines: 1,
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 12,
                        letterSpacing: 1.2,
                        color: Colors.purpleAccent,
                      ),
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.purpleAccent, width: 2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const LeaderboardScreen(),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                _disclaimerText,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white38,
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // =====================================================================
  // --- MATCH CARD (wrestler_a vs wrestler_b + TERMINAL AI + GRADING)
  // =====================================================================

  Widget _buildMatchCard(
    Map<String, dynamic> match, {
    required int index,
    required bool canEdit,
    required String eventStatus,
  }) {
    final String mId = (match['id'] ?? 'match_$index').toString();
    final String rawTitle =
        (match['match_title'] ?? match['question_text'] ?? '').toString().trim();
    final String matchTitle =
        rawTitle.isNotEmpty ? rawTitle : 'MATCH ${index + 1}';
    final int points = _parsePoints(match['points']);
    final String wrestlerA = (match['wrestler_a'] ?? '').toString().trim();
    final String wrestlerB = (match['wrestler_b'] ?? '').toString().trim();
    final String aiPick = (match['ai_pick'] ?? '').toString().trim();
    final String officialWinner =
        (match['winner'] ?? match['correct_answer'] ?? '').toString().trim();
    final String playerPick = (_selectedAnswers[mId] ?? '').trim();

    final bool hasWinner = officialWinner.isNotEmpty;
    final bool isGraded = hasWinner || eventStatus == 'RESULTS FINAL';

    final bool aIsWinner = hasWinner &&
        _matchesPickValue(
          pickValue: officialWinner,
          wrestlerName: wrestlerA,
          isSlotA: true,
        );
    final bool bIsWinner = hasWinner &&
        _matchesPickValue(
          pickValue: officialWinner,
          wrestlerName: wrestlerB,
          isSlotA: false,
        );

    final bool aIsPlayerPick = _matchesPickValue(
      pickValue: playerPick,
      wrestlerName: wrestlerA,
      isSlotA: true,
    );
    final bool bIsPlayerPick = _matchesPickValue(
      pickValue: playerPick,
      wrestlerName: wrestlerB,
      isSlotA: false,
    );

    final bool aIsAiPick = _matchesPickValue(
      pickValue: aiPick,
      wrestlerName: wrestlerA,
      isSlotA: true,
    );
    final bool bIsAiPick = _matchesPickValue(
      pickValue: aiPick,
      wrestlerName: wrestlerB,
      isSlotA: false,
    );

    final bool playerCorrect = hasWinner &&
        (_isSameWrestler(playerPick, officialWinner) ||
            (aIsWinner && aIsPlayerPick) ||
            (bIsWinner && bIsPlayerPick));

    Color cardBorderColor = Colors.white24;
    if (hasWinner) {
      cardBorderColor = playerCorrect
          ? Colors.greenAccent.withOpacity(0.65)
          : Colors.redAccent.withOpacity(0.55);
    } else if (playerPick.isNotEmpty) {
      cardBorderColor = _goldAccent.withOpacity(0.55);
    } else if (!canEdit) {
      cardBorderColor = Colors.white12;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: cardBorderColor, width: 1.2),
        boxShadow: canEdit
            ? [BoxShadow(color: Colors.black.withOpacity(0.45), blurRadius: 8)]
            : [],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // MATCH HEADER: match_title + points / grading badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.04),
              border: const Border(
                bottom: BorderSide(color: Colors.white10, width: 1),
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(9),
                topRight: Radius.circular(9),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    matchTitle.toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.0,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                if (hasWinner)
                  _buildResultBadge(
                    isCorrect: playerCorrect,
                    points: points,
                  )
                else
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(5),
                      border: Border.all(color: _cyanAccent.withOpacity(0.35)),
                    ),
                    child: Text(
                      "$points PTS",
                      style: const TextStyle(
                        color: _cyanAccent,
                        fontWeight: FontWeight.w900,
                        fontSize: 10,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // COMPETITOR BUTTONS (wrestler_a vs wrestler_b)
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                if (wrestlerA.isNotEmpty)
                  _buildCompetitorTile(
                    matchId: mId,
                    name: wrestlerA,
                    isPlayerPick: aIsPlayerPick,
                    isSavedPick: _matchesPickValue(
                      pickValue: _savedAnswers[mId] ?? '',
                      wrestlerName: wrestlerA,
                      isSlotA: true,
                    ),
                    isAiPick: aIsAiPick,
                    isOfficialWinner: aIsWinner,
                    isGraded: isGraded,
                    canEdit: canEdit,
                  ),
                if (wrestlerA.isNotEmpty && wrestlerB.isNotEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 5),
                    child: Row(
                      children: [
                        Expanded(
                          child: Divider(color: Colors.white10, height: 1),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 10),
                          child: Text(
                            "VS",
                            style: TextStyle(
                              color: Colors.white30,
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Divider(color: Colors.white10, height: 1),
                        ),
                      ],
                    ),
                  ),
                if (wrestlerB.isNotEmpty)
                  _buildCompetitorTile(
                    matchId: mId,
                    name: wrestlerB,
                    isPlayerPick: bIsPlayerPick,
                    isSavedPick: _matchesPickValue(
                      pickValue: _savedAnswers[mId] ?? '',
                      wrestlerName: wrestlerB,
                      isSlotA: false,
                    ),
                    isAiPick: bIsAiPick,
                    isOfficialWinner: bIsWinner,
                    isGraded: isGraded,
                    canEdit: canEdit,
                  ),
                // Fallback strip if AI picked a value outside wrestler_a/wrestler_b
                if (aiPick.isNotEmpty && !aIsAiPick && !bIsAiPick) ...[
                  const SizedBox(height: 8),
                  _buildStandaloneAiStrip(aiPick),
                ],
                // Fallback strip if winner was outside wrestler_a/wrestler_b (e.g. Draw / No Contest)
                if (hasWinner && !aIsWinner && !bIsWinner) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.emoji_events_rounded,
                          color: Colors.greenAccent, size: 14),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          "OFFICIAL RESULT: ${officialWinner.toUpperCase()}",
                          style: const TextStyle(
                            color: Colors.greenAccent,
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.7,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompetitorTile({
    required String matchId,
    required String name,
    required bool isPlayerPick,
    required bool isSavedPick,
    required bool isAiPick,
    required bool isOfficialWinner,
    required bool isGraded,
    required bool canEdit,
  }) {
    Color borderColor = Colors.white12;
    Color bgColor = const Color(0xFF121212);

    if (isOfficialWinner) {
      borderColor = Colors.greenAccent;
      bgColor = Colors.greenAccent.withOpacity(0.11);
    } else if (isPlayerPick) {
      borderColor = isGraded ? Colors.redAccent.withOpacity(0.7) : _goldAccent;
      bgColor = isGraded
          ? Colors.redAccent.withOpacity(0.08)
          : _goldAccent.withOpacity(0.12);
    } else if (isAiPick) {
      borderColor = _cyanAccent.withOpacity(0.4);
      bgColor = _cyanAccent.withOpacity(0.05);
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: canEdit
            ? () {
                HapticFeedback.selectionClick();
                setState(() {
                  _selectedAnswers[matchId] = name;
                });
              }
            : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: borderColor,
              width: (isPlayerPick || isOfficialWinner) ? 1.8 : 1.0,
            ),
          ),
          child: Row(
            children: [
              Icon(
                isOfficialWinner
                    ? Icons.emoji_events_rounded
                    : isPlayerPick
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                size: 18,
                color: isOfficialWinner
                    ? Colors.greenAccent
                    : isPlayerPick
                        ? (isGraded ? Colors.redAccent : _goldAccent)
                        : Colors.white24,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name.toUpperCase(),
                      style: TextStyle(
                        color: (isPlayerPick || isOfficialWinner || isAiPick)
                            ? Colors.white
                            : Colors.white70,
                        fontSize: 13,
                        fontWeight: (isPlayerPick || isOfficialWinner)
                            ? FontWeight.w900
                            : FontWeight.w700,
                        letterSpacing: 0.7,
                      ),
                    ),
                    if (isPlayerPick || isAiPick || isOfficialWinner) ...[
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          if (isPlayerPick)
                            _buildYourPickBadge(
                              locked: !canEdit,
                              saved: isSavedPick,
                            ),
                          if (isAiPick) _buildTerminalAiBadge(),
                          if (isOfficialWinner) _buildOfficialWinnerBadge(),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStandaloneAiStrip(String aiPick) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: _cyanAccent.withOpacity(0.08),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: _cyanAccent.withOpacity(0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildTerminalAiBadge(),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              aiPick.toUpperCase(),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildYourPickBadge({required bool locked, required bool saved}) {
    final String label = locked
        ? "YOUR PICK • LOCKED"
        : saved
            ? "YOUR PICK • SAVED"
            : "YOUR PICK";
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: _goldAccent.withOpacity(0.18),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: _goldAccent, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            locked
                ? Icons.lock_rounded
                : saved
                    ? Icons.check_rounded
                    : Icons.person_rounded,
            size: 11,
            color: _goldAccent,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              color: _goldAccent,
              fontSize: 9,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTerminalAiBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: _cyanAccent.withOpacity(0.14),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: _cyanAccent, width: 1),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.memory_rounded, size: 11, color: _cyanAccent),
          SizedBox(width: 4),
          Text(
            "TERMINAL AI",
            style: TextStyle(
              color: _cyanAccent,
              fontSize: 9,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.9,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOfficialWinnerBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.greenAccent.withOpacity(0.16),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: Colors.greenAccent, width: 1),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_rounded, size: 11, color: Colors.greenAccent),
          SizedBox(width: 3),
          Text(
            "WINNER",
            style: TextStyle(
              color: Colors.greenAccent,
              fontSize: 9,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultBadge({required bool isCorrect, required int points}) {
    final Color color = isCorrect ? Colors.greenAccent : Colors.redAccent;
    final String label = isCorrect ? "+$points PTS" : "0 PTS";
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.16),
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: color, width: 1.2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isCorrect ? Icons.check_circle_rounded : Icons.cancel_rounded,
            color: color,
            size: 13,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w900,
              fontSize: 10,
              letterSpacing: 0.7,
            ),
          ),
        ],
      ),
    );
  }

  // =====================================================================
  // --- EMPTY / ERROR STATES & ARTWORK PANE
  // =====================================================================

  Widget _buildErrorState(String message) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.cloud_off_rounded,
                      color: Colors.redAccent, size: 52),
                  const SizedBox(height: 16),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 18),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.refresh_rounded, color: _cyanAccent),
                    label: const Text(
                      "RETRY",
                      style: TextStyle(
                        color: _cyanAccent,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.4,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: _cyanAccent, width: 1.5),
                    ),
                    onPressed: () => _loadEvents(
                      keepSelectedEventId: _activeEvent?['id'],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Text(
            _disclaimerText,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white38,
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.event_busy, color: Colors.white24, size: 60),
                  const SizedBox(height: 18),
                  const Text(
                    "NO ACTIVE CARDS",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "UPCOMING PICK 'EM CARDS WILL APPEAR HERE AUTOMATICALLY.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _cyanAccent.withOpacity(0.8),
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.6,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Text(
            _disclaimerText,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white38,
              fontSize: 10,
              fontWeight: FontWeight.w500,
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
          "assets/images/pickem_bg.png",
          fit: BoxFit.cover,
          alignment: Alignment.center,
          errorBuilder: (c, e, s) => Image.asset(
            "assets/images/office_background.png",
            fit: BoxFit.cover,
            errorBuilder: (c, e, s) =>
                Container(color: const Color(0xFF0A0A0A)),
          ),
        ),
        if (!isMobile)
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Colors.black.withOpacity(0.95),
                  Colors.black.withOpacity(0.4),
                  Colors.black.withOpacity(0.8),
                ],
                stops: const [0.0, 0.5, 1.0],
              ),
            ),
          ),
        TVWatermark(isMobile: isMobile),
      ],
    );
  }
}
