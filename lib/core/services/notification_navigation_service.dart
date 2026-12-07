import 'package:dio/dio.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/application_status/screens/tracking_timeline_screen.dart';
import '../../features/home/screens/profile_screen.dart';
import '../../features/jobs/screens/detail_lowongan_screen.dart';
import '../network/api_config.dart';

class NotificationNavigationService {
  NotificationNavigationService._();

  static final FlutterLocalNotificationsPlugin localNotifications =
      FlutterLocalNotificationsPlugin();

  static const AndroidNotificationChannel highImportanceChannel =
      AndroidNotificationChannel(
    'high_importance_channel',
    'Notifikasi Cafe Job',
    description: 'Notifikasi penting untuk status lamaran dan lowongan.',
    importance: Importance.high,
  );

  static const String _pendingRouteKey = 'pending_notification_route';
  static bool _initialized = false;
  static GlobalKey<NavigatorState>? _navKey;

  static Future<void> initialize({GlobalKey<NavigatorState>? navigatorKey}) async {
    _navKey = navigatorKey ?? _navKey;
    if (_initialized) return;

    const androidSettings =
        AndroidInitializationSettings('@mipmap/launcher_icon');
    const settings = InitializationSettings(android: androidSettings);

    await localNotifications.initialize(
      settings,
      onDidReceiveNotificationResponse: (response) {
        final payload = response.payload;
        if (payload != null && payload.trim().isNotEmpty) {
          savePendingRoute(payload);
          final key = _navKey;
          if (key != null) {
            consumeAndNavigate(key);
          }
        }
      },
    );

    final androidPlugin =
        localNotifications.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.createNotificationChannel(highImportanceChannel);
    await androidPlugin?.requestNotificationsPermission();

    final launchDetails =
        await localNotifications.getNotificationAppLaunchDetails();
    final launchPayload = launchDetails?.notificationResponse?.payload;
    if ((launchDetails?.didNotificationLaunchApp ?? false) &&
        launchPayload != null &&
        launchPayload.trim().isNotEmpty) {
      await savePendingRoute(launchPayload);
    }

    _initialized = true;
  }

  static Future<void> showForegroundNotification(RemoteMessage message) async {
    final title = message.notification?.title ??
        message.data['judul']?.toString() ??
        'Notifikasi Cafe Job';
    final body = message.notification?.body ??
        message.data['pesan']?.toString() ??
        message.data['message']?.toString() ??
        '';
    if (title.isEmpty && body.isEmpty) return;

    final route = extractRoute(message.data);
    await localNotifications.show(
      message.hashCode,
      title,
      body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          highImportanceChannel.id,
          highImportanceChannel.name,
          channelDescription: highImportanceChannel.description,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/launcher_icon',
        ),
      ),
      payload: route,
    );
  }

  static String? extractRoute(Map<String, dynamic> data) {
    final raw =
        (data['route'] ?? data['url'] ?? data['click_action_route'])?.toString().trim();
    if (raw == null || raw.isEmpty) return null;
    if (raw == 'FLUTTER_NOTIFICATION_CLICK') return null;
    return raw;
  }

  static Future<void> savePendingRoute(String route) async {
    final clean = route.trim();
    if (clean.isEmpty || clean == 'FLUTTER_NOTIFICATION_CLICK') return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_pendingRouteKey, clean);
  }

  static Future<String?> consumePendingRoute() async {
    final prefs = await SharedPreferences.getInstance();
    final route = prefs.getString(_pendingRouteKey);
    if (route != null && route.trim().isNotEmpty) {
      await prefs.remove(_pendingRouteKey);
      return route;
    }
    return null;
  }

  static Future<void> handleMessageTap(
      RemoteMessage message, GlobalKey<NavigatorState> navKey) async {
    final route = extractRoute(message.data);
    if (route == null) return;
    await savePendingRoute(route);
    final context = navKey.currentContext;
    if (context != null) {
      await consumeAndNavigate(navKey);
    }
  }

  static Future<void> consumeAndNavigate(GlobalKey<NavigatorState> navKey) async {
    final route = await consumePendingRoute();
    if (route == null) return;
    final context = navKey.currentContext;
    if (context == null) return;
    await _navigateFromRoute(context, route);
  }

  static Future<void> _navigateFromRoute(
      BuildContext context, String rawUrl) async {
    final uri = Uri.tryParse(rawUrl);
    if (uri == null) return;
    final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
    if (segments.isEmpty) return;

    final navigator = Navigator.of(context);

    if (segments.first == 'status-lamaran' && segments.length > 1) {
      final id = int.tryParse(segments[1]);
      if (id == null) return;
      await navigator.push(
        MaterialPageRoute(
          builder: (_) => TrackingTimelineScreen(
            lamaranId: id,
            action: uri.queryParameters['action'],
          ),
        ),
      );
      return;
    }

    if (segments.first == 'lowongan' && segments.length > 1) {
      final id = int.tryParse(segments[1]);
      if (id == null) return;
      await _openLowongan(navigator, id);
      return;
    }

    if (segments.first == 'profil') {
      await navigator.push(
          MaterialPageRoute(builder: (_) => const ProfileScreen()));
    }
  }

  static Future<void> _openLowongan(NavigatorState navigator, int id) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      final dio = Dio();
      final response = await dio.get(
        ApiConfig.detailLowongan(id),
        options: Options(headers: {
          'Accept': 'application/json',
          if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
        }),
      );
      final decoded = response.data;
      final data = decoded is Map ? (decoded['data'] ?? decoded) : decoded;
      if (data is Map) {
        await navigator.push(
          MaterialPageRoute(
            builder: (_) =>
                DetailLowonganScreen(lowongan: Map<String, dynamic>.from(data)),
          ),
        );
      }
    } catch (_) {
      // Jika gagal fetch detail, biarkan tanpa crash.
    }
  }
}
