import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nihongo_tap/main.dart';
import 'package:nihongo_tap/services/speech_service.dart';

class _LearnFakeSpeechService implements SpeechService {
  final List<({String text, bool slow})> spoken = [];

  @override
  Future<bool> initialize() async => true;

  @override
  Future<void> speak(String text, {bool slow = false}) async {
    spoken.add((text: text, slow: slow));
  }

  @override
  Future<void> stop() async {}

  @override
  void dispose() {}
}

void main() {
  testWidgets('Learn tab displays kanji, speaks kanji & sentence, toggles romaji, and filters', (
    tester,
  ) async {
    final speech = _LearnFakeSpeechService();
    await tester.pumpWidget(NihongoTapApp(speechService: speech));
    await tester.pumpAndSettle();

    // Switch to Learn tab
    await tester.tap(find.text('Learn'));
    await tester.pumpAndSettle();

    expect(find.text('Learn Kanji'), findsOneWidget);
    expect(find.text('Daily Quiz · 10 Kanji'), findsOneWidget);

    // Filter by 1 Radical to ensure single-radical kanji are at the top
    await tester.tap(find.text('1 Radical'));
    await tester.pumpAndSettle();

    // Tap first visible kanji TTS box (水 is a 1-radical kanji)
    final waterCard = find.byKey(const ValueKey('kanji_tts_水'));
    if (waterCard.evaluate().isEmpty) {
      await tester.scrollUntilVisible(
        waterCard,
        200,
        scrollable: find.byType(Scrollable).first,
      );
    }
    await tester.tap(waterCard);
    await tester.pump(const Duration(seconds: 1));
    expect(speech.spoken.last.text, 'みず');

    // Tap its sentence TTS bar
    final waterSentence = find.byKey(const ValueKey('kanji_sentence_tts_水'));
    await tester.ensureVisible(waterSentence);
    await tester.pumpAndSettle();
    await tester.tap(waterSentence);
    await tester.pump(const Duration(seconds: 2));
    expect(speech.spoken.last.text, isNot('みず'));
    expect(speech.spoken.last.text, isNotEmpty);

    // Tap its kun and on reading pills if present
    final waterKun = find.byKey(const ValueKey('kanji_kun_水'));
    if (waterKun.evaluate().isNotEmpty) {
      await tester.ensureVisible(waterKun);
      await tester.pumpAndSettle();
      await tester.tap(waterKun);
      await tester.pump(const Duration(seconds: 1));
      expect(speech.spoken.last.text, 'みず');
    }
    final waterOn = find.byKey(const ValueKey('kanji_on_水'));
    if (waterOn.evaluate().isNotEmpty) {
      await tester.ensureVisible(waterOn);
      await tester.pumpAndSettle();
      await tester.tap(waterOn);
      await tester.pump(const Duration(seconds: 1));
      expect(speech.spoken.last.text, 'すい');
    }

    // Cycle kana display mode: standard (あ/ア) -> hiragana (あ) -> katakana (ア) -> standard
    expect(find.text('あ/ア'), findsOneWidget);
    await tester.tap(find.byKey(const Key('learn_kana_mode_toggle')));
    await tester.pump();
    expect(find.text('あ'), findsOneWidget);
    await tester.tap(find.byKey(const Key('learn_kana_mode_toggle')));
    await tester.pump();
    expect(find.text('ア'), findsOneWidget);
    expect(find.text('ミズ'), findsWidgets);
    await tester.tap(find.byKey(const Key('learn_kana_mode_toggle')));
    await tester.pump();
    expect(find.text('あ/ア'), findsOneWidget);

    // Toggle romaji off and back on
    expect(find.textContaining('mizu'), findsWidgets);
    await tester.tap(find.byKey(const Key('learn_romaji_toggle')));
    await tester.pump();
    expect(find.textContaining('みず · mizu'), findsNothing);

    await tester.tap(find.byKey(const Key('learn_romaji_toggle')));
    await tester.pump();
    expect(find.textContaining('mizu'), findsWidgets);

    // Radical dropdown defaults to All radicals and filters by radical
    expect(find.text('All radicals'), findsOneWidget);
    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('radical_dropdown')));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('口 · mouth').last);
    await tester.pumpAndSettle();
    expect(find.text('All radicals'), findsNothing);
  });

  testWidgets('Daily Quiz allows typing romaji, choosing translation, and checking answer', (
    tester,
  ) async {
    final speech = _LearnFakeSpeechService();
    await tester.pumpWidget(NihongoTapApp(speechService: speech));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Learn'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('start_daily_quiz_btn')));
    await tester.pumpAndSettle();

    expect(find.text('Daily Quiz · 1 / 10'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('quiz_romaji_input')), 'test');
    await tester.pump();

    // Tap the first meaning choice card
    final choiceFinder = find.byType(InkWell).at(1);
    await tester.tap(choiceFinder);
    await tester.pump();

    final checkBtn = find.byKey(const Key('quiz_check_btn'));
    await tester.ensureVisible(checkBtn);
    await tester.pumpAndSettle();
    await tester.tap(checkBtn);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('quiz_next_btn')), findsOneWidget);
  });

  testWidgets('Kana chart opens, switches Hiragana/Katakana, and speaks tapped kana', (
    tester,
  ) async {
    final speech = _LearnFakeSpeechService();
    await tester.pumpWidget(NihongoTapApp(speechService: speech));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Learn'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('open_kana_chart_btn')));
    await tester.pumpAndSettle();

    expect(find.text('Hiragana & Katakana'), findsOneWidget);
    expect(find.text('あ'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('kana_tile_あ')));
    await tester.pump(const Duration(seconds: 1));
    expect(speech.spoken.last.text, 'あ');

    await tester.tap(find.text('Katakana (ア)'));
    await tester.pumpAndSettle();
    expect(find.text('ア'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('kana_tile_ア')));
    await tester.pump(const Duration(seconds: 1));
    expect(speech.spoken.last.text, 'ア');
  });
}
