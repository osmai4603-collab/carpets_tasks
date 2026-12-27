# 🔧 تطوير القائمة الجانبية (AppDrawer)

## مسار الملف
`lib/core/widgets/app_drawer.dart`

## التبعيات
- **Bloc**: لا يحتاج Bloc مستقل (يستخدم Navigator فقط)
- يستقبل: `String currentRoute` لتحديد العنصر النشط

## هيكل الـ Widget
```
Drawer
└── Column
    ├── DrawerHeader
    │   ├── Icon (أيقونة التطبيق)
    │   └── Text (اسم التطبيق)
    ├── Expanded
    │   └── ListView
    │       ├── _DrawerItem(icon, title, route, isActive) × 11
    │       ├── Divider (بين المجموعات)
    │       └── ...
    └── Padding
        └── Text ("الإصدار 1.0.0")
```

## منطق العمل
```dart
class AppDrawer extends StatelessWidget {
  final String currentRoute;
  
  void _navigateTo(BuildContext context, String route) {
    Navigator.pop(context); // إغلاق Drawer
    if (route != currentRoute) {
      Navigator.pushReplacementNamed(context, route);
    }
  }
}
```

## مجموعات القائمة
```dart
// المجموعة 1: الرئيسية
[لوحة التحكم]
// Divider
// المجموعة 2: إدارة المهام
[المهام, المساجد]
// Divider
// المجموعة 3: الأشخاص
[فاعلو الخير, المفرشون, الناقلون]
// Divider
// المجموعة 4: المالية
[التكاليف, المشتريات, التقارير]
// Divider
// المجموعة 5: النظام
[الإشعارات, الإعدادات]
```

## الملفات المطلوبة
```
lib/core/widgets/
└── app_drawer.dart
```
