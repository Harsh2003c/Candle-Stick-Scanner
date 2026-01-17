import 'dart:async';
import 'dart:io';

import 'package:css_flutter/Utils/InjectPackageName.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdService {

  InterstitialAd? _interstitialAd;
  RewardedAd? _rewardedAd;

  static String _androidBannerAdUnitId = '';
  static String _iosBannerAdUnitId = '';
  static String _androidInterstitialAdUnitId = '';
  static String _iosInterstitialAdUnitId = '';
  static String _androidRewardAdUnitId = '';
  static String _iosRewardAdUnitId = '';

  Future<void> initGoogleMobileAds() async {
    await MobileAds.instance.initialize();
    if (!Constant.isAdBlocked) {
      preLoadInterstitialAd();
      preLoadRewardAd();
    }
  }

  static void setAdUnitIds({
    required String androidBannerAdUnitId,
    required String iosBannerAdUnitId,
    required String androidInterstitialAdUnitId,
    required String iosInterstitialAdUnitId,
    required String androidRewardAdUnitId,
    required String iosRewardAdUnitId,
  }) {
    _androidBannerAdUnitId = androidBannerAdUnitId;
    _iosBannerAdUnitId = iosBannerAdUnitId;
    _androidInterstitialAdUnitId = androidInterstitialAdUnitId;
    _iosInterstitialAdUnitId = iosInterstitialAdUnitId;
    _androidRewardAdUnitId = androidRewardAdUnitId;
    _iosRewardAdUnitId = iosRewardAdUnitId;
  }

  static String get bannerAdUnitId {
    if (Platform.isAndroid) {
      return _androidBannerAdUnitId;
    } else if (Platform.isIOS) {
      return _iosBannerAdUnitId;
    } else {
      throw UnsupportedError('Unsupported platform');
    }
  }

  static String get interstitialAdUnitId {
    if (Platform.isAndroid) {
      return _androidInterstitialAdUnitId;
    } else if (Platform.isIOS) {
      return _iosInterstitialAdUnitId;
    } else {
      throw UnsupportedError("Unsupported platform");
    }
  }

  static String get rewardAdUnitId {
    if (Platform.isAndroid) {
      return _androidRewardAdUnitId;
    } else if (Platform.isIOS) {
      return _iosRewardAdUnitId;
    } else {
      throw UnsupportedError("Unsupported platform");
    }
  }

  Future<void> preLoadInterstitialAd({Function? onAdLoaded}) async {
    await InterstitialAd.load(
      adUnitId: interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (InterstitialAd ad) {
          _interstitialAd = ad;
          _interstitialAd!.setImmersiveMode(true);
          if (onAdLoaded != null) {
            onAdLoaded();
          }
        },
        onAdFailedToLoad: (LoadAdError error) {

        },
      ),
    );
  }

  Future<void> preLoadRewardAd({Function? onAdLoaded}) async {
    await RewardedAd.load(
        adUnitId: rewardAdUnitId,
        request: const AdRequest(),
        rewardedAdLoadCallback: RewardedAdLoadCallback(
          // Called when an ad is successfully received.
          onAdLoaded: (ad) {
            _rewardedAd = ad;
            if (onAdLoaded != null) {
              onAdLoaded();
            }
          },
          // Called when an ad request failed.
          onAdFailedToLoad: (LoadAdError error) {

          },
        )
    );
  }

  Future<void> showInterstitialAd({Function? onAdDismissed}) async {
    if (Constant.isAdBlocked) {
      if (onAdDismissed != null) {
        onAdDismissed();
      }
      printLog(tag: 'AdService', msg: 'Ads are blocked.');
      return;
    }
    if (_interstitialAd == null) {
      // printLog(tag: 'AdService', msg: 'Interstitial ad is not loaded yet.');
      await preLoadInterstitialAd(
        onAdLoaded: () {
          showInterstitialAd(onAdDismissed: onAdDismissed);
        }
      ).timeout(Duration(seconds: 2), onTimeout: () {
        if (onAdDismissed != null) {
          onAdDismissed();
        }
      });
      return;
    } else {
      _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
        // Called when the ad showed the full screen content.
          onAdShowedFullScreenContent: (ad) {},
          // Called when an impression occurs on the ad.
          onAdImpression: (ad) {},
          // Called when the ad failed to show full screen content.
          onAdFailedToShowFullScreenContent: (ad, err) {
            // Dispose the ad here to free resources.
            ad.dispose();
            _interstitialAd!.dispose();
            _interstitialAd = null; // Clear the ad reference
            preLoadInterstitialAd(); // Load a new ad for next time
          },
          // Called when the ad dismissed full screen content.
          onAdDismissedFullScreenContent: (ad) {
            // Dispose the ad here to free resources.
            ad.dispose();
            _interstitialAd!.dispose();
            _interstitialAd = null; // Clear the ad reference
            preLoadInterstitialAd(); // Load a new ad for next time
            if (onAdDismissed != null) {
              onAdDismissed();
            }
          },
          // Called when a click is recorded for an ad.
          onAdClicked: (ad) {}
      );
      _interstitialAd!.show();
    }
  }

  Future<void> showRewardAd({
    Function? onAdDismissed,
    Function? onRewardEarned,
  }) async {
    if (Constant.isAdBlocked) {
      if (onRewardEarned != null) {
        onRewardEarned();
      }
      printLog(tag: 'AdService', msg: 'Ads are blocked.');
      return;
    }
    if (_rewardedAd == null) {
      printLog(tag: 'AdService', msg: 'RewardAd ad is not loaded yet.');
      await preLoadRewardAd(
        onAdLoaded: () {
          showRewardAd(onAdDismissed: onAdDismissed, onRewardEarned: onRewardEarned);
        }
      ).timeout(Duration(seconds: 2), onTimeout: () {
        if (onAdDismissed != null) {
          onAdDismissed();
        }
      });
    } else {
      _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
        // Called when the ad showed the full screen content.
          onAdShowedFullScreenContent: (ad) {},
          // Called when an impression occurs on the ad.
          onAdImpression: (ad) {},
          // Called when the ad failed to show full screen content.
          onAdFailedToShowFullScreenContent: (ad, err) {
            // Dispose the ad here to free resources.
            ad.dispose();
            _rewardedAd!.dispose();
            _rewardedAd = null; // Clear the ad reference
            preLoadRewardAd(); // Load a new ad for next time
          },
          // Called when the ad dismissed full screen content.
          onAdDismissedFullScreenContent: (ad) {
            // Dispose the ad here to free resources.
            ad.dispose();
            _rewardedAd!.dispose();
            _rewardedAd = null; // Clear the ad reference
            preLoadRewardAd(); // Load a new ad for next time
            if (onAdDismissed != null) {
              onAdDismissed();
            }
          },
          // Called when a click is recorded for an ad.
          onAdClicked: (ad) {}
      );

      _rewardedAd!.show(
        onUserEarnedReward: (ad, reward) {
          printLog(tag: 'onUserEarnedReward', msg: '${reward.type} - ${reward.amount}');
          if (onRewardEarned != null) {
            onRewardEarned();
          }
        },
      );
    }
  }

  Future<BannerAd> loadBannerAd({
    required String adUnitId,
    required AdRequest request,
    required BannerAdSize bannerAdSize,
  }) async {
    final completer = Completer<BannerAd>();

    final adSizeMap = {
      // BannerAdSize.small: AdSize.banner,
      BannerAdSize.small: await AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(MediaQuery.sizeOf(Get.context!).width.truncate()),
      BannerAdSize.medium: AdSize.largeBanner,
      BannerAdSize.large: AdSize.mediumRectangle,
      BannerAdSize.fullBanner: AdSize.fullBanner,
      BannerAdSize.expanded: AdSize.leaderboard,
    };

    AdSize adSize = adSizeMap[bannerAdSize] ?? AdSize.banner;

    // printLog(tag: 'adSize', msg: '${adSize.height}');

    final bannerAd = BannerAd(
      adUnitId: adUnitId,
      size: adSize,
      request: request,
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          completer.complete(ad as BannerAd);
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          completer.completeError(error);
        },
      ),
    );

    bannerAd.load();
    return completer.future;
  }

  static void showConsentUMP() {
    final params = ConsentRequestParameters();
    ConsentInformation.instance.requestConsentInfoUpdate(params, () async {
      if (await ConsentInformation.instance.isConsentFormAvailable()) {
        loadForm();
      }
    },
          (FormError error) {
        // Handle the error
      },
    );
  }

  static void loadForm() {
    ConsentForm.loadConsentForm((ConsentForm consentForm) async {
      var status = await ConsentInformation.instance.getConsentStatus();
      if (status == ConsentStatus.required) {
        consentForm.show((FormError? formError) {
          loadForm();
        },
        );
      }
    }, (formError) {
      // Handle the error
    },
    );
  }

}
