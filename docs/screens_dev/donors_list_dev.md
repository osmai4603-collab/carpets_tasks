# 🔧 تطوير قائمة فاعلي الخير (DonorsListPage)

## مسار الملف
`lib/features/donors/presentation/pages/donors_list_page.dart`

## التبعيات
- **Bloc**: `DonorsBloc`
- **States**: `DonorsInitial`, `DonorsLoading`, `DonorsLoaded(List<DonorEntity>)`, `DonorsError(String)`
- **Events**: `LoadDonorsEvent`, `SearchDonorsEvent(String query)`, `DeleteDonorEvent(int id)`
- **Use Cases**: `GetAllDonorsUseCase`, `DeleteDonorUseCase`

## هيكل الـ Widget
```
BlocProvider<DonorsBloc>
└── Scaffold
    ├── AppBar (عنوان: "فاعلو الخير")
    ├── drawer: AppDrawer(currentRoute)
    ├── body: Column
    │   ├── Padding
    │   │   └── TextFormField (بحث بالاسم أو الهاتف)
    │   └── Expanded
    │       └── BlocBuilder<DonorsBloc, DonorsState>
    │           ├── Loading → CircularProgressIndicator
    │           ├── Loaded(empty) → EmptyStateWidget
    │           ├── Loaded(list) → ListView.builder
    │           │   └── Dismissible (سحب للحذف/تعديل)
    │           │       └── _DonorCard(donor)
    │           └── Error → ErrorWidget
    └── floatingActionButton: FAB → DonorFormPage
```

## Widget: _DonorCard
```
Card
└── ListTile
    ├── leading: CircleAvatar (أول حرف من الاسم)
    ├── title: Text (الاسم)
    ├── subtitle: Column
    │   ├── Text (رقم الهاتف)
    │   └── Text ("X مهام" + التاريخ)
    └── trailing: Icon (سهم)
```

## منطق العمل
1. `initState` → `add(LoadDonorsEvent)`
2. البحث: `onChanged` → `add(SearchDonorsEvent(query))` مع debounce
3. سحب يمين → حذف مع ConfirmDialog
4. سحب يسار → تعديل (Navigator.push → DonorFormPage)
5. FAB → `Navigator.push(DonorFormPage())` بدون donor (إضافة)
6. ضغط بطاقة → `Navigator.push(DonorDetailsPage(donor))`

## الملفات المطلوبة
```
lib/features/donors/presentation/
├── bloc/
│   ├── donors_bloc.dart
│   ├── donors_event.dart
│   └── donors_state.dart
├── pages/
│   └── donors_list_page.dart
└── widgets/
    ├── donor_card.dart
    └── donors_empty_state.dart
```
