import 'package:carpets_tasks/core/errors/failure.dart';
import 'package:carpets_tasks/features/human_resources/domain/entities/mosque_entity.dart';
import 'package:carpets_tasks/features/human_resources/domain/repositories/hr_repository.dart';
import 'package:carpets_tasks/features/human_resources/domain/usecases/mosque_usecases.dart';
import 'package:carpets_tasks/features/human_resources/presentation/cubit/mosques_cubit.dart';
import 'package:carpets_tasks/features/human_resources/presentation/cubit/mosques_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

void main() {
  test(
    'surfaces a delete constraint failure without dropping the mosque',
    () async {
      final repository = _MockHrRepository();
      final mosque = _mosque();
      const errorMessage = 'SQLITE_CONSTRAINT: linked mission task';
      when(
        () => repository.getMosques(),
      ).thenAnswer((_) async => Right([mosque]));
      when(
        () => repository.deleteMosque(mosque.id!),
      ).thenAnswer((_) async => const Left(DatabaseFailure(errorMessage)));
      final cubit = _createCubit(repository);
      addTearDown(cubit.close);

      await cubit.loadMosques();
      await cubit.deleteMosque(mosque.id!);

      expect(cubit.state.status, MosquesStatus.failure);
      expect(cubit.state.errorMessage, errorMessage);
      expect(cubit.state.mosques, [mosque]);
    },
  );
}

MosquesCubit _createCubit(HrRepository repository) {
  return MosquesCubit(
    getMosquesUseCase: GetMosquesUseCase(repository),
    addMosqueUseCase: AddMosqueUseCase(repository),
    updateMosqueUseCase: UpdateMosqueUseCase(repository),
    deleteMosqueUseCase: DeleteMosqueUseCase(repository),
    saveMosqueWithPersonnelUseCase: SaveMosqueWithPersonnelUseCase(repository),
  );
}

MosqueEntity _mosque() {
  final now = DateTime(2026);
  return MosqueEntity(
    id: 7,
    name: 'Linked Mosque',
    city: 'Sanaa',
    district: 'Old City',
    imamName: 'Ali',
    imamPhone: '12345',
    createdAt: now,
    updatedAt: now,
  );
}

class _MockHrRepository extends Mock implements HrRepository {}
