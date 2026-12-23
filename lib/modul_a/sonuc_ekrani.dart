import 'package:flutter/material.dart';

import '../modul_a/oyun_kurulum.dart';
import '../ortak/sahte_veri.dart';
import '../ortak/tema.dart';
import 'oyun.dart';

/// 04 • Modül A • Sonuç Ekranı
///
/// Soru ekranından gelen cevap kayıtlarıyla puanı hesaplar; yıldızları,
/// toplam puanı, bonusları ve her sorunun doğru/yanlış dökümünü gösterir.
class SonucEkrani extends StatefulWidget {
  const SonucEkrani({super.key, required this.kayitlar});

  final List<CevapKaydi> kayitlar;

  @override
  State<SonucEkrani> createState() => _SonucEkraniState();
}

class _SonucEkraniState extends State<SonucEkrani> {
  // Puan hesabı oyun.dart'taki PuanSonucu sınıfında yapılır.
  // widget.kayitlar: bu ekran açılırken soru ekranından gönderilen liste.
  late final PuanSonucu _sonuc = PuanSonucu(widget.kayitlar);

  @override
  // initState: ekran ilk açıldığında bir kez çalışır. Skor burada eklenir
  // ki ekran her yenilendiğinde tekrar eklenmesin.
  void initState() {
    super.initState();
    // Oyun bitince skor tablosuna eklenir.
    SahteVeri.skorlar.add(
      Skor(SahteVeri.oyuncuAdi, _sonuc.toplam, DateTime.now()),
    );
    SahteVeri.kaydet(); // telefona yaz
  }

  @override
  Widget build(BuildContext context) {
    final s = _sonuc;
    return OyunSayfasi(
      baslik: 'OYUN TAMAMLANDI',
      altButon: Column(
        children: [
          OyunButonu(
            yazi: 'TEKRAR OYNA',
            onTap: () => Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const OyunKurulum()),
            ),
          ),
          const SizedBox(height: 14),
          OyunButonu(yazi: 'ANA MENÜ', onTap: () => Navigator.pop(context)),
        ],
      ),
      govde: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < 3; i++)
                Icon(
                  i < s.yildiz
                      ? Icons.star_rounded
                      : Icons.star_outline_rounded,
                  color: Renkler.yildiz,
                  size: 56,
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${s.toplam} PUAN',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Renkler.kahve,
              fontSize: 40,
              fontWeight: FontWeight.w900,
            ),
          ),
          Text(
            '${s.dogru} doğru  •  ${s.yanlis} yanlış',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Renkler.kahve,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Süre bonusu +${s.sureBonusu}  •  Seri +${s.seriBonusu}',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Renkler.kahve,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const BolumBasligi('CEVAP DÖKÜMÜ'),
          // Her soru için bir satır: doğruysa ✓, yanlışsa ✗.
          for (final k in widget.kayitlar)
            BeyazKutu(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    k.dogruMu ? Icons.check : Icons.close,
                    size: 18,
                    color: Renkler.kahve,
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      // Yanlışsa verilen cevap ve doğrusu birlikte yazılır.
                      k.dogruMu
                          ? '${k.dogruCevap} — Doğru'
                          : '${k.verilenCevap ?? 'Süre doldu'} — Yanlış (doğrusu: ${k.dogruCevap})',
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
