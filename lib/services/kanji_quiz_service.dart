import 'dart:math';

import 'package:nihongo_tap/models/kanji_entry.dart';

/// One question in the 10-kanji Daily Quiz.
class KanjiQuizQuestion {
  const KanjiQuizQuestion({
    required this.entry,
    required this.meaningChoices,
  });

  final KanjiEntry entry;
  final List<String> meaningChoices;
}

/// Generates deterministic daily Kanji quizzes and validates romaji answers.
class KanjiQuizService {
  KanjiQuizService._();

  /// Generates [count] unique Kanji questions deterministically for [date],
  /// balanced across difficulty levels when possible.
  static List<KanjiQuizQuestion> generateDailyQuiz(
    List<KanjiEntry> all, {
    DateTime? date,
    int count = 10,
  }) {
    if (all.isEmpty || count <= 0) {
      return const [];
    }

    final targetDate = date ?? DateTime.now();
    final seed =
        targetDate.year * 10000 + targetDate.month * 100 + targetDate.day;
    final rng = Random(seed);

    final easy = all
        .where((k) => k.difficulty == KanjiDifficulty.radicalOnly)
        .toList()
      ..shuffle(rng);
    final medium = all
        .where((k) => k.difficulty == KanjiDifficulty.twoRadicals)
        .toList()
      ..shuffle(rng);
    final complex = all
        .where((k) => k.difficulty == KanjiDifficulty.complex)
        .toList()
      ..shuffle(rng);

    final selected = <KanjiEntry>[];
    final usedKanji = <String>{};

    void takeFrom(List<KanjiEntry> bucket, int limit) {
      for (final entry in bucket) {
        if (selected.length >= count || limit <= 0) break;
        if (usedKanji.add(entry.kanji)) {
          selected.add(entry);
          limit--;
        }
      }
    }

    // Balance across 1-radical, 2-radical, and 3+-radical buckets (~3 / 3 / 4 for 10).
    final perBucket = (count / 3).floor();
    takeFrom(easy, perBucket);
    takeFrom(medium, perBucket);
    takeFrom(complex, count - selected.length);

    // Top up if any bucket had fewer entries than requested.
    if (selected.length < count) {
      final remaining = List<KanjiEntry>.from(all)..shuffle(rng);
      takeFrom(remaining, count - selected.length);
    }

    selected.shuffle(rng);

    final allMeanings =
        all.map((k) => k.meaning).where((m) => m.isNotEmpty).toSet().toList();

    return selected.map((entry) {
      final distractors = allMeanings
          .where((m) => m != entry.meaning)
          .toList()
        ..shuffle(rng);

      final choices = <String>[
        entry.meaning,
        ...distractors.take(3),
      ]..shuffle(rng);

      return KanjiQuizQuestion(
        entry: entry,
        meaningChoices: choices,
      );
    }).toList();
  }

  /// Normalizes user romaji input for forgiving comparison.
  static String normalizeRomaji(String input) {
    var s = input.trim().toLowerCase();
    s = s
        .replaceAll('ō', 'ou')
        .replaceAll('ū', 'uu')
        .replaceAll('ā', 'aa')
        .replaceAll('ī', 'ii')
        .replaceAll('ē', 'ee');
    s = s.replaceAll(RegExp(r"[\s\-']+"), '');
    return s;
  }

  /// Collapses long-vowel `ou`/`uu` to `o`/`u` as a secondary forgiving check.
  static String _collapseLongVowels(String normalized) {
    return normalized
        .replaceAll('ou', 'o')
        .replaceAll('oo', 'o')
        .replaceAll('uu', 'u');
  }

  /// Returns `true` if [input] matches [entry.readingRomaji] or any of [entry.acceptedRomaji].
  static bool isRomajiCorrect(String input, KanjiEntry entry) {
    final normInput = normalizeRomaji(input);
    if (normInput.isEmpty) return false;

    final collapsedInput = _collapseLongVowels(normInput);
    final candidates = <String>{
      entry.readingRomaji,
      ...entry.acceptedRomaji,
    };

    for (final candidate in candidates) {
      final normCandidate = normalizeRomaji(candidate);
      if (normInput == normCandidate ||
          collapsedInput == _collapseLongVowels(normCandidate)) {
        return true;
      }
    }
    return false;
  }
}
