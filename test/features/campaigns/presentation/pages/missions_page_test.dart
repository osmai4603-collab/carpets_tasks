import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:carpets_tasks/l10n/app_localizations.dart';
import 'package:carpets_tasks/features/campaigns/domain/entities/mission_entity.dart';
import 'package:carpets_tasks/features/campaigns/presentation/cubit/missions_cubit.dart';
import 'package:carpets_tasks/features/campaigns/presentation/cubit/missions_state.dart';
import 'package:carpets_tasks/features/campaigns/presentation/pages/missions_page.dart';
import 'package:carpets_tasks/core/enums/mission_status_enum.dart';

class MockMissionsCubit extends Mock implements MissionsCubit {}

void main() {
  late MockMissionsCubit mockMissionsCubit;

  setUpAll(() {
    registerFallbackValue(MissionsLoading());
  });

  setUp(() {
    mockMissionsCubit = MockMissionsCubit();
    // Stub fetchMissions to do nothing
    when(() => mockMissionsCubit.fetchMissions()).thenAnswer((_) async {});
  });

  Widget createWidgetUnderTest() {
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('ar'),
      home: BlocProvider<MissionsCubit>.value(
        value: mockMissionsCubit,
        child: const MissionsPage(),
      ),
    );
  }

  testWidgets('يجب عرض مؤشر التحميل عند حالة MissionsLoading', (WidgetTester tester) async {
    when(() => mockMissionsCubit.state).thenReturn(MissionsLoading());

    await tester.pumpWidget(createWidgetUnderTest());

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('يجب عرض رسالة الخطأ وزر المحاولة عند حالة MissionsError', (WidgetTester tester) async {
    const errorMessage = 'حدث خطأ في تحميل البيانات';
    when(() => mockMissionsCubit.state).thenReturn(const MissionsError(message: errorMessage));

    await tester.pumpWidget(createWidgetUnderTest());

    expect(find.text(errorMessage), findsOneWidget);
    expect(find.text('إعادة المحاولة'), findsOneWidget);

    await tester.tap(find.text('إعادة المحاولة'));
    verify(() => mockMissionsCubit.fetchMissions()).called(1);
  });

  testWidgets('يجب عرض قائمة الحملات وإحصائيات الموارد عند حالة MissionsLoaded', (WidgetTester tester) async {
    final missions = [
      MissionEntity(
        id: 1,
        title: 'حملة الباحة الأولى',
        description: 'وصف حملة الباحة الأولى بالتفصيل',
        status: MissionStatusEnum.executing,
        installationPricePerMeter: 10,
        totalBudget: 1000,
        receivedAmount: 500,
        startDate: '2026-05-01',
        endDate: '2026-06-01',
        createdAt: '2026-05-01',
        updatedAt: '2026-05-01',
        isDeleted: false,
      ),
      MissionEntity(
        id: 2,
        title: 'حملة مكة الكبرى',
        description: 'تغطية مساجد مكة المكرمة الكبرى',
        status: MissionStatusEnum.pendingApproval,
        installationPricePerMeter: 12,
        totalBudget: 2000,
        receivedAmount: 2000,
        startDate: '2026-06-01',
        endDate: '2026-07-01',
        createdAt: '2026-05-01',
        updatedAt: '2026-05-01',
        isDeleted: false,
      ),
    ];

    when(() => mockMissionsCubit.state).thenReturn(MissionsLoaded(missions: missions));

    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pumpAndSettle();

    // Verify stats header titles are displayed
    expect(find.textContaining('نظرة عامة على الموارد'), findsOneWidget);
    expect(find.textContaining('تم تركيبه'), findsOneWidget);
    expect(find.textContaining('تحت التجهيز'), findsOneWidget);

    // Verify search and filter components exist
    expect(find.byType(TextField), findsOneWidget);

    // Verify missions are listed
    expect(find.text('حملة الباحة الأولى'), findsOneWidget);
    expect(find.text('وصف حملة الباحة الأولى بالتفصيل'), findsOneWidget);
    expect(find.text('حملة مكة الكبرى'), findsOneWidget);

    // Verify progress/badges are shown correctly
    expect(find.text('50%'), findsOneWidget); // Budget progress of الباحة is 500/1000 = 50%
    expect(find.text('اكتمال التمويل'), findsOneWidget); // Budget progress of مكة is 2000/2000 = 100%
  });
}
