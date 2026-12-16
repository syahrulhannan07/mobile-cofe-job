import 'package:dio/dio.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/network/api_config.dart';
import 'core/services/bookmark_service.dart';
import 'core/services/notification_navigation_service.dart';
import 'features/splash/splash_screen.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp();
  }
  debugPrint('FCM background: ${message.messageId}');
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await BookmarkService.init();

  try {
    if (kIsWeb) {
      await Firebase.initializeApp(
        options: const FirebaseOptions(
          apiKey: 'AIzaSyAFSiVC-CSY5GMWZDyKGJvi9ko7-i8p1w0',
          authDomain: 'cafejob-6a969.firebaseapp.com',
          projectId: 'cafejob-6a969',
          storageBucket: 'cafejob-6a969.firebasestorage.app',
          messagingSenderId: '234748322219',
          appId: '1:234748322219:web:6bfd0511f59b67127e72ee',
        ),
      );
    } else if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: const FirebaseOptions(
          apiKey: 'AIzaSyABpNgm0jaOgnChTixoKU2lyCgQpR7GEQM',
          appId: '1:234748322219:android:30302aef0796be6c7e72ee',
          messagingSenderId: '234748322219',
          projectId: 'cafejob-6a969',
          storageBucket: 'cafejob-6a969.firebasestorage.app',
        ),
      );
    }
  } catch (e) {
    debugPrint('Firebase init error: $e');
  }

  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  final messaging = FirebaseMessaging.instance;
  final settings = await messaging.requestPermission(
    alert: true,
    badge: true,
    sound: true,
  );
  debugPrint('FCM permission: ${settings.authorizationStatus}');

  if (!kIsWeb) {
    await FirebaseMessaging.instance
        .setForegroundNotificationPresentationOptions(
          alert: true,
          badge: true,
          sound: true,
        );
    await NotificationNavigationService.initialize(navigatorKey: navigatorKey);
  }

  Future<void> syncFcmToken(String? token) async {
    if (token == null || token.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('fcm_token', token);
    debugPrint('FCM token: $token');
    final jwt = prefs.getString('token');
    if (jwt == null || jwt.isEmpty) return;
    try {
      final dio = Dio();
      await dio.post(
        ApiConfig.updateFcmToken,
        data: {'fcm_token': token},
        options: Options(
          headers: {
            'Authorization': 'Bearer $jwt',
            'Accept': 'application/json',
          },
        ),
      );
      debugPrint('FCM token synced to backend');
    } catch (e) {
      debugPrint('Gagal sync FCM token ke backend: $e');
    }
  }

  try {
    String? token;
    if (kIsWeb) {
      token = await messaging.getToken(
        vapidKey:
            'BFyTUtfjsVrRFPZlrLU6KO_O2Olz48gGvv7yLoaWM3qXWQvFUlE2zacy5vlBjm0G-0GhMCLG8uB1toZK0NcVftI',
      );
    } else {
      token = await messaging.getToken();
    }
    await syncFcmToken(token);
  } catch (e) {
    debugPrint('Gagal ambil token FCM: $e');
  }

  FirebaseMessaging.instance.onTokenRefresh.listen((newToken) {
    syncFcmToken(newToken);
  });

  final initialMessage = await FirebaseMessaging.instance.getInitialMessage();
  if (initialMessage != null) {
    final route = NotificationNavigationService.extractRoute(
      initialMessage.data,
    );
    if (route != null) {
      await NotificationNavigationService.savePendingRoute(route);
    }
  }

  FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
    debugPrint('FCM foreground: ${message.messageId} data=${message.data}');
    await NotificationNavigationService.showForegroundNotification(message);
    final context = navigatorKey.currentContext;
    if (context != null && context.mounted) {
      final title =
          message.notification?.title ??
          message.data['judul']?.toString() ??
          'Notifikasi Cafe Job';
      final body =
          message.notification?.body ?? message.data['pesan']?.toString() ?? '';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '$title${body.isNotEmpty ? ': $body' : ''}',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          backgroundColor: const Color(0xFF422E26),
          behavior: SnackBarBehavior.floating,
          action: SnackBarAction(
            label: 'Lihat',
            textColor: const Color(0xFFF0B85E),
            onPressed: () {
              NotificationNavigationService.handleMessageTap(
                message,
                navigatorKey,
              );
            },
          ),
        ),
      );
    }
  });

  FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
    NotificationNavigationService.handleMessageTap(message, navigatorKey);
  });

  final prefs = await SharedPreferences.getInstance();
  final bool isLoggedIn = prefs.getBool('isLoggedIn') ?? false;

  runApp(CafeJobApp(isLoggedIn: isLoggedIn));
}

class CafeJobApp extends StatefulWidget {
  final bool isLoggedIn;
  const CafeJobApp({super.key, required this.isLoggedIn});

  @override
  State<CafeJobApp> createState() => _CafeJobAppState();
}

class _CafeJobAppState extends State<CafeJobApp> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cafe Job',
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(fontFamily: 'sans-serif', useMaterial3: true),
      home: SplashScreen(
        isLoggedIn: widget.isLoggedIn,
        navigatorKey: navigatorKey,
      ),
    );
  }
}
