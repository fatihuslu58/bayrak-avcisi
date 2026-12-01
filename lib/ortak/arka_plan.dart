import 'dart:math';

import 'package:flutter/material.dart';

import 'tema.dart';

/// Mor gradyan zemin, parıldayan yıldızlar ve aşağıdan yukarı süzülen
/// yuvarlak bayrak rozetleri. Giriş ekranında kullanılır; tamamen süs amaçlıdır.
class OyunArkaPlani extends StatefulWidget {
  const OyunArkaPlani({super.key, required this.child});

  /// Arka planın üstünde gösterilecek asıl içerik.
  final Widget child;

  @override
  State<OyunArkaPlani> createState() => _OyunArkaPlaniState();
}

class _OyunArkaPlaniState extends State<OyunArkaPlani>
    with SingleTickerProviderStateMixin {
  static const _kodlar = [
    'tr', 'de', 'fr', 'it', 'jp', 'br', 'ca', 'gb', 'kr', 'mx', //
    'ar', 'se', 'no', 'in', 'za', 'eg', 'au', 'gr', 'es', 'nl',
  ];

  /// 40 saniyelik sonsuz döngü; bütün hareketler bu zamana göre hesaplanır.
  late final AnimationController _zaman = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 40),
  )..repeat();

  late final List<_Parcacik> _parcaciklar;
  late final List<Offset> _yildizlar;

  @override
  void initState() {
    super.initState();
    // Sabit tohumlu Random: her açılışta bayraklar aynı yerlerden çıkar.
    final rnd = Random(7);
    _parcaciklar = List.generate(14, (i) {
      return _Parcacik(
        kod: _kodlar[rnd.nextInt(_kodlar.length)],
        x: rnd.nextDouble(),
        baslangic: rnd.nextDouble(),
        hiz: 0.6 + rnd.nextDouble() * 0.8,
        boyut: 30 + rnd.nextDouble() * 22,
        salinim: rnd.nextDouble() * 2 * pi,
      );
    });
    _yildizlar = List.generate(
      40,
      (_) => Offset(rnd.nextDouble(), rnd.nextDouble()),
    );
  }

  @override
  void dispose() {
    _zaman.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: Renkler.zeminGradyani),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // RepaintBoundary: sadece bu katman her karede yeniden çizilir,
          // üstteki içerik etkilenmez (performans için).
          RepaintBoundary(
            child: AnimatedBuilder(
              animation: _zaman,
              builder: (context, _) => LayoutBuilder(
                builder: (context, k) => Stack(
                  children: [
                    CustomPaint(
                      size: Size(k.maxWidth, k.maxHeight),
                      painter: _YildizCizici(_yildizlar, _zaman.value),
                    ),
                    for (final p in _parcaciklar) _bayrak(p, k),
                  ],
                ),
              ),
            ),
          ),
          widget.child,
        ],
      ),
    );
  }

  /// Bir bayrağın o anki konumu: aşağıdan yukarı süzülür, sağa sola sallanır.
  Widget _bayrak(_Parcacik p, BoxConstraints k) {
    final t = (p.baslangic + _zaman.value * p.hiz) % 1.0;
    final y = k.maxHeight * (1.1 - t * 1.25);
    final x = k.maxWidth * p.x + sin(t * 2 * pi * 2 + p.salinim) * 18;
    return Positioned(
      left: x,
      top: y,
      child: Opacity(
        opacity: 0.22,
        // Bayrak resmi yuvarlak bir rozet içinde gösterilir.
        child: Transform.rotate(
          angle: sin(t * 2 * pi + p.salinim) * 0.4,
          child: ClipOval(
            child: Image.asset(
              'assets/bayraklar/${p.kod}.png',
              width: p.boyut,
              height: p.boyut,
              fit: BoxFit.cover,
            ),
          ),
        ),
      ),
    );
  }
}

/// Süzülen tek bir bayrağın sabit özellikleri.
class _Parcacik {
  const _Parcacik({
    required this.kod,
    required this.x,
    required this.baslangic,
    required this.hiz,
    required this.boyut,
    required this.salinim,
  });

  /// Bayrak resminin ülke kodu (assets/bayraklar/kod.png).
  final String kod;
  final double x, baslangic, hiz, boyut, salinim;
}

/// Parıldayan küçük yıldızları çizer.
class _YildizCizici extends CustomPainter {
  _YildizCizici(this.yildizlar, this.t);

  final List<Offset> yildizlar;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final boya = Paint();
    for (var i = 0; i < yildizlar.length; i++) {
      // Her yıldızın parlaklığı farklı zamanda artıp azalır.
      final parilti = 0.25 + 0.5 * (0.5 + 0.5 * sin(t * 2 * pi * 6 + i));
      boya.color = Colors.white.withValues(alpha: parilti * 0.5);
      canvas.drawCircle(
        Offset(yildizlar[i].dx * size.width, yildizlar[i].dy * size.height),
        i % 3 == 0 ? 1.8 : 1.1,
        boya,
      );
    }
  }

  @override
  bool shouldRepaint(_YildizCizici eski) => eski.t != t;
}
