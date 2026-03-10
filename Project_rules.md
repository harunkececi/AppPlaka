Flutter ile çalışan bir mobil uygulama geliştirmek istiyorum. Bu uygulama araç plakalarının APP plaka mı yoksa orijinal plaka mı olduğunu analiz edecek.

Uygulama tamamen cihaz içinde çalışacak. Herhangi bir backend API kullanılmayacak.

KULLANILACAK TEKNOLOJİLER

Flutter
Google ML Kit Text Recognition
Camera plugin
Opsiyonel olarak OpenCV veya TensorFlow Lite

UYGULAMA AMACI

Kullanıcı araç plakasını kamera ile okutacak veya manuel olarak girecek.

Uygulama şu kriterlere göre plakanın APP plaka mı yoksa orijinal plaka mı olduğunu analiz edecek:

* Font yapısı
* Karakter aralığı
* TR mavi bandının varlığı
* Vida ve mühür konumları
* Harf kalınlıkları
* Karakter hizalanması

UYGULAMA EKRANLARI

1. Ana Ekran

Butonlar:

* Kamera ile plaka tara
* Manuel plaka gir
* Son analizler

2. Kamera Tarama Ekranı

Özellikler:

* Kamera preview
* Plaka için overlay kutu
* Fotoğraf çek
* Görüntüyü analiz et

3. Analiz Ekranı

Gösterilecek bilgiler:

Plaka:
06 ABC 123

Sonuç:
ORİJİNAL PLAKA
veya
APP PLAKA

Güven oranı:
%82

Analiz detayları:

* Karakter aralığı normal
* TR bandı tespit edildi
* Font standart

veya

* TR bandı bulunamadı
* Font farklı
* Karakter aralığı uyumsuz

ALGORİTMA

1. Kamera ile fotoğraf çek
2. Görüntüden plaka bölgesini tespit et
3. OCR ile plakayı metne çevir
4. Karakter spacing analiz et
5. Font kalınlığını analiz et
6. TR bandını renk analizi ile tespit et
7. Vida noktalarını kontrol et
8. Puanlama yap

Puanlama örneği:

TR bandı varsa +20
Font standartsa +20
Spacing doğruysa +20
Vida konumu doğruysa +20
Karakter hizası doğruysa +20

80 üstü:
ORİJİNAL PLAKA

80 altı:
APP PLAKA

PROJE YAPISI

Flutter klasör yapısını oluştur:

lib/
screens/
services/
utils/
models/

Kodlar temiz ve modüler olsun.

PLUGİNLER

camera
google_mlkit_text_recognition
image
tflite_flutter (opsiyonel)

Kod içinde yorum satırları olsun.

Ayrıca uygulamanın çalıştırılması için gerekli komutları ve kurulum adımlarını yaz.
