import 'package:flutter/material.dart';

import '../../../core/helpers/date_helper.dart';
import '../../../core/services/notification_service_exporter.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/loading_error.dart';
import '../../../models/appointment.dart';
import '../../../services/api_service.dart';
import 'create_appointment_screen.dart';

/// Lists all appointments with optional date filter.
class AppointmentsListScreen extends StatefulWidget {
  const AppointmentsListScreen({
    super.key,
    this.filterDate,
  });

  final DateTime? filterDate;

  @override
  State<AppointmentsListScreen> createState() => _AppointmentsListScreenState();
}

class _AppointmentsListScreenState extends State<AppointmentsListScreen> {
  final ApiService _apiService = ApiService(); 
  List<Appointment> _appointments = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadAppointments();
  }

  @override
  void didUpdateWidget(covariant AppointmentsListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.filterDate != widget.filterDate) {
      setState(() {});
    }
  }

  Future<void> _loadAppointments() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final appointments = await _apiService.getAppointments();
      final vaccinations = await _apiService.getVaccinations();
      
      // Manuel if(!kIsWeb) kontrolü kalktı, exporter soyutlaması devraldı.
      await NotificationService.instance.syncReminders(
        appointments: appointments,
        vaccinations: vaccinations,
      );
      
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

  List<Appointment> get _filtered {
    if (widget.filterDate == null) {
      return List.from(_appointments)
        ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
    }
    return _appointments
        .where((a) => DateHelper.isSameDay(a.dateTime, widget.filterDate!))
        .toList()
      ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.filterDate != null
              ? 'Appointments • ${DateHelper.formatDate(widget.filterDate!)}'
              : 'Appointments',
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreate,
        icon: const Icon(Icons.add),
        label: const Text('New'),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const LoadingView(message: 'Loading appointments...');
    }
    if (_error != null) {
      return ErrorView(message: _error!, onRetry: _loadAppointments);
    }
    if (_filtered.isEmpty) {
      return EmptyView(
        message: widget.filterDate != null
            ? 'No appointments on this date.'
            : 'No appointments scheduled.',
        icon: Icons.event_note,
      );
    }

    return RefreshIndicator(
      onRefresh: _loadAppointments,
      color: AppTheme.primaryTeal,
      child: ListView.builder(
        padding: const EdgeInsets.only(bottom: 88, top: 8),
        itemCount: _filtered.length,
        itemBuilder: (context, index) {
          final appointment = _filtered[index];
          return AppCard(
            child: Row(
              children: [
                Container(
                  width: 56,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryTeal.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Text(
                        DateHelper.formatTime(appointment.dateTime)
                            .split(' ')
                            .first,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryTeal,
                        ),
                      ),
                      Text(
                        DateHelper.formatTime(appointment.dateTime)
                            .split(' ')
                            .last,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppTheme.primaryTeal,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        appointment.reason,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        appointment.animalName ??
                            'Animal #${appointment.animalId}',
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                      Text(
                        DateHelper.formatDate(appointment.dateTime),
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _openCreate() async {
    final created = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => CreateAppointmentScreen(
          apiService: _apiService,
          initialDate: widget.filterDate,
        ),
      ),
    );
    if (created == true) _loadAppointments();
  }
}