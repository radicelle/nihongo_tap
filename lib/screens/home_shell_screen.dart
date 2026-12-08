import 'package:material_ui/material_ui.dart';
import 'package:nihongo_tap/models/kanji_entry.dart';
import 'package:nihongo_tap/models/word_entry.dart';
import 'package:nihongo_tap/data/kanji_data.dart';
import 'package:nihongo_tap/data/vocabulary_data.dart';
import 'package:nihongo_tap/screens/kanji_learn_screen.dart';
import 'package:nihongo_tap/screens/word_list_screen.dart';
import 'package:nihongo_tap/services/speech_service.dart';
import 'package:nihongo_tap/services/update_service.dart';

/// Top-level two-tab shell switching between Words and Learn Kanji.
class HomeShellScreen extends StatefulWidget {
  const HomeShellScreen({
    super.key,
    required this.speechService,
    this.updateService,
    this.vocabulary = kVocabularyList,
    this.kanjiList = kKanjiList,
  });

  final SpeechService speechService;
  final UpdateService? updateService;
  final List<WordEntry> vocabulary;
  final List<KanjiEntry> kanjiList;

  @override
  State<HomeShellScreen> createState() => _HomeShellScreenState();
}

class _HomeShellScreenState extends State<HomeShellScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          WordListScreen(
            speechService: widget.speechService,
            updateService: widget.updateService,
            vocabulary: widget.vocabulary,
          ),
          KanjiLearnScreen(
            speechService: widget.speechService,
            kanjiList: widget.kanjiList,
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        indicatorColor: const Color(0xFFEEF1F8),
        height: 64,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book, color: Color(0xFF2B3A67)),
            label: 'Words',
          ),
          NavigationDestination(
            icon: Icon(Icons.translate_outlined),
            selectedIcon: Icon(Icons.translate, color: Color(0xFF2B3A67)),
            label: 'Learn',
          ),
        ],
      ),
    );
  }
}
