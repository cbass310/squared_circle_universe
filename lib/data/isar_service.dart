import 'package:flutter/foundation.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';

import 'models/financial_record.dart';
import 'models/game_save.dart';
import 'models/match.dart';
import 'models/milestone.dart';
import 'models/news_item.dart';
import 'models/rivalry.dart';
import 'models/show_card.dart';
import 'models/show_history.dart';
import 'models/sponsorship_deal.dart';
import 'models/tv_network_deal.dart';
import 'models/wrestler.dart';
import 'models/yearly_archive.dart';

/// Centralized, race-free Isar initializer shared by all providers & screens.
/// Guarantees every caller uses the exact same 12-schema list and surfaces
/// clear errors instead of hanging indefinitely.
class IsarService {
  static Future<Isar?>? _openFuture;
  static String? lastError;

  static const List<CollectionSchema<dynamic>> schemas = [
    WrestlerSchema,
    MatchSchema,
    ShowHistorySchema,
    GameSaveSchema,
    TvNetworkDealSchema,
    SponsorshipDealSchema,
    FinancialRecordSchema,
    NewsItemSchema,
    RivalrySchema,
    MilestoneSchema,
    YearlyArchiveSchema,
    ShowCardSchema,
  ];

  /// Opens (or returns the already-open) Isar instance.
  /// Returns `null` on Web (where Isar 3.1.0+1 has no runtime).
  /// On native failures (e.g., missing/wrong-arch native DLL), records [lastError]
  /// and throws a descriptive exception if [rethrowOnError] is true.
  static Future<Isar?> open({bool rethrowOnError = false}) async {
    if (kIsWeb) {
      lastError = 'Local database persistence is unavailable on Web (in-memory mode).';
      return null;
    }

    final existing = Isar.getInstance();
    if (existing != null && existing.isOpen) {
      lastError = null;
      return existing;
    }

    _openFuture ??= _doOpen();
    try {
      final db = await _openFuture;
      if (db != null) {
        lastError = null;
      }
      return db;
    } catch (e, st) {
      // Allow future callers / Retry buttons to re-attempt opening.
      _openFuture = null;
      lastError = _formatError(e);
      debugPrint('IsarService.open failed: $e\n$st');
      if (rethrowOnError) rethrow;
      return null;
    }
  }

  static Future<Isar?> _doOpen() async {
    final existing = Isar.getInstance();
    if (existing != null && existing.isOpen) return existing;

    final dir = await getApplicationDocumentsDirectory();
    return await Isar.open(
      schemas,
      directory: dir.path,
    );
  }

  static String _formatError(Object e) {
    final msg = e.toString();
    if (msg.contains('193') || msg.contains('isar.dll') || msg.contains('IsarCore')) {
      return 'Native database library (isar.dll) failed to load for this CPU architecture. ($msg)';
    }
    return 'Database initialization failed: $msg';
  }
}
