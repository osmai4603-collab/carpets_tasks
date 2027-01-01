import 'package:carpets_tasks/features/human_resources/domain/entities/mosque_entity.dart';
import 'package:carpets_tasks/features/human_resources/domain/entities/mosque_personnel_entity.dart';
import 'package:carpets_tasks/core/routing/app_route_keys.dart';
import 'package:carpets_tasks/features/human_resources/presentation/cubit/mosques_cubit.dart';
import 'package:carpets_tasks/features/human_resources/presentation/cubit/mosques_state.dart';
import 'package:carpets_tasks/features/human_resources/presentation/pages/mosque_form_page.dart';
import 'package:carpets_tasks/features/human_resources/presentation/pages/mosques_page.dart';
import 'package:carpets_tasks/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MosquesPage', () {
    testWidgets('creates a mosque and includes it in search', (tester) async {
      final cubit = _TestMosquesCubit();
      await tester.pumpWidget(_buildPage(cubit));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      await _fillMosqueForm(tester, [
        'Old Mosque',
        'Sanaa',
        'Old City',
        'Ali',
        '12345',
      ]);
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();
      expect(find.text('Old Mosque'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).first, 'Old Mosque');
      await tester.pumpAndSettle();
      expect(_mosqueInList('Old Mosque'), findsOneWidget);
    });

    testWidgets('edits mosque details reflected in search', (tester) async {
      final cubit = _TestMosquesCubit(
        mosques: [_mosque(id: 1, name: 'Old Mosque')],
      );
      await tester.pumpWidget(_buildPage(cubit));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Edit'));
      await tester.pumpAndSettle();
      expect(find.text('Edit Mosque Data'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).first, 'New Mosque');
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();

      expect(find.text('New Mosque'), findsOneWidget);
      expect(find.text('Old Mosque'), findsNothing);

      await tester.enterText(find.byType(TextFormField).first, 'New Mosque');
      await tester.pumpAndSettle();
      expect(_mosqueInList('New Mosque'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).first, 'Old Mosque');
      await tester.pumpAndSettle();
      expect(find.text('New Mosque'), findsNothing);
    });

    testWidgets('deletes a mosque from the list and search', (tester) async {
      final cubit = _TestMosquesCubit(
        mosques: [_mosque(id: 1, name: 'Mosque to delete')],
      );
      await tester.pumpWidget(_buildPage(cubit));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).first, 'Mosque');
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Delete'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Delete'));
      await tester.pumpAndSettle();

      expect(find.text('Mosque to delete'), findsNothing);
      expect(cubit.state.mosques, isEmpty);
    });

    testWidgets('shows constraint errors and retains the linked mosque', (
      tester,
    ) async {
      final mosque = _mosque(id: 7, name: 'Linked Mosque');
      final cubit = _TestMosquesCubit(mosques: [mosque])
        ..deleteError = 'SQLITE_CONSTRAINT: mosque has linked mission tasks';
      await tester.pumpWidget(_buildPage(cubit));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Delete'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Delete'));
      await tester.pumpAndSettle();

      expect(find.text(cubit.deleteError!), findsOneWidget);
      expect(find.text('Linked Mosque'), findsOneWidget);
      expect(cubit.state.mosques, [mosque]);
    });

    testWidgets('adds an imam and an agent in one mosque form', (tester) async {
      final cubit = _TestMosquesCubit();
      await tester.pumpWidget(_buildPage(cubit));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      await _fillMosqueForm(tester, [
        'Multi-person Mosque',
        'Sanaa',
        'Old City',
        'First imam',
        '111',
      ]);
      final addAgentButton = find.byKey(
        const ValueKey('add-mosque-personnel-agent'),
      );
      await tester.ensureVisible(addAgentButton);
      await tester.pumpAndSettle();
      await tester.tap(addAgentButton);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).at(6), 'First agent');
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();

      expect(cubit.savedPersonnel, hasLength(2));
      expect(cubit.savedPersonnel.map((person) => person.role), [
        MosquePersonnelRole.imam,
        MosquePersonnelRole.agent,
      ]);
      expect(cubit.savedPersonnel.map((person) => person.name), [
        'First imam',
        'First agent',
      ]);
    });
  });
}

Finder _mosqueInList(String name) =>
    find.descendant(of: find.byType(ListView), matching: find.text(name)).first;

Widget _buildPage(_TestMosquesCubit cubit) {
  return BlocProvider<MosquesCubit>.value(
    value: cubit,
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const MosquesPage(),
      onGenerateRoute: (settings) {
        if (settings.name != AppRouteKeys.mosqueForm) return null;
        return MaterialPageRoute<MosqueFormSubmission>(
          builder: (_) => MosqueFormPage(
            mosque: settings.arguments as MosqueEntity?,
            loadPersonnel: (_) async => [],
          ),
        );
      },
    ),
  );
}

Future<void> _fillMosqueForm(WidgetTester tester, List<String> values) async {
  for (var index = 0; index < values.length; index++) {
    await tester.enterText(find.byType(TextFormField).at(index), values[index]);
  }
}

MosqueEntity _mosque({required int id, required String name}) {
  final now = DateTime(2026);
  return MosqueEntity(
    id: id,
    name: name,
    city: 'Sanaa',
    district: 'Old City',
    imamName: 'Ali',
    imamPhone: '12345',
    createdAt: now,
    updatedAt: now,
  );
}

class _TestMosquesCubit extends Cubit<MosquesState> implements MosquesCubit {
  _TestMosquesCubit({List<MosqueEntity> mosques = const []})
    : super(MosquesState(mosques: mosques, status: MosquesStatus.success));

  int _nextId = 1;
  String? deleteError;
  List<MosquePersonnelEntity> savedPersonnel = [];

  @override
  Future<void> loadMosques() async {}

  @override
  Future<void> addMosque(MosqueEntity mosque) async {
    emit(state.addItem(mosque.copyWith(id: _nextId++)));
  }

  @override
  Future<void> updateMosque(MosqueEntity mosque) async {
    emit(state.updateItem(mosque));
  }

  @override
  Future<void> saveMosqueWithPersonnel(
    MosqueEntity mosque,
    List<MosquePersonnelEntity> personnel,
  ) async {
    savedPersonnel = personnel;
    emit(
      mosque.id == null
          ? state.addItem(mosque.copyWith(id: _nextId++))
          : state.updateItem(mosque),
    );
  }

  @override
  Future<void> deleteMosque(int id) async {
    if (deleteError case final error?) {
      emit(state.toError(error));
      return;
    }
    emit(state.removeItem(id));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
