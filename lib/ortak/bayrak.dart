import 'package:flutter/material.dart';

import 'tema.dart';

/// Bir ülkenin bayrak resmini çerçeveli olarak gösterir.
/// [yol]: assets/bayraklar/xx.png biçiminde resim yolu.
class Bayrak extends StatelessWidget {
  const Bayrak(this.yol, {super.key, this.genislik = 260});

  final String yol;
  final double genislik;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Renkler.cizgi, width: genislik > 100 ? 4 : 1),
        borderRadius: BorderRadius.circular(genislik > 100 ? 8 : 3),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(genislik > 100 ? 4 : 2),
        // Bayrakların en-boy oranı farklı olduğu için genişliği sabitleyip
        // yüksekliği resmin kendisine bırakıyoruz.
        child: Image.asset(yol, width: genislik, fit: BoxFit.contain),
      ),
    );
  }
}
