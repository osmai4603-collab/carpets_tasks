import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:carpets_tasks/l10n/app_localizations.dart';
import 'package:carpets_tasks/core/routing/app_router.dart';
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
    registerFallbackValue(
      const MissionEntity(
        id: 0,
        title: '',
        status: MissionStatusEnum.pendingApproval,
        installationPricePerMeter: 0,
        createdAt: '',
        updatedAt: '',
        isDeleted: false,
      ),
    );
  });

  setUp(() {
    mockMissionsCubit = MockMissionsCubit();
    // Stub fetchMissions to do nothing
    when(() => mockMissionsCubit.fetchMissions()).thenAnswer((_) async {});
    when(
      () => mockMissionsCubit.stream,
    ).thenAnswer((_) => const Stream.empty());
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
      onGenerateRoute: AppRouter.onGenerateRoute,
    );
  }

  testWidgets('يجب عرض مؤشر التحميل عند حالة MissionsLoading', (
    WidgetTester tester,
  ) async {
    when(() => mockMissionsCubit.state).thenReturn(MissionsLoading());

    await tester.pumpWidget(createWidgetUnderTest());

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('يجب عرض رسالة الخطأ وزر المحاولة عند حالة MissionsError', (
    WidgetTester tester,
  ) async {
    const errorMessage = 'حدث خطأ في تحميل البيانات';
    when(
      () => mockMissionsCubit.state,
    ).thenReturn(const MissionsError(message: errorMessage));

    await tester.pumpWidget(createWidgetUnderTest());

    expect(find.text(errorMessage), findsOneWidget);
    expect(find.text('إعادة المحاولة'), findsOneWidget);

    clearInteractions(mockMissionsCubit);
    await tester.tap(find.text('إعادة المحاولة'));
    verify(() => mockMissionsCubit.fetchMissions()).called(1);
  });

  testWidgets(
    'يجب عرض قائمة الحملات وإحصائيات الموارد عند حالة MissionsLoaded',
    (WidgetTester tester) async {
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

      when(
        () => mockMissionsCubit.state,
      ).thenReturn(MissionsLoaded(missions: missions));

      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // Header counts are derived from campaigns and their approved statuses.
      expect(find.textContaining('نظرة عامة على الموارد'), findsOneWidget);
      expect(find.text('إجمالي الحملات'), findsOneWidget);
      expect(find.text('المهمات النشطة'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
      expect(find.text('تم تركيبه'), findsNothing);
      expect(find.text('تحت التجهيز'), findsNothing);
      expect(find.text('3 مساجد'), findsNothing);
      expect(find.textContaining('15,400'), findsNothing);
      expect(find.textContaining('53%'), findsNothing);

      // Verify search and filter components exist
      expect(find.byType(TextField), findsOneWidget);

      // Verify missions are listed
      expect(find.text('حملة الباحة الأولى'), findsOneWidget);
      expect(find.text('وصف حملة الباحة الأولى بالتفصيل'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('حملة مكة الكبرى'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('حملة مكة الكبرى'), findsOneWidget);

      // Verify progress/badges are shown correctly
      expect(
        find.text('50%'),
        findsOneWidget,
      ); // Budget progress of الباحة is 500/1000 = 50%
      expect(
        find.text('اكتمال التمويل'),
        findsOneWidget,
      ); // Budget progress of مكة is 2000/2000 = 100%
    },
  );

  testWidgets('creates a campaign with a persisted workflow status', (
    WidgetTester tester,
  ) async {
    when(
      () => mockMissionsCubit.state,
    ).thenReturn(const MissionsLoaded(missions: []));
    when(() => mockMissionsCubit.addMission(any())).thenAnswer((_) async {});

    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('add-campaign-button')));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'حفظ'));
    await tester.pumpAndSettle();
    expect(find.text('اسم الحملة مطلوب'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('campaign-title-field')),
      'حملة جديدة',
    );
    await tester.enterText(
      find.byKey(const ValueKey('campaign-budget-field')),
      '-5',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'حفظ'));
    await tester.pumpAndSettle();
    expect(find.text('أدخل ميزانية صحيحة غير سالبة'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('campaign-description-field')),
      'وصف الحملة',
    );
    await tester.enterText(
      find.byKey(const ValueKey('campaign-budget-field')),
      '1200',
    );
    await tester.tap(find.byKey(const ValueKey('campaign-status-field')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('معاينة').last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'حفظ'));
    await tester.pumpAndSettle();

    final created =
        verify(() => mockMissionsCubit.addMission(captureAny())).captured.single
            as MissionEntity;
    expect(created.id, 0);
    expect(created.title, 'حملة جديدة');
    expect(created.description, 'وصف الحملة');
    expect(created.totalBudget, 1200);
    expect(created.status, MissionStatusEnum.surveying);
    expect(created.isDeleted, isFalse);
  });

  testWidgets('edits and deletes a campaign only after confirmation', (
    WidgetTester tester,
  ) async {
    final mission = MissionEntity(
      id: 23,
      title: 'حملة قائمة',
      description: 'وصف سابق',
      status: MissionStatusEnum.pendingApproval,
      installationPricePerMeter: 12,
      totalBudget: 3000,
      receivedAmount: 500,
      startDate: '2026-05-01',
      endDate: '2026-06-01',
      createdAt: '2026-04-01',
      updatedAt: '2026-04-02',
      isDeleted: false,
    );
    when(
      () => mockMissionsCubit.state,
    ).thenReturn(MissionsLoaded(missions: [mission]));
    when(() => mockMissionsCubit.updateMission(any())).thenAnswer((_) async {});
    when(() => mockMissionsCubit.deleteMission(any())).thenAnswer((_) async {});

    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('edit-campaign-23')));
    await tester.tap(find.byKey(const ValueKey('edit-campaign-23')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('campaign-title-field')),
      'حملة معدلة',
    );
    await tester.tap(find.byKey(const ValueKey('campaign-status-field')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تقدير تكلفة').last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'حفظ'));
    await tester.pumpAndSettle();

    final updated =
        verify(
              () => mockMissionsCubit.updateMission(captureAny()),
            ).captured.single
            as MissionEntity;
    expect(updated.id, mission.id);
    expect(updated.title, 'حملة معدلة');
    expect(updated.status, MissionStatusEnum.estimating);
    expect(updated.receivedAmount, mission.receivedAmount);
    expect(updated.createdAt, mission.createdAt);

    await tester.ensureVisible(
      find.byKey(const ValueKey('delete-campaign-23')),
    );
    await tester.tap(find.byKey(const ValueKey('delete-campaign-23')));
    await tester.pumpAndSettle();
    expect(find.text('هل تريد حذف الحملة «حملة قائمة»؟'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('confirm-delete-campaign-23')));
    await tester.pumpAndSettle();
    verify(() => mockMissionsCubit.deleteMission(23)).called(1);
  });
}
