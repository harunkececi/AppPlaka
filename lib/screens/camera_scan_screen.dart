import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:file_selector/file_selector.dart';

import '../ads/ad_unit_ids.dart';
import '../services/plate_analyzer.dart';
import '../services/history_store.dart';
import 'analysis_screen.dart';

class CameraScanScreen extends StatefulWidget {
  const CameraScanScreen({super.key});

  @override
  State<CameraScanScreen> createState() => _CameraScanScreenState();
}

class _CameraScanScreenState extends State<CameraScanScreen> {
  CameraController? _controller;
  Future<void>? _initializeFuture;
  bool _isProcessing = false;
  final PlateAnalyzer _analyzer = PlateAnalyzer();
  InterstitialAd? _interstitialAd;
  bool _isInterstitialReady = false;
  bool _hasShownPreScanWarning = false;

  String get _interstitialUnitId {
    return AdUnitIds.interstitial();
  }

  @override
  void initState() {
    super.initState();
    _initCamera();
    _loadInterstitial();
  }

  Future<void> _initCamera() async {
    final cameras = await availableCameras();
    final backCamera =
        cameras.firstWhere((c) => c.lensDirection == CameraLensDirection.back);

    _controller = CameraController(
      backCamera,
      ResolutionPreset.high,
      enableAudio: false,
    );

    _initializeFuture = _controller!.initialize();
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _interstitialAd?.dispose();
    _controller?.dispose();
    super.dispose();
  }

