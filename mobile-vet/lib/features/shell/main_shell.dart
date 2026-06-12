import 'package:flutter/material.dart';

import '../../core/services/notification_service_exporter.dart';
import '../../models/appointment.dart';
import '../../models/vaccination.dart';
import '../../services/api_service.dart';
import '../animals/screens/animals_list_screen.dart';
import '../appointments/screens/appointments_list_screen.dart';
import '../appointments/screens/calendar_screen.dart';
import '../dashboard/screens/dashboard_screen.dart';
import '../settings/screens/settings_screen.dart';

/// Root shell with bottom navigation across main modules.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;
  final ApiService _apiService = ApiService();

  @override
  void initState() {
    super.initState();
    _syncNotificationReminders();
  }

  /// Load API data and schedule reminders.
  Future<void> _syncNotificationReminders() async {
    try {
      final results = await Future.wait([
        _apiService.getAppointments(),
        _apiService.getVaccinations(),
      ]);
      
      // Exporter sayesinde Web'de güvenli stub, mobilde gerçek servis çalışır.
      await NotificationService.instance.syncReminders(
        appointments: results[0] as List<Appointment>,
        vaccinations: results[1] as List<Vaccination>,
      );
    } catch (e, stack) {
      debugPrint("================ VETAPP HATA YAKALANDI ================");
      debugPrint("Hata Mesajı: $e");
      debugPrint("Hata Detayı (Stack Trace):\n$stack");
      debugPrint("=======================================================");
    }
  }

  @override
  void dispose() {
    _apiService.dispose();
    super.dispose();
  }

  void _onTabSelected(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      DashboardScreen(
        apiService: _apiService,
        onNavigate: _onTabSelected,
      ),
      AnimalsListScreen(apiService: _apiService),
      const CalendarScreen(), 
      const AppointmentsListScreen(), 
      SettingsScreen(apiService: _apiService),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _onTabSelected,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.pets_outlined),
            selectedIcon: Icon(Icons.pets),
            label: 'Animals',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month),
            label: 'Calendar',
          ),
          NavigationDestination(
            icon: Icon(Icons.event_note_outlined),
            selectedIcon: Icon(Icons.event_note),
            label: 'Appointments',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}