import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ad_unit_ids.dart';

/// Fullscreen reklamları yönetir. Banner, kendi widget'ında yönetilir.
class AdService extends ChangeNotifier {
  InterstitialAd? _interstitial;
  RewardedAd? _rewarded;

  bool _loadingInterstitial = false;
  bool _loadingRewarded = false;
  bool _disposed = false;

  bool get isInterstitialReady => _interstitial != null;
  bool get isRewardedReady => _rewarded != null;
  bool get isRewardedLoading => _loadingRewarded;

  void loadInterstitial() {
    if (_disposed || _loadingInterstitial || _interstitial != null) return;
    _loadingInterstitial = true;

    InterstitialAd.load(
      adUnitId: AdUnitIds.interstitial,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _loadingInterstitial = false;
          if (_disposed) {
            ad.dispose();
            return;
          }
          _interstitial = ad;
          notifyListeners();
        },
        onAdFailedToLoad: (error) {
          _loadingInterstitial = false;
          debugPrint('Interstitial yüklenemedi: $error');
          _notifyIfActive();
        },
      ),
    );
  }

  /// Reklam hazır değilse kullanıcıyı bekletmeden devam eder.
  void showInterstitial({required VoidCallback onFinished}) {
    if (_disposed) return;
    final ad = _interstitial;
    if (ad == null) {
      onFinished();
      return;
    }

    _interstitial = null; // Bir reklam yalnızca bir kez gösterilir.
    notifyListeners();
    bool finished = false;

    void finish() {
      if (finished) return;
      finished = true;
      if (!_disposed) onFinished();
    }

    ad.fullScreenContentCallback = FullScreenContentCallback<InterstitialAd>(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        finish();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        debugPrint('Interstitial gösterilemedi: $error');
        ad.dispose();
        finish();
      },
    );
    ad.show();
  }

  void loadRewarded() {
    if (_disposed || _loadingRewarded || _rewarded != null) return;
    _loadingRewarded = true;
    notifyListeners();

    RewardedAd.load(
      adUnitId: AdUnitIds.rewarded,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _loadingRewarded = false;
          if (_disposed) {
            ad.dispose();
            return;
          }
          _rewarded = ad;
          notifyListeners();
        },
        onAdFailedToLoad: (error) {
          _loadingRewarded = false;
          debugPrint('Rewarded yüklenemedi: $error');
          _notifyIfActive();
        },
      ),
    );
  }

  void showRewarded({
    required VoidCallback onRewardEarned,
    required VoidCallback onNotEarned,
    required VoidCallback onUnavailable,
  }) {
    if (_disposed) return;

    final ad = _rewarded;
    if (ad == null) {
      onUnavailable();
      loadRewarded();
      return;
    }

    _rewarded = null;
    notifyListeners();
    bool earned = false;
    bool handled = false;

    void finish({required bool couldShow}) {
      if (handled) return;
      handled = true;
      if (_disposed) return;
      if (!couldShow) {
        onUnavailable();
      } else if (earned) {
        onRewardEarned();
      } else {
        onNotEarned();
      }
    }

    ad.fullScreenContentCallback = FullScreenContentCallback<RewardedAd>(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        loadRewarded(); // Sonraki kullanım için yeni reklam iste.
        finish(couldShow: true);
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        debugPrint('Rewarded gösterilemedi: $error');
        ad.dispose();
        loadRewarded();
        finish(couldShow: false);
      },
    );

    ad.show(
      onUserEarnedReward: (ad, reward) {
        // Ödül için kesin sinyal; sadece reklamın kapanması yeterli değil.
        earned = true;
        debugPrint('Kazanılan ödül: ${reward.amount} ${reward.type}');
      },
    );
  }

  void _notifyIfActive() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _interstitial?.dispose();
    _rewarded?.dispose();
    _interstitial = null;
    _rewarded = null;
    super.dispose();
  }
}
