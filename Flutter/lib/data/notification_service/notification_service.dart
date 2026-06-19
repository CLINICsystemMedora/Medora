// ═══════════════════════════════════════════════════════════════
//  lib/core/notifications/notification_service.dart
// ═══════════════════════════════════════════════════════════════

import 'dart:async';
import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

@pragma('vm:entry-point')
Future<void> firebaseBackgroundHandler(RemoteMessage message) async {
  await NotificationService.instance.showLocalNotification(message);
}

class NotificationService {

  // ✅ Singleton مضمون — استخدم .instance مش ()
  static final NotificationService instance = NotificationService._internal();
  factory NotificationService() => instance;
  NotificationService._internal();

  final FirebaseMessaging               _fcm   = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _local = FlutterLocalNotificationsPlugin();

  // ✅ Stream بيبعت إشارة لما تيجي Notification جديدة
  final StreamController<RemoteMessage> _newMessageController =
  StreamController<RemoteMessage>.broadcast();

  Stream<RemoteMessage> get onNewMessage => _newMessageController.stream;

  // ✅ Stream مركزي للـ token refresh — بديل listenToTokenRefresh()
  final StreamController<String> _tokenRefreshController =
  StreamController<String>.broadcast();

  Stream<String> get onTokenRefresh => _tokenRefreshController.stream;

  // ✅ Cache للتوكن — بيتحدث فوراً لما يجي refresh
  String? _cachedToken;

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'appointment_channel',
    'Appointment Notifications',
    description: 'Notifications for your doctor appointments',
    importance: Importance.max,
    playSound: true,
    enableVibration: true,
  );

  Future<void> initialize() async {
    FirebaseMessaging.onBackgroundMessage(firebaseBackgroundHandler);
    await _requestPermission();
    await _createAndroidChannel();
    await _initLocalNotifications();
    _listenForeground();
    FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageTap);
    final RemoteMessage? initial = await _fcm.getInitialMessage();
    if (initial != null) _handleMessageTap(initial);
    if (Platform.isIOS) {
      await _fcm.setForegroundNotificationPresentationOptions(
        alert: true, badge: true, sound: true,
      );
    }
    await printFcmToken();

    // ✅ بيشتغل من أول ما الـ app يبدأ — مش بعد الـ login
    _startTokenRefreshListener();
  }

  // ✅ بيتسجل مرة واحدة بس طول عمر الـ app
  void _startTokenRefreshListener() {
    _fcm.onTokenRefresh.listen((newToken) {
      debugPrint('🔄 FCM token refreshed: $newToken');
      // ✅ بيحدث الـ cache فوراً
      _cachedToken = newToken;
      // ✅ بيبعت event لـ FcmTokenService يبعته للـ backend
      _tokenRefreshController.add(newToken);
    });
  }

  Future<void> _requestPermission() async {
    final settings = await _fcm.requestPermission(
      alert: true, badge: true, sound: true,
      provisional: false, announcement: false,
      carPlay: false, criticalAlert: false,
    );
    debugPrint('FCM permission: ${settings.authorizationStatus}');
  }

  Future<void> _createAndroidChannel() async {
    await _local
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_channel);
  }

  Future<void> _initLocalNotifications() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    await _local.initialize(
      const InitializationSettings(android: android, iOS: ios),
      onDidReceiveNotificationResponse: (details) {
        debugPrint('Local notification tapped: ${details.payload}');
      },
    );
  }

  void _listenForeground() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('✅ FCM foreground: ${message.notification?.title}');
      showLocalNotification(message);
      debugPrint('✅ Stream listeners count: ${_newMessageController.hasListener}');
      _newMessageController.add(message);
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint('✅ FCM opened from background');
      _newMessageController.add(message);
    });
  }

  Future<void> showLocalNotification(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;

    final android = AndroidNotificationDetails(
      _channel.id, _channel.name,
      channelDescription: _channel.description,
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
      icon: '@mipmap/ic_launcher',
    );

    final ios = const DarwinNotificationDetails(
      presentAlert: true, presentBadge: true, presentSound: true,
    );

    await _local.show(
      notification.hashCode,
      notification.title,
      notification.body,
      NotificationDetails(android: android, iOS: ios),
      payload: message.data.toString(),
    );
  }

  void _handleMessageTap(RemoteMessage message) {
    debugPrint('Notification tapped: ${message.data}');
    _newMessageController.add(message);
  }

  Future<String?> getFcmToken() async {
    try {
      // ✅ لو عندنا cached token جديد استخدمه — مش بنرجع للـ SDK ونجيب قديم
      _cachedToken ??= await _fcm.getToken();
      return _cachedToken;
    } catch (e) {
      debugPrint('Error getting FCM token: $e');
      return null;
    }
  }

  Future<void> printFcmToken() async {
    final token = await getFcmToken();
    debugPrint('══════════════════════════════════════');
    debugPrint('FCM TOKEN: $token');
    debugPrint('══════════════════════════════════════');
  }

  // ⚠️ Deprecated — استخدم onTokenRefresh stream بدلها
  // محتفظ بيها عشان ما تكسرش كود قديم
  void listenToTokenRefresh(Function(String token) onNewToken) {
    _fcm.onTokenRefresh.listen(onNewToken);
  }

  Future<void> subscribeToTopic(String topic) async {
    await _fcm.subscribeToTopic(topic);
  }

  Future<void> unsubscribeFromTopic(String topic) async {
    await _fcm.unsubscribeFromTopic(topic);
  }
}