import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ─── Background Handler (top-level, required by Firebase) ─────────────────────
/// MUST be top-level. Called when app is KILLED or BACKGROUND.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  log('FCM Background message received: ${message.messageId}, data: ${message.data}');

  // If the push message has no notification payload (data-only push),
  // Android will not show a notification tray item automatically.
  // We initialize local notifications and display it explicitly.
  if (message.notification == null) {
    await NotificationService.initLocalOnly();
    await NotificationService.showLocalNotification(message);
  }
}

/// Returns true when the FCM message is an order or lead notification.
bool _isOrderOrLeadNotification(RemoteMessage message) {
  final type = (message.data['type'] ??
          message.data['notification_type'] ??
          message.data['event'] ??
          '')
      .toString()
      .toLowerCase();

  // If type is empty, or explicitly matches order/lead/booking keywords
  if (type.isEmpty) return true;

  if (type.contains('order') ||
      type.contains('lead') ||
      type.contains('booking') ||
      type.contains('assign') ||
      type.contains('service') ||
      type.contains('job') ||
      type.contains('new')) {
    return true;
  }

  // Also check notification title / body
  final title = (message.notification?.title ?? message.data['title'] ?? '')
      .toString()
      .toLowerCase();
  final body = (message.notification?.body ??
          message.data['body'] ??
          message.data['message'] ??
          '')
      .toString()
      .toLowerCase();

  if (title.contains('order') ||
      title.contains('lead') ||
      title.contains('booking') ||
      body.contains('order') ||
      body.contains('lead') ||
      body.contains('booking')) {
    return true;
  }

  // Default to true for partner alerts unless explicitly marked as silent/chat
  if (type != 'chat' && type != 'silent') {
    return true;
  }

  return false;
}

// ─── NotificationService ──────────────────────────────────────────────────────
class NotificationService {
  static final FirebaseMessaging _firebaseMessaging =
      FirebaseMessaging.instance;

  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  /// AudioPlayer — used in foreground (app open).
  static final AudioPlayer _audioPlayer = AudioPlayer();
  static Timer? _bellTimer;

  /// Stream emitted whenever an order/lead push notification arrives in foreground
  static final StreamController<RemoteMessage> onLeadNotificationStream =
      StreamController<RemoteMessage>.broadcast();

  // ─── Channel IDs ──────────────────────────────────────────────────────────
  static const String _leadChannelId = 'order_lead_alert_channel_v3';
  static const String _standardChannelId = 'high_importance_channel';

  // ─── Channel 1: Standard (general) ────────────────────────────────────────
  static const AndroidNotificationChannel _standardChannel =
      AndroidNotificationChannel(
        _standardChannelId,
        'General Notifications',
        description: 'Used for general app notifications.',
        importance: Importance.max,
        playSound: true,
      );

  // ─── Channel 2: Order & Lead Alert ────────────────────────────────────────
  static const AndroidNotificationChannel _leadChannel =
      AndroidNotificationChannel(
        _leadChannelId,
        'Order & Lead Alert Notifications',
        description: 'Plays a loud alert sound when an order or lead is assigned.',
        importance: Importance.max,
        playSound: true,
        sound: RawResourceAndroidNotificationSound('lead_alert'),
        enableVibration: true,
      );

  // ─── init (call once from main after Firebase.initializeApp) ─────────────
  static Future<void> init() async {
    await _requestPermission();
    await initLocalOnly();
    await _getFcmToken();

    // Ensure notifications are shown in foreground (alert + sound + badge)
    await _firebaseMessaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    _listenForeground();
    _listenOnMessageOpenedApp();
    await _checkInitialMessage();
  }

  // ─── initLocalOnly (safe for background isolate) ──────────────────────────
  static Future<void> initLocalOnly() async {
    await _initLocalNotifications();
    await _createAndroidChannels();
  }

  // ─── Permission ───────────────────────────────────────────────────────────
  static Future<void> _requestPermission() async {
    final settings = await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    log('Notification permission: ${settings.authorizationStatus}');
  }

  // ─── Local Notifications Init ─────────────────────────────────────────────
  static Future<void> _initLocalNotifications() async {
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    await _localNotifications.initialize(
      const InitializationSettings(android: androidSettings, iOS: iosSettings),
      onDidReceiveNotificationResponse: (NotificationResponse response) async {
        await _stopBell();
        if (response.payload != null && response.payload!.isNotEmpty) {
          try {
            final data = jsonDecode(response.payload!);
            log('Notification tapped. Payload: $data');
          } catch (_) {}
        }
      },
    );
  }

  // ─── Create Android Channels ──────────────────────────────────────────────
  static Future<void> _createAndroidChannels() async {
    if (!Platform.isAndroid) return;
    final plugin = _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await plugin?.createNotificationChannel(_standardChannel);
    await plugin?.createNotificationChannel(_leadChannel);
  }

