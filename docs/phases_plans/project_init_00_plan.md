# 🏗️ خطة الميزة 00: تهيئة المشروع (Project Initialization)
> [!NOTE]
> المهام التنفيذية لهذه الخطة موجودة في: [project_init_00_tasks.md](../phases_plans_tasks/project_init_00_tasks.md)


## الهدف
تهيئة بنية المشروع الأساسية وفق معمارية Clean Architecture وإعداد جميع المكونات المشتركة.

## المخرجات المتوقعة
1. بنية مجلدات Clean Architecture كاملة
2. قاعدة بيانات SQLite مهيأة مع نظام إصدارات
3. نظام ثيم متكامل (ألوان، خطوط، مسافات، حواف، أيقونات)
4. نظام ترجمة عربي
5. كلاسات أساسية (Entity, Failure, UseCase, AppEnum)
6. شاشة قفل التطبيق بكلمة مرور
7. MaterialApp مع Navigator
8. نظام التفضيلات (SharedPreferences)

## المكونات الأساسية

### 1. بنية المجلدات
```
lib/
├── core/
│   ├── database/        # SQLite setup
│   ├── theme/           # الثيم والألوان
│   ├── localization/    # الترجمة
│   ├── constants/       # الثوابت (أيقونات، مسافات، أحجام...)
│   ├── routing/         # Navigator
│   ├── utils/           # أدوات مساعدة
│   └── shared/          # كلاسات مشتركة (Entity, Failure, UseCase)
├── features/
│   └── auth/            # شاشة كلمة المرور
└── main.dart
```

### 2. قاعدة البيانات
- إعداد SQLite3 مع DatabaseHelper
- نظام إصدارات (Migration System)
- الإصدار 1: الجداول الأساسية (donors, workers, transporters)

### 3. شاشة كلمة المرور
- شاشة إدخال كلمة المرور عند فتح التطبيق
- حفظ كلمة المرور في SharedPreferences (مشفرة)
- إمكانية تغيير كلمة المرور من الإعدادات

## التبعيات (Dependencies)
```yaml
dependencies:
  flutter_bloc: ^9.x
  
  sqlite3_flutter_libs: ^0.5.x
  sqlite3: ^2.x
  shared_preferences: ^2.x
  path_provider: ^2.x
  equatable: ^2.x
  dartz: ^0.10.x
  intl: ^0.19.x
  flutter_localizations: (sdk)
```
