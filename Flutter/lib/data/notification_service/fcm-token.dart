// ═══════════════════════════════════════════════════════════════
//  lib/data/notification_service/fcm_token_service.dart
// ═══════════════════════════════════════════════════════════════

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../constant/end_points.dart';
import '../../constant/sherd-perfrance/sherd-prefrance.dart';
import 'notification_service.dart';

class FcmTokenService {
  static final FcmTokenService _instance = FcmTokenService._internal();
  factory FcmTokenService() => _instance;
  FcmTokenService._internal();

  final SharedPreference    _pref  = SharedPreference();
  final NotificationService _notif = NotificationService.instance;

  // ✅ بيمنع تسجيل الـ listener أكتر من مرة
  bool _listenerRegistered = false;

  // ── Called right after login succeeds in LoginViewModel ──────────────────
  Future<void> sendTokenToBackend() async {
    try {
      final authToken = await _pref.getToken();     // Bearer auth token
      final fcmToken  = await _notif.getFcmToken(); // Device FCM token (من الـ cache)

      if (authToken == null || authToken.isEmpty) {
        debugPrint('⚠️  FCM skip: no auth token');
        return;
      }
      if (fcmToken == null || fcmToken.isEmpty) {
        debugPrint('⚠️  FCM skip: no FCM token');
        return;
      }

      // ✅ بيبعت التوكن الحالي فوراً
      await _postToken(authToken: authToken, fcmToken: fcmToken);

      // ✅ بيسجّل مرة واحدة بس — لو الـ FCM token اتغير بيبعت الجديد للـ backend
      if (!_listenerRegistered) {
        _listenerRegistered = true;
        _notif.onTokenRefresh.listen((newToken) async {
          final currentAuth = await _pref.getToken();
          if (currentAuth != null && currentAuth.isNotEmpty) {
            debugPrint('🔄 Sending refreshed FCM token to backend...');
            await _postToken(authToken: currentAuth, fcmToken: newToken);
          } else {
            debugPrint('⚠️  FCM refresh skip: user not logged in');
          }
        });
      }
    } catch (e) {
      debugPrint('FCM sendTokenToBackend error: $e');
    }
  }

  // ── POST /api/Notification/save-token ─────────────────────────────────────
  Future<void> _postToken({
    required String authToken,
    required String fcmToken,
  }) async {
    final uri = Uri.parse('${EndPoints.baseUrl}/api/Notification/save-token');

    final response = await http.post(
      uri,
      headers: {
        'Content-Type':  'application/json',
        'Authorization': 'Bearer $authToken', // auth token in header
      },
      body: jsonEncode({
        'token': fcmToken,                    // FCM token in body
      }),
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      debugPrint('✅ FCM token saved to backend: $fcmToken');
    } else {
      debugPrint('❌ FCM token failed [${response.statusCode}]: ${response.body}');
      debugPrint('❌ FCM token sent: $fcmToken');
      debugPrint('❌ Auth token: $authToken');
    }
  }
}