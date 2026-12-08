import 'package:material_ui/material_ui.dart';
import 'package:nihongo_tap/data/radical_data.dart';
import 'package:nihongo_tap/models/kanji_entry.dart';
import 'package:nihongo_tap/services/kanji_quiz_service.dart';
import 'package:nihongo_tap/services/speech_service.dart';
import 'package:nihongo_tap/utils/kana_converter.dart';

class _QuizResult {
  const _QuizResult({
    required this.entry,
    required this.romajiInput,
    required this.selectedMeaning,
    required this.romajiCorrect,
    required this.meaningCorrect,
  });

  final KanjiEntry entry;
  final String romajiInput;
  final String? selectedMeaning;
  final bool romajiCorrect;
  final bool meaningCorrect;

  bool get fullyCorrect => romajiCorrect && meaningCorrect;
}

/// Interactive 10-Kanji daily quiz: type the romaji reading and pick the English meaning.
class KanjiQuizScreen extends StatefulWidget {
  const KanjiQuizScreen({
    super.key,
    required this.questions,
    required this.speechService,
    this.slowSpeed = false,
  });

  final List<KanjiQuizQuestion> questions;
  final SpeechService speechService;
  final bool slowSpeed;

  @override
  State<KanjiQuizScreen> createState() => _KanjiQuizScreenState();
}

class _KanjiQuizScreenState extends State<KanjiQuizScreen> {
  static const Color _indigo = Color(0xFF2B3A67);
  static const Color _primaryInk = Color(0xFF1F2430);
  static const Color _mutedInk = Color(0xFF667085);

  final TextEditingController _romajiController = TextEditingController();
  final List<_QuizResult> _results = [];

  int _index = 0;
  String? _selectedMeaning;
  bool _checked = false;
  bool _finished = false;

  @override
  void dispose() {
    _romajiController.dispose();
    super.dispose();
  }

  KanjiQuizQuestion get _current => widget.questions[_index];

  void _checkAnswer() {
    if (_checked) return;
    final entry = _current.entry;
    final romajiOk =
        KanjiQuizService.isRomajiCorrect(_romajiController.text, entry);
    final meaningOk = _selectedMeaning == entry.meaning;

    setState(() {
      _checked = true;
      _results.add(
        _QuizResult(
          entry: entry,
          romajiInput: _romajiController.text.trim(),
          selectedMeaning: _selectedMeaning,
          romajiCorrect: romajiOk,
          meaningCorrect: meaningOk,
        ),
      );
    });
  }

