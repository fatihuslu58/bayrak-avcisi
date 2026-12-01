import 'dart:math';

import '../ortak/sahte_veri.dart';

// ---------------------------------------------------------------------------
// MODÜL A – OYUN MANTIĞI
// Ekranlardan bağımsız kısım: soruların üretilmesi ve puanın hesaplanması.
// Ekranlar (kurulum, soru, sonuç) bu dosyadaki fonksiyonları kullanır.
// ---------------------------------------------------------------------------

/// Oyun kurulumunda seçilebilen soru türleri.
enum SoruTuru {
  bayrakUlke('Bayrak → Ülke'),
  ulkeBaskent('Ülke → Başkent'),
  kendiSorular('Kendi sorularım');

  const SoruTuru(this.yazi);

  /// Ekranda görünen adı.
  final String yazi;
}

/// Ekranda gösterilen tek bir soru.
class Soru {
  const Soru({
    required this.metin,
    required this.secenekler,
    required this.dogruCevap,
    this.bayrakYolu,
    this.ulkeAdi,
  });

  final String metin;

  /// Dört şık, karışık sırada.
  final List<String> secenekler;
  final String dogruCevap;

  /// Soruda gösterilecek bayrak resmi (yoksa bayrak gösterilmez).
  final String? bayrakYolu;

  /// Başkent sorusunda bayrağın altında yazan ülke adı.
  final String? ulkeAdi;
}

/// Sonuç ekranındaki "cevap dökümü" için her sorunun kaydı.
class CevapKaydi {
  const CevapKaydi({
    required this.dogruCevap,
    required this.verilenCevap,
    required this.kalanSure,
  });

  final String dogruCevap;

  /// Süre dolduysa null.
  final String? verilenCevap;

  /// Cevap verildiğinde kalan saniye (süre bonusu için).
  final int kalanSure;

  bool get dogruMu => verilenCevap == dogruCevap;
}

/// Her soru için verilen süre (saniye).
const soruSuresi = 20;

/// Seçilen kıta ve türe göre [adet] tane soru üretir.
List<Soru> sorulariHazirla(String kita, SoruTuru tur, int adet) {
  final rastgele = Random();

  // 1) Kendi soruları: kullanıcının eklediği sorular karıştırılıp kullanılır.
  if (tur == SoruTuru.kendiSorular) {
    final liste = [
      for (final k in SahteVeri.kendiSorular)
        Soru(
          metin: k.metin,
          secenekler: [...k.secenekler]..shuffle(rastgele),
          dogruCevap: k.secenekler[k.dogruIndex],
          bayrakYolu: k.gorselUlke == null
              ? null
              : ulkeBul(k.gorselUlke!)?.bayrakYolu,
        ),
    ]..shuffle(rastgele);
    return liste.take(adet).toList();
  }

  // 2) Bayrak ve başkent soruları: seçilen kıtadaki ülkeler karıştırılır.
  final havuz =
      ulkeler.where((u) => kita == 'Tüm dünya' || u.kita == kita).toList()
        ..shuffle(rastgele);

  // Sorunun cevabı: bayrak sorusunda ülke adı, başkent sorusunda başkent.
  String cevap(Ulke u) => tur == SoruTuru.bayrakUlke ? u.ad : u.baskent;

  final sorular = <Soru>[];
  for (var i = 0; i < adet; i++) {
    // Kıtada sorulacak sayıdan az ülke varsa ülkeler tekrar eder.
    final ulke = havuz[i % havuz.length];

    // Yanlış şıklar mümkünse aynı kıtadan seçilir (soru daha zor olsun);
    // kıtada yeterli ülke yoksa bütün dünyadan seçilir.
    var adaylar = ulkeler
        .where((u) => u != ulke && u.kita == ulke.kita)
        .toList();
    if (adaylar.length < 3) adaylar = ulkeler.where((u) => u != ulke).toList();
    adaylar.shuffle(rastgele);

    final secenekler = [cevap(ulke), ...adaylar.take(3).map(cevap)]
      ..shuffle(rastgele);

    sorular.add(
      Soru(
        metin: tur == SoruTuru.bayrakUlke
            ? 'Bu bayrak hangi ülkeye ait?'
            : 'Bu ülkenin başkenti neresi?',
        secenekler: secenekler,
        dogruCevap: cevap(ulke),
        bayrakYolu: ulke.bayrakYolu,
        ulkeAdi: tur == SoruTuru.ulkeBaskent ? ulke.ad : null,
      ),
    );
  }
  return sorular;
}

/// Oyun sonundaki puanı hesaplar.
///
/// Kurallar:
/// * Her doğru cevap 10 puan.
/// * 15 saniyeden fazla süre kalmışken verilen doğru cevaba +5 süre bonusu.
/// * Üst üste her 3 doğru cevaba +10 seri bonusu.
class PuanSonucu {
  PuanSonucu(List<CevapKaydi> kayitlar) {
    var seri = 0; // art arda kaç doğru yapıldı
    for (final k in kayitlar) {
      if (k.dogruMu) {
        dogru++;
        if (k.kalanSure > 15) sureBonusu += 5;
        seri++;
        if (seri % 3 == 0) seriBonusu += 10;
      } else {
        yanlis++;
        seri = 0; // yanlış cevap seriyi bozar
      }
    }
  }

  int dogru = 0;
  int yanlis = 0;
  int sureBonusu = 0;
  int seriBonusu = 0;

  int get toplam => dogru * 10 + sureBonusu + seriBonusu;

  /// 3 yıldız: %80 ve üstü, 2 yıldız: %50 ve üstü, 1 yıldız: en az bir doğru.
  int get yildiz {
    final oran = dogru + yanlis == 0 ? 0 : dogru / (dogru + yanlis);
    if (oran >= 0.8) return 3;
    if (oran >= 0.5) return 2;
    return dogru > 0 ? 1 : 0;
  }
}
