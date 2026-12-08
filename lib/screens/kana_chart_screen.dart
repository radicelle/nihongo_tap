import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:nihongo_tap/services/speech_service.dart';

typedef _KanaCell = ({String kana, String romaji});

/// Interactive Hiragana & Katakana chart with tap-to-hear TTS for beginners.
class KanaChartScreen extends StatefulWidget {
  const KanaChartScreen({
    super.key,
    required this.speechService,
    this.initialSlowSpeed = false,
  });

  final SpeechService speechService;
  final bool initialSlowSpeed;

  @override
  State<KanaChartScreen> createState() => _KanaChartScreenState();
}

class _KanaChartScreenState extends State<KanaChartScreen> {
  static const Color _indigo = Color(0xFF2B3A67);
  static const Color _accent = Color(0xFFC84B31);
  static const Color _primaryInk = Color(0xFF1F2430);
  static const Color _mutedInk = Color(0xFF667085);

  bool _isKatakana = false;
  bool _showRomaji = true;
  late bool _slowSpeed = widget.initialSlowSpeed;
  String? _speakingKana;
  Timer? _speakingTimer;

  static const List<List<_KanaCell?>> _hiraganaBasicRows = [
    [(kana: 'あ', romaji: 'a'), (kana: 'い', romaji: 'i'), (kana: 'う', romaji: 'u'), (kana: 'え', romaji: 'e'), (kana: 'お', romaji: 'o')],
    [(kana: 'か', romaji: 'ka'), (kana: 'き', romaji: 'ki'), (kana: 'く', romaji: 'ku'), (kana: 'け', romaji: 'ke'), (kana: 'こ', romaji: 'ko')],
    [(kana: 'さ', romaji: 'sa'), (kana: 'し', romaji: 'shi'), (kana: 'す', romaji: 'su'), (kana: 'せ', romaji: 'se'), (kana: 'そ', romaji: 'so')],
    [(kana: 'た', romaji: 'ta'), (kana: 'ち', romaji: 'chi'), (kana: 'つ', romaji: 'tsu'), (kana: 'て', romaji: 'te'), (kana: 'と', romaji: 'to')],
    [(kana: 'な', romaji: 'na'), (kana: 'に', romaji: 'ni'), (kana: 'ぬ', romaji: 'nu'), (kana: 'ね', romaji: 'ne'), (kana: 'の', romaji: 'no')],
    [(kana: 'は', romaji: 'ha'), (kana: 'ひ', romaji: 'hi'), (kana: 'ふ', romaji: 'fu'), (kana: 'へ', romaji: 'he'), (kana: 'ほ', romaji: 'ho')],
    [(kana: 'ま', romaji: 'ma'), (kana: 'み', romaji: 'mi'), (kana: 'む', romaji: 'mu'), (kana: 'め', romaji: 'me'), (kana: 'も', romaji: 'mo')],
    [(kana: 'や', romaji: 'ya'), null, (kana: 'ゆ', romaji: 'yu'), null, (kana: 'よ', romaji: 'yo')],
    [(kana: 'ら', romaji: 'ra'), (kana: 'り', romaji: 'ri'), (kana: 'る', romaji: 'ru'), (kana: 'れ', romaji: 're'), (kana: 'ろ', romaji: 'ro')],
    [(kana: 'わ', romaji: 'wa'), null, null, null, (kana: 'を', romaji: 'wo')],
    [(kana: 'ん', romaji: 'n'), null, null, null, null],
  ];

  static const List<List<_KanaCell?>> _hiraganaVoicedRows = [
    [(kana: 'が', romaji: 'ga'), (kana: 'ぎ', romaji: 'gi'), (kana: 'ぐ', romaji: 'gu'), (kana: 'げ', romaji: 'ge'), (kana: 'ご', romaji: 'go')],
    [(kana: 'ざ', romaji: 'za'), (kana: 'じ', romaji: 'ji'), (kana: 'ず', romaji: 'zu'), (kana: 'ぜ', romaji: 'ze'), (kana: 'ぞ', romaji: 'zo')],
    [(kana: 'だ', romaji: 'da'), (kana: 'ぢ', romaji: 'ji'), (kana: 'づ', romaji: 'zu'), (kana: 'で', romaji: 'de'), (kana: 'ど', romaji: 'do')],
    [(kana: 'ば', romaji: 'ba'), (kana: 'び', romaji: 'bi'), (kana: 'ぶ', romaji: 'bu'), (kana: 'べ', romaji: 'be'), (kana: 'ぼ', romaji: 'bo')],
    [(kana: 'ぱ', romaji: 'pa'), (kana: 'ぴ', romaji: 'pi'), (kana: 'ぷ', romaji: 'pu'), (kana: 'ぺ', romaji: 'pe'), (kana: 'ぽ', romaji: 'po')],
  ];