  void _next() {
    if (_index + 1 >= widget.questions.length) {
      setState(() => _finished = true);
      return;
    }
    setState(() {
      _index++;
      _selectedMeaning = null;
      _checked = false;
      _romajiController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Daily Quiz')),
        body: const Center(child: Text('No Kanji available for quiz.')),
      );
    }

    if (_finished) {
      return _buildSummary(context);
    }

    final question = _current;
    final entry = question.entry;
    final progress = (_index + 1) / widget.questions.length;
    final canCheck = _selectedMeaning != null &&
        _romajiController.text.trim().isNotEmpty;

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFAFAFA),
        surfaceTintColor: Colors.transparent,
        title: Text(
          'Daily Quiz · ${_index + 1} / ${widget.questions.length}',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: _primaryInk,
          ),
        ),
      ),
      body: Column(
        children: [
          LinearProgressIndicator(
            value: progress,
            minHeight: 3,
            backgroundColor: const Color(0xFFEAECF0),
            color: _indigo,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFEAECF0)),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              entry.kanji,
                              style: const TextStyle(
                                fontSize: 56,
                                fontWeight: FontWeight.w700,
                                color: _primaryInk,
                              ),
                            ),
                            const SizedBox(width: 12),
                            IconButton(
                              tooltip: 'Listen to kanji',
                              onPressed: () => widget.speechService.speak(
                                entry.readingKana,
                                slow: widget.slowSpeed,
                              ),
                              icon: const Icon(
                                Icons.volume_up_outlined,
                                color: _indigo,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          alignment: WrapAlignment.center,
                          children: [
                            for (final rad in entry.radicals)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF8F9FC),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: const Color(0xFFE4E7EC),
                                  ),
                                ),
                                child: Text(
                                  kRadicalInfoMap[rad]?.meaning != null
                                      ? '$rad ${kRadicalInfoMap[rad]!.meaning}'
                                      : rad,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: _mutedInk,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    '1. Type romaji reading',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: _primaryInk,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    key: const Key('quiz_romaji_input'),
                    controller: _romajiController,
                    enabled: !_checked,
                    autocorrect: false,
                    textInputAction: TextInputAction.done,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'e.g. mizu, taberu, eki...',
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFD0D5DD)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFD0D5DD)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    '2. Choose English translation',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: _primaryInk,
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (final choice in question.meaningChoices) ...[
                    _ChoiceCard(
                      label: choice,
                      selected: _selectedMeaning == choice,
                      checked: _checked,
                      isCorrectChoice: choice == entry.meaning,
                      onTap: _checked
                          ? null
                          : () => setState(() => _selectedMeaning = choice),
                    ),
                    const SizedBox(height: 8),
                  ],
                  if (_checked) ...[
                    const SizedBox(height: 8),
                    _FeedbackPanel(
                      result: _results.last,
                      onSpeakSentence: () => widget.speechService.speak(
                        entry.sentence.kana,
                        slow: widget.slowSpeed,
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  FilledButton(
                    key: Key(_checked ? 'quiz_next_btn' : 'quiz_check_btn'),
                    onPressed: _checked
                        ? _next
                        : (canCheck ? _checkAnswer : null),
                    style: FilledButton.styleFrom(
                      backgroundColor: _indigo,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      _checked
                          ? (_index + 1 >= widget.questions.length
                              ? 'See Results'
                              : 'Next Kanji')
                          : 'Check Answer',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummary(BuildContext context) {
    final score = _results.where((r) => r.fullyCorrect).length;
    final total = _results.length;

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFAFAFA),
        surfaceTintColor: Colors.transparent,
        title: const Text(
          'Daily Quiz Results',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: _primaryInk,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFEAECF0)),
            ),
            child: Column(
              children: [
                Text(
                  '$score / $total',
                  style: const TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.w800,
                    color: _indigo,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  score == total
                      ? 'Perfect score! Great kanji recall.'
                      : 'Keep practicing — tap any kanji below to hear it.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 14, color: _mutedInk),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          for (final item in _results) ...[
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: item.fullyCorrect
                      ? const Color(0xFFD0E7D6)
                      : const Color(0xFFF3D0C8),
                ),
              ),
              child: Row(
                children: [
                  Text(
                    item.entry.kanji,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      color: _primaryInk,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${item.entry.readingKana} (${item.entry.readingRomaji}) · ${item.entry.meaning}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: _primaryInk,
                          ),
                        ),
                        if (!item.fullyCorrect)
                          Text(
                            'Your answer: "${item.romajiInput}" · "${item.selectedMeaning ?? ''}"',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFFC84B31),
                            ),
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.volume_up_outlined, color: _indigo),
                    onPressed: () => widget.speechService.speak(
                      item.entry.readingKana,
                      slow: widget.slowSpeed,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(score),
            style: FilledButton.styleFrom(
              backgroundColor: _indigo,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Done',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({
    required this.label,
    required this.selected,
    required this.checked,
    required this.isCorrectChoice,
    this.onTap,
  });

  final String label;
  final bool selected;
  final bool checked;
  final bool isCorrectChoice;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    Color bg = Colors.white;
    Color border = const Color(0xFFD0D5DD);
    Color textColor = const Color(0xFF1F2430);

    if (checked) {
      if (isCorrectChoice) {
        bg = const Color(0xFFECFDF3);
        border = const Color(0xFF12B76A);
        textColor = const Color(0xFF027A48);
      } else if (selected) {
        bg = const Color(0xFFFFF5F2);
        border = const Color(0xFFC84B31);
        textColor = const Color(0xFFB42318);
      }
    } else if (selected) {
      bg = const Color(0xFFEEF1F8);
      border = const Color(0xFF2B3A67);
      textColor = const Color(0xFF2B3A67);
    }

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: border, width: selected || (checked && isCorrectChoice) ? 1.5 : 1),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
        ),
      ),
    );
  }
}

class _FeedbackPanel extends StatelessWidget {
  const _FeedbackPanel({
    required this.result,
    required this.onSpeakSentence,
  });

  final _QuizResult result;
  final VoidCallback onSpeakSentence;

  @override
  Widget build(BuildContext context) {
    final entry = result.entry;
    final readingParts = <String>[
      if (entry.kunReadings.isNotEmpty)
        '訓 ${entry.kunReadings.take(2).map(formatKunReading).join('・')}',
      if (entry.onReadings.isNotEmpty)
        '音 ${entry.onReadings.take(2).join('・')}',
    ];

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: result.fullyCorrect
            ? const Color(0xFFECFDF3)
            : const Color(0xFFFFF8EB),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: result.fullyCorrect
              ? const Color(0xFFA6F4C5)
              : const Color(0xFFFEDF89),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            result.fullyCorrect
                ? 'Correct!'
                : 'Romaji: ${entry.readingKana} (${entry.readingRomaji}) · ${entry.meaning}',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: result.fullyCorrect
                  ? const Color(0xFF027A48)
                  : const Color(0xFF7A2E0E),
            ),
          ),
          if (readingParts.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              readingParts.join('   '),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFF344054),
              ),
            ),
          ],
          const SizedBox(height: 6),
          InkWell(
            onTap: onSpeakSentence,
            child: Row(
              children: [
                const Icon(
                  Icons.volume_up_outlined,
                  size: 16,
                  color: Color(0xFF2B3A67),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${entry.sentence.japanese} (${entry.sentence.romaji})\n${entry.sentence.english}',
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: Color(0xFF344054),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
