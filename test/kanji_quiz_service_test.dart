import 'package:flutter_test/flutter_test.dart';
import 'package:nihongo_tap/data/kanji_data.dart';
import 'package:nihongo_tap/models/kanji_entry.dart';
import 'package:nihongo_tap/models/word_entry.dart';
import 'package:nihongo_tap/services/kanji_quiz_service.dart';

void main() {
  test('generateDailyQuiz returns 10 deterministic questions with 4 unique choices', () {
    final date = DateTime(2026, 12, 7);
    final q1 = KanjiQuizService.generateDailyQuiz(kKanjiList, date: date);
    final q2 = KanjiQuizService.generateDailyQuiz(kKanjiList, date: date);

    expect(q1.length, 10);
    expect(
      q1.map((q) => q.entry.kanji).toList(),
      q2.map((q) => q.entry.kanji).toList(),
    );
    expect(q1.map((q) => q.entry.kanji).toSet().length, 10);

    for (final q in q1) {
      expect(q.meaningChoices.length, 4);
      expect(q.meaningChoices.toSet().length, 4);
      expect(q.meaningChoices.contains(q.entry.meaning), isTrue);
    }
  });

  test('isRomajiCorrect normalizes case, spaces, macrons, and long vowels', () {
    const sample = KanjiEntry(
      kanji: '東',
      readingKana: 'ひがし',
      readingRomaji: 'higashi',
      acceptedRomaji: ['higashi', 'tou'],
      meaning: 'East',
      radicals: ['木', '日'],
      sentence: ExampleSentence(
        japanese: '東京に行きます。',
        kana: 'とうきょうにいきます。',
        romaji: 'Toukyou ni ikimasu.',
        english: 'I go to Tokyo.',
      ),
    );

    expect(KanjiQuizService.isRomajiCorrect('higashi', sample), isTrue);
    expect(KanjiQuizService.isRomajiCorrect(' HIGASHI ', sample), isTrue);
    expect(KanjiQuizService.isRomajiCorrect('tou', sample), isTrue);
    expect(KanjiQuizService.isRomajiCorrect('tō', sample), isTrue);
    expect(KanjiQuizService.isRomajiCorrect('to', sample), isTrue);
    expect(KanjiQuizService.isRomajiCorrect('nishi', sample), isFalse);
    expect(KanjiQuizService.isRomajiCorrect('', sample), isFalse);
  });
}
