import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import '../api/graphql_client.dart';

/// Service for handling Firebase push notifications
class NotificationService extends GetxService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final RandevApiClient _apiClient;
  final Logger _logger = Logger();

  final RxList<RandevNotification> notifications = <RandevNotification>[].obs;
  final RxInt unreadCount = 0.obs;

  // Streams for notification events
  final _notificationController = StreamController<RandevNotification>.broadcast();
  Stream<RandevNotification> get notificationStream => _notificationController.stream;

  NotificationService({RandevApiClient? apiClient})
      : _apiClient = apiClient ?? Get.find<RandevApiClient>();

  Future<NotificationService> init() async {
    await _requestPermission();
    await _setupForegroundHandler();
    _setupTokenRefresh();
    _listenToMessages();
    return this;
  }

  // ─── Permissions ───────────────────────────────────────────────────

  Future<void> _requestPermission() async {
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    _logger.i('Notification permission: ${settings.authorizationStatus}');
  }

  // ─── FCM Token ─────────────────────────────────────────────────────

  Future<String?> getFcmToken() async {
    return _messaging.getToken();
  }

  Future<void> registerToken() async {
    try {
      final token = await getFcmToken();
      if (token == null) return;

      await _apiClient.mutate(
        document: r'''
          mutation RegisterFcmToken($token: String!) {
            registerFcmToken(token: $token)
          }
        ''',
        variables: {'token': token},
        parser: (data) => data['registerFcmToken'],
      );

      _logger.i('FCM token registered');
    } catch (e) {
      _logger.e('Failed to register FCM token: $e');
    }
  }

  void _setupTokenRefresh() {
    _messaging.onTokenRefresh.listen((token) async {
      _logger.i('FCM token refreshed');
      try {
        await _apiClient.mutate(
          document: r'''
            mutation RegisterFcmToken($token: String!) {
              registerFcmToken(token: $token)
            }
          ''',
          variables: {'token': token},
          parser: (data) => data['registerFcmToken'],
        );
      } catch (e) {
        _logger.e('Failed to register refreshed FCM token: $e');
      }
    });
  }

  // ─── Message Handling ──────────────────────────────────────────────

  void _listenToMessages() {
    // Foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      _handleMessage(message);
    });
  }

  static Future<void> handleBackgroundMessage(RemoteMessage message) async {
    await Firebase.initializeApp();
    // Background handling - store notification, etc.
  }

  Future<void> _setupForegroundHandler() async {
    FirebaseMessaging.onMessage.listen((message) {
      final notification = _parseNotification(message);
      if (notification != null) {
        notifications.insert(0, notification);
        unreadCount.value++;
        _notificationController.add(notification);

        // Show in-app notification banner
        Get.snackbar(
          notification.title,
          notification.body,
          duration: const Duration(seconds: 4),
          onTap: (_) => _handleNotificationTap(notification),
        );
      }
    });
  }

  void _handleMessage(RemoteMessage message) {
    final notification = _parseNotification(message);
    if (notification != null) {
      notifications.insert(0, notification);
      unreadCount.value++;
      _notificationController.add(notification);
    }
  }

  RandevNotification? _parseNotification(RemoteMessage message) {
    final notification = message.notification;
    if (notification == null) return null;

    return RandevNotification(
      id: message.messageId ?? DateTime.now().millisecondsSinceEpoch.toString(),
      title: notification.title ?? 'Randev',
      body: notification.body ?? '',
      type: message.data['type'] ?? 'general',
      data: message.data,
      timestamp: DateTime.now(),
      isRead: false,
    );
  }

  void _handleNotificationTap(RandevNotification notification) {
    switch (notification.type) {
      case 'booking_created':
      case 'booking_updated':
      case 'booking_cancelled':
        final bookingId = notification.data?['bookingId'];
        if (bookingId != null) {
          Get.toNamed('/booking/$bookingId');
        }
        break;
      case 'store_message':
        final storeId = notification.data?['storeId'];
        if (storeId != null) {
          Get.toNamed('/store/$storeId');
        }
        break;
      default:
        break;
    }
  }

  // ─── Notification Management ───────────────────────────────────────

  void markAsRead(String id) {
    final index = notifications.indexWhere((n) => n.id == id);
    if (index != -1) {
      notifications[index] = notifications[index].copyWith(isRead: true);
      _updateUnreadCount();
    }
  }

  void markAllAsRead() {
    for (var i = 0; i < notifications.length; i++) {
      if (!notifications[i].isRead) {
        notifications[i] = notifications[i].copyWith(isRead: true);
      }
    }
    unreadCount.value = 0;
  }

  void clearNotifications() {
    notifications.clear();
    unreadCount.value = 0;
  }

  void _updateUnreadCount() {
    unreadCount.value = notifications.where((n) => !n.isRead).length;
  }

  @override
  void onClose() {
    _notificationController.close();
    super.onClose();
  }
}

// ─── Notification Model ─────────────────────────────────────────────

class RandevNotification {
  final String id;
  final String title;
  final String body;
  final String type;
  final Map<String, dynamic> data;
  final DateTime timestamp;
  final bool isRead;

  RandevNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.data,
    required this.timestamp,
    this.isRead = false,
  });

  RandevNotification copyWith({bool? isRead}) => RandevNotification(
        id: id,
        title: title,
        body: body,
        type: type,
        data: data,
        timestamp: timestamp,
        isRead: isRead ?? this.isRead,
      );
}
