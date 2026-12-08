import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nihongo_tap/data/kanji_data.dart';
import 'package:nihongo_tap/data/radical_data.dart';
import 'package:nihongo_tap/data/vocabulary_data.dart';
import 'package:nihongo_tap/models/kanji_entry.dart';
import 'package:nihongo_tap/utils/kana_converter.dart';

Set<String> _extractAllKanjiFromVocabulary() {
  final set = <String>{};
  for (final word in kVocabularyList) {
    for (final rune in word.kanji.runes) {
      if (rune >= 0x4E00 && rune <= 0x9FFF) {
        set.add(String.fromCharCode(rune));
      }
    }
  }
  return set;
}

void main() {
  test('kKanjiList covers 100% of unique Kanji in kVocabularyList', () {
    final expectedKanji = _extractAllKanjiFromVocabulary();
    final actualKanji = kKanjiList.map((k) => k.kanji).toSet();

    expect(kKanjiList.length, actualKanji.length, reason: 'Duplicate kanji entries');
    expect(actualKanji.length, expectedKanji.length);
    for (final kanji in expectedKanji) {
      expect(
        actualKanji.contains(kanji),
        isTrue,
        reason: 'Missing kanji from kKanjiList: $kanji',
      );
    }
  });

  test('every KanjiEntry has valid fields, known radicals, and matching sentence', () {
    for (final entry in kKanjiList) {
      expect(entry.kanji.trim(), isNotEmpty);
      expect(entry.readingKana.trim(), isNotEmpty, reason: 'Empty readingKana on ${entry.kanji}');
      expect(entry.readingRomaji.trim(), isNotEmpty, reason: 'Empty readingRomaji on ${entry.kanji}');
      expect(entry.acceptedRomaji, isNotEmpty, reason: 'Empty acceptedRomaji on ${entry.kanji}');
      expect(entry.meaning.trim(), isNotEmpty, reason: 'Empty meaning on ${entry.kanji}');
      expect(entry.radicals, isNotEmpty, reason: 'Empty radicals on ${entry.kanji}');

      for (final rad in entry.radicals) {
        expect(
          kRadicalInfoMap.containsKey(rad),
          isTrue,
          reason: 'Unknown radical "$rad" on ${entry.kanji}',
        );
      }

      expect(
        entry.sentence.japanese.contains(entry.kanji),
        isTrue,
        reason: 'Sentence "${entry.sentence.japanese}" does not contain ${entry.kanji}',
      );
      expect(entry.sentence.kana.trim(), isNotEmpty, reason: 'Empty sentence kana on ${entry.kanji}');
      expect(entry.sentence.romaji.trim(), isNotEmpty, reason: 'Empty sentence romaji on ${entry.kanji}');
      expect(entry.sentence.english.trim(), isNotEmpty, reason: 'Empty sentence english on ${entry.kanji}');
    }
  });

  test('all three difficulty buckets are populated and filterKanji sorts by radical count', () {
    for (final diff in KanjiDifficulty.values) {
      final filtered = filterKanji(kKanjiList, difficulty: diff);
      expect(filtered, isNotEmpty, reason: 'Empty difficulty bucket: ${diff.name}');
      expect(filtered.every((k) => k.difficulty == diff), isTrue);
    }

    final allSorted = filterKanji(kKanjiList);
    for (var i = 1; i < allSorted.length; i++) {
      expect(
        allSorted[i].radicals.length,
        greaterThanOrEqualTo(allSorted[i - 1].radicals.length),
      );
    }
  });

  test('buildRadicalIndex indexes radicals and filterKanji filters by radical & query', () {
    final index = buildRadicalIndex(kKanjiList);
    expect(index['氵'], isNotEmpty);

    final waterRadKanji = filterKanji(kKanjiList, radical: '氵');
    expect(waterRadKanji, isNotEmpty);
    expect(waterRadKanji.every((k) => k.radicals.contains('氵')), isTrue);

    final searchResult = filterKanji(kKanjiList, query: 'water');
    expect(searchResult.any((k) => k.kanji == '水'), isTrue);
  });

  test('bundled gzipped kanji asset covers all 2,138 Joyo + vocab Kanji cleanly', () {
    final file = File('assets/data/kanji_dataset.json.gz');
    expect(file.existsSync(), isTrue);

    final jsonStr = utf8.decode(gzip.decode(file.readAsBytesSync()));
    final decoded = jsonDecode(jsonStr) as List;
    final entries = decoded
        .whereType<Map<String, dynamic>>()
        .map(KanjiEntry.fromJson)
        .toList();

    expect(entries.length, greaterThanOrEqualTo(2136));

    final uniqueKanji = entries.map((e) => e.kanji).toSet();
    expect(uniqueKanji.length, entries.length, reason: 'Duplicate kanji in asset');

    for (final vocabKanji in _extractAllKanjiFromVocabulary()) {
      expect(
        uniqueKanji.contains(vocabKanji),
        isTrue,
        reason: 'Missing vocab kanji $vocabKanji in asset',
      );
    }

    for (final entry in entries) {
      expect(entry.readingKana.trim(), isNotEmpty);
      expect(entry.readingRomaji.trim(), isNotEmpty);
      expect(entry.acceptedRomaji, isNotEmpty);
      expect(entry.meaning.trim(), isNotEmpty);
      expect(entry.radicals, isNotEmpty);
      expect(
        entry.kunReadings.isNotEmpty || entry.onReadings.isNotEmpty,
        isTrue,
        reason: 'Missing kunReadings and onReadings on ${entry.kanji}',
      );
      for (final rad in entry.radicals) {
        expect(
          kRadicalInfoMap.containsKey(rad),
          isTrue,
          reason: 'Unknown radical "$rad" on ${entry.kanji}',
        );
      }
      expect(
        entry.sentence.japanese.contains(entry.kanji),
        isTrue,
        reason: 'Sentence "${entry.sentence.japanese}" missing ${entry.kanji}',
      );
      expect(entry.sentence.kana.trim(), isNotEmpty);
      final hasLeftoverKanjiInKana = entry.sentence.kana.runes.any(
        (r) => r >= 0x4E00 && r <= 0x9FFF,
      );
      expect(
        hasLeftoverKanjiInKana,
        isFalse,
        reason: 'Leftover kanji in sentence.kana for ${entry.kanji}: ${entry.sentence.kana}',
      );
      expect(entry.sentence.romaji.trim(), isNotEmpty);
      expect(entry.sentence.english.trim(), isNotEmpty);
    }

    for (final diff in KanjiDifficulty.values) {
      expect(
        entries.where((e) => e.difficulty == diff),
        isNotEmpty,
        reason: 'Empty difficulty bucket ${diff.name} in asset',
      );
    }
  });

  test('convertKanaScript and kanaToRomaji convert hiragana/katakana accurately', () {
    expect(convertKanaScript('みず・スイ', KanaDisplayMode.standard), 'みず・スイ');
    expect(convertKanaScript('みず・スイ', KanaDisplayMode.hiragana), 'みず・すい');
    expect(convertKanaScript('みず・スイ', KanaDisplayMode.katakana), 'ミズ・スイ');

    expect(kanaToRomaji('た.べる'), 'taberu');
    expect(kanaToRomaji('スイ'), 'sui');
    expect(kanaToRomaji('シュウ'), 'shuu');
    expect(formatKunReading('た.べる'), 'た(べる)');
  });
}
