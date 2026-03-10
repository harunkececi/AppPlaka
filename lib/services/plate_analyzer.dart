import 'dart:io';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image/image.dart' as img;

import '../models/plate_analysis.dart';

/// Plakanın APP mi yoksa orijinal mi olduğunu tahmin eden temel servis.
///
/// Bu sınıf, metin tanıma (OCR) sonucu ve görüntüden çıkarılan
/// basit görsel özelliklere göre skor hesaplar.
class PlateAnalyzer {
  PlateAnalyzer() {
    _textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
  }

  late final TextRecognizer _textRecognizer;

  /// Kamera veya galeriden alınan görüntüyü dosya yolundan analiz eder.
  ///
  /// filePath: Görüntü dosyasının yolu
  Future<PlateAnalysis> analyzeFromFilePath(String filePath) async {
    // Görüntüyü yüklüyoruz ve merkezdeki plaka alanına yakın 4:1 oranlı
    // bir kırpma uyguluyoruz. Böylece sadece yeşil çerçevenin içi
    // (plakanın beklenen konumu) üzerinden analiz yapılır.
    final fileBytes = await File(filePath).readAsBytes();
    final decoded = img.decodeImage(fileBytes);

    img.Image? plateRegion;
    if (decoded != null) {
      plateRegion = _cropToPlateRegion(decoded);
    }

    // OCR için mümkünse kırpılmış görüntüyü kullan, yoksa orijinal dosyayı.
    final InputImage inputImage;
    if (plateRegion != null) {
      final tempDir = Directory.systemTemp;
      final tempFile = File(
        '${tempDir.path}/plate_region_${DateTime.now().millisecondsSinceEpoch}.jpg',
      );
      final croppedBytes = img.encodeJpg(plateRegion);
      await tempFile.writeAsBytes(croppedBytes);
      inputImage = InputImage.fromFilePath(tempFile.path);
    } else {
      inputImage = InputImage.fromFilePath(filePath);
    }

    final recognizedText = await _textRecognizer.processImage(inputImage);
    final plateText = _extractPlateText(recognizedText);

    final img.Image? analysisImage = plateRegion ?? decoded;

    // TR bandını, hologramı ve mühürü her zaman orijinal görüntü üzerinden kontrol et.
    // Böylece kırpma sebebiyle sol mavi şerit veya orta hologram/mühür kaybolsa bile tespit çalışır.
    final hasTrBand = decoded != null ? _detectTrBand(decoded) : false;
    final hasHologram = decoded != null ? _detectHologram(decoded) : false;
    final hasSeal = decoded != null ? _detectSeal(decoded) : false;
    final hasStandardSpacing =
        plateText != null ? _analyzeCharacterSpacing(plateText) : false;
    final hasStandardFont = analysisImage != null
        ? _analyzeFontWeight(analysisImage, strictForOriginal: true)
        : false;
    final hasGoodAlignment =
        analysisImage != null ? _analyzeAlignment(analysisImage) : false;

    final result = _score(
      plateText: plateText ?? '',
      hasTrBand: hasTrBand,
      hasStandardSpacing: hasStandardSpacing,
      hasStandardFont: hasStandardFont,
      hasGoodAlignment: hasGoodAlignment,
      hasHologram: hasHologram,
      hasSeal: hasSeal,
    );

    return result;
  }

  /// Metin tanıma sonucundan olası plaka satırını çeker.
  String? _extractPlateText(RecognizedText recognizedText) {
    for (final block in recognizedText.blocks) {
      for (final line in block.lines) {
        final text = line.text.replaceAll(' ', '');
        if (RegExp(r'^[0-9]{2}[A-ZÇĞİÖŞÜ]{1,3}[0-9]{2,4}$').hasMatch(text)) {
          return line.text;
        }
      }
    }
    return recognizedText.text.trim().isEmpty ? null : recognizedText.text;
  }

