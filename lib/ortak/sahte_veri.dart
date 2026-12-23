import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ---------------------------------------------------------------------------
// UYGULAMA VERİSİ
// Ekranlar veriyi hep bu dosyadaki SahteVeri sınıfından okur ve yazar.
// Oyuncu adı, hatırlatma saati, skorlar ve kendi sorular shared_preferences
// ile telefona kaydedilir; uygulama kapatılıp açılınca geri yüklenir.
// Ülke listesi ve bayraklar kodun içinde olduğu için kaydedilmez.
// ---------------------------------------------------------------------------

/// Bir ülkenin oyunda kullanılan bilgileri.
class Ulke {
  const Ulke(this.kod, this.ad, this.baskent, this.kita);

  /// İki harfli ülke kodu (tr, de, jp...). Bayrak resminin dosya adıdır:
  /// assets/bayraklar/tr.png
  final String kod;
  final String ad;
  final String baskent;
  final String kita;

  /// Bayrak resminin proje içindeki yolu.
  String get bayrakYolu => 'assets/bayraklar/$kod.png';
}

/// Oyun kurulum ekranındaki kıta seçenekleri.
const kitalar = [
  'Tüm dünya',
  'Avrupa',
  'Asya',
  'Afrika',
  'Amerika',
  'Okyanusya',
];

