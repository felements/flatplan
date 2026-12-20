/// [name] as a slug for a file name: lower-case ASCII letters and digits,
/// everything else turned into single `_` separators.
///
/// Latin letters lose their diacritics (`ř` → `r`, `ß` → `ss`); Russian,
/// Ukrainian and Georgian letters are spelled in Latin ones ("Декабрь 2026" →
/// `dekabr_2026`). The spelling is fixed per letter, not per language, because
/// a name does not say which language it is in: Ukrainian `г` and `и` read as
/// in Russian.
///
/// A script without a table here separates words like punctuation does, so a
/// name written only in one gives an empty slug.
String asciiSlug(String name) {
  final letters = _composeCyrillic(
    _smallGeorgian(name).toLowerCase(),
  ).replaceAll(_combiningMarks, '').replaceAll(_cyrillicApostrophe, '');
  return letters.runes
      .map(String.fromCharCode)
      .map((letter) => _latin[letter] ?? letter)
      .join()
      .replaceAll(RegExp('[^a-z0-9]+'), '_')
      .replaceAll(RegExp(r'^_+|_+$'), '');
}

/// The accents of a decomposed letter, such as the caron of `r` + U+030C.
final _combiningMarks = RegExp('[\u0300-\u036F]');

/// The Ukrainian apostrophe of "п'ятниця", in the three ways it is typed: a
/// sign inside a word, like the hard sign, not a break between two.
final _cyrillicApostrophe = RegExp(
  "(?<=[а-яёґєії])['\u2019\u02BC](?=[а-яёґєії])",
);

/// Puts together the Cyrillic letters whose mark makes another letter, so
/// dropping the marks does not turn a decomposed `й` into `и`.
String _composeCyrillic(String text) => text
    .replaceAll('и\u0306', 'й')
    .replaceAll('і\u0308', 'ї')
    .replaceAll('е\u0308', 'ё');

/// Georgian capitals (Mtavruli, typed with Caps Lock) as small letters;
/// `toLowerCase` leaves them alone.
String _smallGeorgian(String text) => text.replaceAllMapped(
  RegExp('[\u1C90-\u1CBF]'),
  (match) => String.fromCharCode(match[0]!.codeUnitAt(0) - 0x1C90 + 0x10D0),
);

final Map<String, String> _latin = {
  for (final MapEntry(key: latin, value: letters) in _spelledAs.entries)
    for (final rune in letters.runes) String.fromCharCode(rune): latin,
};

/// Latin spelling → the letters it stands for: Latin ones with a diacritic
/// (Latin-1, Latin Extended-A and the Romanian `ș` `ț`), Cyrillic, Georgian.
const _spelledAs = {
  'a':
      'àáâãäåāăą'
      'а'
      'ა',
  'ae': 'æ',
  'b':
      'б'
      'ბ',
  'c': 'çćĉċč',
  'ch':
      'ч'
      'ჩჭ',
  'd':
      'ďđð'
      'д'
      'დ',
  'dz': 'ძ',
  'e':
      'èéêëēĕėęě'
      'еэ'
      'ე',
  'f': 'ф',
  'g':
      'ĝğġģ'
      'гґ'
      'გ',
  'gh': 'ღ',
  'h':
      'ĥħ'
      'ჰ',
  'i':
      'ìíîïĩīĭįı'
      'иі'
      'ი',
  'ij': 'ĳ',
  'j':
      'ĵ'
      'ჯ',
  'k':
      'ķĸ'
      'к'
      'კქ',
  'kh':
      'х'
      'ხ',
  'l':
      'ĺļľŀł'
      'л'
      'ლ',
  'm':
      'м'
      'მ',
  'n':
      'ñńņňŉŋ'
      'н'
      'ნ',
  'o':
      'òóôõöøōŏő'
      'о'
      'ო',
  'oe': 'œ',
  'p':
      'п'
      'პფ',
  'q': 'ყ',
  'r':
      'ŕŗř'
      'р'
      'რ',
  's':
      'śŝşšșſ'
      'с'
      'ს',
  'sh':
      'ш'
      'შ',
  'shch': 'щ',
  'ss': 'ß',
  't':
      'ţťŧț'
      'т'
      'თტ',
  'th': 'þ',
  'ts':
      'ц'
      'ცწ',
  'u':
      'ùúûüũūŭůűų'
      'у'
      'უ',
  'v':
      'в'
      'ვ',
  'w': 'ŵ',
  'y':
      'ýÿŷ'
      'йы',
  'ya': 'я',
  'ye': 'є',
  'yi': 'ї',
  'yo': 'ё',
  'yu': 'ю',
  'z':
      'źżž'
      'з'
      'ზ',
  'zh':
      'ж'
      'ჟ',
  // The hard and soft signs have no sound of their own.
  '': 'ъь',
};
