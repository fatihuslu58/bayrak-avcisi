import 'package:flutter/material.dart';

import '../ortak/sahte_veri.dart';
import '../ortak/tema.dart';

/// 08 • Modül C • Oyuncu Profili
///
/// Oyuncu takma adını değiştirir ve günlük hatırlatma saatini seçer.
/// (Bildirim henüz yok; seçilen saat sadece kaydedilir.)
class OyuncuProfili extends StatefulWidget {
  const OyuncuProfili({super.key});

  @override
  State<OyuncuProfili> createState() => _OyuncuProfiliState();
}

class _OyuncuProfiliState extends State<OyuncuProfili> {
  // TextField'ın içeriği; başlangıçta mevcut oyuncu adı yazılı gelir.
  late final _takmaAd = TextEditingController(text: SahteVeri.oyuncuAdi);

  // Seçilen hatırlatma saati. KAYDET'e basılana kadar sadece bu ekranda tutulur.
  TimeOfDay _saat = SahteVeri.hatirlatma;

  @override
  void dispose() {
    _takmaAd.dispose();
    super.dispose();
  }

  /// Flutter'ın hazır saat seçicisini açar. await: kullanıcı seçim yapıp
  /// pencereyi kapatana kadar bekler; vazgeçerse null döner.
  Future<void> _saatSec() async {
    final secilen = await showTimePicker(context: context, initialTime: _saat);
    if (secilen != null) setState(() => _saat = secilen);
  }

  /// Ad boş değilse değişiklikleri ortak veriye yazar ve ana menüye döner.
  void _kaydet() {
    if (_takmaAd.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Takma ad boş olamaz.')));
      return;
    }
    SahteVeri.oyuncuAdi = _takmaAd.text.trim();
    SahteVeri.hatirlatma = _saat;
    SahteVeri.kaydet(); // telefona yaz
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Profil kaydedildi.')));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    // Saati "09:05" gibi iki haneli yazmak için padLeft kullanılır.
    final saatYazisi =
        '${_saat.hour.toString().padLeft(2, '0')}:${_saat.minute.toString().padLeft(2, '0')}';
    final ad = _takmaAd.text.trim();
    return OyunSayfasi(
      baslik: 'OYUNCU PROFİLİ',
      altButon: OyunButonu(yazi: 'KAYDET', onTap: _kaydet),
      govde: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 12),
          // Avatar: adın baş harfi. Ad değiştikçe anında güncellenir.
          Center(
            child: Container(
              width: 130,
              height: 130,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: Renkler.avatar,
                shape: BoxShape.circle,
              ),
              child: Text(
                ad.isEmpty ? 'AVATAR' : ad[0].toUpperCase(),
                style: TextStyle(
                  color: Renkler.kahve,
                  fontSize: ad.isEmpty ? 20 : 56,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(height: 60),
          const BolumBasligi('Takma ad'),
          BeyazKutu(
            child: TextField(
              controller: _takmaAd,
              // İsimlerde klavyenin otomatik düzeltmesi kapalı (Fatih → Faith olmasın).
              autocorrect: false,
              enableSuggestions: false,
              // Her harfte ekranı yenile ki avatar harfi değişsin.
              onChanged: (_) => setState(() {}),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Renkler.kahve,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
              decoration: const InputDecoration(
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
          const SizedBox(height: 16),
          const BolumBasligi('Günlük yarışma hatırlatması'),
          BeyazKutu(onTap: _saatSec, child: Text('•  $saatYazisi')),
        ],
      ),
    );
  }
}