  /// TR bandını tespit etmeye yönelik basit renk analizi.
  ///
  /// Mantık: Görüntünün sol tarafında (yaklaşık %20 genişlikte) yoğun mavi piksel
  /// var mı diye bakıyoruz. Eşikler bilinçli olarak biraz gevşek tutuldu ki
  /// gerçek plakalarda band daha kolay yakalansın.
  bool _detectTrBand(img.Image image) {
    // KOCAMAN TR alanlarını da daha iyi yakalamak için
    // şeridi genişlettik ve yüksekliği artırdık.
    final bandWidth = (image.width * 0.28).round();
    final sampleHeight = (image.height * 0.8).round();

    int bluePixels = 0;
    int totalSampled = 0;

    for (int y = (image.height - sampleHeight) ~/ 2;
        y < (image.height + sampleHeight) ~/ 2;
        y++) {
      for (int x = 0; x < bandWidth; x++) {
        final pixel = image.getPixel(x, y);
        final r = pixel.r.toDouble();
        final g = pixel.g.toDouble();
        final b = pixel.b.toDouble();

        // Daha toleranslı mavi kontrolü: ton olarak maviye yakın
        // ve parlaklık çok düşük değilse TR bandı kabul et.
        final maxChannel = [r, g, b].reduce((a, b) => a > b ? a : b);
        final minChannel = [r, g, b].reduce((a, b) => a < b ? a : b);
        final chroma = maxChannel - minChannel;
        final lightness = (maxChannel + minChannel) / 2.0;

        bool isBlueTone = false;
        if (chroma > 10) {
          double hue;
          if (maxChannel == r) {
            hue = ((g - b) / chroma) % 6;
          } else if (maxChannel == g) {
            hue = (b - r) / chroma + 2;
          } else {
            hue = (r - g) / chroma + 4;
          }
          hue *= 60; // derece
          if (hue < 0) hue += 360;

          // 180-260 derece arası kabaca "mavi" kabul edelim.
          isBlueTone = hue >= 180 && hue <= 260;
        }

        if (isBlueTone && lightness > 40) {
          bluePixels++;
        }
        totalSampled++;
      }
    }

    if (totalSampled == 0) return false;
    final ratio = bluePixels / totalSampled;
    return ratio > 0.12;
  }

  /// Kameradaki yeşil kutuya benzer 4:1 oranlı merkezi bölgeyi döndürür.
  img.Image _cropToPlateRegion(img.Image image) {
    const targetAspect = 4 / 1;

    int cropWidth = image.width;
    int cropHeight = (cropWidth / targetAspect).round();

    if (cropHeight > image.height) {
      cropHeight = image.height;
      cropWidth = (cropHeight * targetAspect).round();
    }

    final centerX = image.width ~/ 2;
    final centerY = image.height ~/ 2;

    int left = centerX - cropWidth ~/ 2;
    int top = centerY - cropHeight ~/ 2;

    if (left < 0) left = 0;
    if (top < 0) top = 0;
    if (left + cropWidth > image.width) {
      left = image.width - cropWidth;
    }
    if (top + cropHeight > image.height) {
      top = image.height - cropHeight;
    }

    return img.copyCrop(
      image,
      x: left,
      y: top,
      width: cropWidth,
      height: cropHeight,
    );
  }

