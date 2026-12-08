import 'package:material_ui/material_ui.dart';
import 'package:nihongo_tap/data/radical_data.dart';
import 'package:nihongo_tap/models/kanji_entry.dart';

/// Light, airy card displaying a Kanji, its radicals, reading, and example sentence with TTS.
class KanjiCard extends StatelessWidget {
  const KanjiCard({
    super.key,
    required this.entry,
    required this.showRomaji,
    required this.isSpeakingKanji,
    required this.isSpeakingSentence,
    required this.onTapKanji,
    required this.onTapSentence,
    this.onTapRadical,
  });

  final KanjiEntry entry;
  final bool showRomaji;
  final bool isSpeakingKanji;
  final bool isSpeakingSentence;
  final VoidCallback onTapKanji;
  final VoidCallback onTapSentence;
  final ValueChanged<String>? onTapRadical;

  static const Color _indigo = Color(0xFF2B3A67);
  static const Color _accent = Color(0xFFC84B31);
  static const Color _primaryInk = Color(0xFF1F2430);
  static const Color _mutedInk = Color(0xFF667085);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                key: ValueKey('kanji_tts_${entry.kanji}'),
                borderRadius: BorderRadius.circular(14),
                onTap: onTapKanji,
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: isSpeakingKanji
                        ? const Color(0xFFFFF5F2)
                        : const Color(0xFFF6F7FA),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isSpeakingKanji
                          ? _accent
                          : const Color(0xFFE4E7EC),
                    ),
                  ),
                  child: Stack(
                    children: [
                      Center(
                        child: Text(
                          entry.kanji,
                          style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w700,
                            color: isSpeakingKanji ? _accent : _primaryInk,
                          ),
                        ),
                      ),
                      Positioned(
                        right: 4,
                        bottom: 4,
                        child: Icon(
                          isSpeakingKanji
                              ? Icons.volume_up_rounded
                              : Icons.volume_up_outlined,
                          size: 13,
                          color: isSpeakingKanji ? _accent : _mutedInk,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            entry.meaning,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: _primaryInk,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEEF1F8),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            entry.difficulty.shortLabel,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: _indigo,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      showRomaji
                          ? '${entry.readingKana} · ${entry.readingRomaji}'
                          : entry.readingKana,
                      style: const TextStyle(
                        fontSize: 13,
                        color: _mutedInk,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final rad in entry.radicals)
                          _RadicalChip(
                            symbol: rad,
                            meaning: kRadicalInfoMap[rad]?.meaning,
                            onTap: onTapRadical == null
                                ? null
                                : () => onTapRadical!(rad),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          InkWell(
            key: ValueKey('kanji_sentence_tts_${entry.kanji}'),
            borderRadius: BorderRadius.circular(10),
            onTap: onTapSentence,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: isSpeakingSentence
                    ? const Color(0xFFFFF5F2)
                    : const Color(0xFFF8F9FC),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isSpeakingSentence
                      ? _accent
                      : const Color(0xFFEAECF0),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Icon(
                      isSpeakingSentence
                          ? Icons.volume_up_rounded
                          : Icons.volume_up_outlined,
                      size: 18,
                      color: isSpeakingSentence ? _accent : _mutedInk,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _HighlightedSentenceText(
                          sentence: entry.sentence.japanese,
                          targetKanji: entry.kanji,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          entry.sentence.kana,
                          style: const TextStyle(
                            fontSize: 12,
                            color: _mutedInk,
                          ),
                        ),
                        if (showRomaji) ...[
                          const SizedBox(height: 2),
                          Text(
                            entry.sentence.romaji,
                            style: const TextStyle(
                              fontSize: 12,
                              color: _mutedInk,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                        const SizedBox(height: 3),
                        Text(
                          entry.sentence.english,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF344054),
                          ),
                        ),
                      ],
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
}

class _RadicalChip extends StatelessWidget {
  const _RadicalChip({
    required this.symbol,
    this.meaning,
    this.onTap,
  });

  final String symbol;
  final String? meaning;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final label = meaning == null ? symbol : '$symbol $meaning';
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: const Color(0xFFFAFAFA),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFE4E7EC)),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w500,
            color: Color(0xFF475467),
          ),
        ),
      ),
    );
  }
}

class _HighlightedSentenceText extends StatelessWidget {
  const _HighlightedSentenceText({
    required this.sentence,
    required this.targetKanji,
  });

  final String sentence;
  final String targetKanji;

  @override
  Widget build(BuildContext context) {
    final index = sentence.indexOf(targetKanji);
    if (index < 0) {
      return Text(
        sentence,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: Color(0xFF1F2430),
        ),
      );
    }

    final before = sentence.substring(0, index);
    final after = sentence.substring(index + targetKanji.length);

    return Text.rich(
      TextSpan(
        style: const TextStyle(
          fontSize: 15,
          color: Color(0xFF1F2430),
          height: 1.35,
        ),
        children: [
          if (before.isNotEmpty) TextSpan(text: before),
          TextSpan(
            text: targetKanji,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              color: Color(0xFF2B3A67),
            ),
          ),
          if (after.isNotEmpty) TextSpan(text: after),
        ],
      ),
    );
  }
}
