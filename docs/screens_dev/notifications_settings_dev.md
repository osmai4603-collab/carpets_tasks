# 🔧 تطوير الإشعارات + الإعدادات

## 1. الإشعارات (NotificationsPage)
**المسار**: `lib/features/notifications/presentation/pages/notifications_page.dart`

### التبعيات
- **Bloc**: `NotificationsBloc`
- **Events**: `LoadNotificationsEvent`, `MarkAsReadEvent(id)`, `MarkAllAsReadEvent`, `DeleteNotificationEvent(id)`
- **حزمة**: `flutter_local_notifications`

### هيكل الـ Widget
```
Scaffold
├── AppBar ("الإشعارات" + زر "تحديد الكل كمقروء")
└── body: BlocBuilder
    └── list.isEmpty ? EmptyState : ListView.builder
        └── Dismissible (سحب للحذف)
            └── _NotificationTile
                ├── leading: Icon (حسب النوع: ⏰💰⚠️)
                ├── title: Text (العنوان)
                ├── subtitle: Text (النص + التاريخ)
                └── tileColor: isRead ? null : highlightColor
                onTap: → markAsRead + navigate to related item
```

### الملفات
```
lib/features/notifications/
├── data/ + domain/ + presentation/
│   ├── bloc/ (notifications_bloc +events +states)
│   ├── pages/notifications_page.dart
│   └── widgets/notification_tile.dart
└── services/
    └── notification_scheduler_service.dart
```

---

## 2. الإعدادات (SettingsPage)
**المسار**: `lib/features/settings/presentation/pages/settings_page.dart`

### التبعيات
- **Bloc**: `SettingsBloc`
- **Events**: `LoadSettingsEvent`, `ChangeThemeEvent`, `ChangeCurrencyEvent`, `ChangeAutoLockEvent`, `ExportBackupEvent`, `ImportBackupEvent`, `ChangePasswordEvent`
- **خدمات**: `BackupService`, `ThemeService`

### هيكل الـ Widget
```
Scaffold
├── AppBar ("الإعدادات")
└── body: ListView
    ├── _SectionTitle("الحماية")
    ├── ListTile ("تغيير كلمة المرور") → _PasswordChangeDialog
    ├── ListTile ("القفل التلقائي") → trailing: DropdownButton
    ├── Divider
    ├── _SectionTitle("المظهر")
    ├── ListTile ("الثيم") → trailing: SegmentedButton(فاتح/داكن/تلقائي)
    ├── Divider
    ├── _SectionTitle("العملة")
    ├── ListTile → trailing: DropdownButton(YER/SAR/USD)
    ├── Divider
    ├── _SectionTitle("النسخ الاحتياطي")
    ├── ListTile ("تصدير نسخة") → onTap: exportBackup
    ├── ListTile ("استيراد نسخة") → onTap: importBackup
    ├── ListTile ("آخر نسخة: [التاريخ]")
    ├── Divider
    ├── _SectionTitle("حول التطبيق")
    └── ListTile (الاسم + الإصدار)
```

### BackupService
```dart
class BackupService {
  Future<File> exportDatabase() async {
    final dbPath = await getDatabasePath();
    final backupDir = await getApplicationDocumentsDirectory();
    final backupFile = File('${backupDir.path}/backup_${DateTime.now()}.db');
    return File(dbPath).copy(backupFile.path);
  }

  Future<void> importDatabase(File backupFile) async {
    final dbPath = await getDatabasePath();
    await backupFile.copy(dbPath);
    // إعادة تشغيل التطبيق
  }
}
```

### الملفات
```
lib/features/settings/
├── presentation/
│   ├── bloc/ (settings_bloc +events +states)
│   ├── pages/settings_page.dart
│   └── widgets/ (password_change_dialog)
└── services/
    └── backup_service.dart
```
