import 'package:get_it/get_it.dart';

import '../../core/database/sqlite_service.dart';
import 'data/datasources/campaigns_local_datasource.dart';
import 'data/datasources/campaigns_local_datasource_impl.dart';
import 'data/repositories/campaigns_repository_impl.dart';
import 'domain/repositories/campaigns_repository.dart';
import 'domain/usecases/cost_estimate_usecases.dart';
import 'domain/usecases/donor_usecases.dart';
import 'domain/usecases/donor_reconciliation_usecases.dart';
import 'domain/usecases/mission_donor_usecases.dart';
import 'domain/usecases/mission_usecases.dart';
import 'presentation/cubit/cost_estimate_cubit.dart';
import 'presentation/cubit/donors_cubit.dart';
import 'presentation/cubit/donor_reconciliation_cubit.dart';
import 'presentation/cubit/mission_donors_cubit.dart';
import 'presentation/cubit/missions_cubit.dart';

final sl = GetIt.instance;

Future<void> initCampaignsDependencies() async {
  // Data Source
  sl.registerLazySingleton<CampaignsLocalDataSource>(
    () => CampaignsLocalDataSourceImpl(sqliteService: sl<SqliteService>()),
  );

  // Repository
  sl.registerLazySingleton<CampaignsRepository>(
    () => CampaignsRepositoryImpl(localDataSource: sl()),
  );

  // Use Cases - Missions
  sl.registerLazySingleton(() => GetMissionsUseCase(sl()));
  sl.registerLazySingleton(() => GetMissionByIdUseCase(sl()));
  sl.registerLazySingleton(() => AddMissionUseCase(sl()));
  sl.registerLazySingleton(() => UpdateMissionUseCase(sl()));
  sl.registerLazySingleton(() => DeleteMissionUseCase(sl()));

  // Use Cases - Cost Estimates
  sl.registerLazySingleton(() => GetCostEstimateUseCase(sl()));
  sl.registerLazySingleton(() => GetCostEstimateQuantitiesUseCase(sl()));
  sl.registerLazySingleton(() => AddCostEstimateUseCase(sl()));
  sl.registerLazySingleton(() => UpdateCostEstimateUseCase(sl()));

  // Use Cases - Donors
  sl.registerLazySingleton(() => GetDonorsUseCase(sl()));
  sl.registerLazySingleton(() => AddDonorUseCase(sl()));
  sl.registerLazySingleton(() => UpdateDonorUseCase(sl()));
  sl.registerLazySingleton(() => DeleteDonorUseCase(sl()));

  // Use Cases - Mission Donors
  sl.registerLazySingleton(() => GetMissionDonorsUseCase(sl()));
  sl.registerLazySingleton(() => AddMissionDonorUseCase(sl()));
  sl.registerLazySingleton(() => DeleteMissionDonorUseCase(sl()));

  // Donor reconciliation
  sl.registerLazySingleton(() => GetLatestDonorReconciliationsUseCase(sl()));
  sl.registerLazySingleton(() => MarkDonorReconciliationReviewedUseCase(sl()));

  // Cubits
  sl.registerFactory(
    () => MissionsCubit(
      getMissionsUseCase: sl(),
      addMissionUseCase: sl(),
      updateMissionUseCase: sl(),
      deleteMissionUseCase: sl(),
    ),
  );

  sl.registerFactory(
    () => CostEstimateCubit(
      getCostEstimateUseCase: sl(),
      getCostEstimateQuantitiesUseCase: sl(),
      addCostEstimateUseCase: sl(),
      updateCostEstimateUseCase: sl(),
    ),
  );

  sl.registerFactory(
    () => DonorsCubit(
      getDonorsUseCase: sl(),
      addDonorUseCase: sl(),
      updateDonorUseCase: sl(),
      deleteDonorUseCase: sl(),
    ),
  );

  sl.registerFactory(
    () => MissionDonorsCubit(
      getMissionDonorsUseCase: sl(),
      addMissionDonorUseCase: sl(),
      deleteMissionDonorUseCase: sl(),
    ),
  );

  sl.registerFactory(
    () => DonorReconciliationCubit(
      getReconciliationsUseCase: sl(),
      markReviewedUseCase: sl(),
    ),
  );
}
