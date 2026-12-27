import 'package:flutter/material.dart';
import 'package:carpets_tasks/core/theme/app_theme.dart';
import 'package:carpets_tasks/core/localization/app_locale.dart';
import 'package:carpets_tasks/features/auth/presentation/pages/auth_gate.dart';
import 'package:carpets_tasks/features/execution/presentation/pages/dashboard_page.dart';

class CarpetsApp extends StatelessWidget {
  const CarpetsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'إدارة سجاد المساجد',

      // التنقل
      // navigatorKey: AppRoute.navigatorKey,

      // الهوية البصرية
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.light, // يدعم الوضع التلقائي بناءً على النظام
      // اللغة والترجمة
      localizationsDelegates: AppLocale.localizationsDelegates,
      supportedLocales: AppLocale.supportedLocales,
      locale: AppLocale.defaultLocale,

      // المسارات (استخدام Navigator القياسي)
      home: const AuthGate(child: DashboardPage()),
    );
  }
}
