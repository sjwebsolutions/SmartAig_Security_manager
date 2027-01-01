import 'dart:convert';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:security_manager/utils.dart';
import 'package:security_manager/view/screens/notification_screen.dart';
import 'package:security_manager/view_models/auth_controller.dart';
import 'package:security_manager/view_models/dashboard_controller.dart';
import 'package:security_manager/view_models/event_controller.dart';
import 'package:security_manager/view_models/event_entry_controller.dart';
import 'package:security_manager/view_models/gate_pass_controller.dart';
import 'package:security_manager/view_models/notification_controller.dart';
import 'package:security_manager/view_models/visitor_controller.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  debugPrint("Handling background FCM message: ${message.messageId}");
  // When app is terminated/closed, Android System OS natively displays FCM notifications.
  // We do NOT post local notifications here to avoid duplicate banners on swipe/dismiss.
}

class PushNotificationService {
  static final PushNotificationService _instance = PushNotificationService._internal();
  factory PushNotificationService() => _instance;
  PushNotificationService._internal();

  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();

  static const String channelId = 'high_importance_channel';
  static const String channelName = 'High Importance Notifications';
  static const String channelDescription = 'This channel is used for gate pass, visitor, and alert notifications.';

  final Set<String> _processedNotificationKeys = <String>{};

  bool _isDuplicateNotification(RemoteMessage message) {
    String key = message.messageId ?? '';
    if (key.isEmpty) {
      String title = message.notification?.title ?? message.data['title'] ?? '';
      String body = message.notification?.body ?? message.data['body'] ?? message.data['message'] ?? '';
      String id = message.data['id'] ?? message.data['gate_pass_id'] ?? '';
      key = '$title|$body|$id';
    }

    if (key.isEmpty) return false;

    if (_processedNotificationKeys.contains(key)) {
      debugPrint('Ignoring duplicate FCM notification ($key)');
      return true;
    }

    _processedNotificationKeys.add(key);

    Future.delayed(const Duration(seconds: 8), () {
      _processedNotificationKeys.remove(key);
    });

    return false;
  }

