import 'premium.dart';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Interstitial ads: pehle se load, zaroorat par turant show.
class Ads {
  // Test ID - release se pehle apna AdMob Interstitial Ad Unit ID lagayein
  static const _unitId = 'ca-app-pub-3940256099942544/1033173712';

  static InterstitialAd? _ad;
  static bool _showing = false;

  /// Users bachche hain, isliye har ad request child-safe hai
  static Future<void> init() async {
    await MobileAds.instance.updateRequestConfiguration(RequestConfiguration(
      ageRestrictedTreatment: AgeRestrictedTreatment.child,
      maxAdContentRating: MaxAdContentRating.g,
    ));
    await MobileAds.instance.initialize();
    _load();
  }

  static void _load() {
    if (Premium.active.value) return;
    InterstitialAd.load(
      adUnitId: _unitId,
      request: const AdRequest(nonPersonalizedAds: true),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          if (_ad != null) {
            ad.dispose();
          } else {
            _ad = ad;
          }
        },
        onAdFailedToLoad: (e) => debugPrint('Ad load fail: $e'),
      ),
    );
  }

  static void showBreak({required VoidCallback onDone}) {
    if (Premium.active.value) {
      onDone();
      return;
    }
    final ad = _ad;
    if (ad == null || _showing) {
      if (ad == null) _load();
      onDone();
      return;
    }
    _ad = null;
    _showing = true;

    void finish(InterstitialAd a) {
      a.dispose();
      _showing = false;
      _load();
      onDone();
    }

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: finish,
      onAdFailedToShowFullScreenContent: (a, _) => finish(a),
    );
    ad.show();
  }
}
