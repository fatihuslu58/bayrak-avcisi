import 'dart:async';

import 'package:flutter/material.dart';

import '../ortak/bayrak.dart';
import '../ortak/tema.dart';
import 'oyun.dart';
import 'sonuc_ekrani.dart';

/// 03 • Modül A • Soru Ekranı
class SoruEkrani extends StatefulWidget {
  const SoruEkrani({super.key, required this.sorular});

  final List<Soru> sorular;

  @override
  State<SoruEkrani> createState() => _SoruEkraniState();
}

class _SoruEkraniState extends State<SoruEkrani> {
  int _sira = 0;
  int _kalanSure = soruSuresi;
  Timer? _sayac;

  /// Kullanıcının seçtiği şık; doğru/yanlış rengi gösterilirken dolu olur.
  String? _secilen;
  final List<CevapKaydi> _kayitlar = [];

  Soru get _soru => widget.sorular[_sira];

  @override
  void initState() {
    super.initState();
    _sayaciBaslat();
  }

  @override
  void dispose() {
    // Ekran kapanınca sayaç durdurulmalı, yoksa arka planda çalışmaya devam eder.
    _sayac?.cancel();
    super.dispose();
  }

  /// Her soru için 20 saniyelik geri sayımı başlatır. Timer.periodic her
  /// saniye çalışır; süre biterse soru boş geçilmiş (yanlış) sayılır.
  void _sayaciBaslat() {
    _kalanSure = soruSuresi;
    _sayac?.cancel();
    _sayac = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_kalanSure <= 1) {
        _cevapla(null); // süre doldu: yanlış sayılır
      } else {
        setState(() => _kalanSure--);
      }
    });
  }

  /// Bir şıkka basıldığında (veya süre dolduğunda secenek = null) çağrılır.
  void _cevapla(String? secenek) {
    if (_secilen != null) return; // aynı soruya iki kez cevap verilmesin
    _sayac?.cancel();
    setState(() => _secilen = secenek ?? '');
    // Cevabı kaydet; sonuç ekranı puanı bu kayıtlardan hesaplar.
    _kayitlar.add(
      CevapKaydi(
        dogruCevap: _soru.dogruCevap,
        verilenCevap: secenek,
        kalanSure: _kalanSure,
      ),
    );

    // Doğru şık kısa bir süre yeşil görünsün, sonra sıradaki soruya geç.
    Future.delayed(const Duration(milliseconds: 800), () {
      if (!mounted) return;
      if (_sira == widget.sorular.length - 1) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => SonucEkrani(kayitlar: _kayitlar)),
        );
      } else {
        setState(() {
          _sira++;
          _secilen = null;
        });
        _sayaciBaslat();
      }
    });
  }

  /// Cevap verildikten sonra doğru şık yeşil, yanlış seçilen kırmızı olur.
  Color _sikRengi(String secenek) {
    if (_secilen == null) return Renkler.turuncu;
    if (secenek == _soru.dogruCevap) return const Color(0xFF2E9E4F);
    if (secenek == _secilen) return const Color(0xFFD9412B);
    return Renkler.turuncu.withValues(alpha: 0.5);
  }

  @override
  Widget build(BuildContext context) {
    return OyunSayfasi(
      baslik: 'SORU ${_sira + 1} / ${widget.sorular.length}',
      govde: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.timer_outlined, color: Renkler.kahve, size: 20),
              const SizedBox(width: 6),
              Text(
                '$_kalanSure saniye',
                style: const TextStyle(
                  color: Renkler.kahve,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: _kalanSure / soruSuresi,
              minHeight: 10,
              color: Renkler.turuncu,
              backgroundColor: Renkler.cizgi,
            ),
          ),
          BolumBasligi(_soru.metin),
          if (_soru.bayrakYolu != null)
            Center(child: Bayrak(_soru.bayrakYolu!)),
          if (_soru.ulkeAdi != null) BolumBasligi(_soru.ulkeAdi!, buyuk: true),
          const SizedBox(height: 20),
          for (final secenek in _soru.secenekler)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _SikButonu(
                yazi: secenek,
                renk: _sikRengi(secenek),
                onTap: () => _cevapla(secenek),
              ),
            ),
        ],
      ),
    );
  }
}

/// OyunButonu'nun rengi değişebilen, daha alçak hâli.
class _SikButonu extends StatelessWidget {
  const _SikButonu({
    required this.yazi,
    required this.renk,
    required this.onTap,
  });

  final String yazi;
  final Color renk;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Renkler.turuncuGolge,
        borderRadius: BorderRadius.circular(14),
      ),
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: renk,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: SizedBox(
            height: 52,
            child: Center(
              child: Text(
                yazi,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
