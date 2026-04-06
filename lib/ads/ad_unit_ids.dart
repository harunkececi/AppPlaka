import 'package:flutter/foundation.dart';

class AdUnitIds {
  // Real production ids (your AdMob units)
  static const String _prodBanner = 'ca-app-pub-5604747963074266/8279703129';
  static const String _prodInterstitial = 'ca-app-pub-5604747963074266/6883336330';

  // Google-provided test ids (safe to ship, but should be used only in debug)
  static const String _testBanner = 'ca-app-pub-3940256099942544/6300978111';
  static const String _testInterstitial = 'ca-app-pub-3940256099942544/1033173712';

  // Switch this to true when you want to force Google test ads.
  // For real ads, keep it false and test using a release build.
  static const bool forceTestAds = false;

  static String banner() =>
      (forceTestAds && !kReleaseMode) ? _testBanner : _prodBanner;
  static String interstitial() =>
      (forceTestAds && !kReleaseMode) ? _testInterstitial : _prodInterstitial;
}

