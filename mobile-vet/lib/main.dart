import 'package:flutter/foundation.dart' show kIsWeb; // Web kontrolü için şart
import 'package:flutter/material.dart';

import 'app.dart';
import 'core/services/notification_service_exporter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // EĞER WEB (Tarayıcı) ORTAMINDA DEĞİLSEK BİLDİRİMLERİ BAŞLAT (Kesin Çözüm)
  if (!kIsWeb) {
    await NotificationService.instance.initialize();
  }
  
  runApp(const VetApp());
}