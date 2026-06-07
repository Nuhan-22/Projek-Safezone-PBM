import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

import 'firestore_service.dart';

class NotificationService {
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  static Future<void> initialize() async {
    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    FirebaseMessaging.onMessage.listen((message) {
      debugPrint('FCM message received: ${message.notification?.title} - ${message.notification?.body}');
    });
  }

  static Future<String?> getToken() async {
    return await _messaging.getToken();
  }

  static Future<void> saveTokenForUser(String uid) async {
    final token = await getToken();
    if (token == null || uid.isEmpty) return;
    await FirestoreService().saveDeviceToken(uid, token);
  }
}
