import 'package:flutter/material.dart';

/// Uygulamanın renkleri ve gradyanları. Bir rengi burada değiştirmek
/// bütün ekranları değiştirir.
class Renkler {
  // Koyu mor zemin tonları (giriş ekranı ve başlık şeritleri).
  static const morKoyu = Color(0xFF120D36);
  static const mor = Color(0xFF261866);
  static const morAcik = Color(0xFF45208A);

  /// Butonların ana rengi (gradyanın başı) ve altındaki gölge şeridi.
  static const turuncu = Color(0xFFFF7A3D);
  static const mercan = Color(0xFFFF4D6D);
  static const turuncuGolge = Color(0xFFB8173F);

  /// Altın sarısı vurgu (yıldızlar, "AVCISI" yazısı).
  static const altin = Color(0xFFFFC83D);

  /// İçerik alanının açık zemini ve yazı rengi.
  static const krem = Color(0xFFF6F3FF);
  static const kahve = Color(0xFF1E1550);
  static const cizgi = Color(0xFFE2DCF5);
  static const yildiz = altin;
  static const avatar = Color(0xFFFFD6DE);

  /// Giriş ekranı zemini: yukarıdan aşağı koyu mordan mora.
  static const zeminGradyani = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [morKoyu, mor, morAcik],
  );

  /// Başlık şeridi: soldan sağa mor geçiş.
  static const baslikGradyani = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [mor, morAcik],
  );

  /// Butonlar: turuncudan mercana çapraz geçiş.
  static const butonGradyani = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [turuncu, mercan],
  );
}

/// Başlık yazıları için oyun fontu.
const baslikFontu = 'LuckiestGuy';

ThemeData uygulamaTemasi() {
  return ThemeData(
    fontFamily: 'Nunito',
    colorScheme: ColorScheme.fromSeed(seedColor: Renkler.morAcik),
    scaffoldBackgroundColor: Renkler.krem,
  );
}

/// Bütün ekranlarda kullanılan iskelet: üstte turuncu başlık, altta krem içerik.
class OyunSayfasi extends StatelessWidget {
  const OyunSayfasi({
    super.key,
    required this.baslik,
    required this.govde,
    this.altButon,
  });

  final String baslik;
  final Widget govde;

  /// Ekranın en altında duran buton (KAYDET, ANA MENÜ gibi).
  final Widget? altButon;

  @override
  Widget build(BuildContext context) {
    final geriVar = Navigator.canPop(context);
    return Scaffold(
      body: Column(
        children: [
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(gradient: Renkler.baslikGradyani),
            child: SafeArea(
              bottom: false,
              child: SizedBox(
                width: double.infinity,
                height: 64,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Text(
                      baslik,
                      style: const TextStyle(
                        fontFamily: baslikFontu,
                        color: Colors.white,
                        fontSize: 24,
                        letterSpacing: 1,
                      ),
                    ),
                    if (geriVar)
                      Positioned(
                        left: 4,
                        child: IconButton(
                          icon: const Icon(
                            Icons.arrow_back,
                            color: Colors.white,
                          ),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
              child: govde,
            ),
          ),
          if (altButon != null)
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                child: altButon,
              ),
            ),
        ],
      ),
    );
  }
}

/// Altında koyu turuncu gölge şeridi olan büyük turuncu buton.
class OyunButonu extends StatelessWidget {
  const OyunButonu({
    super.key,
    required this.yazi,
    required this.onTap,
    this.ikon,
  });

