import 'package:flutter_test/flutter_test.dart';
import 'package:cremen_eatstreet_shop_application/core/services/ad_manager_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AdManagerService', () {
    final adManager = AdManagerService.instance;

    test('has safe and robust fallback defaults', () {
      expect(adManager.enabled, isTrue);
      // Banner is disabled by default per user request ("only full screen 5-sec skip ads")
      expect(adManager.bannerEnabled, isFalse);
      expect(adManager.interstitialEnabled, isTrue);
    });

    test('canShowInterstitial returns false when no ad is preloaded or on desktop/web', () {
      // In a unit test environment (not Android/iOS hardware), canShowInterstitial should safely return false
      expect(adManager.canShowInterstitial, isFalse);
    });

    test('Ad unit IDs resolve properly to fallback test IDs', () {
      expect(adManager.interstitialAdUnitId, isNotEmpty);
      expect(adManager.bannerAdUnitId, isNotEmpty);
    });
  });
}
