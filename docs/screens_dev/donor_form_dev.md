# 🔧 تطوير نموذج فاعل الخير (DonorFormPage)

## مسار الملف
`lib/features/donors/presentation/pages/donor_form_page.dart`

## التبعيات
- **Bloc**: `DonorFormBloc`
- **States**: `DonorFormInitial`, `DonorFormSaving`, `DonorFormSuccess`, `DonorFormError(String)`
- **Events**: `SaveDonorEvent(DonorEntity)`, `InitFormEvent(DonorEntity?)`
- **Use Cases**: `AddDonorUseCase`, `UpdateDonorUseCase`

## هيكل الـ Widget
```
BlocProvider<DonorFormBloc>
└── Scaffold
    ├── AppBar
    │   ├── title: Text (إضافة/تعديل حسب donor == null)
    │   └── leading: BackButton (مع تأكيد التجاهل)
    └── body: BlocListener<DonorFormBloc, DonorFormState>
        └── Form(key: _formKey)
            └── SingleChildScrollView
                └── Padding
                    └── Column
                        ├── TextFormField (الاسم)
                        │   └── validator: required, minLength(2)
                        ├── SizedBox
                        ├── TextFormField (الهاتف)
                        │   └── keyboardType: phone
                        │   └── validator: required, digitsOnly
                        ├── SizedBox
                        ├── TextFormField (ملاحظات)
                        │   └── maxLines: 3
                        ├── SizedBox
                        └── ElevatedButton ("حفظ")
```

## منطق العمل
1. `initState`: إذا `donor != null` → تعبئة الحقول بالبيانات الحالية
2. ضغط "حفظ":
   ```dart
   if (_formKey.currentState!.validate()) {
     final entity = DonorEntity(name: ..., phone: ..., notes: ...);
     context.read<DonorFormBloc>().add(SaveDonorEvent(entity));
   }
   ```
3. `BlocListener`:
   - `DonorFormSuccess` → `Navigator.pop(context, true)` مع نتيجة
   - `DonorFormError` → SnackBar بالخطأ
4. زر الرجوع: `WillPopScope` → إذا تغيرت البيانات → ConfirmDialog

## الملفات المطلوبة
```
lib/features/donors/presentation/
├── bloc/
│   ├── donor_form_bloc.dart
│   ├── donor_form_event.dart
│   └── donor_form_state.dart
└── pages/
    └── donor_form_page.dart
```
