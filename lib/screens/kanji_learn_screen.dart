import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:nihongo_tap/data/kanji_data.dart';
import 'package:nihongo_tap/data/kanji_repository.dart';
import 'package:nihongo_tap/data/radical_data.dart';
import 'package:nihongo_tap/models/kanji_entry.dart';
import 'package:nihongo_tap/screens/kana_chart_screen.dart';
import 'package:nihongo_tap/screens/kanji_quiz_screen.dart';
import 'package:nihongo_tap/services/kanji_quiz_service.dart';
import 'package:nihongo_tap/services/speech_service.dart';
import 'package:nihongo_tap/utils/kana_converter.dart';
import 'package:nihongo_tap/widgets/kanji_card.dart';

/// Light Kanji learning screen organized by radicals, difficulty, and short sentences.
class KanjiLearnScreen extends StatefulWidget {
  const KanjiLearnScreen({
    super.key,
    required this.speechService,
    this.kanjiList,
  });

  final SpeechService speechService;
  final List<KanjiEntry>? kanjiList;

  @override
  State<KanjiLearnScreen> createState() => _KanjiLearnScreenState();
}

class _KanjiLearnScreenState extends State<KanjiLearnScreen> {
  static const Color _mutedInk = Color(0xFF667085);

  KanjiDifficulty? _selectedDifficulty;
  String? _selectedRadical;
  KanaDisplayMode _kanaMode = KanaDisplayMode.standard;
  bool _showRomaji = true;
  bool _slowSpeed = false;
  bool _isSearching = false;
  String _searchQuery = '';
  String? _speakingKanji;
  String? _speakingSentenceKanji;
  int? _todayQuizScore;

  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  Timer? _speakingTimer;

  late List<KanjiEntry> _kanjiList = widget.kanjiList ?? kKanjiList;
  late Map<String, List<KanjiEntry>> _radicalIndex =
      buildRadicalIndex(_kanjiList);
  late List<MapEntry<String, List<KanjiEntry>>> _sortedRadicals =
      _sortRadicals(_radicalIndex);

  static List<MapEntry<String, List<KanjiEntry>>> _sortRadicals(
    Map<String, List<KanjiEntry>> index,
  ) {
    return index.entries.toList()
      ..sort((a, b) => b.value.length.compareTo(a.value.length));
  }

  @override
  void initState() {
    super.initState();
    if (widget.kanjiList == null) {
      _loadFullDataset();
    }
  }

  Future<void> _loadFullDataset() async {
    final full = await KanjiRepository.loadAll();
    if (!mounted || full.length <= _kanjiList.length) return;
    final index = buildRadicalIndex(full);
    setState(() {
      _kanjiList = full;
      _radicalIndex = index;
      _sortedRadicals = _sortRadicals(index);
    });
  }

  @override
  void dispose() {
    _speakingTimer?.cancel();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _resetScroll() {
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  Future<void> _speakKanji(KanjiEntry entry) async {
    _speakingTimer?.cancel();
    setState(() {
      _speakingKanji = entry.kanji;
      _speakingSentenceKanji = null;
    });
    _speakingTimer = Timer(const Duration(milliseconds: 900), () {
      if (mounted) {
        setState(() => _speakingKanji = null);
      }
    });
    await widget.speechService.speak(entry.readingKana, slow: _slowSpeed);
  }

  Future<void> _speakSentence(KanjiEntry entry) async {
    _speakingTimer?.cancel();
    setState(() {
      _speakingKanji = null;
      _speakingSentenceKanji = entry.kanji;
    });
    _speakingTimer = Timer(const Duration(milliseconds: 1400), () {
      if (mounted) {
        setState(() => _speakingSentenceKanji = null);
      }
    });
    await widget.speechService.speak(entry.sentence.kana, slow: _slowSpeed);
  }

  void _toggleSearch() {
    setState(() {
      _isSearching = !_isSearching;
      if (!_isSearching) {
        _searchQuery = '';
        _searchController.clear();
      }
    });
  }

  Future<void> _openDailyQuiz() async {
    final questions = KanjiQuizService.generateDailyQuiz(_kanjiList);
    final score = await Navigator.of(context).push<int>(
      MaterialPageRoute(
        builder: (_) => KanjiQuizScreen(
          questions: questions,
          speechService: widget.speechService,
          slowSpeed: _slowSpeed,
        ),
      ),
    );
    if (mounted && score != null) {
      setState(() => _todayQuizScore = score);
    }
  }

  void _openKanaChart() {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => KanaChartScreen(
          speechService: widget.speechService,
          initialSlowSpeed: _slowSpeed,
        ),
      ),
    );
  }

