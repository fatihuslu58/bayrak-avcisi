import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'ortak/giris_ekrani.dart';
import 'ortak/sahte_veri.dart';
import 'ortak/tema.dart';

/// Uygulamanın başlangıç noktası.
Future<void> main() async {
  // runApp'ten önce shared_preferences kullanılacağı için Flutter'ın
  // önceden hazırlanması gerekir.
  WidgetsFlutterBinding.ensureInitialized();
  // Kayıtlı veriler (ad, skorlar, sorular...) ilk ekrandan önce okunur.
  await SahteVeri.yukle();
  // Üstteki saat/pil simgeleri mor başlık üzerinde beyaz görünsün.
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);
  runApp(const BayrakAvcisiApp());
}

/// Uygulamanın kökü: tema ve ilk ekran burada belirlenir.
class BayrakAvcisiApp extends StatelessWidget {
  const BayrakAvcisiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bayrak Avcısı',
      debugShowCheckedModeBanner: false,
      theme: uygulamaTemasi(),
      // İlk açılan ekran: oyuncunun adını girdiği giriş ekranı.
      home: const GirisEkrani(),
    );
  }
}
