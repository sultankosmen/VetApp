import 'package:flutter/material.dart';

import '../../../core/helpers/date_helper.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/loading_error.dart';
import '../../../models/animal.dart';
import '../../../models/appointment.dart';
import '../../../models/vaccination.dart';
import '../../../services/api_service.dart';
import '../../vaccinations/widgets/vaccination_tile.dart';

/// Home dashboard with stats, today's schedule, and quick navigation.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    required this.apiService,
    required this.onNavigate,
  });

  final ApiService apiService;
  final void Function(int tabIndex) onNavigate;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<Animal> _animals = [];
  List<Appointment> _appointments = [];
  List<Vaccination> _vaccinations = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        widget.apiService.getAnimals(),
        widget.apiService.getAppointments(),
        widget.apiService.getVaccinations(),
      ]);
      if (!mounted) return;
      setState(() {
        _animals = results[0] as List<Animal>;
        _appointments = results[1] as List<Appointment>;
        _vaccinations = results[2] as List<Vaccination>;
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

  List<Appointment> get _todayAppointments {
    final now = DateTime.now();
    return _appointments
        .where((a) => DateHelper.isSameDay(a.dateTime, now))
        .toList()
      ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
  }

  List<Vaccination> get _upcomingVaccinations {
    return _vaccinations.where((v) => v.isUpcoming()).toList()
      ..sort((a, b) => a.nextDueDate.compareTo(b.nextDueDate));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 140,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: const Text('VetAPP'),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppTheme.primaryTeal, AppTheme.primaryGreen],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: const Align(
                  alignment: Alignment(0.9, 0.3),
                  child: Icon(
                    Icons.local_hospital,
                    size: 80,
                    color: Colors.white24,
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) return const LoadingView(message: 'Loading dashboard...');
    if (_error != null) {
      return ErrorView(message: _error!, onRetry: _loadDashboard);
    }

    return RefreshIndicator(
      onRefresh: _loadDashboard,
      color: AppTheme.primaryTeal,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StatCard(
              title: 'Total Animals',
              value: '${_animals.length}',
              icon: Icons.pets,
              subtitle: 'Registered in clinic',
            ),
            StatCard(
              title: "Today's Appointments",
              value: '${_todayAppointments.length}',
              icon: Icons.event,
              subtitle: DateHelper.formatDate(DateTime.now()),
            ),
            StatCard(
              title: 'Upcoming Vaccinations',
              value: '${_upcomingVaccinations.length}',
              icon: Icons.vaccines,
              subtitle: 'Due within 7 days',
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text(
                'Quick Navigation',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryTeal,
                    ),
              ),
            ),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              mainAxisSpacing: 0,
              crossAxisSpacing: 0,
              childAspectRatio: 1.3,
              children: [
                QuickNavCard(
                  icon: Icons.pets,
                  label: 'Animals',
                  color: AppTheme.primaryTeal,
                  onTap: () => widget.onNavigate(1),
                ),
                QuickNavCard(
                  icon: Icons.calendar_month,
                  label: 'Calendar',
                  color: AppTheme.primaryGreen,
                  onTap: () => widget.onNavigate(2),
                ),
                QuickNavCard(
                  icon: Icons.event_note,
                  label: 'Appointments',
                  color: AppTheme.warningAmber,
                  onTap: () => widget.onNavigate(3),
                ),
                QuickNavCard(
                  icon: Icons.vaccines,
                  label: 'Vaccinations',
                  color: AppTheme.errorRed,
                  onTap: () => widget.onNavigate(4),
                ),
              ],
            ),
            _sectionHeader("Today's Appointments"),
            if (_todayAppointments.isEmpty)
              const AppCard(child: Text('No appointments scheduled for today.'))
            else
              ..._todayAppointments.take(3).map(_appointmentPreview),
            _sectionHeader('Upcoming Vaccinations'),
            if (_upcomingVaccinations.isEmpty)
              const AppCard(
                child: Text('No vaccinations due in the next 7 days.'),
              )
            else
              ..._upcomingVaccinations
                  .take(3)
                  .map((v) => VaccinationTile(vaccination: v)),
          ],
        ),
      ),
    );
  }

  Widget _sectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 16,
          color: AppTheme.primaryTeal,
        ),
      ),
    );
  }

  Widget _appointmentPreview(Appointment apt) {
    return AppCard(
      child: Row(
        children: [
          const Icon(Icons.access_time, color: AppTheme.primaryTeal),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  apt.reason,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  '${apt.animalName ?? 'Animal #${apt.animalId}'} • ${DateHelper.formatTime(apt.dateTime)}',
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
