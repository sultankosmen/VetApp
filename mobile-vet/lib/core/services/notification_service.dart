import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../models/appointment.dart';
import '../../models/vaccination.dart';
import 'notification_service_interface.dart';

/// Mobil cihazlar için yerel bildirim yönetimi ve planlaması yapan servis.
class NotificationService implements NotificationServiceInterface {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  static const String _appointmentChannelId = 'appointment_reminders';
  static const String _vaccinationChannelId = 'vaccination_reminders';

  @override
  Future<void> initialize() async {
    if (_initialized) return;

    try {
      // Zaman dilimi verilerini yükle ve yerel konumu ayarla
      tz_data.initializeTimeZones();
      tz.setLocalLocation(tz.local);

      const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
      const iosSettings = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      await _plugin.initialize(
        const InitializationSettings(android: androidSettings, iOS: iosSettings),
        onDidReceiveNotificationResponse: (_) {},
      );

      await _plugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();

      _initialized = true;
    } catch (e) {
      debugPrint("NotificationService başlatılamadı: $e");
    }
  }

  @override
  Future<void> scheduleAppointmentReminder(Appointment appointment) async {
    await initialize();
    final reminderTime = appointment.dateTime.subtract(const Duration(hours: 1));
    if (reminderTime.isBefore(DateTime.now())) return;

    await _schedule(
      id: appointment.id,
      channelId: _appointmentChannelId,
      channelName: 'Appointment Reminders',
      title: 'Upcoming Appointment',
      body: 'Appointment in 1 hour${appointment.animalName != null ? ' for ${appointment.animalName}' : ''}: ${appointment.reason}',
      scheduledDate: reminderTime,
    );
  }

  @override
  Future<void> scheduleVaccinationReminder(Vaccination vaccination) async {
    await initialize();
    final dueDate = vaccination.nextDueDate;
    final reminderTime = DateTime(dueDate.year, dueDate.month, dueDate.day - 1, 9, 0);
    if (reminderTime.isBefore(DateTime.now())) return;

    await _schedule(
      id: 100000 + vaccination.id,
      channelId: _vaccinationChannelId,
      channelName: 'Vaccination Reminders',
      title: 'Vaccination Due Tomorrow',
      body: '${vaccination.vaccineName}${vaccination.animalName != null ? ' for ${vaccination.animalName}' : ''} is due tomorrow.',
      scheduledDate: reminderTime,
    );
  }

  @override
  Future<void> syncReminders({
    required List<Appointment> appointments,
    required List<Vaccination> vaccinations,
  }) async {
    await cancelAll();
    for (final appointment in appointments) {
      await scheduleAppointmentReminder(appointment);
    }
    for (final vaccination in vaccinations) {
      await scheduleVaccinationReminder(vaccination);
    }
  }

  Future<void> _schedule({
    required int id,
    required String channelId,
    required String channelName,
    required String title,
    required String body,
    required DateTime scheduledDate,
  }) async {
    final tzDate = tz.TZDateTime.from(scheduledDate, tz.local);

    await _plugin.zonedSchedule(
      id,
      title,
      body,
      tzDate,
      NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          channelName,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  @override
  Future<void> cancelAll() => _plugin.cancelAll();

  @override
  Future<void> showInstantNotification({required String title, required String body}) async {
    await initialize();
    await _plugin.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'instant',
          'Instant Notifications',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }
}