/// Oyundaki bütün ülkeler. Bayrak resimleri assets/bayraklar klasöründe
/// olduğu için oyun internetsiz de çalışır.
const ulkeler = [
  // Avrupa
  Ulke('de', 'Almanya', 'Berlin', 'Avrupa'),
  Ulke('fr', 'Fransa', 'Paris', 'Avrupa'),
  Ulke('it', 'İtalya', 'Roma', 'Avrupa'),
  Ulke('es', 'İspanya', 'Madrid', 'Avrupa'),
  Ulke('pt', 'Portekiz', 'Lizbon', 'Avrupa'),
  Ulke('gb', 'Birleşik Krallık', 'Londra', 'Avrupa'),
  Ulke('ie', 'İrlanda', 'Dublin', 'Avrupa'),
  Ulke('nl', 'Hollanda', 'Amsterdam', 'Avrupa'),
  Ulke('be', 'Belçika', 'Brüksel', 'Avrupa'),
  Ulke('ch', 'İsviçre', 'Bern', 'Avrupa'),
  Ulke('at', 'Avusturya', 'Viyana', 'Avrupa'),
  Ulke('pl', 'Polonya', 'Varşova', 'Avrupa'),
  Ulke('gr', 'Yunanistan', 'Atina', 'Avrupa'),
  Ulke('se', 'İsveç', 'Stockholm', 'Avrupa'),
  Ulke('no', 'Norveç', 'Oslo', 'Avrupa'),
  Ulke('fi', 'Finlandiya', 'Helsinki', 'Avrupa'),
  Ulke('dk', 'Danimarka', 'Kopenhag', 'Avrupa'),
  Ulke('ua', 'Ukrayna', 'Kiev', 'Avrupa'),
  Ulke('ru', 'Rusya', 'Moskova', 'Avrupa'),
  Ulke('hu', 'Macaristan', 'Budapeşte', 'Avrupa'),
  Ulke('cz', 'Çekya', 'Prag', 'Avrupa'),
  Ulke('ro', 'Romanya', 'Bükreş', 'Avrupa'),
  Ulke('bg', 'Bulgaristan', 'Sofya', 'Avrupa'),
  Ulke('hr', 'Hırvatistan', 'Zagreb', 'Avrupa'),
  // Asya
  Ulke('tr', 'Türkiye', 'Ankara', 'Asya'),
  Ulke('jp', 'Japonya', 'Tokyo', 'Asya'),
  Ulke('cn', 'Çin', 'Pekin', 'Asya'),
  Ulke('kr', 'Güney Kore', 'Seul', 'Asya'),
  Ulke('in', 'Hindistan', 'Yeni Delhi', 'Asya'),
  Ulke('id', 'Endonezya', 'Cakarta', 'Asya'),
  Ulke('th', 'Tayland', 'Bangkok', 'Asya'),
  Ulke('vn', 'Vietnam', 'Hanoi', 'Asya'),
  Ulke('pk', 'Pakistan', 'İslamabad', 'Asya'),
  Ulke('sa', 'Suudi Arabistan', 'Riyad', 'Asya'),
  Ulke('ir', 'İran', 'Tahran', 'Asya'),
  Ulke('iq', 'Irak', 'Bağdat', 'Asya'),
  Ulke('az', 'Azerbaycan', 'Bakü', 'Asya'),
  Ulke('kz', 'Kazakistan', 'Astana', 'Asya'),
  Ulke('bd', 'Bangladeş', 'Dakka', 'Asya'),
  Ulke('ph', 'Filipinler', 'Manila', 'Asya'),
  Ulke('my', 'Malezya', 'Kuala Lumpur', 'Asya'),
  // Afrika
  Ulke('eg', 'Mısır', 'Kahire', 'Afrika'),
  Ulke('ng', 'Nijerya', 'Abuja', 'Afrika'),
  Ulke('za', 'Güney Afrika', 'Pretorya', 'Afrika'),
  Ulke('ma', 'Fas', 'Rabat', 'Afrika'),
  Ulke('ke', 'Kenya', 'Nairobi', 'Afrika'),
  Ulke('et', 'Etiyopya', 'Addis Ababa', 'Afrika'),
  Ulke('dz', 'Cezayir', 'Cezayir', 'Afrika'),
  Ulke('tn', 'Tunus', 'Tunus', 'Afrika'),
  Ulke('gh', 'Gana', 'Akra', 'Afrika'),
  Ulke('sn', 'Senegal', 'Dakar', 'Afrika'),
  // Amerika
  Ulke('us', 'Amerika Birleşik Devletleri', 'Washington', 'Amerika'),
  Ulke('ca', 'Kanada', 'Ottawa', 'Amerika'),
  Ulke('mx', 'Meksika', 'Meksiko', 'Amerika'),
  Ulke('br', 'Brezilya', 'Brasilia', 'Amerika'),
  Ulke('ar', 'Arjantin', 'Buenos Aires', 'Amerika'),
  Ulke('cl', 'Şili', 'Santiago', 'Amerika'),
  Ulke('co', 'Kolombiya', 'Bogota', 'Amerika'),
  Ulke('pe', 'Peru', 'Lima', 'Amerika'),
  Ulke('cu', 'Küba', 'Havana', 'Amerika'),
  Ulke('ve', 'Venezuela', 'Karakas', 'Amerika'),
  // Okyanusya
  Ulke('au', 'Avustralya', 'Kanberra', 'Okyanusya'),
  Ulke('nz', 'Yeni Zelanda', 'Wellington', 'Okyanusya'),
  Ulke('fj', 'Fiji', 'Suva', 'Okyanusya'),
  Ulke('pg', 'Papua Yeni Gine', 'Port Moresby', 'Okyanusya'),
];

/// Adı verilen ülkeyi bulur; yoksa null döner.
Ulke? ulkeBul(String ad) {
  for (final u in ulkeler) {
    if (u.ad == ad) return u;
  }
  return null;
}

/// Kullanıcının "Kendi Sorularım" bölümünde (Modül B) eklediği soru.
/// Alanlar düzenlenebilsin diye final değil.
class KendiSoru {
  KendiSoru({
    required this.kategori,
    required this.metin,
    required this.secenekler,
    required this.dogruIndex,
    this.gorselUlke,
  });

  String kategori;
  String metin;

  /// Dört şık: A, B, C, D.
  List<String> secenekler;

  /// Doğru şıkkın sırası (0 = A, 1 = B ...).
  int dogruIndex;

  /// "Görsel ekle" ile seçilen bayrağın ülke adı (isteğe bağlı).
  String? gorselUlke;

  /// Kaydetmek için soruyu Map'e çevirir; Map de jsonEncode ile yazıya döner.
  Map<String, dynamic> toJson() => {
    'kategori': kategori,
    'metin': metin,
    'secenekler': secenekler,
    'dogruIndex': dogruIndex,
    'gorselUlke': gorselUlke,
  };

