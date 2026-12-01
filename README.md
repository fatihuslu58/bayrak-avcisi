# Bayrak Avcısı

Bayrağı gösterilen ülkeyi veya ülkenin başkentini süre dolmadan bulmaya dayanan bilgi yarışması.

## Çalıştırma

```bash
flutter pub get
flutter run
```

Veritabanı henüz yok; veriler `lib/ortak/sahte_veri.dart` içinde bellekte tutulur.
Bayrak resimleri `assets/bayraklar/` klasöründedir, internet gerekmez.

## Modüller ve ekranlar

| Modül | Ekranlar | Dosyalar |
|---|---|---|
| Ortak Çekirdek | Giriş, Ana Menü | `main.dart`, `ortak/` |
| Modül A | Oyun Kurulum, Soru Ekranı, Sonuç Ekranı | `modul_a/` |
| Modül B | Soru Ekle / Düzenle, Kendi Sorularım | `modul_b/` |
| Modül C | Skor Tablosu, Oyuncu Profili | `modul_c/` |