  /// Plakanın orta bölgesinde yer alan güvenlik hologramını kaba bir şekilde
  /// tespit etmeye çalışır.
  ///
  /// Mantık: Tam merkezde küçük bir dairesel alan ve hemen çevresinde bir halka
  /// alıyoruz. Hologram varsa merkezdeki parlaklık/kontrast, çevresine göre
  /// belirgin şekilde farklı oluyor.
  bool _detectHologram(img.Image image) {
    final centerX = (image.width * 0.5).round();
    final centerY = (image.height * 0.5).round();

    final innerRadius = (image.height * 0.08).round();
    final outerRadius = (image.height * 0.14).round();

    double innerLumaSum = 0;
    int innerCount = 0;

    double ringLumaSum = 0;
    int ringCount = 0;

    for (int y = centerY - outerRadius; y <= centerY + outerRadius; y++) {
      for (int x = centerX - outerRadius; x <= centerX + outerRadius; x++) {
        if (x < 0 || y < 0 || x >= image.width || y >= image.height) {
          continue;
        }

        final dx = x - centerX;
        final dy = y - centerY;
        final dist2 = dx * dx + dy * dy;

        if (dist2 <= innerRadius * innerRadius) {
          final luma = img.getLuminance(image.getPixel(x, y));
          innerLumaSum += luma;
          innerCount++;
        } else if (dist2 <= outerRadius * outerRadius) {
          final luma = img.getLuminance(image.getPixel(x, y));
          ringLumaSum += luma;
          ringCount++;
        }
      }
    }

    if (innerCount == 0 || ringCount == 0) return false;

    final innerAvg = innerLumaSum / innerCount;
    final ringAvg = ringLumaSum / ringCount;

    final diff = (innerAvg - ringAvg).abs();

    // Hologram için daha seçici bir eşik: fark yüksek olmalı ve merkez
    // çevresinden genelde biraz daha parlak olmalı.
    return diff > 18 && innerAvg > ringAvg;
  }

  /// Plakanın alt-orta bölgesinde yer alan mühür/damga desenini kaba bir
  /// şekilde tespit etmeye çalışır.
  ///
  /// Mantık: Holograma benzer ama biraz daha aşağı kaydırılmış daha küçük bir
  /// daireyi ve çevresini örnekliyoruz. Mühür varsa bu bölgedeki parlaklık
  /// çevresine göre anlamlı şekilde farklı oluyor.
  bool _detectSeal(img.Image image) {
    final centerX = (image.width * 0.5).round();
    final centerY = (image.height * 0.6).round();

    // Mühür genelde daha küçük bir kabartma; alanı biraz büyütüp
    // eşiği holograma göre daha esnek tutuyoruz.
    final innerRadius = (image.height * 0.07).round();
    final outerRadius = (image.height * 0.13).round();

    double innerLumaSum = 0;
    int innerCount = 0;

    double ringLumaSum = 0;
    int ringCount = 0;

    for (int y = centerY - outerRadius; y <= centerY + outerRadius; y++) {
      for (int x = centerX - outerRadius; x <= centerX + outerRadius; x++) {
        if (x < 0 || y < 0 || x >= image.width || y >= image.height) {
          continue;
        }

        final dx = x - centerX;
        final dy = y - centerY;
        final dist2 = dx * dx + dy * dy;

        if (dist2 <= innerRadius * innerRadius) {
          final luma = img.getLuminance(image.getPixel(x, y));
          innerLumaSum += luma;
          innerCount++;
        } else if (dist2 <= outerRadius * outerRadius) {
          final luma = img.getLuminance(image.getPixel(x, y));
          ringLumaSum += luma;
          ringCount++;
        }
      }
    }

    if (innerCount == 0 || ringCount == 0) return false;

    final innerAvg = innerLumaSum / innerCount;
    final ringAvg = ringLumaSum / ringCount;

    final diff = (innerAvg - ringAvg).abs();

    // Mühürde merkez çevreye göre genelde biraz daha koyu ve
    // belirgin bir kontrast olur; farkı orta seviye bir eşikle arıyoruz.
    return diff > 10 && innerAvg < ringAvg;
  }

  /// Karakterler arası boşlukları tahmin eder (sadece metne göre kaba kontrol).
  bool _analyzeCharacterSpacing(String plateText) {
    final hasSpaces = plateText.contains(' ');
    final parts = plateText.split(' ').where((p) => p.isNotEmpty).toList();
    if (parts.length < 2) {
      return false;
    }
    return hasSpaces && parts.length >= 2 && parts.length <= 3;
  }

