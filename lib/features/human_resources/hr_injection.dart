import 'package:carpets_tasks/features/human_resources/data/datasources/hr_local_datasource.dart';
import 'package:carpets_tasks/features/human_resources/data/repositories/hr_repository_impl.dart';
import 'package:carpets_tasks/features/human_resources/domain/repositories/hr_repository.dart';
import 'package:carpets_tasks/features/human_resources/domain/usecases/worker_usecases.dart';
import 'package:carpets_tasks/features/human_resources/domain/usecases/transporter_usecases.dart';
import 'package:carpets_tasks/features/human_resources/domain/usecases/mosque_usecases.dart';
import 'package:carpets_tasks/features/human_resources/presentation/cubit/workers_cubit.dart';
import 'package:carpets_tasks/features/human_resources/presentation/cubit/transporters_cubit.dart';
import 'package:carpets_tasks/features/human_resources/presentation/cubit/mosques_cubit.dart';
import 'package:get_it/get_it.dart';

final sl = GetIt.instance;

Future<void> initHrDependencies() async {
  // Data Source
  sl.registerLazySingleton<HrLocalDataSource>(
    () => HrLocalDataSourceImpl(sl()),
  );

  // Repository
  sl.registerLazySingleton<HrRepository>(() => HrRepositoryImpl(sl()));

  // Use Cases - Workers
  sl.registerLazySingleton(() => GetWorkersUseCase(sl()));
  sl.registerLazySingleton(() => AddWorkerUseCase(sl()));
  sl.registerLazySingleton(() => UpdateWorkerUseCase(sl()));
  sl.registerLazySingleton(() => DeleteWorkerUseCase(sl()));

  // Use Cases - Transporters
  sl.registerLazySingleton(() => GetTransportersUseCase(sl()));
  sl.registerLazySingleton(() => AddTransporterUseCase(sl()));
  sl.registerLazySingleton(() => UpdateTransporterUseCase(sl()));
  sl.registerLazySingleton(() => DeleteTransporterUseCase(sl()));

  // Use Cases - Mosques
  sl.registerLazySingleton(() => GetMosquesUseCase(sl()));
  sl.registerLazySingleton(() => AddMosqueUseCase(sl()));
  sl.registerLazySingleton(() => UpdateMosqueUseCase(sl()));
  sl.registerLazySingleton(() => DeleteMosqueUseCase(sl()));
  sl.registerLazySingleton(() => GetMosquePersonnelUseCase(sl()));
  sl.registerLazySingleton(() => SaveMosqueWithPersonnelUseCase(sl()));

  // Cubits (Factory registration)
  sl.registerFactory(
    () => WorkersCubit(
      getWorkersUseCase: sl(),
      addWorkerUseCase: sl(),
      updateWorkerUseCase: sl(),
      deleteWorkerUseCase: sl(),
    ),
  );

  sl.registerFactory(
    () => TransportersCubit(
      getTransportersUseCase: sl(),
      addTransporterUseCase: sl(),
      updateTransporterUseCase: sl(),
      deleteTransporterUseCase: sl(),
    ),
  );

  sl.registerFactory(
    () => MosquesCubit(
      getMosquesUseCase: sl(),
      addMosqueUseCase: sl(),
      updateMosqueUseCase: sl(),
      deleteMosqueUseCase: sl(),
      saveMosqueWithPersonnelUseCase: sl(),
    ),
  );
}
