# APP Plaka Analiz Uygulaması

Bu proje, araç plakalarının **APP plaka mı yoksa orijinal plaka mı** olduğunu cihaz üzerinde analiz eden bir **Flutter** mobil uygulamasıdır.

## Özellikler

- **Kamera ile plaka tarama**
- **Analiz sonucu ekranı**
  - Plaka metni
  - ORİJİNAL / APP sonucu
  - Güven oranı
  - Analiz detayları (TR bandı, font, karakter aralığı, vida konumu, hizalama)
- **Son analizler** ekranı (örnek verilerle)

## Klasör Yapısı

- `lib/main.dart` – Uygulama girişi
- `lib/screens/` – Ekranlar
  - `home_screen.dart` – Ana ekran (kamera, son analizler)
  - `camera_scan_screen.dart` – Kamera ile plaka tarama
  - `analysis_screen.dart` – Analiz sonucu
  - `history_screen.dart` – Son analizler
- `lib/models/plate_analysis.dart` – Analiz sonucu modeli
- `lib/services/plate_analyzer.dart` – ML Kit + görüntü analizi ile puanlama servisi

## Kurulum

1. Flutter kurulu değilse önce kurun:
   - Resmi doküman: <https://docs.flutter.dev/get-started/install>

2. Proje klasörüne gidin:

```bash
cd d:/ozel/AppPlaka
```

3. Gerekli paketleri indirin:

```bash
flutter pub get
```

4. Android cihazda/Emülatörde çalıştırın:

```bash
flutter run
```

> Not: İlk çalıştırmadan önce Android Studio / Xcode üzerinden platform ayarlarını ve gerekli SDK'ları tamamlamanız gerekebilir.

## Kullanılan Paketler

- `camera` – Kamera önizleme ve fotoğraf çekme
- `google_mlkit_text_recognition` – Plaka üzerindeki metni tanıma (OCR)
- `image` – Görüntü üzerinde basit renk/parlaklık analizi
- `tflite_flutter` – (Opsiyonel) Daha gelişmiş modeller için TensorFlow Lite entegrasyonu

## Analiz Algoritması (Özet)

1. Kamera ile plaka fotoğrafı çekilir.
2. **Google ML Kit Text Recognition** ile plaka metni okunur.
3. Resim üzerinde basit görsel analizler yapılır:
   - Sol tarafta **mavi TR bandı** olup olmadığı (renk analizi)
   - Ortalama **font kalınlığı** (karanlık piksel oranı)
   - **Karakter aralığı** (metin formatına göre kaba kontrol)
   - Plakanın sağ/sol uçlarındaki **vida bölgeleri** (koyu dairesel alanlar)
   - **Hizalama** (üst-alt koyu piksel dağılımı)
4. Her kriter için puan verilir:
   - TR bandı: +20
   - Font standart: +20
   - Spacing doğru: +20
   - Vida konumu doğru: +20
   - Karakter hizası doğru: +20
5. Toplam puan:
   - **80 ve üzeri** → ORİJİNAL PLAKA
   - **80 altı** → APP PLAKA

Bu algoritma örnek bir yaklaşımdır; gerçek dünyada daha gelişmiş modeller ve dataset ile iyileştirilebilir.

## İzinler

- Android tarafında `camera` izni gereklidir.
- Gerekirse `AndroidManifest.xml` içinde kamera iznini eklemeyi unutmayın:

```xml
<uses-permission android:name="android.permission.CAMERA" />
```

## Notlar

- Uygulama şu an için **tamamen cihaz içinde** çalışacak şekilde tasarlanmıştır; herhangi bir backend/API kullanılmamaktadır.
- Kod yapısı, ekranlar, servisler ve modeller **modüler** olacak şekilde ayrılmıştır.
