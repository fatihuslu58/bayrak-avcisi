import 'package:flutter/material.dart';

import '../ortak/bayrak.dart';
import '../ortak/sahte_veri.dart';
import '../ortak/tema.dart';

/// 05 • Modül B • Soru Ekle / Düzenle
///
/// [soru] verilirse o soru düzenlenir, verilmezse yeni soru eklenir.
class SoruEkle extends StatefulWidget {
  const SoruEkle({super.key, this.soru});

  final KendiSoru? soru;

  @override
  State<SoruEkle> createState() => _SoruEkleState();
}

class _SoruEkleState extends State<SoruEkle> {
  // Düzenleme modundaysa alanlar mevcut sorunun bilgileriyle dolu gelir;
  // yeni soruysa (widget.soru == null) boş başlar. ?. ve ?? bunu sağlar.
  late String _kategori = widget.soru?.kategori ?? 'Bayrak';
  late final _metin = TextEditingController(text: widget.soru?.metin);
  // Dört şık için dört ayrı yazı alanı denetleyicisi.
  late final _secenekler = [
    for (var i = 0; i < 4; i++)
      TextEditingController(text: widget.soru?.secenekler[i]),
  ];
  late int _dogruIndex = widget.soru?.dogruIndex ?? 0;
  late String? _gorselUlke = widget.soru?.gorselUlke;

  @override
  void dispose() {
    _metin.dispose();
    for (final k in _secenekler) {
      k.dispose();
    }
    super.dispose();
  }

  /// Kamera/galeri henüz yok; görsel olarak hazır bayraklardan biri seçilir.
  Future<void> _gorselSec() async {
    final secilen = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Renkler.krem,
      builder: (context) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final u in ulkeler)
            ListTile(
              leading: Bayrak(u.bayrakYolu, genislik: 48),
              title: Text(
                u.ad,
                style: const TextStyle(
                  color: Renkler.kahve,
                  fontWeight: FontWeight.w700,
                ),
              ),
              onTap: () => Navigator.pop(context, u.ad),
            ),
        ],
      ),
    );
    if (secilen != null) setState(() => _gorselUlke = secilen);
  }

  /// Alanlar doluysa soruyu kaydeder: yeni soruysa listeye ekler,
  /// düzenlemeyse var olan sorunun alanlarını günceller.
  void _kaydet() {
    // Soru metni veya şıklardan biri boşsa kaydetme.
    final bos =
        _metin.text.trim().isEmpty ||
        _secenekler.any((k) => k.text.trim().isEmpty);
    if (bos) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Soru metnini ve dört cevabı doldur.')),
      );
      return;
    }
    final cevaplar = [for (final k in _secenekler) k.text.trim()];
    final mevcut = widget.soru;
    if (mevcut == null) {
      // Yeni soru: listeye ekle.
      SahteVeri.kendiSorular.add(
        KendiSoru(
          kategori: _kategori,
          metin: _metin.text.trim(),
          secenekler: cevaplar,
          dogruIndex: _dogruIndex,
          gorselUlke: _gorselUlke,
        ),
      );
    } else {
      // Düzenleme: aynı nesnenin alanlarını değiştir (.. = art arda atama).
      mevcut
        ..kategori = _kategori
        ..metin = _metin.text.trim()
        ..secenekler = cevaplar
        ..dogruIndex = _dogruIndex
        ..gorselUlke = _gorselUlke;
    }
    SahteVeri.kaydet(); // telefona yaz
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    const harfler = ['A', 'B', 'C', 'D'];
    final gorsel = _gorselUlke == null ? null : ulkeBul(_gorselUlke!);
    return OyunSayfasi(
      baslik: 'SORU EKLE / DÜZENLE',
      altButon: OyunButonu(yazi: 'KAYDET', onTap: _kaydet),
      govde: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AcilirSecim<String>(
            deger: _kategori,
            secenekler: soruKategorileri,
            yazi: (k) => k,
            onEk: 'Kategori: ',
            degisti: (k) => setState(() => _kategori = k),
          ),
          BeyazKutu(
            child: _KutuAlani(kontrol: _metin, ipucu: 'Soru metni'),
          ),
          BeyazKutu(
            onTap: _gorselSec,
            child: gorsel == null
                ? const Text('Görsel Ekle')
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Bayrak(gorsel.bayrakYolu, genislik: 42),
                      const SizedBox(width: 10),
                      Flexible(child: Text('${gorsel.ad} bayrağı')),
                    ],
                  ),
          ),
          const BolumBasligi('Cevaplar'),
          for (var i = 0; i < 4; i++)
            BeyazKutu(
              child: Row(
                children: [
                  // Daireye basınca o şık doğru cevap olur.
                  IconButton(
                    icon: Icon(
                      i == _dogruIndex
                          ? Icons.radio_button_checked
                          : Icons.radio_button_unchecked,
                      color: Renkler.kahve,
                      size: 20,
                    ),
                    onPressed: () => setState(() => _dogruIndex = i),
                  ),
                  Text('${harfler[i]}) '),
                  Expanded(
                    child: _KutuAlani(
                      kontrol: _secenekler[i],
                      ipucu: 'Cevap',
                      sola: true,
                    ),
                  ),
                ],
              ),
            ),
          const Text(
            'Doğru cevabı soldaki daireyle işaretle.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Renkler.kahve, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

/// Çerçevesiz, kutunun içine oturan yazı alanı.
class _KutuAlani extends StatelessWidget {
  const _KutuAlani({
    required this.kontrol,
    required this.ipucu,
    this.sola = false,
  });

  final TextEditingController kontrol;
  final String ipucu;
  final bool sola;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: kontrol,
      textAlign: sola ? TextAlign.left : TextAlign.center,
      textCapitalization: TextCapitalization.sentences,
      style: const TextStyle(
        color: Renkler.kahve,
        fontSize: 16,
        fontWeight: FontWeight.w700,
      ),
      decoration: InputDecoration(
        hintText: ipucu,
        hintStyle: TextStyle(color: Renkler.kahve.withValues(alpha: 0.6)),
        border: InputBorder.none,
        isDense: true,
      ),
    );
  }
}