  // ─── Show Local Notification ──────────────────────────────────────────────
  static Future<void> showLocalNotification(RemoteMessage message) async {
    final title = message.notification?.title ??
        message.data['title'] ??
        'New Order Received!';
    final body = message.notification?.body ??
        message.data['body'] ??
        message.data['message'] ??
        'You have a new order assignment.';

    final isOrderOrLead = _isOrderOrLeadNotification(message);

    final androidDetails = AndroidNotificationDetails(
      isOrderOrLead ? _leadChannelId : _standardChannelId,
      isOrderOrLead
          ? 'Order & Lead Alert Notifications'
          : 'General Notifications',
      channelDescription: isOrderOrLead
          ? 'Plays a loud alert sound when an order or lead is assigned.'
          : 'Used for general app notifications.',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      sound: isOrderOrLead
          ? const RawResourceAndroidNotificationSound('lead_alert')
          : null,
      enableVibration: true,
      vibrationPattern: Int64List.fromList([0, 500, 200, 500]),
      icon: '@mipmap/ic_launcher',
    );

    final notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        sound: isOrderOrLead ? 'lead_alert.wav' : null,
      ),
    );

    final notificationId =
        DateTime.now().millisecondsSinceEpoch.remainder(100000);
    await _localNotifications.show(
      notificationId,
      title,
      body,
      notificationDetails,
      payload: jsonEncode(message.data),
    );
  }

  // ─── FCM Token ────────────────────────────────────────────────────────────
  static Future<void> _getFcmToken() async {
    try {
      final token = await _firebaseMessaging.getToken();
      log('FCM TOKEN: $token');
      if (token != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('fcmToken', token);
      }
    } catch (e) {
      log('Error getting FCM token: $e');
    }

    _firebaseMessaging.onTokenRefresh.listen((newToken) async {
      log('FCM TOKEN REFRESHED: $newToken');
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('fcmToken', newToken);
    });
  }

  // ─── Foreground Listener ──────────────────────────────────────────────────
  /// App is OPEN — FCM delivers via onMessage stream.
  static void _listenForeground() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      log('FOREGROUND FCM MESSAGE — title: ${message.notification?.title}, data: ${message.data}');

      // 1. Always display local notification banner in foreground with custom channel
      await showLocalNotification(message);

      // 2. If it's an order or lead notification, play looping bell sound via AudioPlayer & notify UI
      if (_isOrderOrLeadNotification(message)) {
        onLeadNotificationStream.add(message);
        await _startBell();
      }
    });
  }

  // ─── Background Opened Listener ───────────────────────────────────────────
  static void _listenOnMessageOpenedApp() {
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) async {
      await _stopBell();
      await _handleNotificationClick(message);
    });
  }

  // ─── Initial Message (app launched from killed via notification tap) ───────
  static Future<void> _checkInitialMessage() async {
    final RemoteMessage? msg = await FirebaseMessaging.instance
        .getInitialMessage();
    if (msg != null) {
      await _handleNotificationClick(msg);
    }
  }

  // ─── Bell (AudioPlayer) — foreground only ─────────────────────────────────
  /// Plays the loud alert for 8 seconds (loops) while app is open.
  static Future<void> _startBell() async {
    try {
      log('🔔 _startBell() called — playing alert sound');
      _bellTimer?.cancel();
      await _audioPlayer.stop();

      // Configure audio context to use ALARM / NOTIFICATION stream at max volume
      await _audioPlayer.setAudioContext(
        AudioContext(
          android: const AudioContextAndroid(
            isSpeakerphoneOn: true,
            stayAwake: true,
            contentType: AndroidContentType.sonification,
            usageType: AndroidUsageType.alarm,
            audioFocus: AndroidAudioFocus.gainTransientExclusive,
          ),
          iOS: AudioContextIOS(
            category: AVAudioSessionCategory.playback,
            options: {
              AVAudioSessionOptions.duckOthers,
              AVAudioSessionOptions.defaultToSpeaker,
            },
          ),
        ),
      );

      await _audioPlayer.setVolume(1.0);
      await _audioPlayer.setReleaseMode(ReleaseMode.loop);

      try {
        await _audioPlayer.play(AssetSource('sounds/lead_alert.mp3'));
        log('🔔 Alert started playing successfully (mp3)');
      } catch (mp3Error) {
        log('🔔 MP3 play error ($mp3Error), falling back to WAV...');
        await _audioPlayer.play(AssetSource('sounds/lead_alert.wav'));
        log('🔔 Alert started playing successfully (wav)');
      }

      _bellTimer = Timer(const Duration(seconds: 8), () async {
        await _stopBell();
      });
    } catch (e) {
      log('🔔 Alert play error: $e');
    }
  }

  static Future<void> _stopBell() async {
    _bellTimer?.cancel();
    _bellTimer = null;
    try {
      await _audioPlayer.stop();
    } catch (_) {}
  }

  // ─── Notification Click Handler ───────────────────────────────────────────
  static Future<void> _handleNotificationClick(RemoteMessage message) async {
    log('Notification clicked. Data: ${message.data}');
  }
}
