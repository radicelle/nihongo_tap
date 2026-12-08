import 'package:nihongo_tap/models/word_entry.dart';

/// Difficulty level of a Kanji based on its radical count.
enum KanjiDifficulty {
  radicalOnly,
  twoRadicals,
  complex;

  String get label => switch (this) {
        KanjiDifficulty.radicalOnly => '1 Radical',
        KanjiDifficulty.twoRadicals => '2 Radicals',
        KanjiDifficulty.complex => '3+ Radicals',
      };

  String get shortLabel => switch (this) {
        KanjiDifficulty.radicalOnly => '1 rad',
        KanjiDifficulty.twoRadicals => '2 rad',
        KanjiDifficulty.complex => '3+ rad',
      };

  String get description => switch (this) {
        KanjiDifficulty.radicalOnly => 'Single-radical foundational kanji',
        KanjiDifficulty.twoRadicals => 'Two-component kanji',
        KanjiDifficulty.complex => 'Multi-radical kanji (3+)',
      };
}

/// Metadata for a constituent Kanji radical.
class RadicalInfo {
  const RadicalInfo({
    required this.symbol,
    required this.meaning,
    required this.japaneseName,
  });

  final String symbol;
  final String meaning;
  final String japaneseName;
}

/// A single Kanji study entry with radical decomposition, readings, and example sentence.
class KanjiEntry {
  const KanjiEntry({
    required this.kanji,
    required this.readingKana,
    required this.readingRomaji,
    required this.acceptedRomaji,
    required this.meaning,
    required this.radicals,
    required this.sentence,
    this.kunReadings = const [],
    this.onReadings = const [],
  });

  final String kanji;
  final String readingKana;
  final String readingRomaji;
  final List<String> acceptedRomaji;
  final String meaning;
  final List<String> radicals;
  final ExampleSentence sentence;
  final List<String> kunReadings;
  final List<String> onReadings;

  /// Difficulty bucket derived from the number of constituent radicals.
  KanjiDifficulty get difficulty {
    if (radicals.length <= 1) return KanjiDifficulty.radicalOnly;
    if (radicals.length == 2) return KanjiDifficulty.twoRadicals;
    return KanjiDifficulty.complex;
  }

  factory KanjiEntry.fromJson(Map<String, dynamic> json) {
    return KanjiEntry(
      kanji: json['kanji'] as String? ?? '',
      readingKana: json['readingKana'] as String? ?? '',
      readingRomaji: json['readingRomaji'] as String? ?? '',
      acceptedRomaji:
          (json['acceptedRomaji'] as List?)?.cast<String>() ?? const [],
      meaning: json['meaning'] as String? ?? '',
      radicals: (json['radicals'] as List?)?.cast<String>() ?? const [],
      sentence: ExampleSentence.fromJson(
        (json['sentence'] as Map<String, dynamic>?) ?? const {},
      ),
      kunReadings:
          (json['kunReadings'] as List?)?.cast<String>() ?? const [],
      onReadings: (json['onReadings'] as List?)?.cast<String>() ?? const [],
    );
  }
}
