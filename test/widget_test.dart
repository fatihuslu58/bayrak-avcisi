import 'package:bayrak_avcisi/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Logo sürekli hareket ettiği için pumpAndSettle bitmez; bunun yerine
  // animasyonları 3 saniye ilerletiyoruz.
  Future<void> bekle(WidgetTester tester) async {
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  // Giriş ekranında ad yazılıp ana menüye geçilir.
  Future<void> girisYap(WidgetTester tester) async {
    await tester.enterText(find.byType(TextField), 'Fatih');
    await tester.tap(find.text('BAŞLA'));
    await bekle(tester);
  }

  // Testler telefon boyutunda bir ekranda çalışsın.
  Future<void> telefonBoyutu(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
  }

  testWidgets('ana menüden bütün ekranlara geçilir', (tester) async {
    await telefonBoyutu(tester);
    await tester.pumpWidget(const BayrakAvcisiApp());
    await bekle(tester);
    await girisYap(tester);
    expect(find.text('OYNA'), findsOneWidget);

    for (final (buton, baslik) in [
      ('KENDİ SORULARIM', 'KENDİ SORULARIM'),
      ('SKOR TABLOSU', 'SKOR TABLOSU'),
      ('OYUNCU PROFİLİ', 'OYUNCU PROFİLİ'),
    ]) {
      await tester.tap(find.text(buton));
      await bekle(tester);
      expect(find.text(baslik), findsOneWidget);
      await tester.tap(find.byIcon(Icons.arrow_back));
      await bekle(tester);
    }
  });

  testWidgets('oyun oynanır ve sonuç ekranı gelir', (tester) async {
    await telefonBoyutu(tester);
    await tester.pumpWidget(const BayrakAvcisiApp());
    await bekle(tester);
    await girisYap(tester);
    await tester.tap(find.text('OYNA'));
    await bekle(tester);
    expect(find.text('OYUN KURULUM'), findsOneWidget);

    // Soru sayısını 5'e indir.
    for (var i = 0; i < 5; i++) {
      await tester.tap(find.byIcon(Icons.remove));
      await tester.pump();
    }
    await tester.tap(find.text('OYUNU BAŞLAT'));
    await bekle(tester);

    for (var i = 1; i <= 5; i++) {
      expect(find.text('SORU $i / 5'), findsOneWidget);
      // İlk şıkkı seç.
      await tester.tap(find.byType(InkWell).last, warnIfMissed: false);
      // Sayaç sürekli çalıştığı için pumpAndSettle yerine süre ilerletilir.
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(milliseconds: 500));
    }
    expect(find.text('OYUN TAMAMLANDI'), findsOneWidget);
    expect(find.text('CEVAP DÖKÜMÜ'), findsOneWidget);

    await tester.tap(find.text('ANA MENÜ'));
    await bekle(tester);
    expect(find.text('OYNA'), findsOneWidget);
  });

  testWidgets('yeni soru eklenir', (tester) async {
    await telefonBoyutu(tester);
    await tester.pumpWidget(const BayrakAvcisiApp());
    await bekle(tester);
    await girisYap(tester);
    await tester.tap(find.text('KENDİ SORULARIM'));
    await bekle(tester);
    await tester.tap(find.text('+ YENİ SORU'));
    await bekle(tester);

    final alanlar = find.byType(TextField);
    await tester.enterText(alanlar.at(0), 'Almanya bayrağı');
    for (var i = 1; i <= 4; i++) {
      await tester.enterText(alanlar.at(i), 'Cevap $i');
    }
    await tester.tap(find.text('KAYDET'));
    await bekle(tester);
    expect(find.textContaining('Almanya bayrağı'), findsOneWidget);
  });
}