  final String yazi;
  final VoidCallback onTap;
  final IconData? ikon;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Renkler.turuncuGolge,
        borderRadius: BorderRadius.circular(14),
      ),
      padding: const EdgeInsets.only(bottom: 4),
      // Material saydam; rengi alttaki Ink'in gradyanı verir. Ink kullanılınca
      // basma efekti (dalga) gradyanın üstünde görünür.
      child: Material(
        type: MaterialType.transparency,
        child: Ink(
          decoration: BoxDecoration(
            gradient: Renkler.butonGradyani,
            borderRadius: BorderRadius.circular(14),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onTap,
            child: SizedBox(
              height: 56,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (ikon != null) ...[
                    Icon(ikon, color: Colors.white, size: 22),
                    const SizedBox(width: 4),
                  ],
                  Flexible(
                    child: Text(
                      yazi,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Beyaz, köşeleri yuvarlak satır kutusu (seçim, liste elemanı vb.).
class BeyazKutu extends StatelessWidget {
  const BeyazKutu({super.key, required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 50),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: DefaultTextStyle.merge(
              style: const TextStyle(
                color: Renkler.kahve,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

/// "Kıta seç", "Soru türü" gibi ortalanmış bölüm başlıkları.
class BolumBasligi extends StatelessWidget {
  const BolumBasligi(this.yazi, {super.key, this.buyuk = false});

  final String yazi;
  final bool buyuk;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 12),
      child: Text(
        yazi,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: Renkler.kahve,
          fontSize: buyuk ? 20 : 18,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

/// Beyaz kutu içinde açılır liste ("Tüm dünya ▾").
class AcilirSecim<T> extends StatelessWidget {
  const AcilirSecim({
    super.key,
    required this.deger,
    required this.secenekler,
    required this.yazi,
    required this.degisti,
    this.onEk = '',
  });

  final T deger;
  final List<T> secenekler;
  final String Function(T) yazi;
  final ValueChanged<T> degisti;
  final String onEk;

  @override
  Widget build(BuildContext context) {
    return BeyazKutu(
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: deger,
          isDense: true,
          icon: const Icon(Icons.arrow_drop_down, color: Renkler.kahve),
          style: const TextStyle(
            color: Renkler.kahve,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
          dropdownColor: Colors.white,
          borderRadius: BorderRadius.circular(10),
          items: [
            for (final s in secenekler)
              DropdownMenuItem(value: s, child: Text('$onEk${yazi(s)}')),
          ],
          onChanged: (s) {
            if (s != null) degisti(s);
          },
        ),
      ),
    );
  }
}

void sayfayaGit(BuildContext context, Widget sayfa) {
  Navigator.push(context, MaterialPageRoute(builder: (_) => sayfa));
}

/// Koyu kenarlı, gölgeli oyun başlığı yazısı (LuckiestGuy fontu).
/// Aynı yazı üst üste üç kez çizilir: gölge, kalın kenar ve asıl renk.
class OyunYazisi extends StatelessWidget {
  const OyunYazisi(
    this.yazi, {
    super.key,
    this.boyut = 40,
    this.renk = Colors.white,
  });

  final String yazi;
  final double boyut;
  final Color renk;

  @override
  Widget build(BuildContext context) {
    final temel = TextStyle(
      fontFamily: baslikFontu,
      fontSize: boyut,
      letterSpacing: boyut * 0.04,
      height: 1.15,
    );
    // Yazının kenarını çizen "fırça".
    Paint kenar(Color c) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = boyut * 0.16
      ..strokeJoin = StrokeJoin.round
      ..color = c;
    return Stack(
      children: [
        Transform.translate(
          offset: Offset(0, boyut * 0.08),
          child: Text(
            yazi,
            style: temel.copyWith(
              foreground: kenar(Colors.black.withValues(alpha: 0.35)),
            ),
          ),
        ),
        Text(yazi, style: temel.copyWith(foreground: kenar(Renkler.morKoyu))),
        Text(yazi, style: temel.copyWith(color: renk)),
      ],
    );
  }
}

/// Liste boşken gösterilen bilgi kutusu (ikon, başlık ve açıklama).
class BosDurum extends StatelessWidget {
  const BosDurum({
    super.key,
    required this.ikon,
    required this.baslik,
    required this.aciklama,
  });

  final IconData ikon;
  final String baslik;
  final String aciklama;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          // Gradyanlı yuvarlak içinde ikon.
          Container(
            width: 88,
            height: 88,
            decoration: const BoxDecoration(
              gradient: Renkler.baslikGradyani,
              shape: BoxShape.circle,
            ),
            child: Icon(ikon, color: Colors.white, size: 42),
          ),
          const SizedBox(height: 18),
          Text(
            baslik,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Renkler.kahve,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            aciklama,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Renkler.kahve.withValues(alpha: 0.65),
              fontSize: 15,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
