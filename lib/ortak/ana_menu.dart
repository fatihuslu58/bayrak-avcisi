import 'package:flutter/material.dart';

import '../modul_a/oyun_kurulum.dart';
import '../modul_b/kendi_sorularim.dart';
import '../modul_c/oyuncu_profili.dart';
import '../modul_c/skor_tablosu.dart';
import 'logo.dart';
import 'sahte_veri.dart';
import 'tema.dart';

/// 01 • Ortak Çekirdek • Ana Menü
class AnaMenu extends StatefulWidget {
  const AnaMenu({super.key});

  @override
  State<AnaMenu> createState() => _AnaMenuState();
}

class _AnaMenuState extends State<AnaMenu> {
  /// Başka bir sayfaya gider; dönünce oyuncu adı değişmiş olabileceği için
  /// ekranı yeniler.
  Future<void> _git(Widget sayfa) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => sayfa));
    setState(() {});
  }

  Future<void> _adDegistir() async {
    final kontrol = TextEditingController(text: SahteVeri.oyuncuAdi);
    final yeni = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Oyuncu adı'),
        content: TextField(controller: kontrol, autofocus: true),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Vazgeç'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, kontrol.text),
            child: const Text('Tamam'),
          ),
        ],
      ),
    );
    if (yeni != null && yeni.trim().isNotEmpty) {
      setState(() => SahteVeri.oyuncuAdi = yeni.trim());
      SahteVeri.kaydet(); // telefona yaz
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Container(
            width: double.infinity,
            // Başlık alanı giriş ekranıyla aynı mor gradyan zemin.
            decoration: const BoxDecoration(
              gradient: Renkler.zeminGradyani,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
                child: Column(
                  children: [
                    const BayrakLogo(boyut: 120),
                    const SizedBox(height: 20),
                    // FittedBox: dar ekranlarda başlık sığmazsa küçültür.
                    const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          OyunYazisi('BAYRAK ', boyut: 36),
                          OyunYazisi('AVCISI', boyut: 36, renk: Renkler.altin),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(32, 24, 32, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  BeyazKutu(
                    onTap: _adDegistir,
                    child: Text('Oyuncu adı: ${SahteVeri.oyuncuAdi}'),
                  ),
                  const SizedBox(height: 16),
                  OyunButonu(
                    yazi: 'OYNA',
                    ikon: Icons.play_arrow,
                    onTap: () => _git(const OyunKurulum()),
                  ),
                  const SizedBox(height: 16),
                  OyunButonu(
                    yazi: 'KENDİ SORULARIM',
                    onTap: () => _git(const KendiSorularim()),
                  ),
                  const SizedBox(height: 16),
                  OyunButonu(
                    yazi: 'SKOR TABLOSU',
                    onTap: () => _git(const SkorTablosu()),
                  ),
                  const SizedBox(height: 16),
                  OyunButonu(
                    yazi: 'OYUNCU PROFİLİ',
                    onTap: () => _git(const OyuncuProfili()),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
