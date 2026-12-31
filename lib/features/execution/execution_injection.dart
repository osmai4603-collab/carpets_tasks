import 'package:get_it/get_it.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/database/sqlite_service.dart';
import 'data/datasources/execution_local_datasource.dart';
import 'data/datasources/execution_local_datasource_impl.dart';
import 'data/repositories/execution_repository_impl.dart';
import 'data/services/media_capture_service.dart';
import 'data/services/media_storage_service.dart';
import 'domain/repositories/execution_repository.dart';
import 'domain/usecases/media_usecases.dart';
import 'domain/usecases/mission_task_usecases.dart';
import 'domain/usecases/mission_task_worker_usecases.dart';
import 'presentation/cubit/media_cubit.dart';
import 'presentation/cubit/mission_tasks_cubit.dart';
import 'presentation/cubit/task_workers_cubit.dart';

Future<void> initExecutionDependencies() async {
  final sl = GetIt.instance;

  sl.registerLazySingleton<MediaStorageService>(() => MediaStorageService());
  sl.registerLazySingleton<ImagePicker>(() => ImagePicker());
  sl.registerLazySingleton<MediaCaptureService>(
    () => MediaCaptureService(imagePicker: sl()),
  );

  // Data Sources
  sl.registerLazySingleton<ExecutionLocalDataSource>(
    () => ExecutionLocalDataSourceImpl(sqliteService: sl<SqliteService>()),
  );

  // Repositories
  sl.registerLazySingleton<ExecutionRepository>(
    () => ExecutionRepositoryImpl(localDataSource: sl()),
  );

  // Use Cases
  sl.registerLazySingleton(() => GetMissionTasksUseCase(sl()));
  sl.registerLazySingleton(() => ReorderMissionTasksUseCase(sl()));
  sl.registerLazySingleton(() => CreateMissionTaskUseCase(sl()));
  sl.registerLazySingleton(() => UpdateMissionTaskUseCase(sl()));
  sl.registerLazySingleton(() => GetMissionTaskDetailsUseCase(sl()));
  sl.registerLazySingleton(() => UpdateMissionTaskStatusUseCase(sl()));
  sl.registerLazySingleton(
    () => UpdateMissionTaskDeliveredQuantitiesUseCase(sl()),
  );

  sl.registerLazySingleton(() => GetTaskWorkersUseCase(sl()));
  sl.registerLazySingleton(() => AssignWorkerToTaskUseCase(sl()));
  sl.registerLazySingleton(() => UpdateWorkerAssignmentUseCase(sl()));
  sl.registerLazySingleton(() => RemoveWorkerFromTaskUseCase(sl()));

  sl.registerLazySingleton(() => GetMosqueMediaUseCase(sl()));
  sl.registerLazySingleton(() => AddMediaUseCase(sl()));
  sl.registerLazySingleton(() => DeleteMediaUseCase(sl()));

  // Cubits
  sl.registerFactory(
    () => MissionTasksCubit(
      getMissionTasksUseCase: sl(),
      reorderMissionTasksUseCase: sl(),
      createMissionTaskUseCase: sl(),
      updateMissionTaskUseCase: sl(),
      getMissionTaskDetailsUseCase: sl(),
      updateMissionTaskStatusUseCase: sl(),
      updateMissionTaskDeliveredQuantitiesUseCase: sl(),
    ),
  );

  sl.registerFactory(
    () => TaskWorkersCubit(
      getTaskWorkersUseCase: sl(),
      assignWorkerToTaskUseCase: sl(),
      updateWorkerAssignmentUseCase: sl(),
      removeWorkerFromTaskUseCase: sl(),
    ),
  );

  sl.registerFactory(
    () => MediaCubit(
      getMosqueMediaUseCase: sl(),
      addMediaUseCase: sl(),
      deleteMediaUseCase: sl(),
      mediaStorageService: sl(),
    ),
  );
}
