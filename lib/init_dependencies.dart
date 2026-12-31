import 'package:get_it/get_it.dart';
import 'package:carpets_tasks/core/database/sqlite_service.dart';
import 'package:carpets_tasks/features/human_resources/hr_injection.dart';
// import 'package:carpets_tasks/features/donors/donors_injection.dart';
// import 'package:carpets_tasks/features/workers/workers_injection.dart';
// import 'package:carpets_tasks/features/transporters/transporters_injection.dart';
import 'package:carpets_tasks/features/campaigns/campaigns_injection.dart';
// import 'package:carpets_tasks/features/mosques/mosques_injection.dart';
// import 'package:carpets_tasks/features/cost_estimation/cost_estimation_injection.dart';
// import 'package:carpets_tasks/features/purchases/purchases_injection.dart';
// import 'package:carpets_tasks/features/route_planning/route_planning_injection.dart';

// import 'package:carpets_tasks/features/task_execution/task_execution_injection.dart';
import 'package:carpets_tasks/features/execution/execution_injection.dart';
import 'package:carpets_tasks/features/finances/finances_injection.dart';
// import 'package:carpets_tasks/features/documentation/documentation_injection.dart';
// import 'package:carpets_tasks/features/reports/reports_injection.dart';
import 'package:carpets_tasks/features/control/control_injection.dart';
import 'package:carpets_tasks/features/reports/data/report_export_service.dart';
import 'package:carpets_tasks/features/reports/data/reports_local_data_source.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  // Core
  sl.registerLazySingleton<SqliteService>(() => SqliteService.instance);
  sl.registerLazySingleton<ReportsLocalDataSource>(
    () => ReportsLocalDataSource(() => sl<SqliteService>().database),
  );
  sl.registerLazySingleton<ReportExportService>(ReportExportService.new);

  // Features
  await initHrDependencies();
  await initCampaignsDependencies();
  await initExecutionDependencies();
  initFinances();
  await initControlDependencies();
  // await initDonors();
  // await initWorkers();
  // await initTransporters();
  // await initMissions();
  // await initMosques();
  // await initCostEstimation();
  // await initPurchases();
  // await initRoutePlanning();
  // await initTaskExecution();
  // initDocumentationDependencies(sl);
  // await initReports();
  // await initNotifications();
}
