import 'dart:math';

import 'package:flutter/material.dart';

import 'ana_menu.dart';
import 'arka_plan.dart';
import 'logo.dart';
import 'sahte_veri.dart';
import 'tema.dart';

/// 00 • Ortak Çekirdek • Giriş Ekranı
///
/// Açılış animasyonu: logo yukarıdan düşüp seker, bayrak direkten açılır,
/// başlığın harfleri tek tek büyüyerek belirir; en son oyuncudan adı
/// istenir. Arkada bayrak rozetleri süzülür.
class GirisEkrani extends StatefulWidget {
  const GirisEkrani({super.key});

  @override
  State<GirisEkrani> createState() => _GirisEkraniState();
}

// TickerProviderStateMixin: birden fazla AnimationController için gerekli.
class _GirisEkraniState extends State<GirisEkrani>
    with TickerProviderStateMixin {
  /// Açılış animasyonu: 2,6 saniyede bir kez oynar (0'dan 1'e).
  late final AnimationController _giris = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  )..forward();

  /// Bayrağın sürekli dalgalanması için sonsuz döngü.
  late final AnimationController _dalga = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  )..repeat();

  /// TextField'a yazılan adı okumak için. Daha önce kaydedilmiş ad varsa
  /// kutuda hazır yazılı gelir.
  final _ad = TextEditingController(text: SahteVeri.oyuncuAdi);

  @override
  void dispose() {
    _giris.dispose();
    _dalga.dispose();
    _ad.dispose();
    super.dispose();
  }

  /// Animasyonun [bas]-[son] arasındaki diliminde 0'dan 1'e giden değer.
  /// Örn. _aralik(0.2, 0.4): animasyonun %20'si ile %40'ı arasında ilerler.
  double _aralik(double bas, double son, [Curve egri = Curves.linear]) {
    final t = ((_giris.value - bas) / (son - bas)).clamp(0.0, 1.0);
    return egri.transform(t);
  }

  void _girisYap() {
    final ad = _ad.text.trim();
    if (ad.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Lütfen oyuncu adını yaz.')));
      return;
    }
    SahteVeri.oyuncuAdi = ad;
    SahteVeri.kaydet(); // telefona yaz
    // pushReplacement: geri tuşuyla giriş ekranına dönülmesin.
    // PageRouteBuilder ile geçiş yumuşak bir solma (fade) olur.
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 450),
        pageBuilder: (_, _, _) => const AnaMenu(),
        transitionsBuilder: (_, animasyon, _, child) =>
            FadeTransition(opacity: animasyon, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final genislik = MediaQuery.sizeOf(context).width;
    final logoBoyutu = min(genislik * 0.38, 160.0);
    final baslikBoyutu = min(genislik * 0.12, 52.0);

    return Scaffold(
      body: OyunArkaPlani(
        child: SafeArea(
          // AnimatedBuilder: iki animasyondan biri her ilerlediğinde
          // içindeki her şey yeniden çizilir.
          child: AnimatedBuilder(
            animation: Listenable.merge([_giris, _dalga]),
            builder: (context, _) {
              // Her parça, animasyonun farklı bir zaman diliminde oynar.
              final dusus = _aralik(
                0.0,
                0.32,
                Curves.bounceOut,
              ); // logonun düşüşü
              final acilma = _aralik(
                0.28,
                0.50,
                Curves.easeOutBack,
              ); // bayrağın açılışı
              final form = _aralik(0.82, 1.0, Curves.easeOut); // ad kutusu

              return Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    children: [
                      // Logo ekranın üstünden düşer, yere çarpıp seker.
                      Opacity(
                        opacity: _aralik(0.0, 0.08),
                        child: Transform.translate(
                          offset: Offset(0, -300 * (1 - dusus)),
                          child: LogoIsareti(
                            boyut: logoBoyutu,
                            acilma: acilma,
                            dalga: _dalga.value * 2 * pi,
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
                      _BelirenHarfler(
                        yazi: 'BAYRAK',
                        ilerleme: _aralik(0.45, 0.80),
                        boyut: baslikBoyutu,
                        renk: Colors.white,
                      ),
                      _BelirenHarfler(
                        yazi: 'AVCISI',
                        ilerleme: _aralik(0.55, 0.92),
                        boyut: baslikBoyutu,
                        renk: Renkler.altin,
                      ),
                      const SizedBox(height: 12),
                      // Alt yazı ve ad formu aşağıdan kayarak belirir.
                      Opacity(
                        opacity: form,
                        child: Transform.translate(
                          offset: Offset(0, 24 * (1 - form)),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const Text(
                                'Bayrağı gör, ülkeyi bul, süreyi yen',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Color(0xFFC4BEF0),
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 36),
                              BeyazKutu(
                                child: TextField(
                                  controller: _ad,
                                  textAlign: TextAlign.center,
                                  textCapitalization: TextCapitalization.words,
                                  // İsimlerde klavyenin otomatik düzeltmesi kapalı (Fatih → Faith olmasın).
                                  autocorrect: false,
                                  enableSuggestions: false,
                                  onSubmitted: (_) =>
                                      _girisYap(), // klavyedeki "bitti" tuşu
                                  style: const TextStyle(
                                    color: Renkler.kahve,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: 'Oyuncu adın',
                                    hintStyle: TextStyle(
                                      color: Renkler.kahve.withValues(
                                        alpha: 0.45,
                                      ),
                                    ),
                                    border: InputBorder.none,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              OyunButonu(
                                yazi: 'BAŞLA',
                                ikon: Icons.play_arrow,
                                onTap: _girisYap,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Harfleri sırayla, küçükten büyüyerek ("pop") belirtir.
/// [ilerleme] 0 iken hiçbir harf görünmez, 1 iken hepsi yerindedir.
class _BelirenHarfler extends StatelessWidget {
  const _BelirenHarfler({
    required this.yazi,
    required this.ilerleme,
    required this.boyut,
    required this.renk,
  });

  final String yazi;
  final double ilerleme;
  final double boyut;
  final Color renk;

  @override
  Widget build(BuildContext context) {
    final harfler = yazi.characters.toList();
    final n = harfler.length;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < n; i++)
          Builder(
            builder: (context) {
              // Her harf bir öncekinden biraz sonra başlar.
              final bas = i / (n + 2);
              final t = ((ilerleme - bas) / (3 / (n + 2))).clamp(0.0, 1.0);
              // elasticOut: önce biraz fazla büyüyüp sonra yerine oturur.
              final olcek = Curves.elasticOut.transform(t);
              return Opacity(
                opacity: t > 0 ? 1 : 0,
                child: Transform.scale(
                  scale: olcek,
                  child: OyunYazisi(harfler[i], boyut: boyut, renk: renk),
                ),
              );
            },
          ),
      ],
    );
  }
}
