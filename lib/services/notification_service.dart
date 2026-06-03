import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final NotificationService instance = NotificationService._internal();

  NotificationService._internal();

  final FlutterLocalNotificationsPlugin notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Future<void> initNotification() async {
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
    );

    await notificationsPlugin.initialize(settings);
  }

  Future<void> showQuestNotification() async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'quest_channel',
      'Quest Notification',
      channelDescription: 'Notifikasi pengingat quest wisata',
      importance: Importance.high,
      priority: Priority.high,
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
    );

    await notificationsPlugin.show(
      1,
      'TripQuest',
      'Jangan lupa selesaikan quest wisata hari ini!',
      details,
    );
  }

  Future<void> showGameNotification() async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'game_channel',
      'Game Notification',
      channelDescription: 'Notifikasi ajakan bermain mini game',
      importance: Importance.high,
      priority: Priority.high,
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
    );

    await notificationsPlugin.show(
      2,
      'Mini Game TripQuest',
      'Ayo mainkan game keseimbangan dan kumpulkan skor!',
      details,
    );
  }

  Future<void> showLoginNotification(String username) async {
  const AndroidNotificationDetails androidDetails =
      AndroidNotificationDetails(
    'login_channel',
    'Login Notification',
    channelDescription: 'Notifikasi login pengguna',
    importance: Importance.high,
    priority: Priority.high,
  );

  const NotificationDetails details = NotificationDetails(
    android: androidDetails,
  );

  await notificationsPlugin.show(
    3,
    'Login Berhasil',
    'Selamat datang kembali, $username!',
    details,
  );
}

  Future<void> showLogoutNotification(String message) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'logout_channel',
      'Logout Notification',
      channelDescription: 'Notifikasi logout pengguna',
      importance: Importance.high,
      priority: Priority.high,
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
    );

    await notificationsPlugin.show(
      4,
      'Logout Berhasil',
      message,
      details,
    );
  }
}