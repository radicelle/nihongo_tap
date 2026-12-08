/// How kana readings and subtitles are rendered for beginners.
enum KanaDisplayMode {
  standard,
  hiragana,
  katakana;

  String get label => switch (this) {
        KanaDisplayMode.standard => 'あ/ア',
        KanaDisplayMode.hiragana => 'あ',
        KanaDisplayMode.katakana => 'ア',
      };

  String get tooltip => switch (this) {
        KanaDisplayMode.standard => 'Standard kana (switch to Hiragana)',
        KanaDisplayMode.hiragana => 'Hiragana subtitles (switch to Katakana)',
        KanaDisplayMode.katakana => 'Katakana subtitles (switch to Standard)',
      };

  KanaDisplayMode get next => switch (this) {
        KanaDisplayMode.standard => KanaDisplayMode.hiragana,
        KanaDisplayMode.hiragana => KanaDisplayMode.katakana,
        KanaDisplayMode.katakana => KanaDisplayMode.standard,
      };
}

/// Converts hiragana/katakana characters in [input] according to [mode].
String convertKanaScript(String input, KanaDisplayMode mode) {
  if (mode == KanaDisplayMode.standard || input.isEmpty) {
    return input;
  }

  final sb = StringBuffer();
  for (final r in input.runes) {
    if (mode == KanaDisplayMode.hiragana && r >= 0x30A1 && r <= 0x30F6) {
      sb.writeCharCode(r - 0x60);
    } else if (mode == KanaDisplayMode.katakana &&
        r >= 0x3041 &&
        r <= 0x3096) {
      sb.writeCharCode(r + 0x60);
    } else {
      sb.writeCharCode(r);
    }
  }
  return sb.toString();
}

/// Formats a KANJIDIC kun'yomi reading (e.g. `'た.べる'` -> `'た(べる)'`).
String formatKunReading(String raw) {
  final cleaned = raw.replaceAll('-', '').trim();
  final dotIdx = cleaned.indexOf('.');
  if (dotIdx <= 0 || dotIdx == cleaned.length - 1) {
    return cleaned.replaceAll('.', '');
  }
  final stem = cleaned.substring(0, dotIdx);
  final okurigana = cleaned.substring(dotIdx + 1);
  return '$stem($okurigana)';
}

/// Strips okurigana markers (`.`, `(`, `)`, `-`) so TTS speaks the reading naturally.
String speakableReading(String raw) {
  return raw.replaceAll(RegExp(r'[.\-()]'), '').trim();
}

const Map<String, String> _digraphs = {
  'きゃ': 'kya', 'きゅ': 'kyu', 'きょ': 'kyo',
  'しゃ': 'sha', 'しゅ': 'shu', 'しょ': 'sho',
  'ちゃ': 'cha', 'ちゅ': 'chu', 'ちょ': 'cho',
  'にゃ': 'nya', 'にゅ': 'nyu', 'にょ': 'nyo',
  'ひゃ': 'hya', 'ひゅ': 'hyu', 'ひょ': 'hyo',
  'みゃ': 'mya', 'みゅ': 'myu', 'みょ': 'myo',
  'りゃ': 'rya', 'りゅ': 'ryu', 'りょ': 'ryo',
  'ぎゃ': 'gya', 'ぎゅ': 'gyu', 'ぎょ': 'gyo',
  'じゃ': 'ja', 'じゅ': 'ju', 'じょ': 'jo',
  'びゃ': 'bya', 'びゅ': 'byu', 'びょ': 'byo',
  'ぴゃ': 'pya', 'ぴゅ': 'pyu', 'ぴょ': 'pyo',
  'ふぁ': 'fa', 'ふぃ': 'fi', 'ふぇ': 'fe', 'ふぉ': 'fo',
  'てぃ': 'ti', 'でぃ': 'di', 'うぃ': 'wi', 'うぇ': 'we', 'うぉ': 'wo',
  'ちぇ': 'che', 'しぇ': 'she', 'じぇ': 'je',
};

