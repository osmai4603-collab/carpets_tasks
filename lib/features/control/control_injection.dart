import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/datasources/backup_local_data_source.dart';
import 'data/datasources/backup_local_data_source_impl.dart';
import 'data/datasources/notifications_local_data_source.dart';
import 'data/datasources/notifications_local_data_source_impl.dart';
import 'data/datasources/settings_local_data_source.dart';
import 'data/datasources/settings_local_data_source_impl.dart';
import 'data/datasources/statistics_local_data_source.dart';
import 'data/datasources/statistics_local_data_source_impl.dart';
import 'data/services/notification_generation_service.dart';
import 'data/repositories/backup_repository_impl.dart';
import 'data/repositories/notifications_repository_impl.dart';
import 'data/repositories/settings_repository_impl.dart';
import 'data/repositories/statistics_repository_impl.dart';
import 'domain/repositories/backup_repository.dart';
import 'domain/repositories/notifications_repository.dart';
import 'domain/repositories/settings_repository.dart';
import 'domain/repositories/statistics_repository.dart';
import 'domain/use_cases/backup_database_use_case.dart';
import 'domain/use_cases/delete_notification_use_case.dart';
import 'domain/use_cases/get_executive_statistics_use_case.dart';
import 'domain/use_cases/get_notifications_use_case.dart';
import 'domain/use_cases/get_settings_use_case.dart';
import 'domain/use_cases/mark_notification_as_read_use_case.dart';
import 'domain/use_cases/restore_database_use_case.dart';
import 'domain/use_cases/update_settings_use_case.dart';
import 'presentation/cubit/dashboard_cubit.dart';
import 'presentation/cubit/notifications_cubit.dart';
import 'presentation/cubit/settings_cubit.dart';

Future<void> initControlDependencies() async {
  final sl = GetIt.instance;

  // External
  if (!sl.isRegistered<SharedPreferences>()) {
    final sharedPreferences = await SharedPreferences.getInstance();
    sl.registerLazySingleton<SharedPreferences>(() => sharedPreferences);
  }

  // Data Sources
  sl.registerLazySingleton<BackupLocalDataSource>(
    () => BackupLocalDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<NotificationsLocalDataSource>(
    () => NotificationsLocalDataSourceImpl(sqliteService: sl()),
  );
  sl.registerLazySingleton<LocalNotificationGateway>(
    () => FlutterLocalNotificationGateway(),
  );
  sl.registerLazySingleton(
    () => NotificationGenerationService(
      sqliteService: sl(),
      gateway: sl(),
    ),
  );
  sl.registerLazySingleton<SettingsLocalDataSource>(
    () => SettingsLocalDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<StatisticsLocalDataSource>(
    () => StatisticsLocalDataSourceImpl(sl()),
  );

  // Repositories
  sl.registerLazySingleton<BackupRepository>(
    () => BackupRepositoryImpl(sl()),
  );
  sl.registerLazySingleton<NotificationsRepository>(
    () => NotificationsRepositoryImpl(sl()),
  );
  sl.registerLazySingleton<SettingsRepository>(
    () => SettingsRepositoryImpl(sl()),
  );
  sl.registerLazySingleton<StatisticsRepository>(
    () => StatisticsRepositoryImpl(sl()),
  );

  // Use Cases
  sl.registerLazySingleton(() => BackupDatabaseUseCase(sl()));
  sl.registerLazySingleton(() => RestoreDatabaseUseCase(sl()));
  sl.registerLazySingleton(() => DeleteNotificationUseCase(sl()));
  sl.registerLazySingleton(() => GetExecutiveStatisticsUseCase(sl()));
  sl.registerLazySingleton(() => GetNotificationsUseCase(sl()));
  sl.registerLazySingleton(() => GetSettingsUseCase(sl()));
  sl.registerLazySingleton(() => MarkNotificationAsReadUseCase(sl()));
  sl.registerLazySingleton(() => UpdateSettingsUseCase(sl()));

  // Cubits
  sl.registerFactory(
    () => DashboardCubit(getExecutiveStatisticsUseCase: sl()),
  );
  sl.registerFactory(
    () => NotificationsCubit(
      getNotificationsUseCase: sl(),
      markNotificationAsReadUseCase: sl(),
      deleteNotificationUseCase: sl(),
    ),
  );
  sl.registerFactory(
    () => SettingsCubit(
      getSettingsUseCase: sl(),
      updateSettingsUseCase: sl(),
      backupDatabaseUseCase: sl(),
      restoreDatabaseUseCase: sl(),
    ),
  );
}
