import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

/// Top-level background FCM handler required by `firebase_messaging`.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }
    debugPrint('FCM background message: ${message.messageId}');
  } catch (e) {
    debugPrint('FCM background init skipped: $e');
  }
}

/// Manages Firebase Core, Google Analytics (GA4), and Push Notifications (FCM).
class FirebaseService {
  FirebaseService._();
  static final FirebaseService instance = FirebaseService._();

  bool _initialized = false;
  bool get isAvailable => _initialized;

  FirebaseAnalytics? get analytics =>
      _initialized ? FirebaseAnalytics.instance : null;

  FirebaseAnalyticsObserver? get navigatorObserver => _initialized
      ? FirebaseAnalyticsObserver(analytics: FirebaseAnalytics.instance)
      : null;

  String? _fcmToken;
  String? get fcmToken => _fcmToken;

  Future<void> init() async {
    if (kIsWeb) return;
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
      _initialized = true;
      await _setupMessaging();
    } catch (e) {
      // Safe fallback when google-services.json / GoogleService-Info.plist
      // has not been placed yet.
      _initialized = false;
      debugPrint('FirebaseService.init skipped: $e');
    }
  }

  Future<void> _setupMessaging() async {
    try {
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      await messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );
      messaging.onRegistered.listen((token) {
        _fcmToken = token;
        debugPrint('FCM Token registered: $_fcmToken');
      });

      await messaging.subscribeToTopic('cremenkart_offers');

      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        debugPrint('FCM foreground message: ${message.notification?.title}');
      });
    } catch (e) {
      debugPrint('FCM setup warning: $e');
    }
  }

  Future<void> logLogin({String method = 'google'}) async {
    if (!_initialized) return;
    try {
      await FirebaseAnalytics.instance.logLogin(loginMethod: method);
    } catch (_) {}
  }

  Future<void> logAddToCart({
    required String itemId,
    required String itemName,
    required double price,
  }) async {
    if (!_initialized) return;
    try {
      await FirebaseAnalytics.instance.logAddToCart(
        currency: 'INR',
        value: price,
        items: [
          AnalyticsEventItem(
            itemId: itemId,
            itemName: itemName,
            price: price,
            quantity: 1,
          ),
        ],
      );
    } catch (_) {}
  }

  Future<void> logPurchase({
    required String transactionId,
    required double total,
  }) async {
    if (!_initialized) return;
    try {
      await FirebaseAnalytics.instance.logPurchase(
        currency: 'INR',
        transactionId: transactionId,
        value: total,
      );
    } catch (_) {}
  }
}
