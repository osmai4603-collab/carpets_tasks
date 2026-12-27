import 'package:carpets_tasks/core/usecase/usecase.dart';
import 'package:carpets_tasks/core/errors/failure.dart';
import 'package:carpets_tasks/features/human_resources/domain/entities/worker_entity.dart';
import 'package:carpets_tasks/features/human_resources/domain/usecases/worker_usecases.dart';
import 'package:carpets_tasks/features/human_resources/presentation/cubit/workers_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockGetWorkersUseCase extends Mock implements GetWorkersUseCase {}

class MockAddWorkerUseCase extends Mock implements AddWorkerUseCase {}

class MockUpdateWorkerUseCase extends Mock implements UpdateWorkerUseCase {}

class MockDeleteWorkerUseCase extends Mock implements DeleteWorkerUseCase {}

class FakeNoParams extends Fake implements NoParams {}

class FakeWorkerParams extends Fake implements WorkerParams {}

class FakeIdParams extends Fake implements IdParams {}

void main() {
  late MockGetWorkersUseCase getWorkers;
  late MockAddWorkerUseCase addWorker;
  late MockUpdateWorkerUseCase updateWorker;
  late MockDeleteWorkerUseCase deleteWorker;
  late WorkersCubit cubit;

  setUpAll(() {
    registerFallbackValue(FakeNoParams());
    registerFallbackValue(FakeWorkerParams());
    registerFallbackValue(FakeIdParams());
  });

  setUp(() {
    getWorkers = MockGetWorkersUseCase();
    addWorker = MockAddWorkerUseCase();
    updateWorker = MockUpdateWorkerUseCase();
    deleteWorker = MockDeleteWorkerUseCase();
    cubit = WorkersCubit(
      getWorkersUseCase: getWorkers,
      addWorkerUseCase: addWorker,
      updateWorkerUseCase: updateWorker,
      deleteWorkerUseCase: deleteWorker,
    );
  });

  tearDown(() => cubit.close());

  test('lists active workers and completes add, edit, and delete', () async {
    final active = WorkerEntity(
      id: 1,
      name: 'Existing worker',
      phone: '0500000001',
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
    );
    final deleted = active.copyWith(id: 2, name: 'Deleted worker', isDeleted: true);
    when(() => getWorkers(params: any(named: 'params'))).thenAnswer(
      (_) async => Right<Failure, List<WorkerEntity>>([active, deleted]),
    );
    when(() => addWorker(params: any(named: 'params'))).thenAnswer(
      (_) async => const Right<Failure, int>(3),
    );
    when(() => updateWorker(params: any(named: 'params'))).thenAnswer(
      (_) async => const Right<Failure, void>(null),
    );
    when(() => deleteWorker(params: any(named: 'params'))).thenAnswer(
      (_) async => const Right<Failure, void>(null),
    );

    await cubit.loadWorkers();
    expect(cubit.state.workers, [active]);

    final newWorker = WorkerEntity(
      name: 'New worker',
      phone: '0500000002',
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
    );
    await cubit.addWorker(newWorker);
    expect(cubit.state.workers.first.id, 3);

    final edited = cubit.state.workers.first.copyWith(name: 'Edited worker');
    await cubit.updateWorker(edited);
    expect(cubit.state.workers.first.name, 'Edited worker');

    await cubit.deleteWorker(3);
    expect(cubit.state.workers.map((worker) => worker.id), [1]);
  });
}
