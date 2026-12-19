import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:okji_partner_service/Constant/api.dart';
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

/// Returns true ONLY when the FCM message is a new broadcast lead notification.
/// Normal stage notifications (cancelled, status updates, general) return false
/// so they play the default system notification sound.
bool _isOrderOrLeadNotification(RemoteMessage message) {
  final type = (message.data['type'] ??
          message.data['notification_type'] ??
          message.data['event'] ??
          '')
      .toString()
      .trim()
      .toLowerCase();

  if (type.isNotEmpty) {
    if (type == 'partner_new_lead' ||
        type == 'new_lead' ||
        type.contains('new_lead') ||
        type.contains('broadcast')) {
      return true;
    }
    return false;
  }

  // Fallback check on title / body if data.type is omitted
  final title = (message.notification?.title ?? message.data['title'] ?? '')
      .toString()
      .toLowerCase();
  final body = (message.notification?.body ??
          message.data['body'] ??
          message.data['message'] ??
          '')
      .toString()
      .toLowerCase();

  if (title.contains('cancel') ||
      title.contains('complete') ||
      body.contains('cancelled')) {
    return false;
  }

  if (title.contains('new paid lead') ||
      title.contains('new lead') ||
      title.contains('new booking') ||
      body.contains('available in pincode') ||
      body.contains('tap to accept')) {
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
  static AudioPlayer? _audioPlayer;
  static Timer? _bellTimer;
  static bool _isInitialized = false;
  static bool _audioContextConfigured = false;
  static final Map<String, int> _recentNotifications = {};

  static final AudioContext _bellAudioContext = AudioContext(
    android: const AudioContextAndroid(
      isSpeakerphoneOn: false,
      stayAwake: false,
      contentType: AndroidContentType.sonification,
      usageType: AndroidUsageType.notificationRingtone,
      audioFocus: AndroidAudioFocus.none,
    ),
    iOS: AudioContextIOS(
      category: AVAudioSessionCategory.playback,
      options: const {
        AVAudioSessionOptions.mixWithOthers,
      },
    ),
  );

  static bool _isDuplicateMessage(RemoteMessage message) {
    final now = DateTime.now().millisecondsSinceEpoch;
    _recentNotifications.removeWhere((_, ts) => now - ts > 15000);

    final type = (message.data['type'] ?? '').toString();
    final bookingId = (message.data['bookingId'] ?? message.data['referenceId'] ?? '').toString();
    final title = (message.notification?.title ?? message.data['title'] ?? '').toString();
    final body = (message.notification?.body ?? message.data['body'] ?? '').toString();
    final dedupKey = bookingId.isNotEmpty
        ? '$type|$bookingId|$title'
        : '${message.messageId ?? ''}|$type|$title|$body';

    if (dedupKey.replaceAll('|', '').isEmpty) return false;
    final prevTs = _recentNotifications[dedupKey];
    if (prevTs != null && now - prevTs <= 15000) {
      log('Skipping duplicate FCM notification: $dedupKey');
      return true;
    }
    _recentNotifications[dedupKey] = now;
    return false;
  }

  /// Stream emitted whenever an order/lead push notification arrives in foreground
  static final StreamController<RemoteMessage> onLeadNotificationStream =
      StreamController<RemoteMessage>.broadcast();

  // ─── Channel IDs ──────────────────────────────────────────────────────────
  static const String _broadcastBeepChannelId = 'okji_broadcast_beep_v6';
  static const String _legacyBroadcastChannelV5 = 'okji_broadcast_beep_v5';
  static const String _legacyBroadcastChannelV4 = 'okji_broadcast_beep_v4';
  static const String _okjiOrderChannelId = 'okji_order_channel';
  static const String _leadChannelId = 'order_lead_alert_channel_v3';
  static const String _standardChannelId = 'high_importance_channel';

  // ─── Channel 1: Standard (general / normal stage default sound) ───────────
  static const AndroidNotificationChannel _standardChannel =
      AndroidNotificationChannel(
        _standardChannelId,
        'General Notifications',
        description: 'Used for normal stage and general app notifications with default sound.',
        importance: Importance.max,
        playSound: true,
        enableVibration: true,
      );

  // ─── Channel 2: Broadcast Lead Beep Channel (fresh channel ID) ────────────
  static const AndroidNotificationChannel _broadcastBeepChannel =
      AndroidNotificationChannel(
        _broadcastBeepChannelId,
        'New Lead Broadcast Alerts',
        description: 'Plays the custom beep alert sound when a new broadcast lead arrives.',
        importance: Importance.max,
        playSound: true,
        sound: RawResourceAndroidNotificationSound('beep'),
        audioAttributesUsage: AudioAttributesUsage.notificationRingtone,
        enableVibration: true,
      );

  // ─── Channel 3: Legacy OKJI Order Beep Channel ────────────────────────────
  static const AndroidNotificationChannel _okjiOrderChannel =
      AndroidNotificationChannel(
        _okjiOrderChannelId,
        'Order & Lead Beep Alerts',
        description: 'Plays the custom beep alert sound when a new order or lead arrives.',
        importance: Importance.max,
        playSound: true,
        sound: RawResourceAndroidNotificationSound('beep'),
        audioAttributesUsage: AudioAttributesUsage.notificationRingtone,
        enableVibration: true,
      );

  // ─── Channel 4: Order & Lead Alert (legacy fallback) ──────────────────────
  static const AndroidNotificationChannel _leadChannel =
      AndroidNotificationChannel(
        _leadChannelId,
        'Order & Lead Alert Notifications',
        description: 'Plays a loud alert sound when an order or lead is assigned.',
        importance: Importance.max,
        playSound: true,
        sound: RawResourceAndroidNotificationSound('beep'),
        audioAttributesUsage: AudioAttributesUsage.notificationRingtone,
        enableVibration: true,
      );

  // ─── init (call once from main after Firebase.initializeApp) ─────────────
  static Future<void> init() async {
    if (_isInitialized) return;
    _isInitialized = true;

    try {
      await AudioPlayer.global.setAudioContext(_bellAudioContext);
      _audioContextConfigured = true;
    } catch (e) {
      log('AudioPlayer global context init warning: $e');
    }

    await _requestPermission();
    await initLocalOnly();
    await _getFcmToken();

    // Disable automatic OS foreground banner so showLocalNotification() displays once
    await _firebaseMessaging.setForegroundNotificationPresentationOptions(
      alert: false,
      badge: true,
      sound: false,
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
    await plugin?.createNotificationChannel(_broadcastBeepChannel);
    await plugin?.createNotificationChannel(
      const AndroidNotificationChannel(
        _legacyBroadcastChannelV5,
        'New Lead Broadcast Alerts (v5)',
        description: 'Plays the custom beep alert sound when a new broadcast lead arrives.',
        importance: Importance.max,
        playSound: true,
        sound: RawResourceAndroidNotificationSound('beep'),
        audioAttributesUsage: AudioAttributesUsage.notificationRingtone,
        enableVibration: true,
      ),
    );
    await plugin?.createNotificationChannel(
      const AndroidNotificationChannel(
        _legacyBroadcastChannelV4,
        'New Lead Broadcast Alerts (v4)',
        description: 'Plays the custom beep alert sound when a new broadcast lead arrives.',
        importance: Importance.max,
        playSound: true,
        sound: RawResourceAndroidNotificationSound('beep'),
        audioAttributesUsage: AudioAttributesUsage.notificationRingtone,
        enableVibration: true,
      ),
    );
    await plugin?.createNotificationChannel(_okjiOrderChannel);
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
      isOrderOrLead ? _broadcastBeepChannelId : _standardChannelId,
      isOrderOrLead
          ? 'New Lead Broadcast Alerts'
          : 'General Notifications',
      channelDescription: isOrderOrLead
          ? 'Plays the custom beep alert sound when a new broadcast lead arrives.'
          : 'Used for normal stage and general app notifications with default sound.',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      sound: isOrderOrLead
          ? const RawResourceAndroidNotificationSound('beep')
          : null,
      audioAttributesUsage: isOrderOrLead
          ? AudioAttributesUsage.notificationRingtone
          : AudioAttributesUsage.notification,
      enableVibration: true,
      vibrationPattern: Int64List.fromList([0, 400, 150, 400]),
      icon: '@mipmap/ic_launcher',
    );

    final notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        sound: isOrderOrLead ? 'beep.mp3' : 'default',
      ),
    );

    final bookingIdStr = (message.data['bookingId'] ?? '').toString();
    final typeStr = (message.data['type'] ?? '').toString();
    final notificationId = bookingIdStr.isNotEmpty
        ? '$typeStr:$bookingIdStr'.hashCode.abs().remainder(100000)
        : DateTime.now().millisecondsSinceEpoch.remainder(100000);
    await _localNotifications.show(
      notificationId,
      title,
      body,
      notificationDetails,
      payload: jsonEncode(message.data),
    );
  }

  // ─── Device ID Helper ─────────────────────────────────────────────────────
  static Future<String> _getDeviceId() async {
    try {
      final deviceInfo = DeviceInfoPlugin();
      if (Platform.isAndroid) {
        final androidInfo = await deviceInfo.androidInfo;
        return androidInfo.id;
      } else if (Platform.isIOS) {
        final iosInfo = await deviceInfo.iosInfo;
        return iosInfo.identifierForVendor ?? 'ios_device';
      }
    } catch (e) {
      log('Error getting deviceId: $e');
    }
    return 'unknown_device';
  }

  // ─── Sync FCM Token With Backend ──────────────────────────────────────────
  /// Automatically registers/refreshes the partner's active FCM token with the backend
  /// whenever the app starts with a valid auth session or when FCM rotates the token.
  static Future<void> syncTokenWithServer([String? tokenOverride]) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final authToken = prefs.getString('token');
      if (authToken == null || authToken.isEmpty) {
        return;
      }

      String? fcmToken = tokenOverride ?? prefs.getString('fcmToken');
      if (fcmToken == null || fcmToken.isEmpty) {
        fcmToken = await _firebaseMessaging.getToken();
        if (fcmToken != null && fcmToken.isNotEmpty) {
          await prefs.setString('fcmToken', fcmToken);
        }
      }

      if (fcmToken == null || fcmToken.isEmpty) return;

      final deviceType = Platform.isIOS ? 'ios' : 'android';
      final deviceId = await _getDeviceId();
      await LoginFlowApi().notificationApi(fcmToken, deviceType, deviceId);
      log('FCM token synced with backend ($deviceId)');
    } catch (e) {
      log('Failed to sync FCM token with backend: $e');
    }
  }

  // ─── FCM Token ────────────────────────────────────────────────────────────
  static Future<void> _getFcmToken() async {
    try {
      final token = await _firebaseMessaging.getToken();
      log('FCM TOKEN: $token');
      if (token != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('fcmToken', token);
        await syncTokenWithServer(token);
      }
    } catch (e) {
      log('Error getting FCM token: $e');
    }

    _firebaseMessaging.onTokenRefresh.listen((newToken) async {
      log('FCM TOKEN REFRESHED: $newToken');
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('fcmToken', newToken);
      await syncTokenWithServer(newToken);
    });
  }

  // ─── Foreground Listener ──────────────────────────────────────────────────
  /// App is OPEN — FCM delivers via onMessage stream.
  static void _listenForeground() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      log('FOREGROUND FCM MESSAGE — title: ${message.notification?.title}, data: ${message.data}');

      if (_isDuplicateMessage(message)) {
        return;
      }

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
  /// Plays the custom broadcast beep for 8 seconds (loops) while app is open.
  static Future<void> _startBell() async {
    try {
      log('🔔 _startBell() called — playing broadcast beep sound');
      _bellTimer?.cancel();
      _bellTimer = null;

      if (!_audioContextConfigured) {
        try {
          await AudioPlayer.global.setAudioContext(_bellAudioContext);
          _audioContextConfigured = true;
        } catch (ctxErr) {
          log('🔔 global setAudioContext warning: $ctxErr');
        }
      }

      try {
        await _audioPlayer?.stop();
        await _audioPlayer?.release();
        await _audioPlayer?.dispose();
      } catch (_) {}

      final player = AudioPlayer();
      _audioPlayer = player;

      try {
        await player.setAudioContext(_bellAudioContext);
      } catch (ctxErr) {
        log('🔔 player setAudioContext warning: $ctxErr');
      }

      await player.setPlayerMode(PlayerMode.mediaPlayer);
      await player.setReleaseMode(ReleaseMode.loop);
      await player.setVolume(1.0);

      try {
        await player.play(AssetSource('sounds/beep.mp3'), volume: 1.0);
        log('🔔 Broadcast beep started playing successfully (beep.mp3)');
      } catch (mp3Error) {
        log('🔔 MP3 play error ($mp3Error), falling back to WAV...');
        await player.play(AssetSource('sounds/lead_alert.wav'), volume: 1.0);
        log('🔔 Broadcast alert started playing successfully (wav)');
      }

      _bellTimer = Timer(const Duration(seconds: 30), () async {
        await _stopBell();
      });
    } catch (e) {
      log('🔔 Alert play error: $e');
    }
  }

  static Future<void> stopBell() => _stopBell();

  static Future<void> _stopBell() async {
    _bellTimer?.cancel();
    _bellTimer = null;
    final player = _audioPlayer;
    _audioPlayer = null;
    if (player != null) {
      try {
        await player.stop();
        await player.release();
        await player.dispose();
      } catch (_) {}
    }
  }

  // ─── Notification Click Handler ───────────────────────────────────────────
  static Future<void> _handleNotificationClick(RemoteMessage message) async {
    log('Notification clicked. Data: ${message.data}');
  }
}
