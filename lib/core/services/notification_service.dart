import 'dart:async';
import 'package:firebase_messaging/firebase_messaging.dart';

class StardustNotification {
  final String id;
  final String title;
  final String body;
  final DateTime timestamp;
  final String category;

  StardustNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.timestamp,
    required this.category,
  });
}

class NotificationService {
  final List<StardustNotification> _notifications = [];
  final _streamController =
      StreamController<List<StardustNotification>>.broadcast();

  Stream<List<StardustNotification>> get notificationsStream =>
      _streamController.stream;
  List<StardustNotification> get notifications =>
      List.unmodifiable(_notifications);

  void initializeFirebaseMessaging() {
    try {
      FirebaseMessaging.instance.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );

      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        if (message.notification != null) {
          triggerNotification(
            title: message.notification!.title ?? 'Cosmic Alert',
            body: message.notification!.body ?? '',
            category: 'fcm',
          );
        }
      });
    } catch (_) {
      // Firebase Messaging not initialized or supported
    }
  }

  void triggerNotification({
    required String title,
    required String body,
    required String category,
  }) {
    final notification = StardustNotification(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      body: body,
      timestamp: DateTime.now(),
      category: category,
    );

    _notifications.insert(0, notification);
    _streamController.add(List.from(_notifications));
  }

  void scheduleMockEventReminder(String eventName, DateTime time) {
    // Calculates delay
    final delay = time.difference(DateTime.now());
    if (delay.isNegative) return;

    Timer(delay, () {
      triggerNotification(
        title: 'Event Starting Now!',
        body: 'The event "$eventName" has commenced. Look up to the skies!',
        category: 'event',
      );
    });
  }

  void clearAll() {
    _notifications.clear();
    _streamController.add(List.from(_notifications));
  }
}