  void _loadInterstitial() {
    InterstitialAd.load(
      adUnitId: _interstitialUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          _isInterstitialReady = true;
          debugPrint('AdMob Interstitial: loaded (unitId=$_interstitialUnitId)');
        },
        onAdFailedToLoad: (error) {
          _interstitialAd = null;
          _isInterstitialReady = false;
          debugPrint(
            'AdMob Interstitial: failed to load (unitId=$_interstitialUnitId) -> $error',
          );
        },
      ),
    );
  }

  Future<void> _showInterstitialIfReady() async {
    if (_isInterstitialReady && _interstitialAd != null) {
      _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (ad) {
          ad.dispose();
          _interstitialAd = null;
          _isInterstitialReady = false;
          _loadInterstitial();
          debugPrint('AdMob Interstitial: dismissed');
        },
        onAdFailedToShowFullScreenContent: (ad, error) {
          ad.dispose();
          _interstitialAd = null;
          _isInterstitialReady = false;
          _loadInterstitial();
          debugPrint('AdMob Interstitial: failed to show -> $error');
        },
      );

      await _interstitialAd!.show();
      _isInterstitialReady = false;
    } else {
      _loadInterstitial();
    }
  }

  void _showScanGuide() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Kameradan nasıl okutmalıyım?',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 16),
                  AspectRatio(
                    aspectRatio: 4 / 1,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.black87,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 36,
                            decoration: const BoxDecoration(
                              color: Color(0xFF0052A5),
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(12),
                                bottomLeft: Radius.circular(12),
                              ),
                            ),
                            child: const Center(
                              child: Text(
                                'TR',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Center(
                              child: Container(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 8),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  color: Colors.white,
                                ),
                                child: const Text(
                                  '34 ABC 123',
                                  style: TextStyle(
                                    letterSpacing: 4,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Plakayı ekrandaki yeşil kutunun içine tamamen sığacak ve yatay olacak şekilde hizalayın.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  _GuideStep(
                    icon: Icons.straighten,
                    title: 'Plakayı ortalayın',
                    description:
                        'Plaka tam ortada ve yeşil çerçevenin içinde olacak şekilde telefonu konumlandırın.',
                  ),
                  const SizedBox(height: 12),
                  _GuideStep(
                    icon: Icons.light_mode,
                    title: 'Yeterli ışık olsun',
                    description:
                        'Plaka aydınlık olsun, güçlü yansımalar ve karanlık gölgelerden kaçının.',
                  ),
                  const SizedBox(height: 12),
                  _GuideStep(
                    icon: Icons.stay_current_portrait,
                    title: 'Telefonu sabit tutun',
                    description:
                        'Titremeyi azaltmak için telefonu iki elinizle veya bir destekle sabit tutun.',
                  ),
                  const SizedBox(height: 12),
                  _GuideStep(
                    icon: Icons.center_focus_strong,
                    title: 'Yakın ama net olsun',
                    description:
                        'Plaka okunacak kadar yakın, ancak bulanıklaşmayacak kadar uzaktan kadrajlayın.',
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.check),
                    label: const Text('Anladım'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<bool> _showPreScanWarningIfNeeded() async {
    if (_hasShownPreScanWarning) return true;
    _hasShownPreScanWarning = true;

    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: const Text('Taramadan önce'),
          content: const Text(
            'Daha doğru sonuç için:\n'
            '• Kamerayı plakaya mümkün olduğunca dik tutun (eğik açıdan kaçının).\n'
            '• Plaka temiz ve okunaklı olsun (çamur, toz, yansıma).\n'
            '• Plakayı yeşil çerçevenin içine tam sığdırın.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('İptal'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Devam et'),
            ),
          ],
        );
      },
    );

    return result ?? false;
  }

  Future<void> _captureAndAnalyze() async {
    if (_controller == null || !_controller!.value.isInitialized) return;
    if (_isProcessing) return;

    final shouldContinue = await _showPreScanWarningIfNeeded();
    if (!shouldContinue) return;

    setState(() {
      _isProcessing = true;
    });

    try {
      final picture = await _controller!.takePicture();
      final analysis = await _analyzer.analyzeFromFilePath(picture.path);
      HistoryStore.instance.add(analysis);

      if (!mounted) return;
      await _showInterstitialIfReady();
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => AnalysisScreen(analysis: analysis),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Analiz sırasında hata oluştu: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  Future<void> _pickFromGalleryAndAnalyze() async {
    if (_isProcessing) return;

    setState(() {
      _isProcessing = true;
    });

    try {
      final picked = await openFile(
        acceptedTypeGroups: const [
          XTypeGroup(
            label: 'images',
            extensions: ['jpg', 'jpeg', 'png', 'webp'],
          ),
        ],
      );
      if (picked == null) {
        if (mounted) {
          setState(() {
            _isProcessing = false;
          });
        }
        return;
      }

      final analysis =
          await _analyzer.analyzeFromFilePath(picked.path);
      HistoryStore.instance.add(analysis);

      if (!mounted) return;
      await _showInterstitialIfReady();
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => AnalysisScreen(analysis: analysis),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Galeri analizi hata verdi: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kamera ile Tara'),
        actions: [
          IconButton(
            onPressed: _showScanGuide,
            tooltip: 'Nasıl okutmalıyım?',
            icon: const Icon(Icons.help_outline),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                FutureBuilder<void>(
                  future: _initializeFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.done &&
                        _controller != null &&
                        _controller!.value.isInitialized) {
                      // Kamerayı ekranı mümkün olduğunca dolduracak ve
                      // ortalanmış şekilde göster.
                      return Center(
                        child: FittedBox(
                          fit: BoxFit.cover,
                          child: SizedBox(
                            width: _controller!.value.previewSize!.height,
                            height: _controller!.value.previewSize!.width,
                            child: CameraPreview(_controller!),
                          ),
                        ),
                      );
                    } else if (snapshot.hasError) {
                      return Center(
                        child:
                            Text('Kamera başlatılamadı: ${snapshot.error}'),
                      );
                    } else {
                      return const Center(
                        child: CircularProgressIndicator(),
                      );
                    }
                  },
                ),
                Align(
                  alignment: Alignment.center,
                  child: AspectRatio(
                    aspectRatio: 4 / 1,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: Colors.greenAccent,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Icon(
                  Icons.info_outline,
                  size: 18,
                  color: Colors.grey,
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Kamerayı yatay tutup plakayı yeşil çerçevenin içine tam sığacak şekilde ortalayın. '
                    'Plaka ne kadar düz ve ekranı doldurursa sonuç o kadar sağlıklı olur.',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed:
                          _isProcessing ? null : _captureAndAnalyze,
                      icon: _isProcessing
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child:
                                  CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.camera_alt),
                      label: Text(_isProcessing
                          ? 'Analiz ediliyor...'
                          : 'Kameradan tara'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _isProcessing
                          ? null
                          : _pickFromGalleryAndAnalyze,
                      icon: const Icon(Icons.photo_library),
                      label: const Text('Galeriden seç'),
                    ),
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

class _GuideStep extends StatelessWidget {
  const _GuideStep({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withOpacity(0.08),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ],
    );
  }
}


