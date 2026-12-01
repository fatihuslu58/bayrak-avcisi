import 'package:flutter/material.dart';

import '../ortak/sahte_veri.dart';
import '../ortak/tema.dart';
import 'oyun.dart';
import 'soru_ekrani.dart';

/// 02 • Modül A • Oyun Kurulum
///
/// Oyuncu kıtayı, soru türünü ve soru sayısını seçer. "OYUNU BAŞLAT"a
/// basınca sorular üretilir ve soru ekranına geçilir.
class OyunKurulum extends StatefulWidget {
  const OyunKurulum({super.key});

  @override
  State<OyunKurulum> createState() => _OyunKurulumState();
}

// StatefulWidget: kullanıcı seçim yaptıkça ekran değişeceği için durum (state)
// tutan widget kullanılır. setState çağrılınca build yeniden çalışır.
class _OyunKurulumState extends State<OyunKurulum> {
  // Ekrandaki seçimler; başlangıç değerleri.
  String _kita = 'Tüm dünya';
  SoruTuru _tur = SoruTuru.bayrakUlke;
  int _soruSayisi = 10;

  /// Seçimlere göre soruları hazırlar ve oyunu başlatır.
  void _baslat() {
    // Soru üretme işi oyun.dart dosyasındaki fonksiyonda yapılır.
    final sorular = sorulariHazirla(_kita, _tur, _soruSayisi);
    // "Kendi sorularım" seçili ama hiç soru eklenmemişse uyarı gösterilir.
    if (sorular.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Önce Kendi Sorularım ekranından soru ekle.'),
        ),
      );
      return;
    }
    // pushReplacement: kurulum ekranı soru ekranıyla değiştirilir; oyun
    // bitince geri tuşu kuruluma değil ana menüye döner.
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => SoruEkrani(sorular: sorular)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return OyunSayfasi(
      baslik: 'OYUN KURULUM',
      altButon: OyunButonu(yazi: 'OYUNU BAŞLAT', onTap: _baslat),
      govde: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1) Kıta: açılır listeden seçilir.
          const BolumBasligi('Kıta seç'),
          AcilirSecim<String>(
            deger: _kita,
            secenekler: kitalar,
            yazi: (k) => k,
            degisti: (k) => setState(() => _kita = k),
          ),
          // 2) Soru türü: enum'daki her değer için bir seçim kutusu çizilir.
          const BolumBasligi('Soru türü'),
          for (final tur in SoruTuru.values)
            _SecimKutusu(
              yazi: tur.yazi,
              secili: tur == _tur,
              onTap: () => setState(() => _tur = tur),
            ),
          // 3) Soru sayısı: 5 ile 20 arasında. Sınıra gelince buton pasif olur
          // (onPressed: null).
          const BolumBasligi('Soru sayısı'),
          BeyazKutu(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.remove, color: Renkler.kahve),
                  onPressed: _soruSayisi > 5
                      ? () => setState(() => _soruSayisi--)
                      : null,
                ),
                SizedBox(
                  width: 48,
                  child: Text('$_soruSayisi', textAlign: TextAlign.center),
                ),
                IconButton(
                  icon: const Icon(Icons.add, color: Renkler.kahve),
                  onPressed: _soruSayisi < 20
                      ? () => setState(() => _soruSayisi++)
                      : null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Seçiliyse turuncu çerçeveli beyaz kutu.
class _SecimKutusu extends StatelessWidget {
  const _SecimKutusu({
    required this.yazi,
    required this.secili,
    required this.onTap,
  });

  final String yazi;
  final bool secili;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(
            color: secili ? Renkler.turuncu : Colors.white,
            width: 2,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: SizedBox(
            height: 50,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (secili)
                  const Icon(Icons.check, size: 18, color: Renkler.turuncu),
                if (secili) const SizedBox(width: 6),
                Text(
                  yazi,
                  style: const TextStyle(
                    color: Renkler.kahve,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
