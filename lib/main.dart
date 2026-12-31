import 'package:flutter/material.dart';
import 'package:carpets_tasks/app.dart';
import 'package:carpets_tasks/core/utils/prefs_service.dart';
import 'package:carpets_tasks/core/database/sqlite_service.dart';
import 'package:carpets_tasks/features/control/data/services/notification_generation_service.dart';
import 'package:carpets_tasks/init_dependencies.dart';

void main() async {
  // 1. ضمان تهيئة روابط فلاتر
  WidgetsFlutterBinding.ensureInitialized();

  // 2. تهيئة التفضيلات المحلية
  await PrefsService.init();
  // hello world

  // 3. تهيئة حقن التبعيات
  await initDependencies();

  // 4. تهيئة قاعدة البيانات (لضمان إنشاء الجداول عند التشغيل الأول)
  await SqliteService.instance.database;
  await sl<NotificationGenerationService>().initialize();

  // 5. تشغيل التطبيق
  runApp(const CarpetsApp());
}