  Future<bool> _isFirebaseAvailable() async {
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
      return Firebase.apps.isNotEmpty;
    } catch (e) {
      debugPrint('[PushNotificationService] Firebase init check failed: $e');
      return false;
    }
  }

  Future<void> initialize() async {
    try {
      if (!await _isFirebaseAvailable()) {
        debugPrint('[PushNotificationService] Skipped initialization: Firebase is not initialized.');
        return;
      }

      FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

      NotificationSettings settings = await _fcm.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: true,
        provisional: false,
        sound: true,
      );

      debugPrint('User notification permission status: ${settings.authorizationStatus}');

      if (defaultTargetPlatform == TargetPlatform.iOS) {
        await _fcm.setForegroundNotificationPresentationOptions(
          alert: true,
          badge: true,
          sound: true,
        );
      }

      await _setupLocalNotifications();

      // Foreground notification listener
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        if (_isDuplicateNotification(message)) return;

        debugPrint('Received foreground message: ${message.notification?.title} - ${message.notification?.body}');
        _showNotificationWithSound(message);
        _refreshNotificationController();
      });

      // Notification opened app listener
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        debugPrint('App opened from background notification: ${message.data}');
        _navigateToNotifications();
      });

      // Check if app launched from terminated state via notification click
      RemoteMessage? initialMessage = await _fcm.getInitialMessage();
      if (initialMessage != null) {
        debugPrint('App launched from terminated state notification: ${initialMessage.data}');
        _navigateToNotifications();
      }

      // FCM Token update
      String? token = await getFcmToken();
      if (token != null && token.isNotEmpty) {
        debugPrint('FCM Registration Token: $token');
        await sendTokenToBackend(token);
      }

      _fcm.onTokenRefresh.listen((newToken) async {
        debugPrint('FCM Token Refreshed: $newToken');
        await sendTokenToBackend(newToken);
      });
    } catch (e) {
      debugPrint('Error initializing PushNotificationService: $e');
    }
  }

  Future<String?> getFcmToken() async {
    try {
      if (!await _isFirebaseAvailable()) return null;
      return await _fcm.getToken();
    } catch (e) {
      debugPrint('Error getting FCM token: $e');
      return null;
    }
  }

  Future<void> subscribeToTopics(int? schoolId, int? gatekeeperId) async {
    try {
      if (!await _isFirebaseAvailable()) return;

      // Unsubscribe from duplicate broadcast topics so FCM delivers ONLY 1 direct message
      await _fcm.unsubscribeFromTopic('all');
      await _fcm.unsubscribeFromTopic('gatekeeper');
      await _fcm.unsubscribeFromTopic('gatekeepers');
      await _fcm.unsubscribeFromTopic('gatepass');
      await _fcm.unsubscribeFromTopic('visitor');
      await _fcm.unsubscribeFromTopic('visitors');
      await _fcm.unsubscribeFromTopic('security');

      if (schoolId != null && schoolId > 0) {
        await _fcm.unsubscribeFromTopic('school_$schoolId');
      }
      if (gatekeeperId != null && gatekeeperId > 0) {
        await _fcm.unsubscribeFromTopic('gatekeeper_$gatekeeperId');
      }
    } catch (e) {
      debugPrint('Error managing FCM topics: $e');
    }
  }

  Future<void> _setupLocalNotifications() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings initializationSettingsDarwin =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsDarwin,
    );

    await _localNotifications.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        if (response.notificationResponseType == NotificationResponseType.selectedNotification) {
          _navigateToNotifications();
        }
      },
    );

    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      channelId,
      channelName,
      description: channelDescription,
      importance: Importance.max,
      playSound: true,
      enableVibration: true,
    );

    final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
        _localNotifications.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    if (androidImplementation != null) {
      await androidImplementation.createNotificationChannel(channel);
      await androidImplementation.requestNotificationsPermission();
    }
  }

  Future<void> _showNotificationWithSound(RemoteMessage message) async {
    String title = message.notification?.title ?? message.data['title'] ?? 'Security Alert';
    String body = message.notification?.body ?? message.data['body'] ?? message.data['message'] ?? 'New notification received';

    int notifId = message.messageId?.hashCode ?? (title.hashCode ^ body.hashCode);

    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      channelId,
      channelName,
      channelDescription: channelDescription,
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
      styleInformation: BigTextStyleInformation(''),
    );

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        sound: 'default',
      ),
    );

    await _localNotifications.show(
      notifId,
      title,
      body,
      notificationDetails,
      payload: jsonEncode(message.data),
    );
  }

  Future<void> showLocalNotification({
    required String title,
    required String body,
    Map<String, dynamic>? payloadData,
  }) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      channelId,
      channelName,
      channelDescription: channelDescription,
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
      styleInformation: BigTextStyleInformation(''),
    );

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        sound: 'default',
      ),
    );

    await _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      notificationDetails,
      payload: payloadData != null ? jsonEncode(payloadData) : null,
    );
  }

  void _refreshNotificationController() {
    try {
      if (Get.isRegistered<NotificationController>()) {
        final nc = Get.find<NotificationController>();
        nc.incrementUnreadCount();
        nc.fetchNotifications(isRefresh: true);
      }
      if (Get.isRegistered<GatePassController>()) {
        Get.find<GatePassController>().fetchGatePasses();
      }
      if (Get.isRegistered<VisitorController>()) {
        Get.find<VisitorController>().fetchVisitors();
      }
      if (Get.isRegistered<EventEntryController>()) {
        Get.find<EventEntryController>().fetchAllData(isUserRefresh: true);
      }
      if (Get.isRegistered<EventController>()) {
        Get.find<EventController>().fetchTodayScans(isUserRefresh: true);
      }
      if (Get.isRegistered<DashboardController>()) {
        Get.find<DashboardController>().fetchDashboardData(isUserRefresh: true);
      }
    } catch (_) {}
  }

  void _navigateToNotifications() {
    try {
      if (Get.isRegistered<NotificationController>()) {
        Get.find<NotificationController>().markNotificationsAsSeen();
      }
      _refreshNotificationController();
      if (Get.currentRoute != '/NotificationScreen') {
        Get.to(() => const NotificationScreen());
      }
    } catch (_) {}
  }

  Future<void> sendTokenToBackend(String fcmToken) async {
    String token = AuthController.authToken;
    if (token.isEmpty) {
      final savedToken = await TokenManager.getToken();
      if (savedToken != null && savedToken.isNotEmpty) {
        token = savedToken;
      }
    }

    if (token.isEmpty) return;

    const String baseUrl = 'https://smartaig.com/api/v1';
    final List<String> endpoints = [
      '$baseUrl/gate-keeper/fcm-token',
      '$baseUrl/gate-keeper/save-device-token',
      '$baseUrl/gate-keeper/device-token',
      '$baseUrl/gate-keeper/update-fcm-token',
      '$baseUrl/gate-keeper/store-fcm-token',
      '$baseUrl/gate-keeper/profile/fcm-token',
      '$baseUrl/save-device-token',
      '$baseUrl/fcm-token',
      '$baseUrl/device-token',
    ];

    final Map<String, dynamic> bodyPayload = {
      'fcm_token': fcmToken,
      'device_token': fcmToken,
      'push_token': fcmToken,
      'token': fcmToken,
    };

    for (final endpoint in endpoints) {
      try {
        final response = await http.post(
          Uri.parse(endpoint),
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode(bodyPayload),
        ).timeout(const Duration(seconds: 6));

        if (response.statusCode == 200 || response.statusCode == 201) {
          debugPrint('FCM Token successfully synced with server ($endpoint)');
          break;
        }
      } catch (e) {
        debugPrint('Token sync error ($endpoint): $e');
      }
    }
  }

  Future<void> updateFcmToken() async {
    try {
      String? token = await getFcmToken();
      if (token != null && token.isNotEmpty) {
        await sendTokenToBackend(token);
      }
    } catch (e) {
      debugPrint('Error updating FCM token: $e');
    }
  }
}