  Future<void> _speakReading(KanjiEntry entry, String readingKana) async {
    _speakingTimer?.cancel();
    setState(() {
      _speakingKanji = entry.kanji;
      _speakingSentenceKanji = null;
    });
    _speakingTimer = Timer(const Duration(milliseconds: 900), () {
      if (mounted) {
        setState(() => _speakingKanji = null);
      }
    });
    await widget.speechService.speak(readingKana, slow: _slowSpeed);
  }

  @override
  Widget build(BuildContext context) {
    final filtered = filterKanji(
      _kanjiList,
      difficulty: _selectedDifficulty,
      radical: _selectedRadical,
      query: _searchQuery,
    );

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFFAFAFA),
        surfaceTintColor: Colors.transparent,
        titleSpacing: 20,
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Search kanji, reading, meaning...',
                  border: InputBorder.none,
                  isDense: true,
                ),
                onChanged: (value) => setState(() => _searchQuery = value),
              )
            : const Text(
                'Learn Kanji',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1F2430),
                ),
              ),
        actions: [
          _LearnTogglePill(
            key: const Key('learn_kana_mode_toggle'),
            label: _kanaMode.label,
            tooltip: _kanaMode.tooltip,
            active: _kanaMode != KanaDisplayMode.standard,
            onTap: () => setState(() => _kanaMode = _kanaMode.next),
          ),
          const SizedBox(width: 6),
          _LearnTogglePill(
            key: const Key('learn_romaji_toggle'),
            label: 'Aa',
            tooltip: _showRomaji ? 'Hide romaji' : 'Show romaji',
            active: _showRomaji,
            onTap: () => setState(() => _showRomaji = !_showRomaji),
          ),
          const SizedBox(width: 6),
          _LearnTogglePill(
            key: const Key('learn_speed_toggle'),
            label: _slowSpeed ? '0.7×' : '1×',
            tooltip: _slowSpeed ? 'Normal speed' : 'Slow pronunciation',
            active: _slowSpeed,
            onTap: () => setState(() => _slowSpeed = !_slowSpeed),
          ),
          IconButton(
            onPressed: _toggleSearch,
            tooltip: _isSearching ? 'Close search' : 'Search kanji',
            icon: Icon(_isSearching ? Icons.close : Icons.search),
          ),
          const SizedBox(width: 4),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(54),
          child: SizedBox(
            height: 54,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              children: [
                _DifficultyChip(
                  label: 'All',
                  selected: _selectedDifficulty == null,
                  onSelected: () {
                    setState(() => _selectedDifficulty = null);
                    _resetScroll();
                  },
                ),
                const SizedBox(width: 8),
                for (final diff in KanjiDifficulty.values) ...[
                  _DifficultyChip(
                    label: diff.label,
                    selected: _selectedDifficulty == diff,
                    onSelected: () {
                      setState(() => _selectedDifficulty = diff);
                      _resetScroll();
                    },
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          _RadicalFilterBar(
            selectedRadical: _selectedRadical,
            sortedRadicals: _sortedRadicals,
            kanjiCount: filtered.length,
            onChanged: (value) {
              setState(() => _selectedRadical = value);
              _resetScroll();
            },
          ),
          _DailyQuizBanner(
            score: _todayQuizScore,
            onStart: _openDailyQuiz,
            onOpenKana: _openKanaChart,
          ),
          Expanded(
            child: filtered.isEmpty
                ? const Center(
                    child: Text(
                      'No matching kanji found.',
                      style: TextStyle(fontSize: 15, color: _mutedInk),
                    ),
                  )
                : ListView.separated(
                    controller: _scrollController,
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const Divider(
                      height: 1,
                      indent: 16,
                      endIndent: 16,
                      color: Color(0xFFEAECF0),
                    ),
                    itemBuilder: (context, index) {
                      final entry = filtered[index];
                      return KanjiCard(
                        key: ValueKey('kanji_card_${entry.kanji}'),
                        entry: entry,
                        showRomaji: _showRomaji,
                        kanaMode: _kanaMode,
                        isSpeakingKanji: _speakingKanji == entry.kanji,
                        isSpeakingSentence:
                            _speakingSentenceKanji == entry.kanji,
                        onTapKanji: () => _speakKanji(entry),
                        onTapSentence: () => _speakSentence(entry),
                        onSpeakReading: (kana) => _speakReading(entry, kana),
                        onTapRadical: (rad) {
                          setState(() {
                            _selectedRadical =
                                _selectedRadical == rad ? null : rad;
                          });
                          _resetScroll();
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _LearnTogglePill extends StatelessWidget {
  const _LearnTogglePill({
    super.key,
    required this.label,
    required this.tooltip,
    required this.active,
    required this.onTap,
  });

  final String label;
  final String tooltip;
  final bool active;
  final VoidCallback onTap;

  static const Color _indigo = Color(0xFF2B3A67);

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: active ? const Color(0xFFEEF1F8) : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: active ? _indigo : const Color(0xFFD0D5DD),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: active ? _indigo : const Color(0xFF667085),
            ),
          ),
        ),
      ),
    );
  }
}

class _DifficultyChip extends StatelessWidget {
  const _DifficultyChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  static const Color _indigo = Color(0xFF2B3A67);

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      onSelected: (_) => onSelected(),
      selectedColor: _indigo,
      backgroundColor: Colors.white,
      side: BorderSide(
        color: selected ? _indigo : const Color(0xFFD0D5DD),
      ),
      labelStyle: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: selected ? Colors.white : const Color(0xFF344054),
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
    );
  }
}

class _RadicalFilterBar extends StatelessWidget {
  const _RadicalFilterBar({
    required this.selectedRadical,
    required this.sortedRadicals,
    required this.kanjiCount,
    required this.onChanged,
  });

  final String? selectedRadical;
  final List<MapEntry<String, List<KanjiEntry>>> sortedRadicals;
  final int kanjiCount;
  final ValueChanged<String?> onChanged;

  static const Color _indigo = Color(0xFF2B3A67);
  static const Color _mutedInk = Color(0xFF667085);

  @override
  Widget build(BuildContext context) {
    final isFiltered = selectedRadical != null;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: const BoxDecoration(
        color: Color(0xFFFAFAFA),
        border: Border(
          bottom: BorderSide(color: Color(0xFFEAECF0)),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
            decoration: BoxDecoration(
              color: isFiltered ? const Color(0xFFEEF1F8) : Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isFiltered ? _indigo : const Color(0xFFD0D5DD),
              ),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String?>(
                key: const Key('radical_dropdown'),
                value: selectedRadical,
                isDense: true,
                icon: Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 18,
                  color: isFiltered ? _indigo : _mutedInk,
                ),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isFiltered ? _indigo : const Color(0xFF344054),
                ),
                items: [
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text('All radicals'),
                  ),
                  for (final entry in sortedRadicals)
                    DropdownMenuItem<String?>(
                      value: entry.key,
                      child: Text(
                        '${entry.key} · ${kRadicalInfoMap[entry.key]?.meaning ?? ''} (${entry.value.length})',
                      ),
                    ),
                ],
                onChanged: onChanged,
              ),
            ),
          ),
          const Spacer(),
          Text(
            '$kanjiCount kanji',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: _mutedInk,
            ),
          ),
        ],
      ),
    );
  }
}

