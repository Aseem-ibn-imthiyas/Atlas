
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'core/services/local_notification_service.dart';

import 'app/app.dart';
import 'firebase_options.dart';

// Handle notifications received while the app is in the background.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(
    RemoteMessage message,
    ) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  debugPrint('Background notification: ${message.messageId}');
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await LocalNotificationService.initialize();

  // Register background message handler.
  FirebaseMessaging.onBackgroundMessage(
    firebaseMessagingBackgroundHandler,
  );

  final messaging = FirebaseMessaging.instance;

// Listen for Firebase Installation ID registration.
  messaging.onRegistered.listen((installationId) {
    debugPrint('Atlas FCM Installation ID: $installationId');
  }).onError((error) {
    debugPrint('FCM registration error: $error');
  });

// Register the app instance with Firebase.
  try {
    await messaging.register();
  } catch (e) {
    debugPrint('FCM registration failed: $e');
  }

  // Handle messages received while the app is open.
  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    debugPrint('Foreground notification received');

    final notification = message.notification;

    debugPrint('Body: ${notification?.body}');

    if (notification != null) {
      LocalNotificationService.showNotification(
        title: notification.title ?? 'Atlas',
        body: notification.body ?? '',
      );
    }
  });

  // Handle notification taps when the app is in the background.
  FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
    debugPrint('Notification opened: ${message.messageId}');
  });

  // Handle notification taps that launch the terminated app.
  final initialMessage = await messaging.getInitialMessage();

  if (initialMessage != null) {
    debugPrint('App opened from notification: ${initialMessage.messageId}');
  }

  runApp(
    const ProviderScope(
      child: AtlasApp(),
    ),
  );
}
