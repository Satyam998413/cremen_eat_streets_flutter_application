import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/app_config.dart';

/// Central AdMob manager for CremenKart (Banner + Interstitial with Supabase remote config).
class AdManagerService {
  AdManagerService._();
  static final AdManagerService instance = AdManagerService._();

  bool _enabled = true;
  bool _interstitialEnabled = true;
  bool _bannerEnabled = true;
  int _interstitialIntervalSeconds = 180;
  int _maxAdsPerSession = 5;

  String? _customInterstitialAndroid;
  String? _customInterstitialIOS;
  String? _customBannerAndroid;
  String? _customBannerIOS;

  int _adsShownThisSession = 0;
  DateTime? _lastAdShownTime;
  InterstitialAd? _interstitialAd;
  bool _isLoadingAd = false;
  bool _isInitialized = false;

  bool get _isMobile =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  bool get bannerEnabled => _isMobile && _enabled && _bannerEnabled;
  bool get interstitialEnabled =>
      _isMobile && _enabled && _interstitialEnabled;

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

  Future<void> init() async {
    if (!_isMobile || _isInitialized) return;
    _isInitialized = true;
    try {
      await MobileAds.instance.initialize();
    } catch (e) {
      debugPrint('MobileAds.initialize failed: $e');
    }
    await refreshSettings();
    if (interstitialEnabled) {
      _loadInterstitial();
    }
  }

  Future<void> refreshSettings() async {
    try {
      final data = await Supabase.instance.client
          .from('ad_settings')
          .select('*')
          .eq('id', 1)
          .maybeSingle();
      if (data == null) return;
      _enabled = (data['enabled'] as bool?) ?? true;
      _interstitialEnabled = (data['interstitial_enabled'] as bool?) ?? true;
      _bannerEnabled = (data['banner_enabled'] as bool?) ?? true;
      _interstitialIntervalSeconds =
          (data['interstitial_interval_seconds'] as int?) ?? 180;
      _maxAdsPerSession = (data['max_ads_per_session'] as int?) ?? 5;
      _customInterstitialAndroid =
          data['admob_interstitial_id_android'] as String?;
      _customInterstitialIOS = data['admob_interstitial_id_ios'] as String?;
      _customBannerAndroid = data['admob_banner_id_android'] as String?;
      _customBannerIOS = data['admob_banner_id_ios'] as String?;
    } catch (_) {
      // Safe fallback to AppConfig defaults when offline.
    }
  }

  void _loadInterstitial() {
    if (!interstitialEnabled || _isLoadingAd || _interstitialAd != null) return;
    _isLoadingAd = true;
    InterstitialAd.load(
      adUnitId: interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          _isLoadingAd = false;
        },
        onAdFailedToLoad: (_) {
          _interstitialAd = null;
          _isLoadingAd = false;
        },
      ),
    );
  }

  void maybeShowInterstitial({VoidCallback? onComplete}) {
    if (!interstitialEnabled || _adsShownThisSession >= _maxAdsPerSession) {
      onComplete?.call();
      return;
    }
    if (_lastAdShownTime != null &&
        DateTime.now().difference(_lastAdShownTime!).inSeconds <
            _interstitialIntervalSeconds) {
      onComplete?.call();
      return;
    }
    final ad = _interstitialAd;
    if (ad == null) {
      _loadInterstitial();
      onComplete?.call();
      return;
    }
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _interstitialAd = null;
        _loadInterstitial();
        onComplete?.call();
      },
      onAdFailedToShowFullScreenContent: (ad, _) {
        ad.dispose();
        _interstitialAd = null;
        _loadInterstitial();
        onComplete?.call();
      },
    );
    _adsShownThisSession++;
    _lastAdShownTime = DateTime.now();
    _interstitialAd = null;
    ad.show();
  }
}

/// Reusable AdMob banner widget that collapses cleanly when disabled or on web.
class CremenBannerAd extends StatefulWidget {
  const CremenBannerAd({super.key});

  @override
  State<CremenBannerAd> createState() => _CremenBannerAdState();
}

class _CremenBannerAdState extends State<CremenBannerAd> {
  BannerAd? _banner;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    if (!AdManagerService.instance.bannerEnabled) return;
    _banner = BannerAd(
      adUnitId: AdManagerService.instance.bannerAdUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (mounted) setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, _) {
          ad.dispose();
        },
      ),
    )..load();
  }

  @override
  void dispose() {
    _banner?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded || _banner == null) return const SizedBox.shrink();
    return Container(
      alignment: Alignment.center,
      width: _banner!.size.width.toDouble(),
      height: _banner!.size.height.toDouble(),
      child: AdWidget(ad: _banner!),
    );
  }
}
