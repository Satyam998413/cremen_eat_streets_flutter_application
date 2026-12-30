/// Central runtime configuration for CremenKart.
///
/// Values default to the production endpoints & IDs configured for
/// CREMEN ENTERPRISES (`https://cremen.in`) and can be overridden at build
/// time via `--dart-define=...`.
class AppConfig {
  AppConfig._();

  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://cremen.in',
  );

  static const supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://xatewivvfedmugurixwh.supabase.co',
  );

  static const supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'sb_publishable_iYyzQLtVJeKYbM0db51rmw_7QgAIlHL',
  );

  /// Firebase `cremen-enterprises` Web OAuth Client ID for native Google Sign-In.
  static const googleWebClientId = String.fromEnvironment(
    'GOOGLE_WEB_CLIENT_ID',
    defaultValue:
        '907808812572-s5oj6ocag3fssgqi5a5snqe8jsbvmu2m.apps.googleusercontent.com',
  );

  static const razorpayKeyId = String.fromEnvironment(
    'RAZORPAY_KEY_ID',
    defaultValue: 'rzp_test_TYPfKKhlOZTsCk',
  );

  // Production AdMob Unit IDs (CremenKart)
  static const admobBannerAdUnitIdAndroid = String.fromEnvironment(
    'ADMOB_BANNER_AD_UNIT_ID_ANDROID',
    defaultValue: 'ca-app-pub-5886022879032493/2251934133',
  );

  static const admobBannerAdUnitIdIOS = String.fromEnvironment(
    'ADMOB_BANNER_AD_UNIT_ID_IOS',
    defaultValue: 'ca-app-pub-5886022879032493/1828941509',
  );

  static const admobInterstitialAdUnitIdAndroid = String.fromEnvironment(
    'ADMOB_INTERSTITIAL_AD_UNIT_ID_ANDROID',
    defaultValue: 'ca-app-pub-5886022879032493/7312689129',
  );

  static const admobInterstitialAdUnitIdIOS = String.fromEnvironment(
    'ADMOB_INTERSTITIAL_AD_UNIT_ID_IOS',
    defaultValue: 'ca-app-pub-5886022879032493/8697747978',
  );
}
