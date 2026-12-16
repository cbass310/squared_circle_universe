import 'isar_compat.dart';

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

/// Web-safe IsarService backed by the pure-Dart in-memory store (zero `dart:ffi`).
/// Keeps the 4-week browser demo playable end-to-end without native Isar binaries.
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

  static Future<Isar?> open({bool rethrowOnError = false}) async {
    final existing = Isar.getInstance();
    if (existing != null && existing.isOpen) {
      lastError = null;
      return existing;
    }

    _openFuture ??= Isar.open(schemas, directory: '');
    final db = await _openFuture;
    lastError = null;
    return db;
  }
}
