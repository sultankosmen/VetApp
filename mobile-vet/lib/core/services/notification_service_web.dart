import '../../models/appointment.dart';
import '../../models/vaccination.dart';
import 'notification_service_interface.dart';

class NotificationService implements NotificationServiceInterface {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  @override
  Future<void> initialize() async {}

  @override
  Future<void> scheduleAppointmentReminder(Appointment appointment) async {}

  @override
  Future<void> scheduleVaccinationReminder(Vaccination vaccination) async {}

  @override
  Future<void> syncReminders({
    required List<Appointment> appointments,
    required List<Vaccination> vaccinations,
  }) async {}

  @override
  Future<void> cancelAll() async {}

  @override
  Future<void> showInstantNotification({required String title, required String body}) async {}
}