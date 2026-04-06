import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:url_launcher/url_launcher.dart';

import '../ads/ad_unit_ids.dart';
import 'camera_scan_screen.dart';
import 'history_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Üst başlık barı
              Row(
                children: const [
                  Spacer(),
                  Text(
                    'ANA EKRAN',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      letterSpacing: 1.4,
                    ),
                  ),
                  Spacer(),
                ],
              ),
              const SizedBox(height: 24),

              // Uygulama başlık ve açıklaması
              const Text(
                'APP PLAKA ANALİZ',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Araç plakasının orijinal mi, APP plaka mı olduğunu saniyeler içinde kontrol edin.',
                style: TextStyle(
                  color: Colors.white60,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 28),

              // Orta kısımda kamera illüstrasyonu / büyük buton
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 140,
                      height: 140,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFF00D26A),
                          width: 3,
                        ),
                        color: const Color(0xFF111320),
                      ),
                      child: const Icon(
                        Icons.photo_camera_rounded,
                        size: 60,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Yeni sorgu başlat',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Ana aksiyon butonları
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF00D26A),
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const CameraScanScreen(),
                            ),
                          );
                        },
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.photo_camera_rounded, size: 20),
                            SizedBox(width: 8),
                            Text(
                              'KAMERA İLE PLAKA TARA',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white24),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const CameraScanScreen(),
                            ),
                          );
                        },
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.photo_library_outlined, size: 20),
                            SizedBox(width: 8),
                            Text(
                              'GALERİDEN PLAKA SEÇ',
                              style: TextStyle(
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: TextButton(
                        style: TextButton.styleFrom(
                          foregroundColor: const Color(0xFF0064FF),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const HistoryScreen(),
                            ),
                          );
                        },
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.history, size: 18),
                            SizedBox(width: 6),
                            Text(
                              'SORGU GEÇMİŞİ',
                              style: TextStyle(fontSize: 12.5),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Alt küçük bilgi satırı
              const SizedBox(height: 8),
              const Center(
                child: Text(
                  'Son sorgularınıza kolayca ulaşmak için geçmişi kullanın.',
                  style: TextStyle(
                    color: Colors.white30,
                    fontSize: 11,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 4),
              const _HomeBannerAd(),
              const SizedBox(height: 4),
              const Center(
                child: Text(
                  'Bu uygulama yalnızca bilgilendirme amaçlıdır, resmi bir değerlendirme niteliği taşımaz.',
                  style: TextStyle(
                    color: Colors.white38,
                    fontSize: 10,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 4),
              const Center(
                child: Text(
                  'Üretici: TeknoGrid Yapay Zeka Destekli Akıllı Yazılım Çözümleri',
                  style: TextStyle(
                    color: Colors.white24,
                    fontSize: 10,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 2),
              Center(
                child: InkWell(
                  onTap: () async {
                    final uri = Uri.parse('https://teknogrid.com.tr/');
                    if (await canLaunchUrl(uri)) {
                      await launchUrl(uri, mode: LaunchMode.externalApplication);
                    }
                  },
                  child: const Text(
                    'www.teknogrid.com.tr',
                    style: TextStyle(
                      color: Colors.white38,
                      fontSize: 10,
                      decoration: TextDecoration.underline,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeBannerAd extends StatefulWidget {
  const _HomeBannerAd();

  @override
  State<_HomeBannerAd> createState() => _HomeBannerAdState();
}

class _HomeBannerAdState extends State<_HomeBannerAd> {
  BannerAd? _bannerAd;
  bool _isLoaded = false;
  String? _lastError;

  String get _bannerUnitId {
    return AdUnitIds.banner();
  }

  @override
  void initState() {
    super.initState();
    _bannerAd = BannerAd(
      size: AdSize.banner,
      adUnitId: _bannerUnitId,
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          setState(() {
            _isLoaded = true;
          });
          debugPrint('AdMob Banner: loaded (unitId=$_bannerUnitId)');
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          setState(() {
            _lastError = error.toString();
          });
          debugPrint(
            'AdMob Banner: failed to load (unitId=$_bannerUnitId) -> $error',
          );
        },
      ),
      request: const AdRequest(),
    )..load();
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isLoaded || _bannerAd == null) {
      // Debug amaçlı: yüklenmiyorsa en azından yer kaplamasın ama
      // bir önceki hatayı görmek isteyenler için log basılıyor.
      if (_lastError != null) {
        debugPrint('AdMob Banner lastError: $_lastError');
      }
      return const SizedBox(height: 0);
    }

    return SizedBox(
      height: _bannerAd!.size.height.toDouble(),
      width: _bannerAd!.size.width.toDouble(),
      child: AdWidget(ad: _bannerAd!),
    );
  }
}
