import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    tz.initializeTimeZones();

    const AndroidInitializationSettings initializationSettingsAndroid =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
    );

    await _notifications.initialize(
      settings: initializationSettings,
    );
  }

  static Future<void> programarAlerta(DateTime fecha, String mascota, String vacuna) async {
    final scheduledDate = tz.TZDateTime.from(
      DateTime(fecha.year, fecha.month, fecha.day, 9, 0),
      tz.local,
    );

    await _notifications.zonedSchedule(
      id: DateTime.now().millisecond,
      title: 'Recordatorio de Vacuna 🐾',
      body: 'Mañana le toca la vacuna $vacuna a $mascota',

      scheduledDate: tz.TZDateTime.now(tz.local).add(const Duration(seconds: 15)),

      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'canal_vacunas',
          'Vacunas',
          channelDescription: 'Recordatorios de vacunación',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }
}