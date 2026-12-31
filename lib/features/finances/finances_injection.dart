import 'package:carpets_tasks/features/finances/data/datasources/finances_local_datasource.dart';
import 'package:carpets_tasks/features/finances/data/datasources/finances_local_datasource_impl.dart';
import 'package:carpets_tasks/features/finances/data/datasources/settlement_ledger_data_source.dart';
import 'package:carpets_tasks/features/finances/data/repositories/finances_repository_impl.dart';
import 'package:carpets_tasks/features/finances/domain/repositories/finances_repository.dart';
import 'package:carpets_tasks/features/finances/domain/usecases/financial_summary_usecases.dart';
import 'package:carpets_tasks/features/finances/domain/usecases/purchases_usecases.dart';
import 'package:carpets_tasks/features/finances/domain/usecases/transporter_transactions_usecases.dart';
import 'package:carpets_tasks/features/finances/domain/usecases/worker_transactions_usecases.dart';
import 'package:carpets_tasks/features/finances/presentation/cubit/financial_summary_cubit.dart';
import 'package:carpets_tasks/features/finances/presentation/cubit/purchases_cubit.dart';
import 'package:carpets_tasks/features/finances/presentation/cubit/transporter_transactions_cubit.dart';
import 'package:carpets_tasks/features/finances/presentation/cubit/worker_transactions_cubit.dart';
import 'package:get_it/get_it.dart';

void initFinances() {
  final sl = GetIt.instance;

  // Data Sources
  sl.registerLazySingleton<FinancesLocalDataSource>(
    () => FinancesLocalDataSourceImpl(sqliteService: sl()),
  );
  sl.registerLazySingleton(() => SettlementLedgerDataSource(sl()));

  // Repositories
  sl.registerLazySingleton<FinancesRepository>(
    () => FinancesRepositoryImpl(sl()),
  );

  // Use Cases
  // Purchases
  sl.registerLazySingleton(() => GetPurchasesUseCase(sl()));
  sl.registerLazySingleton(() => AddPurchaseUseCase(sl()));
  sl.registerLazySingleton(() => UpdatePurchaseUseCase(sl()));
  sl.registerLazySingleton(() => DeletePurchaseUseCase(sl()));

  // Worker Transactions
  sl.registerLazySingleton(() => GetWorkerTransactionsUseCase(sl()));
  sl.registerLazySingleton(() => AddWorkerTransactionUseCase(sl()));
  sl.registerLazySingleton(() => UpdateWorkerTransactionUseCase(sl()));
  sl.registerLazySingleton(() => DeleteWorkerTransactionUseCase(sl()));

  // Transporter Transactions
  sl.registerLazySingleton(() => GetTransporterTransactionsUseCase(sl()));
  sl.registerLazySingleton(() => AddTransporterTransactionUseCase(sl()));
  sl.registerLazySingleton(() => UpdateTransporterTransactionUseCase(sl()));
  sl.registerLazySingleton(() => DeleteTransporterTransactionUseCase(sl()));

  // Financial Summary
  sl.registerLazySingleton(() => GetMissionFinancialSummaryUseCase(sl()));

  // Cubits
  sl.registerFactory(
    () => PurchasesCubit(
      getPurchasesUseCase: sl(),
      addPurchaseUseCase: sl(),
      updatePurchaseUseCase: sl(),
      deletePurchaseUseCase: sl(),
    ),
  );

  sl.registerFactory(
    () => WorkerTransactionsCubit(
      getWorkerTransactionsUseCase: sl(),
      addWorkerTransactionUseCase: sl(),
      updateWorkerTransactionUseCase: sl(),
      deleteWorkerTransactionUseCase: sl(),
    ),
  );

  sl.registerFactory(
    () => TransporterTransactionsCubit(
      getTransporterTransactionsUseCase: sl(),
      addTransporterTransactionUseCase: sl(),
      updateTransporterTransactionUseCase: sl(),
      deleteTransporterTransactionUseCase: sl(),
    ),
  );

  sl.registerFactory(
    () => FinancialSummaryCubit(getMissionFinancialSummaryUseCase: sl()),
  );
}
