import 'package:carpets_tasks/core/enums/transporter_type_enum.dart';
import 'package:carpets_tasks/core/errors/failure.dart';
import 'package:carpets_tasks/core/usecase/usecase.dart';
import 'package:carpets_tasks/features/human_resources/domain/entities/transporter_entity.dart';
import 'package:carpets_tasks/features/human_resources/domain/usecases/transporter_usecases.dart';
import 'package:carpets_tasks/features/human_resources/presentation/cubit/transporters_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockGetTransportersUseCase extends Mock
    implements GetTransportersUseCase {}

class MockAddTransporterUseCase extends Mock
    implements AddTransporterUseCase {}

class MockUpdateTransporterUseCase extends Mock
    implements UpdateTransporterUseCase {}

class MockDeleteTransporterUseCase extends Mock
    implements DeleteTransporterUseCase {}

class FakeNoParams extends Fake implements NoParams {}

class FakeTransporterParams extends Fake implements TransporterParams {}

class FakeIdParams extends Fake implements IdParams {}

void main() {
  late MockGetTransportersUseCase getTransporters;
  late MockAddTransporterUseCase addTransporter;
  late MockUpdateTransporterUseCase updateTransporter;
  late MockDeleteTransporterUseCase deleteTransporter;
  late TransportersCubit cubit;

  setUpAll(() {
    registerFallbackValue(FakeNoParams());
    registerFallbackValue(FakeTransporterParams());
    registerFallbackValue(FakeIdParams());
  });

  setUp(() {
    getTransporters = MockGetTransportersUseCase();
    addTransporter = MockAddTransporterUseCase();
    updateTransporter = MockUpdateTransporterUseCase();
    deleteTransporter = MockDeleteTransporterUseCase();
    cubit = TransportersCubit(
      getTransportersUseCase: getTransporters,
      addTransporterUseCase: addTransporter,
      updateTransporterUseCase: updateTransporter,
      deleteTransporterUseCase: deleteTransporter,
    );
  });

  tearDown(() => cubit.close());

  test('lists active transporters and completes add, edit, and delete', () async {
    final active = TransporterEntity(
      id: 1,
      name: 'Existing transporter',
      phone: '0500000001',
      type: TransporterTypeEnum.pickup,
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
    );
    final deleted = TransporterEntity(
      id: 2,
      name: 'Deleted transporter',
      phone: '0500000002',
      type: TransporterTypeEnum.dina,
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
      isDeleted: true,
    );
    when(() => getTransporters(params: any(named: 'params'))).thenAnswer(
      (_) async => Right<Failure, List<TransporterEntity>>([active, deleted]),
    );
    when(() => addTransporter(params: any(named: 'params'))).thenAnswer(
      (_) async => const Right<Failure, int>(3),
    );
    when(() => updateTransporter(params: any(named: 'params'))).thenAnswer(
      (_) async => const Right<Failure, void>(null),
    );
    when(() => deleteTransporter(params: any(named: 'params'))).thenAnswer(
      (_) async => const Right<Failure, void>(null),
    );

    await cubit.loadTransporters();
    expect(cubit.state.transporters, [active]);

    final newTransporter = TransporterEntity(
      name: 'New transporter',
      phone: '0500000003',
      type: TransporterTypeEnum.trailer,
      routes: 'North route',
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
    );
    await cubit.addTransporter(newTransporter);
    expect(cubit.state.transporters.first.id, 3);
    expect(cubit.state.transporters.first.routes, 'North route');

    final added = cubit.state.transporters.first;
    final edited = TransporterEntity(
      id: added.id,
      name: 'Edited transporter',
      phone: added.phone,
      type: added.type,
      routes: added.routes,
      address: added.address,
      notes: added.notes,
      createdAt: added.createdAt,
      updatedAt: DateTime(2026, 1, 2),
    );
    await cubit.updateTransporter(edited);
    expect(cubit.state.transporters.first.name, 'Edited transporter');

    await cubit.deleteTransporter(3);
    expect(
      cubit.state.transporters.map((transporter) => transporter.id),
      [1],
    );
  });
}
