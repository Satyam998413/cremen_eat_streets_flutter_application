import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../services/ad_manager_service.dart';

/// AdMob is Android/iOS-only — the plugin has no web or desktop
/// implementation, so every other platform must render nothing.
bool get _adsSupportedOnThisPlatform =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS) &&
    AdManagerService.instance.bannerEnabled;

String get _bannerAdUnitId => AdManagerService.instance.bannerAdUnitId;

/// A persistent, screen-width anchored adaptive banner ad.
///
/// Renders nothing until the ad has loaded, and nothing at all on platforms
/// AdMob doesn't support (web, Windows, macOS, Linux).
class BannerAdWidget extends StatefulWidget {
  const BannerAdWidget({super.key});

  @override
  State<BannerAdWidget> createState() => _BannerAdWidgetState();
}

class _BannerAdWidgetState extends State<BannerAdWidget> {
  BannerAd? _bannerAd;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_adsSupportedOnThisPlatform && _bannerAd == null) {
      _loadAd();
    }
  }

  Future<void> _loadAd() async {
    try {
      if (!mounted) return;
      final width = MediaQuery.sizeOf(context).width.truncate();
      if (width <= 0) return;
      final size = await AdSize.getLargeAnchoredAdaptiveBannerAdSizeWithOrientation(Orientation.portrait, width);
      if (size == null || !mounted) return;

      final ad = BannerAd(
        adUnitId: _bannerAdUnitId,
        size: size,
        request: const AdRequest(),
        listener: BannerAdListener(
          onAdLoaded: (ad) {
            if (!mounted) {
              ad.dispose();
              return;
            }
            setState(() => _bannerAd = ad as BannerAd);
          },
          onAdFailedToLoad: (ad, error) {
            debugPrint('BannerAd failed to load: $error');
            ad.dispose();
            if (mounted) {
              setState(() => _bannerAd = null);
            }
          },
        ),
      );
      await ad.load();
    } catch (e) {
      debugPrint('BannerAd _loadAd error: $e');
    }
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!AdManagerService.instance.bannerEnabled) return const SizedBox.shrink();
    final ad = _bannerAd;
    if (ad == null) return const SizedBox.shrink();
    return SafeArea(
      top: false,
      child: SizedBox(
        width: ad.size.width.toDouble(),
        height: ad.size.height.toDouble(),
        child: AdWidget(ad: ad),
      ),
    );
  }
}
