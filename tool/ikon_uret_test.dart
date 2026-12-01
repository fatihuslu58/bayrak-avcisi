// Logoyu 1024x1024 PNG olarak çizip uygulama ikonu dosyasını üretir.
// Çalıştırma: flutter test tool/ikon_uret_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:bayrak_avcisi/ortak/logo.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('ikon üret', (tester) async {
    tester.view.physicalSize = const Size(1024, 1024);
    tester.view.devicePixelRatio = 1;
    final anahtar = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: anahtar,
        child: const LogoIsareti(boyut: 1024, golge: false, koseOrani: 0),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tester.runAsync(() async {
      final sinir = anahtar.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final resim = await sinir.toImage();
      final veri = await resim.toByteData(format: ui.ImageByteFormat.png);
      File('tool/ikon_1024.png').writeAsBytesSync(veri!.buffer.asUint8List());
    });
  });
}