  /// Kayıttan okunan Map'ten soruyu geri oluşturur.
  factory KendiSoru.fromJson(Map<String, dynamic> m) => KendiSoru(
    kategori: m['kategori'] as String,
    metin: m['metin'] as String,
    secenekler: List<String>.from(m['secenekler'] as List),
    dogruIndex: m['dogruIndex'] as int,
    gorselUlke: m['gorselUlke'] as String?,
  );
}

const soruKategorileri = ['Bayrak', 'Başkent'];

/// Biten bir oyunun skoru (Modül C'de listelenir).
class Skor {
  const Skor(this.oyuncu, this.puan, this.tarih);

  final String oyuncu;
  final int puan;
  final DateTime tarih;

  /// Tarih yazı olarak saklanır ("2026-12-22T21:30:00.000").
  Map<String, dynamic> toJson() => {
    'oyuncu': oyuncu,
    'puan': puan,
    'tarih': tarih.toIso8601String(),
  };

  factory Skor.fromJson(Map<String, dynamic> m) => Skor(
    m['oyuncu'] as String,
    m['puan'] as int,
    DateTime.parse(m['tarih'] as String),
  );
}

/// Uygulamanın paylaşılan verisi. "static" olduğu için her ekran
/// SahteVeri.oyuncuAdi gibi doğrudan erişebilir.
class SahteVeri {
  /// Giriş ekranında oyuncunun yazdığı ad.
  static String oyuncuAdi = '';

  /// Profil ekranındaki günlük hatırlatma saati.
  static TimeOfDay hatirlatma = const TimeOfDay(hour: 19, minute: 0);

  /// Biten oyunların skorları. Uygulama ilk açıldığında boştur.
  static final List<Skor> skorlar = [];

  /// Kullanıcının eklediği sorular. Uygulama ilk açıldığında boştur.
  static final List<KendiSoru> kendiSorular = [];

  /// Telefona kaydedilmiş verileri okur. main() içinde, uygulama açılırken
  /// bir kez çağrılır. Kayıt yoksa (ilk açılış) başlangıç değerleri kalır.
  static Future<void> yukle() async {
    final kayit = await SharedPreferences.getInstance();
    oyuncuAdi = kayit.getString('oyuncuAdi') ?? '';
    // Saat, gece yarısından itibaren geçen dakika olarak saklanır (19:00 = 1140).
    final dakika = kayit.getInt('hatirlatma');
    if (dakika != null) {
      hatirlatma = TimeOfDay(hour: dakika ~/ 60, minute: dakika % 60);
    }
    // Listeler, her elemanı JSON yazısına çevrilmiş String listesi olarak saklanır.
    skorlar
      ..clear()
      ..addAll([
        for (final s in kayit.getStringList('skorlar') ?? <String>[])
          Skor.fromJson(jsonDecode(s) as Map<String, dynamic>),
      ]);
    kendiSorular
      ..clear()
      ..addAll([
        for (final s in kayit.getStringList('kendiSorular') ?? <String>[])
          KendiSoru.fromJson(jsonDecode(s) as Map<String, dynamic>),
      ]);
  }

  /// Bütün verileri telefona yazar. Veriyi değiştiren her ekran,
  /// değişiklikten sonra bunu çağırır.
  static Future<void> kaydet() async {
    final kayit = await SharedPreferences.getInstance();
    await kayit.setString('oyuncuAdi', oyuncuAdi);
    await kayit.setInt('hatirlatma', hatirlatma.hour * 60 + hatirlatma.minute);
    await kayit.setStringList('skorlar', [
      for (final s in skorlar) jsonEncode(s.toJson()),
    ]);
    await kayit.setStringList('kendiSorular', [
      for (final s in kendiSorular) jsonEncode(s.toJson()),
    ]);
  }
}

const _aylar = [
  'Ocak',
  'Şubat',
  'Mart',
  'Nisan',
  'Mayıs',
  'Haziran',
  'Temmuz',
  'Ağustos',
  'Eylül',
  'Ekim',
  'Kasım',
  'Aralık',
];

/// Tarihi "24 Kasım" biçiminde yazar.
String tarihYazisi(DateTime t) => '${t.day} ${_aylar[t.month - 1]}';
