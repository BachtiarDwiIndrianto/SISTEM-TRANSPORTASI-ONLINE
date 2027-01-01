import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'api_service.dart';
import 'firebase_push_options.dart';

class PushNotificationService {
  PushNotificationService._();

  static final PushNotificationService instance = PushNotificationService._();
  static const _storage = FlutterSecureStorage();
  static const _deviceIdKey = 'push_device_id';
  static const _channelId = 'order_updates';
  static final _localNotifications = FlutterLocalNotificationsPlugin();

  FirebaseMessaging? _messaging;
  StreamSubscription<String>? _tokenSubscription;
  StreamSubscription<RemoteMessage>? _messageSubscription;
  String? _deviceId;
  bool _active = false;

  Future<void> initialize() async {
    if (kIsWeb || _messaging != null) return;
    final options = configuredFirebaseOptions();
    if (options == null) return;
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(options: options);
      }
      _messaging = FirebaseMessaging.instance;
      await _localNotifications.initialize(
        const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
      );
      await _localNotifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.createNotificationChannel(
            const AndroidNotificationChannel(
              _channelId,
              'Pembaruan pesanan',
              description: 'Status pesanan, pembayaran, dan bantuan',
              importance: Importance.high,
            ),
          );
      await _messaging!.setForegroundNotificationPresentationOptions(
        alert: false,
        badge: false,
        sound: false,
      );
      _messageSubscription ??= FirebaseMessaging.onMessage.listen((message) {
        unawaited(_showForegroundNotification(message));
      });
    } catch (_) {
      _messaging = null;
    }
  }

  Future<void> registerForSignedInCustomer() async {
    final messaging = _messaging;
    if (messaging == null ||
        kIsWeb ||
        (!Platform.isAndroid && !Platform.isIOS)) {
      return;
    }
    try {
      final settings = await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      if (settings.authorizationStatus != AuthorizationStatus.authorized &&
          settings.authorizationStatus != AuthorizationStatus.provisional) {
        return;
      }
      _active = true;
      _deviceId ??= await _loadDeviceId();
      final token = await messaging.getToken();
      if (token != null && token.isNotEmpty) await _register(token);
      _tokenSubscription ??= messaging.onTokenRefresh.listen((token) {
        if (_active) unawaited(_register(token));
      });
    } catch (_) {
      // Push is optional; an unavailable Firebase project must not block login.
    }
  }

  Future<void> unregisterSignedInCustomer() async {
    final messaging = _messaging;
    if (!_active || messaging == null) return;
    _active = false;
    await _tokenSubscription?.cancel();
    _tokenSubscription = null;
    try {
      _deviceId ??= await _loadDeviceId();
      await ApiService.instance.notifications.unregisterDeviceToken(_deviceId!);
      await messaging.deleteToken();
    } catch (_) {
      // Session logout still proceeds if the device is offline.
    }
  }

  Future<void> _register(String token) async {
    final deviceId = _deviceId ??= await _loadDeviceId();
    await ApiService.instance.notifications.registerDeviceToken(
      token: token,
      deviceId: deviceId,
      platform: Platform.isIOS ? 'ios' : 'android',
    );
  }

  Future<void> _showForegroundNotification(RemoteMessage message) async {
    final notification = message.notification;
    final title = notification?.title ?? message.data['title']?.toString();
    final body = notification?.body ?? message.data['body']?.toString();
    if (title == null && body == null) return;
    await _localNotifications.show(
      message.messageId?.hashCode ?? DateTime.now().millisecondsSinceEpoch,
      title ?? 'Pembaruan layanan',
      body ?? '',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          'Pembaruan pesanan',
          channelDescription: 'Status pesanan, pembayaran, dan bantuan',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }

  Future<String> _loadDeviceId() async {
    final saved = await _storage.read(key: _deviceIdKey);
    if (saved != null && saved.length >= 8) return saved;
    final random = Random.secure();
    final id = List<int>.generate(
      16,
      (_) => random.nextInt(256),
    ).map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();
    await _storage.write(key: _deviceIdKey, value: id);
    return id;
  }
}
