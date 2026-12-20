import 'package:flatplan/src/storage/file_slug.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('asciiSlug', () {
    const slugs = {
      // English, as before.
      'October 2025 Budget!': 'october_2025_budget',
      '  --March--  ': 'march',
      // Russian and Ukrainian.
      'Декабрь 2026': 'dekabr_2026',
      'Щучий ёж, объём': 'shchuchiy_yozh_obyom',
      'Грудень 2026': 'gruden_2026',
      'Їжак, Євген, ґанок, січень': 'yizhak_yevgen_ganok_sichen',
      // Czech, Slovak, Polish.
      'Září': 'zari',
      'Příliš žluťoučký kůň': 'prilis_zlutoucky_kun',
      'Máj, ľad, vŕba, stĺp, kôň': 'maj_lad_vrba_stlp_kon',
      'Październik': 'pazdziernik',
      'Żółć, łąka, źrebię': 'zolc_laka_zrebie',
      // German and Italian.
      'März': 'marz',
      'Straße': 'strasse',
      'STRAẞE': 'strasse',
      'Perché, città': 'perche_citta',
      // Spanish, Portuguese, Turkish.
      'Año, março, coração': 'ano_marco_coracao',
      'Şubat, Ağustos, ılık, İstanbul': 'subat_agustos_ilik_istanbul',
      // Georgian.
      'დეკემბერი 2026': 'dekemberi_2026',
      'ჭაღი, ყვავი, ძმა, წყალი, ჯიხვი, ჟოლო':
          'chaghi_qvavi_dzma_tsqali_jikhvi_zholo',
      // Several scripts in one name.
      'Dovolená / Отпуск / შვებულება': 'dovolena_otpusk_shvebuleba',
      // No table for the script, or no letters at all.
      '12月': '12',
      'दिसंबर': '',
      '!!! --- ***': '',
      '': '',
    };
    for (final MapEntry(key: name, value: slug) in slugs.entries) {
      test('"$name" becomes "$slug"', () => expect(asciiSlug(name), slug));
    }

    test('a name in decomposed Unicode gets the slug of its composed form', () {
      expect(asciiSlug('Za\u0301r\u030Ci\u0301'), asciiSlug('Září'));
      expect(asciiSlug('маи\u0306'), 'may');
      expect(asciiSlug('маи\u0306'), asciiSlug('май'));
      expect(asciiSlug('е\u0308ж і\u0308жак'), asciiSlug('ёж їжак'));
    });

    test('an apostrophe inside a Cyrillic word does not split it', () {
      for (final apostrophe in ["'", '\u2019', '\u02BC']) {
        expect(
          asciiSlug('П$apostropheятниця, сім$apostropheя'),
          'pyatnitsya_simya',
        );
      }
      // Elsewhere it separates words, as it always did.
      expect(asciiSlug("Mom's birthday"), 'mom_s_birthday');
      expect(asciiSlug("'Відпустка' 2026"), 'vidpustka_2026');
    });

    test('Georgian capitals (Mtavruli) read as the small letters', () {
      expect(asciiSlug('ᲓᲔᲙᲔᲛᲑᲔᲠᲘ'), 'dekemberi');
    });

    test('every letter of the Russian, Ukrainian and Georgian alphabets has a '
        'Latin form', () {
      const alphabets =
          'абвгдеёжзийклмнопрстуфхцчшщыэюя'
          'ґєії'
          'აბგდევზთიკლმნოპჟრსტუფქღყშჩცძწჭხჯჰ';
      for (final rune in alphabets.runes) {
        final letter = String.fromCharCode(rune);
        expect(asciiSlug(letter), matches(r'^[a-z]+$'), reason: letter);
      }
    });

    test('every Latin letter with a diacritic folds to plain letters', () {
      // Latin-1's letters and the whole of Latin Extended-A.
      for (var rune = 0xC0; rune <= 0x17F; rune++) {
        if (rune == 0xD7 || rune == 0xF7) continue; // × and ÷
        final letter = String.fromCharCode(rune);
        expect(asciiSlug(letter), matches(r'^[a-z]+$'), reason: letter);
      }
    });
  });
}
