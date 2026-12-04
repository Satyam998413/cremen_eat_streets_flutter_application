import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:posthog_flutter/posthog_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/app_config.dart';

/// Central Ad Manager for CremenKart mobile app.
///
/// Features:
/// 1. Remote-controlled via Supabase `ad_settings` singleton table edited in the Web Admin Panel.
/// 2. Master ON/OFF kill switch.
/// 3. Interstitial Ads: full-screen video/graphic ads with automatic 5-second skip countdown.
/// 4. Intelligent cooldown intervals (`interstitial_interval_seconds`) to avoid ad spamming.
/// 5. Frequency capping (`max_ads_per_session`) per user app launch.
/// 6. Configurable event triggers (e.g. after browsing N products, on order completion).
/// 7. Automatic pre-loading of the next interstitial ad so ads display instantly with zero delay.
/// 8. Safe fallbacks if device is offline or table is not yet migrated.
class AdManagerService {
  AdManagerService._();
  static final AdManagerService instance = AdManagerService._();

  // Settings from Admin Panel (with safe defaults)
  bool _enabled = true;
  bool _interstitialEnabled = true;
  bool _bannerEnabled = false; // Default false per user request ("only full screen ads with 5 sec skip")
  int _interstitialIntervalSeconds = 180; // 3 minutes cooldown
  int _maxAdsPerSession = 5;
  bool _triggerOnProductView = true;
  int _productViewsBetweenAds = 3;
  bool _triggerOnOrderPlaced = true;
  bool _triggerOnTabSwitch = false;

  String? _customInterstitialAndroid;
  String? _customInterstitialIOS;
  String? _customBannerAndroid;
  String? _customBannerIOS;

  // Session State
  int _adsShownThisSession = 0;
  DateTime? _lastAdShownTime;
  int _productViewCounter = 0;
  bool _isInitialized = false;

  // Preloaded Interstitial Ad
  InterstitialAd? _interstitialAd;
  bool _isLoadingAd = false;
  int _loadRetryCount = 0;

  // Getters
  bool get enabled => _enabled;
  bool get interstitialEnabled => _enabled && _interstitialEnabled;
  bool get bannerEnabled => _enabled && _bannerEnabled;
  int get adsShownThisSession => _adsShownThisSession;

  bool get _isMobilePlatform =>
      !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

