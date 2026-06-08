import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class NotificationService {
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  
  // Ganti dengan IP komputer Anda jika testing device real
  // Untuk emulator Android: 10.0.2.2
  // Untuk Windows: localhost atau 127.0.0.1
  static const String baseUrl = 'http://localhost:3000';

  Future<void> initialize() async {
    // Request izin notifikasi
    NotificationSettings settings = await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      print('✅ Izin notifikasi diberikan');
      
      // Dapatkan FCM Token
      String? token = await _firebaseMessaging.getToken();
      print('📱 FCM Token: $token');
      
      // Handler untuk notifikasi saat app di foreground
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        print('📨 Notifikasi diterima: ${message.notification?.title}');
        // Tampilkan dialog di foreground
        // Bisa diintegrasikan dengan GlobalKey atau callback
      });
      
    } else {
      print('❌ Izin notifikasi ditolak');
    }
  }

  Future<String?> getToken() async {
    return await _firebaseMessaging.getToken();
  }

  Future<void> sendNotificationToDevice({
    required String deviceToken,
    required String title,
    required String body,
    Map<String, dynamic>? data,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/send-notification'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'token': deviceToken,
          'title': title,
          'body': body,
          'data': data ?? {},
        }),
      );
      
      if (response.statusCode == 200) {
        print('✅ Notifikasi terkirim via backend');
      } else {
        print('❌ Gagal: ${response.body}');
      }
    } catch (e) {
      print('❌ Error kirim notifikasi: $e');
    }
  }
}