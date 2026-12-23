# Bayrak Avcısı

Bayrağı gösterilen ülkeyi veya ülkenin başkentini süre dolmadan bulmaya dayanan bilgi yarışması.

## Çalıştırma

Proje Android için hazırlanmıştır. Android cihaz veya emülatör bağlıyken:

```bash
flutter pub get
flutter run
```

Veriler `lib/ortak/sahte_veri.dart` içinde tutulur. Oyuncu adı, hatırlatma saati,
skorlar ve kullanıcının eklediği sorular `shared_preferences` ile telefona kaydedilir;
uygulama kapatılıp açılınca geri gelir.
Bayrak resimleri `assets/bayraklar/` klasöründedir, internet gerekmez.

## Modüller ve ekranlar

| Modül | Ekranlar | Dosyalar |
|---|---|---|
| Ortak Çekirdek | Giriş, Ana Menü | `main.dart`, `ortak/` |
| Modül A | Oyun Kurulum, Soru Ekranı, Sonuç Ekranı | `modul_a/` |
| Modül B | Soru Ekle / Düzenle, Kendi Sorularım | `modul_b/` |
| Modül C | Skor Tablosu, Oyuncu Profili | `modul_c/` |
