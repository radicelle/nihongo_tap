import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:nihongo_tap/data/kanji_data.dart';
import 'package:nihongo_tap/models/kanji_entry.dart';

/// Loads and caches the full 2,138-Kanji dataset from the bundled gzipped JSON asset.
class KanjiRepository {
  KanjiRepository._();

  static const String assetPath = 'assets/data/kanji_dataset.json.gz';
  static List<KanjiEntry>? _cached;

  /// Returns all Kanji entries, loading from [assetPath] on first call and
  /// falling back to the built-in 304-Kanji core list on error.
  static Future<List<KanjiEntry>> loadAll() async {
    if (_cached != null) {
      return _cached!;
    }
    try {
      final data = await rootBundle.load(assetPath);
      final bytes = data.buffer.asUint8List(
        data.offsetInBytes,
        data.lengthInBytes,
      );
      final jsonStr = utf8.decode(gzip.decode(bytes));
      final decoded = jsonDecode(jsonStr);
      if (decoded is List) {
        final entries = decoded
            .whereType<Map<String, dynamic>>()
            .map(KanjiEntry.fromJson)
            .toList(growable: false);
        if (entries.isNotEmpty) {
          _cached = entries;
          return entries;
        }
      }
    } catch (_) {
      // Fall back to built-in core Kanji list if asset is unavailable.
    }
    return kKanjiList;
  }
}
