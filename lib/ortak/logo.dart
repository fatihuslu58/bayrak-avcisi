import 'dart:math';

import 'package:flutter/material.dart';

import 'tema.dart';

/// Bayrak Avcısı logosu: turuncu-mercan gradyanlı yuvarlak kare içinde
/// direğe takılı, dalgalanan beyaz bir bayrak. Bayrağın üstünde yıldız,
/// köşede iki küçük parıltı vardır. Her şey CustomPainter ile çizilir.
///
/// Giriş animasyonunda bayrak direkten açılsın diye [acilma] (0-1)
/// dışarıdan verilir. [dalga] bayrağın dalgalanma açısıdır.
class LogoIsareti extends StatelessWidget {
  const LogoIsareti({
    super.key,
    this.boyut = 96,
    this.acilma = 1,
    this.dalga = 0,
    this.golge = true,
    this.koseOrani = 0.3,
  });

  final double boyut;
  final double acilma;
  final double dalga;
  final bool golge;

  /// Köşe yuvarlaklığı (boyutun oranı). Uygulama ikonunda 0.
  final double koseOrani;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: boyut,
      height: boyut,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFB347), Renkler.turuncu, Renkler.mercan],
        ),
        borderRadius: BorderRadius.circular(boyut * koseOrani),
        boxShadow: golge
            ? [
                BoxShadow(
                  color: Renkler.mercan.withValues(alpha: 0.45),
                  blurRadius: boyut * 0.35,
                  offset: Offset(0, boyut * 0.12),
                ),
              ]
            : null,
      ),
      child: CustomPaint(painter: _LogoCizici(acilma, dalga)),
    );
  }
}

class _LogoCizici extends CustomPainter {
  _LogoCizici(this.acilma, this.dalga);

  final double acilma;
  final double dalga;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final beyaz = Paint()..color = Colors.white;

    // 1) Direk: sol tarafta, aşağıdan yukarı.
    final direkX = s * 0.30;
    final direkUst = s * 0.20;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(
          direkX - s * 0.035,
          direkUst,
          direkX + s * 0.035,
          s * 0.82,
        ),
        Radius.circular(s * 0.035),
      ),
      beyaz,
    );
    // Direğin tepesindeki top.
    canvas.drawCircle(Offset(direkX, direkUst), s * 0.055, beyaz);

    // 2) Bayrak: direkten sağa [acilma] oranında açılır. Üst ve alt kenar
    // sinüs eğrisiyle çizildiği için bayrak dalgalanır.
    if (acilma > 0) {
      final bas = direkX + s * 0.03;
      final genislik = s * 0.46 * acilma;
      final ust = s * 0.25;
      final yukseklik = s * 0.30;
      double kayma(double x) {
        final u = (x - bas) / (s * 0.46); // direkten uzaklık oranı
        return sin(dalga + u * pi * 1.8) * s * 0.035 * u;
      }

      final bayrak = Path()..moveTo(bas, ust);
      for (var x = bas; x <= bas + genislik; x += 1) {
        bayrak.lineTo(x, ust + kayma(x));
      }
      for (var x = bas + genislik; x >= bas; x -= 1) {
        bayrak.lineTo(x, ust + yukseklik + kayma(x));
      }
      bayrak.close();
      canvas.drawPath(bayrak, beyaz);

      // 3) Bayrağın ortasında mercan rengi yıldız (bayrak açıldıkça büyür).
      final orta = bas + s * 0.23;
      if (bas + genislik > orta) {
        final merkez = Offset(orta, ust + yukseklik / 2 + kayma(orta));
        canvas.drawPath(
          _yildiz(merkez, s * 0.085 * acilma, 0.45),
          Paint()..color = Renkler.mercan,
        );
      }
    }

    // 4) Sağ alttaki iki parıltı ("avlanan" bayrak hissi).
    final parilti = Paint()..color = Colors.white.withValues(alpha: 0.9);
    canvas.drawPath(
      _yildiz(Offset(s * 0.74, s * 0.72), s * 0.07, 0.25, kose: 4),
      parilti,
    );
    canvas.drawPath(
      _yildiz(Offset(s * 0.62, s * 0.83), s * 0.04, 0.25, kose: 4),
      parilti,
    );
  }

  /// [kose] köşeli yıldız. [ic] iç yarıçapın dış yarıçapa oranıdır.
  Path _yildiz(Offset c, double r, double ic, {int kose = 5}) {
    final yol = Path();
    for (var i = 0; i < kose * 2; i++) {
      final yaricap = i.isEven ? r : r * ic;
      final aci = -pi / 2 + i * pi / kose;
      final nokta = c + Offset(cos(aci), sin(aci)) * yaricap;
      i == 0 ? yol.moveTo(nokta.dx, nokta.dy) : yol.lineTo(nokta.dx, nokta.dy);
    }
    return yol..close();
  }

  @override
  bool shouldRepaint(_LogoCizici eski) =>
      eski.acilma != acilma || eski.dalga != dalga;
}

/// Bayrağı sürekli dalgalanan logo (ana menüde kullanılır).
class BayrakLogo extends StatefulWidget {
  const BayrakLogo({super.key, this.boyut = 96});

  final double boyut;

  @override
  State<BayrakLogo> createState() => _BayrakLogoState();
}

class _BayrakLogoState extends State<BayrakLogo>
    with SingleTickerProviderStateMixin {
  // 2,4 saniyede bir tam dalga; repeat() ile sonsuz tekrar eder.
  late final AnimationController _dalga = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  )..repeat();

  @override
  void dispose() {
    _dalga.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _dalga,
      builder: (context, _) =>
          LogoIsareti(boyut: widget.boyut, dalga: _dalga.value * 2 * pi),
    );
  }
}