  /// Ortalama piksel parlaklığına göre font kalınlığı hakkında kaba tahmin.
  bool _analyzeFontWeight(img.Image image, {bool strictForOriginal = false}) {
    int darkPixels = 0;
    int totalPixels = 0;

    for (int y = (image.height * 0.2).round();
        y < (image.height * 0.8).round();
        y += 3) {
      for (int x = (image.width * 0.1).round();
          x < (image.width * 0.9).round();
          x += 3) {
        final pixel = image.getPixel(x, y);
        final luma = img.getLuminance(pixel);
        if (luma < 80) {
          darkPixels++;
        }
        totalPixels++;
      }
    }

    if (totalPixels == 0) return false;
    final ratio = darkPixels / totalPixels;

    // APP baskılarda font genelde çok kalın; bunu özellikle yakalamak için
    // yüksek oranları ayrı işaretleyeceğiz.
    final isTooBold = ratio >= 0.45;

    if (strictForOriginal && isTooBold) {
      return false;
    }

    return ratio > 0.15 && ratio < 0.4;
  }

  /// Karakter hizalamasını anlamaya çalışan basit bir istatistik.
  bool _analyzeAlignment(img.Image image) {
    int darkTop = 0;
    int darkCenter = 0;
    int darkBottom = 0;

    final left = (image.width * 0.2).round();
    final right = (image.width * 0.8).round();

    for (int y = (image.height * 0.2).round();
        y < (image.height * 0.8).round();
        y++) {
      for (int x = left; x < right; x++) {
        final pixel = image.getPixel(x, y);
        final luma = img.getLuminance(pixel);
        if (luma < 90) {
          if (y < image.height * 0.4) {
            darkTop++;
          } else if (y < image.height * 0.6) {
            darkCenter++;
          } else {
            darkBottom++;
          }
        }
      }
    }

    final total = darkTop + darkCenter + darkBottom;
    if (total == 0) return false;

    final topRatio = darkTop / total;
    final bottomRatio = darkBottom / total;
    final centerRatio = darkCenter / total;

    // Hafif eğik çekimlerde çok katı olmamak için eşikleri gevşetiyoruz.
    // Temel fikir: merkez bölge baskın olsun, üst–alt farkı da çok büyümesin.
    final verticalDiff = (topRatio - bottomRatio).abs();

    final centerDominant = centerRatio >= 0.4;
    final diffAcceptable = verticalDiff < 0.25;

    return centerDominant && diffAcceptable;
  }

  /// Kriterleri puanlayıp nihai sonucu üretir.
  PlateAnalysis _score({
    required String plateText,
    required bool hasTrBand,
    required bool hasStandardSpacing,
    required bool hasStandardFont,
    required bool hasGoodAlignment,
    required bool hasHologram,
    required bool hasSeal,
  }) {
    int score = 0;
    final details = <String>[];

    if (hasTrBand) {
      score += 17;
      details.add('TR bandı tespit edildi.');
    } else {
      details.add('TR bandı bulunamadı.');
    }

    if (hasStandardFont) {
      score += 17;
      details.add('Font kalınlığı standart görünüyor.');
    } else {
      details.add('Font kalınlığı standart dışı görünüyor.');
    }

    if (hasStandardSpacing) {
      score += 17;
      details.add('Karakter aralığı normal.');
    } else {
      details.add('Karakter aralığı uyumsuz.');
    }

    if (hasGoodAlignment) {
      score += 17;
      details.add('Karakter hizalanması düzgün.');
    } else {
      details.add('Karakter hizalanması dengesiz.');
    }

    if (hasHologram) {
      score += 16;
      details.add('Orta bölgede hologram benzeri desen tespit edildi.');
    } else {
      details.add('Orta bölgede belirgin hologram deseni görülmedi.');
    }

    if (hasSeal) {
      score += 16;
      details.add('Alt orta bölgede mühür/damga benzeri desen tespit edildi.');
    } else {
      details.add('Alt orta bölgede belirgin mühür/damga deseni görülmedi.');
    }

    score = score.clamp(0, 100);

    // Hologram, mühür VE TR bandı birlikte yoksa, her zaman APP olarak işaretle.
    final allowOriginal = hasTrBand && hasHologram && hasSeal;

    final result = allowOriginal && score >= 80
        ? PlateType.original
        : PlateType.app;

    return PlateAnalysis(
      plateText: plateText,
      result: result,
      confidence: score / 100.0,
      details: details,
      createdAt: DateTime.now(),
    );
  }
}

