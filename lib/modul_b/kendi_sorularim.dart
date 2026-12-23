import 'package:flutter/material.dart';

import '../ortak/bayrak.dart';
import '../ortak/sahte_veri.dart';
import '../ortak/tema.dart';
import 'soru_ekle.dart';

/// 06 • Modül B • Kendi Sorularım
///
/// Kullanıcının eklediği soruları listeler. Kategoriye göre filtrelenir;
/// her soru düzenlenebilir veya silinebilir.
class KendiSorularim extends StatefulWidget {
  const KendiSorularim({super.key});

  @override
  State<KendiSorularim> createState() => _KendiSorularimState();
}

class _KendiSorularimState extends State<KendiSorularim> {
  // Filtre: 'Tümü', 'Bayrak' veya 'Başkent'.
  String _kategori = 'Tümü';

  /// Soru ekleme / düzenleme ekranını açar; dönünce listeyi yeniler.
  Future<void> _formAc([KendiSoru? soru]) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => SoruEkle(soru: soru)),
    );
    // Form ekranında liste değişmiş olabilir; ekranı yenile.
    setState(() {});
  }

  /// Onay penceresi açar; "Sil" seçilirse soruyu listeden çıkarır.
  /// showDialog, pencere kapanınca Navigator.pop ile verilen değeri döndürür.
  Future<void> _sil(KendiSoru soru) async {
    final onay = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Soru silinsin mi?'),
        content: Text(soru.metin),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Vazgeç'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
    if (onay == true) {
      setState(() => SahteVeri.kendiSorular.remove(soru));
      SahteVeri.kaydet(); // telefona yaz
    }
  }

  @override
  Widget build(BuildContext context) {
    // Seçili kategoriye uyan sorular (where = filtrele).
    final liste = SahteVeri.kendiSorular
        .where((s) => _kategori == 'Tümü' || s.kategori == _kategori)
        .toList();
    return OyunSayfasi(
      baslik: 'KENDİ SORULARIM',
      altButon: OyunButonu(yazi: '+ YENİ SORU', onTap: () => _formAc()),
      govde: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AcilirSecim<String>(
            deger: _kategori,
            secenekler: const ['Tümü', ...soruKategorileri],
            yazi: (k) => k,
            onEk: 'Kategori: ',
            degisti: (k) => setState(() => _kategori = k),
          ),
          const SizedBox(height: 16),
          // Hiç soru yoksa (ilk giriş) veya seçili kategoride soru yoksa.
          if (liste.isEmpty)
            BosDurum(
              ikon: Icons.quiz_outlined,
              baslik: SahteVeri.kendiSorular.isEmpty
                  ? 'Henüz soru eklemedin'
                  : 'Bu kategoride soru yok',
              aciklama:
                  'Aşağıdaki "+ YENİ SORU" butonuyla kendi bayrak ve başkent sorularını ekle; '
                  'sonra oyun kurulumunda "Kendi sorularım" ile oyna.',
            ),
          for (final soru in liste)
            BeyazKutu(
              child: Row(
                children: [
                  // Görsel seçildiyse sorunun başında küçük bayrağı görünür.
                  if (soru.gorselUlke != null &&
                      ulkeBul(soru.gorselUlke!) != null) ...[
                    Bayrak(ulkeBul(soru.gorselUlke!)!.bayrakYolu, genislik: 40),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: Text(
                      // Cevap da gösterilir ki aynı metinli sorular ayırt edilsin.
                      '${soru.metin}\nCevap: ${soru.secenekler[soru.dogruIndex]}',
                      textAlign: TextAlign.left,
                    ),
                  ),
                  TextButton(
                    onPressed: () => _formAc(soru),
                    child: const Text(
                      'Düzenle',
                      style: TextStyle(
                        color: Renkler.kahve,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => _sil(soru),
                    child: const Text(
                      'Sil',
                      style: TextStyle(
                        color: Color(0xFFD9412B),
                        fontWeight: FontWeight.w800,
                      ),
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
