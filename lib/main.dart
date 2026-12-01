import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'ortak/giris_ekrani.dart';
import 'ortak/tema.dart';

/// Uygulamanın başlangıç noktası.
void main() {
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
