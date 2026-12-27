# 🔧 تطوير شاشة كلمة المرور (PasswordLockPage)

## مسار الملف
`lib/features/auth/presentation/pages/password_lock_page.dart`

## التبعيات
- **Bloc**: `AuthBloc`
- **States**: `AuthInitial`, `AuthLoading`, `AuthSuccess`, `AuthFailure`, `AuthLocked`
- **Events**: `CheckPasswordEvent(String password)`, `ResetAttemptsEvent`
- **مصدر البيانات**: `SharedPreferences` (كلمة المرور المشفرة + عدد المحاولات)

## هيكل الـ Widget
```
BlocProvider<AuthBloc>
└── Scaffold
    └── Center
        └── SingleChildScrollView
            └── Column
                ├── Icon / AppLogo
                ├── Text (اسم التطبيق)
                ├── SizedBox
                ├── TextFormField (كلمة المرور)
                │   └── suffixIcon: IconButton (إظهار/إخفاء)
                ├── SizedBox
                ├── BlocConsumer<AuthBloc, AuthState>
                │   └── ElevatedButton ("دخول")
                └── BlocBuilder (رسالة خطأ / قفل مؤقت)
```

## منطق العمل
1. عند الضغط "دخول": `context.read<AuthBloc>().add(CheckPasswordEvent(password))`
2. في الـ Bloc:
   - جلب كلمة المرور من SharedPreferences
   - مقارنة (مع تشفير)
   - نجاح → `AuthSuccess` → Navigator.pushReplacement → DashboardPage
   - فشل → زيادة عداد المحاولات
   - 3 محاولات → `AuthLocked(duration: 30)` → عداد تنازلي
3. عند أول استخدام: إذا لم توجد كلمة مرور → توجيه لشاشة تعيين كلمة مرور

## الملفات المطلوبة
```
lib/features/auth/
├── data/
│   └── datasources/
│       └── auth_local_data_source.dart
├── domain/
│   └── usecases/
│       ├── verify_password_usecase.dart
│       └── set_password_usecase.dart
└── presentation/
    ├── bloc/
    │   ├── auth_bloc.dart
    │   ├── auth_event.dart
    │   └── auth_state.dart
    └── pages/
        └── password_lock_page.dart
```