  static String _toKatakana(String hira) {
    final code = hira.runes.first;
    return String.fromCharCode(code + 0x60);
  }

  @override
  void dispose() {
    _speakingTimer?.cancel();
    super.dispose();
  }

  Future<void> _speak(String kana) async {
    _speakingTimer?.cancel();
    setState(() => _speakingKana = kana);
    _speakingTimer = Timer(const Duration(milliseconds: 700), () {
      if (mounted) {
        setState(() => _speakingKana = null);
      }
    });
    await widget.speechService.speak(kana, slow: _slowSpeed);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFAFAFA),
        surfaceTintColor: Colors.transparent,
        title: const Text(
          'Hiragana & Katakana',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: _primaryInk,
          ),
        ),
        actions: [
          _ChartTogglePill(
            label: 'Aa',
            tooltip: _showRomaji ? 'Hide romaji' : 'Show romaji',
            active: _showRomaji,
            onTap: () => setState(() => _showRomaji = !_showRomaji),
          ),
          const SizedBox(width: 6),
          _ChartTogglePill(
            label: _slowSpeed ? '0.7×' : '1×',
            tooltip: _slowSpeed ? 'Normal speed' : 'Slow pronunciation',
            active: _slowSpeed,
            onTap: () => setState(() => _slowSpeed = !_slowSpeed),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: const BoxDecoration(
              color: Color(0xFFFAFAFA),
              border: Border(bottom: BorderSide(color: Color(0xFFEAECF0))),
            ),
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text('Hiragana (あ)'),
                  selected: !_isKatakana,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _isKatakana = false),
                  selectedColor: _indigo,
                  backgroundColor: Colors.white,
                  side: BorderSide(
                    color: !_isKatakana ? _indigo : const Color(0xFFD0D5DD),
                  ),
                  labelStyle: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: !_isKatakana ? Colors.white : const Color(0xFF344054),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Katakana (ア)'),
                  selected: _isKatakana,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _isKatakana = true),
                  selectedColor: _indigo,
                  backgroundColor: Colors.white,
                  side: BorderSide(
                    color: _isKatakana ? _indigo : const Color(0xFFD0D5DD),
                  ),
                  labelStyle: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: _isKatakana ? Colors.white : const Color(0xFF344054),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text(
                  'Basic Kana (Gojūon) · Tap any character to hear',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: _mutedInk,
                  ),
                ),
                const SizedBox(height: 10),
                ..._buildRows(_hiraganaBasicRows),
                const SizedBox(height: 20),
                const Text(
                  'Voiced Kana (Dakuten & Handakuten)',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: _mutedInk,
                  ),
                ),
                const SizedBox(height: 10),
                ..._buildRows(_hiraganaVoicedRows),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildRows(List<List<_KanaCell?>> rows) {
    return [
      for (final row in rows)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              for (var i = 0; i < row.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: row[i] == null
                      ? const SizedBox(height: 58)
                      : _buildTile(row[i]!),
                ),
              ],
            ],
          ),
        ),
    ];
  }

  Widget _buildTile(_KanaCell cell) {
    final displayChar = _isKatakana ? _toKatakana(cell.kana) : cell.kana;
    final speaking = _speakingKana == displayChar;

    return InkWell(
      key: ValueKey('kana_tile_$displayChar'),
      borderRadius: BorderRadius.circular(12),
      onTap: () => _speak(displayChar),
      child: Container(
        height: 58,
        decoration: BoxDecoration(
          color: speaking ? const Color(0xFFFFF5F2) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: speaking ? _accent : const Color(0xFFE4E7EC),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              displayChar,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: speaking ? _accent : _primaryInk,
              ),
            ),
            if (_showRomaji)
              Text(
                cell.romaji,
                style: TextStyle(
                  fontSize: 11,
                  color: speaking ? _accent : _mutedInk,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ChartTogglePill extends StatelessWidget {
  const _ChartTogglePill({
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
