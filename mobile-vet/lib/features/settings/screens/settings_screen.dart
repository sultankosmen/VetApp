import 'package:flutter/foundation.dart' show kIsWeb; // Web kontrolü eklendi
import 'package:flutter/material.dart';

import '../../../core/services/notification_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../services/api_service.dart';
import '../../vaccinations/screens/vaccinations_screen.dart';

/// App settings and utilities.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.apiService,
  });

  final ApiService apiService;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          const SizedBox(height: 8),
          _SettingsTile(
            icon: Icons.vaccines,
            title: 'Vaccination Tracking',
            subtitle: 'View full vaccination schedule',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      VaccinationsScreen(apiService: apiService),
                ),
              );
            },
          ),
          _SettingsTile(
            icon: Icons.notifications_active,
            title: 'Test Notification',
            subtitle: 'Send a sample local notification',
            onTap: () async {
              // DEĞİŞEN BLOK: Sadece web dışı platformlarda bildirimi fırlat
              if (!kIsWeb) {
                await NotificationService.instance.showInstantNotification(
                  title: 'VetAPP Reminder',
                  body: 'Notifications are working correctly.',
                );
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Notification sent')),
                  );
                }
              } else {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Notifications are disabled on Web')),
                  );
                }
              }
            },
          ),
          _SettingsTile(
            icon: Icons.info_outline,
            title: 'About VetAPP',
            subtitle: 'Veterinary clinic management',
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: 'VetAPP',
                applicationVersion: '1.0.0',
                applicationIcon: const Icon(
                  Icons.local_hospital,
                  size: 48,
                  color: AppTheme.primaryTeal,
                ),
                children: const [
                  Text(
                    'Mobile frontend for veterinary clinic operations: '
                    'animals, appointments, vaccinations, and reminders.',
                  ),
                ],
              );
            },
          ),
          _SettingsTile(
            icon: Icons.cloud,
            title: 'API Endpoint',
            subtitle: 'http://10.0.2.2:5059/api',
            onTap: () {},
          ),
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppTheme.accentLight,
          child: Icon(icon, color: AppTheme.primaryTeal),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}