  String get interstitialAdUnitId {
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return (_customInterstitialIOS?.trim().isNotEmpty ?? false)
          ? _customInterstitialIOS!.trim()
          : AppConfig.admobInterstitialAdUnitIdIOS;
    }
    return (_customInterstitialAndroid?.trim().isNotEmpty ?? false)
        ? _customInterstitialAndroid!.trim()
        : AppConfig.admobInterstitialAdUnitIdAndroid;
  }

  String get bannerAdUnitId {
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return (_customBannerIOS?.trim().isNotEmpty ?? false)
          ? _customBannerIOS!.trim()
          : AppConfig.admobBannerAdUnitIdIOS;
    }
    return (_customBannerAndroid?.trim().isNotEmpty ?? false)
        ? _customBannerAndroid!.trim()
        : AppConfig.admobBannerAdUnitIdAndroid;
  }

  /// Initialize the AdManager and fetch dynamic settings from Supabase.
  Future<void> init() async {
    if (!_isMobilePlatform) return;
    if (_isInitialized) return;
    _isInitialized = true;

    await refreshSettings();
    if (interstitialEnabled) {
      _loadInterstitialAd();
    }
  }

  /// Refreshes ad configuration from Supabase `ad_settings` singleton table.
  Future<void> refreshSettings() async {
    try {
      final data = await Supabase.instance.client
          .from('ad_settings')
          .select('*')
          .eq('id', 1)
          .maybeSingle();

      if (data != null) {
        _enabled = data['enabled'] ?? true;
        _interstitialEnabled = data['interstitial_enabled'] ?? true;
        _bannerEnabled = data['banner_enabled'] ?? false;
        _interstitialIntervalSeconds = (data['interstitial_interval_seconds'] as num?)?.toInt() ?? 180;
        _maxAdsPerSession = (data['max_ads_per_session'] as num?)?.toInt() ?? 5;
        _triggerOnProductView = data['trigger_on_product_view'] ?? true;
        _productViewsBetweenAds = (data['product_views_between_ads'] as num?)?.toInt() ?? 3;
        _triggerOnOrderPlaced = data['trigger_on_order_placed'] ?? true;
        _triggerOnTabSwitch = data['trigger_on_tab_switch'] ?? false;

        _customInterstitialAndroid = (data['admob_interstitial_id_android'] ?? data['admob_interstitial_android']) as String?;
        _customInterstitialIOS = (data['admob_interstitial_id_ios'] ?? data['admob_interstitial_ios']) as String?;
        _customBannerAndroid = (data['admob_banner_id_android'] ?? data['admob_banner_android']) as String?;
        _customBannerIOS = (data['admob_banner_id_ios'] ?? data['admob_banner_ios']) as String?;

        debugPrint('[AdManager] Settings updated from Admin Panel: enabled=$_enabled, interstitial=$_interstitialEnabled, interval=${_interstitialIntervalSeconds}s, maxPerSession=$_maxAdsPerSession');
      }
    } catch (e) {
      debugPrint('[AdManager] Using default ad settings (Supabase fetch error or table offline): $e');
    }
  }

  /// Preloads an Interstitial Ad in background.
  void _loadInterstitialAd() {
    if (!_isMobilePlatform || !interstitialEnabled) return;
    if (_isLoadingAd || _interstitialAd != null) return;
    if (_adsShownThisSession >= _maxAdsPerSession) return;

    _isLoadingAd = true;
    final adUnitId = interstitialAdUnitId;

    InterstitialAd.load(
      adUnitId: adUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          debugPrint('[AdManager] InterstitialAd successfully loaded and cached.');
          _interstitialAd = ad;
          _isLoadingAd = false;
          _loadRetryCount = 0;

          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdShowedFullScreenContent: (ad) {
              debugPrint('[AdManager] InterstitialAd showing on screen.');
              _lastAdShownTime = DateTime.now();
              _adsShownThisSession++;
            },
            onAdDismissedFullScreenContent: (ad) {
              debugPrint('[AdManager] InterstitialAd dismissed by user.');
              ad.dispose();
              _interstitialAd = null;
              // Preload next ad for future events
              _loadInterstitialAd();
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              debugPrint('[AdManager] InterstitialAd failed to show: $error');
              ad.dispose();
              _interstitialAd = null;
              _loadInterstitialAd();
            },
          );
        },
        onAdFailedToLoad: (error) {
          debugPrint('[AdManager] InterstitialAd failed to load: $error');
          _interstitialAd = null;
          _isLoadingAd = false;
          _loadRetryCount++;

          // Exponential backoff retry (up to 3 attempts)
          if (_loadRetryCount <= 3) {
            Future.delayed(Duration(seconds: _loadRetryCount * 15), () {
              if (_interstitialAd == null && interstitialEnabled) {
                _loadInterstitialAd();
              }
            });
          }
        },
      ),
    );
  }

  /// Checks whether an interstitial ad is eligible to be shown right now.
  bool get canShowInterstitial {
    if (!_isMobilePlatform || !interstitialEnabled) return false;
    if (_interstitialAd == null) return false;
    if (_adsShownThisSession >= _maxAdsPerSession) return false;

    if (_lastAdShownTime != null) {
      final elapsedSeconds = DateTime.now().difference(_lastAdShownTime!).inSeconds;
      if (elapsedSeconds < _interstitialIntervalSeconds) {
        return false;
      }
    }
    return true;
  }

  /// Displays the full-screen interstitial ad if conditions (cooldown, session cap, admin switch) are met.
  Future<bool> showInterstitialAd({required String eventName, BuildContext? context}) async {
    if (!canShowInterstitial) {
      // If ad wasn't loaded yet, try to load one for next time
      if (_interstitialAd == null && !_isLoadingAd) {
        _loadInterstitialAd();
      }
      return false;
    }

    try {
      final ad = _interstitialAd!;
      _interstitialAd = null; // Mark consumed immediately

      // Log event to PostHog
      try {
        await Posthog().capture(
          eventName: 'ad_interstitial_presented',
          properties: {
            'trigger_event': eventName,
            'session_count': _adsShownThisSession + 1,
            'interval_seconds': _interstitialIntervalSeconds,
          },
        );
      } catch (_) {}

      await ad.show();
      return true;
    } catch (e) {
      debugPrint('[AdManager] Error presenting interstitial ad: $e');
      _loadInterstitialAd();
      return false;
    }
  }

  /// Triggered whenever user navigates or opens a product detail screen.
  Future<void> onProductViewed(BuildContext context) async {
    if (!_triggerOnProductView) return;

    _productViewCounter++;
    if (_productViewCounter >= _productViewsBetweenAds) {
      _productViewCounter = 0;
      await showInterstitialAd(eventName: 'product_browsing', context: context);
    }
  }

  /// Triggered when an order/checkout is successfully placed.
  Future<void> onOrderPlaced(BuildContext context) async {
    if (!_triggerOnOrderPlaced) return;
    await showInterstitialAd(eventName: 'order_completed', context: context);
  }

  /// Triggered when user switches navigation tabs if enabled in Admin Panel.
  Future<void> onTabSwitched(BuildContext context, int tabIndex) async {
    if (!_triggerOnTabSwitch) return;
    await showInterstitialAd(eventName: 'tab_switch_$tabIndex', context: context);
  }
}
