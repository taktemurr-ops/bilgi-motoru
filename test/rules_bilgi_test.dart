import 'package:flutter_test/flutter_test.dart';
import 'package:bilgi_motoru/src/data/countries.dart';
import 'package:bilgi_motoru/src/data/events.dart';
import 'package:bilgi_motoru/src/data/extra.dart';
import 'package:bilgi_motoru/src/data/spaceart.dart';
import 'package:bilgi_motoru/src/data/sport.dart';
import 'package:bilgi_motoru/src/quiz.dart';

/// QA (28.11): bilgi içeriğinin doğruluğu ve çevirisi. Bilinen doğru
/// cevaplarla karşılaştırılır; kırılırsa CI kırmızı olur.
void main() {
  int ci(String iso) => kCountries.indexWhere((c) => c.iso == iso);

  test('her başkentin 33 dilde kendi adı var (Latin harfle geri düşme yok)', () {
    for (var i = 0; i < kCapitals.length; i++) {
      expect(kCapitals[i].length, 33, reason: kCountries[i].iso);
      for (var l = 0; l < 33; l++) {
        expect(kCapitals[i][l], isNotNull, reason: '${kCountries[i].iso} dil $l');
      }
    }
    // Latin olmayan yazılarda başkent adı Latin harf içermez.
    final latin = RegExp('[A-Za-z]');
    for (final lang in const ['ar', 'fa', 'he', 'ur', 'ru', 'uk', 'el', 'ja', 'ko', 'zh', 'hi', 'bn', 'th']) {
      for (var i = 0; i < kCapitals.length; i++) {
        final s = capitalLocal(i, lang)!;
        // "D.C." gibi kısaltmalar dışında Latin harf olmamalı.
        expect(latin.hasMatch(s.replaceAll('D.C.', '')), isFalse, reason: '$lang ${kCountries[i].iso} $s');
      }
    }
  });

  test('bilinen başkentler', () {
    expect(capitalLocal(ci('TR'), 'tr'), 'Ankara');
    expect(capitalLocal(ci('TR'), 'ar'), 'أنقرة');
    expect(capitalLocal(ci('TR'), 'ja'), 'アンカラ');
    expect(capitalLocal(ci('TR'), 'ru'), 'Анкара');
    expect(capitalLocal(ci('AU'), 'en'), 'Canberra');
    expect(capitalLocal(ci('UA'), 'uk'), 'Київ');
    expect(capitalLocal(ci('CA'), 'zh'), '渥太华');
    expect(capitalLocal(ci('BR'), 'en'), 'Brasília');
    expect(capitalLocal(ci('JP'), 'en'), 'Tokyo');
    expect(capitalLocal(ci('EG'), 'ar'), 'القاهرة');
    expect(capitalLocal(ci('KZ'), 'en'), 'Astana');
    expect(capitalLocal(ci('NG'), 'en'), 'Abuja');
  });

  test('tarihî olay yılları', () {
    int y(String en) => kEvents.firstWhere((e) => e.en == en).year;
    expect(y('Battle of Manzikert'), 1071);
    expect(y('Conquest of Constantinople (Istanbul)'), 1453);
    expect(y('Proclamation of the Republic of Türkiye'), 1923);
    expect(y('Sinking of the Titanic'), 1912);
    expect(y('First crewed Moon landing'), 1969);
    expect(y('Fall of the Berlin Wall'), 1989);
    expect(y('Suez Canal opens'), 1869);
    expect(y('Bosphorus Bridge opens'), 1973);
    expect(y('First modern Olympic Games (Athens)'), 1896);
    expect(y('James Webb Space Telescope is launched'), 2021);
    // Sıralama: dosya yıl sırasında.
    for (var i = 1; i < kEvents.length; i++) {
      expect(kEvents[i].year >= kEvents[i - 1].year, isTrue);
    }
  });

  test('spor: ev sahipleri, kural sayıları', () {
    expect(kSummerGames.firstWhere((g) => g.$1 == 2024).$2, 'FR');
    expect(kSummerGames.firstWhere((g) => g.$1 == 1964).$2, 'JP');
    expect(kWinterGames.firstWhere((g) => g.$1 == 2026).$2, 'IT');
    expect(kWinterGames.firstWhere((g) => g.$1 == 1994).$2, 'NO');
    expect(kCups.firstWhere((c) => c.$1 == 2022).$3, 'AR');
    expect(kCups.firstWhere((c) => c.$1 == 2010).$3, 'ES');
    double rule(String k, int s) => kSportRules.firstWhere((r) => r.$1 == k && r.$2 == s).$3;
    expect(rule('spPlayers', 0), 11); // futbol
    expect(rule('spPlayers', 1), 5); // basketbol
    expect(rule('spPlayers', 2), 6); // voleybol
    expect(rule('spPoints', 5), 11); // masa tenisi
    expect(rule('spPoints', 2), 25); // voleybol seti
    for (final r in kSportRules) {
      expect(r.$6.contains(r.$3), isFalse, reason: 'yanlış seçenekte doğru cevap: ${r.$1}');
    }
  });

  test('uzay ve sayısal sorular', () {
    // Gezegen sırası: 0 Merkür … 7 Neptün.
    expect(kSpcFactAns[0], [5]); // en çok uydu: Satürn
    expect(kSpcFactAns[1], [1]); // en sıcak: Venüs
    expect(kSpcFactAns[16], [0, 1]); // uydusuz: Merkür ve Venüs
    for (final o in kSpcNumOpts) {
      expect(o.toSet().length, o.length);
    }
    double nf(String en) => kNumFacts.firstWhere((f) => f.en == en).value;
    expect(nf('How many provinces does Türkiye have?'), 81);
    expect(nf('How many keys does a standard piano have?'), 88);
    expect(nf('How many constellations are officially recognised?'), 88);
    expect(kMountains.first.en, 'Mount Everest');
    for (var i = 1; i < kMountains.length; i++) {
      expect(kMountains[i].m < kMountains[i - 1].m, isTrue);
    }
  });
}