class _DailyQuizBanner extends StatelessWidget {
  const _DailyQuizBanner({
    required this.score,
    required this.onStart,
    required this.onOpenKana,
  });

  final int? score;
  final VoidCallback onStart;
  final VoidCallback onOpenKana;

  static const Color _indigo = Color(0xFF2B3A67);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        color: Color(0xFFF6F7FB),
        border: Border(
          bottom: BorderSide(color: Color(0xFFEAECF0)),
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.quiz_outlined, size: 18, color: _indigo),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              score == null
                  ? 'Daily Quiz · 10 Kanji'
                  : 'Daily Quiz · Today: $score / 10',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1F2430),
              ),
            ),
          ),
          OutlinedButton(
            key: const Key('open_kana_chart_btn'),
            onPressed: onOpenKana,
            style: OutlinedButton.styleFrom(
              foregroundColor: _indigo,
              side: const BorderSide(color: Color(0xFFD0D7E6)),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              minimumSize: const Size(0, 30),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Text(
              'Kana',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 6),
          OutlinedButton(
            key: const Key('start_daily_quiz_btn'),
            onPressed: onStart,
            style: OutlinedButton.styleFrom(
              foregroundColor: _indigo,
              side: const BorderSide(color: Color(0xFFD0D7E6)),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              minimumSize: const Size(0, 30),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: Text(
              score == null ? 'Start' : 'Retry',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
