import '../../models/appointment.dart';
import '../../models/vaccination.dart';

abstract class NotificationServiceInterface {
  Future<void> initialize();
  Future<void> scheduleAppointmentReminder(Appointment appointment);
  Future<void> scheduleVaccinationReminder(Vaccination vaccination);
  Future<void> syncReminders({
    required List<Appointment> appointments,
    required List<Vaccination> vaccinations,
  });
  Future<void> cancelAll();
  Future<void> showInstantNotification({required String title, required String body});
}