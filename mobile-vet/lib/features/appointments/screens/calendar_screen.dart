import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../../core/helpers/date_helper.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/loading_error.dart';
import '../../../models/appointment.dart';
import '../../../services/api_service.dart';

/// Monthly and daily calendar view with appointment filtering.
class CalendarScreen extends StatefulWidget {
  // Bağımlılığı parametre olmaktan çıkardık, böylece çağrıldığı yerlerde hata vermez!
  const CalendarScreen({super.key}); 

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  // Sınıfın kendi içinden Singleton örneği doğrudan çekiyoruz
  final ApiService _apiService = ApiService(); 

  CalendarFormat _format = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();
  List<Appointment> _appointments = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadAppointments();
  }

  Future<void> _loadAppointments() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      // widget.apiService yerine doğrudan içerideki _apiService kullanılıyor
      final appointments = await _apiService.getAppointments();
      if (!mounted) return;
      setState(() {
        _appointments = appointments;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  List<Appointment> _appointmentsForDay(DateTime day) {
    return _appointments
        .where((a) => DateHelper.isSameDay(a.dateTime, day))
        .toList()
      ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
  }

  @override
  Widget build(BuildContext context) {
    final dayAppointments = _appointmentsForDay(_selectedDay);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendar'),
        actions: [
          IconButton(
            icon: Icon(
              _format == CalendarFormat.month
                  ? Icons.view_day
                  : Icons.calendar_month,
            ),
            tooltip: _format == CalendarFormat.month
                ? 'Daily view'
                : 'Monthly view',
            onPressed: () {
              setState(() {
                _format = _format == CalendarFormat.month
                    ? CalendarFormat.week
                    : CalendarFormat.month;
              });
            },
          ),
        ],
      ),
      body: _error != null && _appointments.isEmpty
          ? ErrorView(message: _error!, onRetry: _loadAppointments)
          : Column(
              children: [
                AppCard(
                  margin: const EdgeInsets.all(16),
                  padding: EdgeInsets.zero,
                  child: TableCalendar<Appointment>(
                    firstDay: DateTime.utc(2020, 1, 1),
                    lastDay: DateTime.utc(2030, 12, 31),
                    focusedDay: _focusedDay,
                    selectedDayPredicate: (day) =>
                        DateHelper.isSameDay(_selectedDay, day),
                    calendarFormat: _format,
                    eventLoader: _appointmentsForDay,
                    startingDayOfWeek: StartingDayOfWeek.monday,
                    calendarStyle: CalendarStyle(
                      todayDecoration: BoxDecoration(
                        color: AppTheme.primaryGreen.withValues(alpha: 0.3),
                        shape: BoxShape.circle,
                      ),
                      selectedDecoration: const BoxDecoration(
                        color: AppTheme.primaryTeal,
                        shape: BoxShape.circle,
                      ),
                      markerDecoration: const BoxDecoration(
                        color: AppTheme.primaryGreen,
                        shape: BoxShape.circle,
                      ),
                      markersMaxCount: 3,
                    ),
                    headerStyle: HeaderStyle(
                      formatButtonVisible: false,
                      titleCentered: true,
                      titleTextStyle: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    onDaySelected: (selected, focused) {
                      setState(() {
                        _selectedDay = selected;
                        _focusedDay = focused;
                      });
                    },
                    onPageChanged: (focused) => _focusedDay = focused,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      const Icon(Icons.event, color: AppTheme.primaryTeal),
                      const SizedBox(width: 8),
                      Text(
                        DateHelper.formatDate(_selectedDay),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const Spacer(),
                      if (_loading)
                        const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      else
                        Text(
                          '${dayAppointments.length} appointment(s)',
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: dayAppointments.isEmpty
                      ? const EmptyView(
                          message: 'No appointments on this day.',
                          icon: Icons.event_busy,
                        )
                      : RefreshIndicator(
                          onRefresh: _loadAppointments,
                          color: AppTheme.primaryTeal,
                          child: ListView.builder(
                            padding: const EdgeInsets.only(bottom: 24),
                            itemCount: dayAppointments.length,
                            itemBuilder: (context, index) {
                              final apt = dayAppointments[index];
                              return AppCard(
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: AppTheme.accentLight,
                                    child: Text(
                                      DateHelper.formatTime(apt.dateTime)
                                          .substring(0, 2),
                                      style: const TextStyle(
                                        color: AppTheme.primaryTeal,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                  title: Text(apt.reason),
                                  subtitle: Text(
                                    '${apt.animalName ?? 'Animal #${apt.animalId}'}\n${DateHelper.formatTime(apt.dateTime)}',
                                  ),
                                  isThreeLine: true,
                                ),
                              );
                            },
                          ),
                        ),
                ),
              ],
            ),
    );
  }
}