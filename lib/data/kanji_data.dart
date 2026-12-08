import 'package:nihongo_tap/data/kanji_data_part1.dart';
import 'package:nihongo_tap/data/kanji_data_part2.dart';
import 'package:nihongo_tap/data/kanji_data_part3.dart';
import 'package:nihongo_tap/data/kanji_data_part4.dart';
import 'package:nihongo_tap/models/kanji_entry.dart';

/// All 304 unique Kanji extracted from `kVocabularyList`, each indexed with
/// EDRDG KRADFILE radicals, readings, meaning, and an example sentence.
const List<KanjiEntry> kKanjiList = [
  ...kKanjiPart1,
  ...kKanjiPart2,
  ...kKanjiPart3,
  ...kKanjiPart4,
];

/// Builds a map from each radical symbol to the list of Kanji containing it.
Map<String, List<KanjiEntry>> buildRadicalIndex(List<KanjiEntry> all) {
  final index = <String, List<KanjiEntry>>{};
  for (final entry in all) {
    for (final radical in entry.radicals) {
      index.putIfAbsent(radical, () => []).add(entry);
    }
  }
  return index;
}

/// Filters [all] Kanji by optional [difficulty], [radical], and search [query],
/// sorted by radical count ascending (easiest first).
List<KanjiEntry> filterKanji(
  List<KanjiEntry> all, {
  KanjiDifficulty? difficulty,
  String? radical,
  String query = '',
}) {
  Iterable<KanjiEntry> items = all;

  if (difficulty != null) {
    items = items.where((k) => k.difficulty == difficulty);
  }

  if (radical != null && radical.isNotEmpty) {
    items = items.where((k) => k.radicals.contains(radical));
  }

  final trimmed = query.trim().toLowerCase();
  if (trimmed.isNotEmpty) {
    items = items.where(
      (k) =>
          k.kanji.contains(trimmed) ||
          k.readingKana.contains(trimmed) ||
          k.readingRomaji.toLowerCase().contains(trimmed) ||
          k.acceptedRomaji.any((r) => r.toLowerCase().contains(trimmed)) ||
          k.meaning.toLowerCase().contains(trimmed) ||
          k.sentence.japanese.contains(trimmed) ||
          k.sentence.english.toLowerCase().contains(trimmed),
    );
  }

  final result = items.toList()
    ..sort((a, b) => a.radicals.length.compareTo(b.radicals.length));
  return result;
}
