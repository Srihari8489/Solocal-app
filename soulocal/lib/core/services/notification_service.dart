import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'api_service.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint('[FCM Background] Handling background message: ${message.messageId}');
}

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  FirebaseMessaging? _fcm;
  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();

  final StreamController<Map<String, dynamic>> _onNotificationTappedController =
      StreamController<Map<String, dynamic>>.broadcast();

  Stream<Map<String, dynamic>> get onNotificationTapped => _onNotificationTappedController.stream;

  String? _fcmToken;
  String? get fcmToken => _fcmToken;
  bool get hasLiveFCM => _fcmToken != null && _fcmToken!.isNotEmpty;

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'soulocal_order_updates',
    'SouLocal Order Updates',
    description: 'Notifications for order status changes and delivery updates',
    importance: Importance.max,
    playSound: true,
    enableVibration: true,
  );

  Future<void> initialize() async {
    // 1. Setup Local Notifications first
    try {
      const initializationSettingsAndroid = AndroidInitializationSettings('@mipmap/ic_launcher');
      const initializationSettingsIOS = DarwinInitializationSettings();
      const initializationSettings = InitializationSettings(
        android: initializationSettingsAndroid,
        iOS: initializationSettingsIOS,
      );

      await _localNotifications.initialize(
        initializationSettings,
        onDidReceiveNotificationResponse: (response) {
          if (response.payload != null && response.payload!.isNotEmpty) {
            try {
              final payloadData = jsonDecode(response.payload!) as Map<String, dynamic>;
              _onNotificationTappedController.add(payloadData);
            } catch (e) {
              debugPrint('[LocalNotification] Error parsing tap payload: $e');
            }
          }
        },
      );

      await _localNotifications
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(_channel);
    } catch (e) {
      debugPrint('[NotificationService] Local notification setup notice: $e');
    }

    // 2. Initialize Firebase Core safely
    try {
      await Firebase.initializeApp();
      _fcm = FirebaseMessaging.instance;
      debugPrint('[Firebase] Firebase.initializeApp() succeeded on client.');

      // Request permissions
      final settings = await _fcm!.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );
      debugPrint('[FCM] User granted permission: ${settings.authorizationStatus}');

      // Register background handler
      FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

      // Fetch Token
      await _fetchAndRegisterToken();

      // Token refresh listener
      _fcm!.onTokenRefresh.listen((newToken) {
        _fcmToken = newToken;
        ApiService.registerDeviceToken(newToken);
      });

      // Foreground message listener
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        debugPrint('[FCM Foreground] Received: ${message.notification?.title} - ${message.notification?.body}');
        _showForegroundNotification(message);
      });

      // Background tap listener
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        debugPrint('[FCM onMessageOpenedApp] Notification clicked: ${message.data}');
        _handleMessagePayload(message.data);
      });

      // Terminated tap check
      final initialMessage = await _fcm!.getInitialMessage();
      if (initialMessage != null) {
        debugPrint('[FCM getInitialMessage] Launched from terminated: ${initialMessage.data}');
        _handleMessagePayload(initialMessage.data);
      }
    } catch (e) {
      debugPrint('[Firebase] Client Firebase notice (running in local notification mode): $e');
    }
  }

  Future<void> _fetchAndRegisterToken() async {
    try {
      if (_fcm != null) {
        _fcmToken = await _fcm!.getToken();
        if (_fcmToken != null) {
          debugPrint('[FCM] Device Token: $_fcmToken');
          await ApiService.registerDeviceToken(_fcmToken!);
        }
      }
    } catch (e) {
      debugPrint('[FCM] Token fetch notice: $e');
    }
  }

  void _showForegroundNotification(RemoteMessage message) {
    final notification = message.notification;
    final data = message.data;

    final title = notification?.title ?? 'SouLocal Update';
    final body = notification?.body ?? 'Your order status has changed';
    final id = message.messageId != null ? message.messageId.hashCode : DateTime.now().millisecondsSinceEpoch ~/ 1000;

    _localNotifications.show(
      id,
      title,
      body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          icon: '@mipmap/ic_launcher',
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
          enableVibration: true,
        ),
      ),
      payload: jsonEncode(data),
    );
  }

  Future<void> showSimulatedNotification({
    required String title,
    required String body,
    required Map<String, dynamic> data,
  }) async {
    // Deduplicate: If live FCM is registered and receiving real push from backend, skip local fallback
    if (hasLiveFCM) {
      debugPrint('[NotificationService] Skipping local simulation because live FCM is active.');
      return;
    }

    await _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          icon: '@mipmap/ic_launcher',
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
          enableVibration: true,
        ),
      ),
      payload: jsonEncode(data),
    );
  }

  void _handleMessagePayload(Map<String, dynamic> data) {
    _onNotificationTappedController.add(data);
  }

  void dispose() {
    _onNotificationTappedController.close();
  }
}
