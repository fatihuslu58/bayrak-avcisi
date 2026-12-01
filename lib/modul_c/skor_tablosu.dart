import 'package:flutter/material.dart';

import '../ortak/sahte_veri.dart';
import '../ortak/tema.dart';

/// 07 • Modül C • Skor Tablosu
///
/// Üstte bütün oyunculardan en yüksek 3 skor, altta seçilen oyuncunun
/// oyun geçmişi gösterilir. Skorlar sonuç ekranında listeye eklenir.
class SkorTablosu extends StatefulWidget {
  const SkorTablosu({super.key});

  @override
  State<SkorTablosu> createState() => _SkorTablosuState();
}

class _SkorTablosuState extends State<SkorTablosu> {
  // Geçmişi gösterilen oyuncu; başlangıçta giriş yapan oyuncu.
  String _oyuncu = SahteVeri.oyuncuAdi;

  @override
  Widget build(BuildContext context) {
    // Skorların kopyası alınıp puana göre büyükten küçüğe sıralanır
    // (asıl liste bozulmasın diye kopya: [...liste]).
    final enYuksek = [...SahteVeri.skorlar]
      ..sort((a, b) => b.puan.compareTo(a.puan));
    // Set kullanıldığı için her oyuncu adı listede bir kez geçer.
    final oyuncular = {for (final s in SahteVeri.skorlar) s.oyuncu}.toList();
    if (!oyuncular.contains(_oyuncu)) oyuncular.insert(0, _oyuncu);
    // Seçili oyuncunun oyunları, en yeniden eskiye.
    final gecmis = SahteVeri.skorlar.where((s) => s.oyuncu == _oyuncu).toList()
      ..sort((a, b) => b.tarih.compareTo(a.tarih));

    return OyunSayfasi(
      baslik: 'SKOR TABLOSU',
      altButon: OyunButonu(
        yazi: 'ANA MENÜ',
        onTap: () => Navigator.pop(context),
      ),
      // Hiç oyun oynanmadıysa (ilk giriş) tablo yerine bilgi gösterilir.
      govde: SahteVeri.skorlar.isEmpty
          ? const BosDurum(
              ikon: Icons.emoji_events_outlined,
              baslik: 'Henüz skor yok',
              aciklama: 'İlk oyununu oyna; puanın burada listelensin.',
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const BolumBasligi('EN YÜKSEK SKORLAR'),
                for (var i = 0; i < enYuksek.length && i < 3; i++)
                  BeyazKutu(
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${i + 1}. ${enYuksek[i].oyuncu}',
                            textAlign: TextAlign.right,
                          ),
                        ),
                        const SizedBox(width: 40),
                        Expanded(
                          child: Text(
                            '${enYuksek[i].puan}',
                            textAlign: TextAlign.left,
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 16),
                const BolumBasligi('OYUNCU GEÇMİŞİ'),
                AcilirSecim<String>(
                  deger: _oyuncu,
                  secenekler: oyuncular,
                  yazi: (o) => o,
                  onEk: 'Oyuncu: ',
                  degisti: (o) => setState(() => _oyuncu = o),
                ),
                if (gecmis.isEmpty)
                  const Text(
                    'Bu oyuncunun henüz oyunu yok.',
                    textAlign: TextAlign.center,
                  ),
                for (final s in gecmis)
                  BeyazKutu(
                    child: Text('${tarihYazisi(s.tarih)}  •  ${s.puan} puan'),
                  ),
              ],
            ),
    );
  }
}
