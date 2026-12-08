import 'package:material_ui/material_ui.dart';
import 'package:nihongo_tap/data/radical_data.dart';
import 'package:nihongo_tap/models/kanji_entry.dart';
import 'package:nihongo_tap/utils/kana_converter.dart';

/// Light, airy card displaying a Kanji, standalone/compound readings, radicals, and sentence with TTS.
class KanjiCard extends StatelessWidget {
  const KanjiCard({
    super.key,
    required this.entry,
    required this.showRomaji,
    required this.isSpeakingKanji,
    required this.isSpeakingSentence,
    required this.onTapKanji,
    required this.onTapSentence,
    this.kanaMode = KanaDisplayMode.standard,
    this.onSpeakReading,
    this.onTapRadical,
  });

  final KanjiEntry entry;
  final bool showRomaji;
  final bool isSpeakingKanji;
  final bool isSpeakingSentence;
  final VoidCallback onTapKanji;
  final VoidCallback onTapSentence;
  final KanaDisplayMode kanaMode;
  final ValueChanged<String>? onSpeakReading;
  final ValueChanged<String>? onTapRadical;

  static const Color _indigo = Color(0xFF2B3A67);
  static const Color _accent = Color(0xFFC84B31);
  static const Color _primaryInk = Color(0xFF1F2430);
  static const Color _mutedInk = Color(0xFF667085);

  @override
  Widget build(BuildContext context) {
    final kanjiSubtitle = convertKanaScript(entry.readingKana, kanaMode);
    final kunList = entry.kunReadings.take(2).toList();
    final onList = entry.onReadings.take(2).toList();
    final hasKunOrOn = kunList.isNotEmpty || onList.isNotEmpty;
    final sentenceKana = convertKanaScript(entry.sentence.kana, kanaMode);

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
                  width: 68,
                  padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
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
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        entry.kanji,
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w700,
                          height: 1.15,
                          color: isSpeakingKanji ? _accent : _primaryInk,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(
                            child: Text(
                              kanjiSubtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w500,
                                color: isSpeakingKanji ? _accent : _mutedInk,
                              ),
                            ),
                          ),
                          const SizedBox(width: 2),
                          Icon(
                            isSpeakingKanji
                                ? Icons.volume_up_rounded
                                : Icons.volume_up_outlined,
                            size: 11,
                            color: isSpeakingKanji ? _accent : _mutedInk,
                          ),
                        ],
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
                    const SizedBox(height: 6),
                    if (hasKunOrOn)
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (var i = 0; i < kunList.length; i++)
                            _ReadingPill(
                              key: i == 0
                                  ? ValueKey('kanji_kun_${entry.kanji}')
                                  : null,
                              badge: '訓',
                              reading: convertKanaScript(
                                formatKunReading(kunList[i]),
                                kanaMode,
                              ),
                              romaji: showRomaji
                                  ? kanaToRomaji(kunList[i])
                                  : null,
                              isCompound: false,
                              onTap: () => (onSpeakReading ?? (_) => onTapKanji())(
                                speakableReading(kunList[i]),
                              ),
                            ),
                          for (var i = 0; i < onList.length; i++)
                            _ReadingPill(
                              key: i == 0
                                  ? ValueKey('kanji_on_${entry.kanji}')
                                  : null,
                              badge: '音',
                              reading: convertKanaScript(
                                onList[i],
                                kanaMode == KanaDisplayMode.standard
                                    ? KanaDisplayMode.katakana
                                    : kanaMode,
                              ),
                              romaji: showRomaji
                                  ? kanaToRomaji(onList[i])
                                  : null,
                              isCompound: true,
                              onTap: () => (onSpeakReading ?? (_) => onTapKanji())(
                                speakableReading(onList[i]),
                              ),
                            ),
                        ],
                      )
                    else
                      Text(
                        showRomaji
                            ? '$kanjiSubtitle · ${entry.readingRomaji}'
                            : kanjiSubtitle,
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
                          sentenceKana,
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

class _ReadingPill extends StatelessWidget {
  const _ReadingPill({
    super.key,
    required this.badge,
    required this.reading,
    required this.isCompound,
    required this.onTap,
    this.romaji,
  });

  final String badge;
  final String reading;
  final String? romaji;
  final bool isCompound;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final badgeColor =
        isCompound ? const Color(0xFFC84B31) : const Color(0xFF2B3A67);
    final bgColor =
        isCompound ? const Color(0xFFFFF5F2) : const Color(0xFFF3F5FA);
    final borderColor =
        isCompound ? const Color(0xFFF5D0C7) : const Color(0xFFD8DFEE);

    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              badge,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: badgeColor,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              romaji == null || romaji!.isEmpty
                  ? reading
                  : '$reading · $romaji',
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1F2430),
              ),
            ),
          ],
        ),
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