const Map<String, String> _monographs = {
  'あ': 'a', 'い': 'i', 'う': 'u', 'え': 'e', 'お': 'o',
  'か': 'ka', 'き': 'ki', 'く': 'ku', 'け': 'ke', 'こ': 'ko',
  'さ': 'sa', 'し': 'shi', 'す': 'su', 'せ': 'se', 'そ': 'so',
  'た': 'ta', 'ち': 'chi', 'つ': 'tsu', 'て': 'te', 'と': 'to',
  'な': 'na', 'に': 'ni', 'ぬ': 'nu', 'ね': 'ne', 'の': 'no',
  'は': 'ha', 'ひ': 'hi', 'ふ': 'fu', 'へ': 'he', 'ほ': 'ho',
  'ま': 'ma', 'み': 'mi', 'む': 'mu', 'め': 'me', 'も': 'mo',
  'や': 'ya', 'ゆ': 'yu', 'よ': 'yo',
  'ら': 'ra', 'り': 'ri', 'る': 'ru', 'れ': 're', 'ろ': 'ro',
  'わ': 'wa', 'を': 'o', 'ん': 'n',
  'が': 'ga', 'ぎ': 'gi', 'ぐ': 'gu', 'げ': 'ge', 'ご': 'go',
  'ざ': 'za', 'じ': 'ji', 'ず': 'zu', 'ぜ': 'ze', 'ぞ': 'zo',
  'だ': 'da', 'ぢ': 'ji', 'づ': 'zu', 'で': 'de', 'ど': 'do',
  'ば': 'ba', 'び': 'bi', 'ぶ': 'bu', 'べ': 'be', 'ぼ': 'bo',
  'ぱ': 'pa', 'ぴ': 'pi', 'ぷ': 'pu', 'ぺ': 'pe', 'ぽ': 'po',
  'ぁ': 'a', 'ぃ': 'i', 'ぅ': 'u', 'ぇ': 'e', 'ぉ': 'o',
  'ゃ': 'ya', 'ゅ': 'yu', 'ょ': 'yo', 'ゎ': 'wa',
};

/// Converts a hiragana or katakana reading into Hepburn romaji.
String kanaToRomaji(String input) {
  final hira = convertKanaScript(
    speakableReading(input),
    KanaDisplayMode.hiragana,
  );
  final sb = StringBuffer();
  var i = 0;
  var lastVowel = '';

  String? nextRomaji(int idx) {
    if (idx + 1 < hira.length) {
      final two = hira.substring(idx, idx + 2);
      if (_digraphs.containsKey(two)) return _digraphs[two];
    }
    if (idx < hira.length) {
      return _monographs[hira[idx]];
    }
    return null;
  }

  while (i < hira.length) {
    final ch = hira[i];

    if (ch == 'っ') {
      final next = nextRomaji(i + 1);
      if (next != null && next.isNotEmpty) {
        final first = next[0];
        if (!'aeiouy'.contains(first)) {
          sb.write(first == 'c' ? 't' : first);
        }
      }
      i++;
      continue;
    }

    if (ch == 'ー') {
      if (lastVowel.isNotEmpty) {
        sb.write(lastVowel);
      }
      i++;
      continue;
    }

    if (ch == 'ん') {
      final next = nextRomaji(i + 1);
      if (next != null && next.isNotEmpty && 'aeiouy'.contains(next[0])) {
        sb.write("n'");
      } else {
        sb.write('n');
      }
      lastVowel = '';
      i++;
      continue;
    }

    if (i + 1 < hira.length) {
      final two = hira.substring(i, i + 2);
      final di = _digraphs[two];
      if (di != null) {
        sb.write(di);
        lastVowel = di[di.length - 1];
        i += 2;
        continue;
      }
    }

    final mono = _monographs[ch];
    if (mono != null) {
      sb.write(mono);
      lastVowel = mono[mono.length - 1];
      i++;
      continue;
    }

    sb.write(ch);
    lastVowel = '';
    i++;
  }

  return sb.toString().trim();
}
