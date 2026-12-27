// import 'package:carpets_tasks/features/auth/presentation/pages/pin_lock_page.dart';
// import 'package:carpets_tasks/features/carriers/presentation/pages/carriers_list_page.dart';
// import 'package:carpets_tasks/features/cost_estimation/presentation/pages/cost_summary_report_page.dart';
// import 'package:carpets_tasks/features/dashboard/presentation/pages/dashboard_page.dart';
// import 'package:carpets_tasks/features/dashboard/presentation/widgets/main_shell.dart';
// import 'package:carpets_tasks/features/donors/presentation/pages/add_donor_page.dart';
// import 'package:carpets_tasks/features/donors/presentation/pages/donor_detail_page.dart';
// import 'package:carpets_tasks/features/donors/presentation/pages/donors_list_page.dart';
// import 'package:carpets_tasks/features/expenses/presentation/pages/add_expense_page.dart';
// import 'package:carpets_tasks/features/inventory/presentation/pages/inventory_management_page.dart';
// import 'package:carpets_tasks/features/mosques/presentation/pages/add_mosque_page.dart';
// import 'package:carpets_tasks/features/mosques/presentation/pages/mosques_list_page.dart';
// import 'package:carpets_tasks/features/notifications/presentation/pages/notifications_page.dart';
// import 'package:carpets_tasks/features/performers/presentation/pages/add_performer_page.dart';
// import 'package:carpets_tasks/features/performers/presentation/pages/carpet_performers_list_page.dart';
// import 'package:carpets_tasks/features/performers/presentation/pages/performer_account_statement_page.dart';
// import 'package:carpets_tasks/features/purchases/presentation/pages/add_purchase_order_page.dart';
// import 'package:carpets_tasks/features/purchases/presentation/pages/purchases_list_page.dart';
// import 'package:carpets_tasks/features/reports/presentation/pages/financial_reports_page.dart';
// import 'package:carpets_tasks/features/reports/presentation/pages/report_viewer_page.dart';
// import 'package:carpets_tasks/features/reports/presentation/pages/reports_list_page.dart';
// import 'package:carpets_tasks/features/settings/presentation/pages/settings_page.dart';
// import 'package:carpets_tasks/features/tasks/presentation/pages/add_task_page.dart';
// import 'package:carpets_tasks/features/tasks/presentation/pages/mosque_task_detail_page.dart';
// import 'package:carpets_tasks/features/tasks/presentation/pages/task_detail_dashboard_page.dart';
// import 'package:carpets_tasks/features/tasks/presentation/pages/tasks_list_page.dart';
// import 'package:flutter/material.dart';

// final class AppRouter {
//   // Navigation Helper Methods
//   static void toDashboard(BuildContext context) =>
//       AppRoute.toAndRemoveUntil(const DashboardPage());
//   // Navigation Helper Methods
//   static void toMainShell(BuildContext context) =>
//       AppRoute.toAndRemoveUntil(const MainShell());

//   static void toDonors(BuildContext context) =>
//       AppRoute.replace(const DonorsListPage());

//   static void toAddDonor(BuildContext context) =>
//       AppRoute.to(const AddDonorPage());

//   static void toDonorDetail(BuildContext context, {Object? arguments}) =>
//       AppRoute.to(const DonorDetailPage(), arguments: arguments);

//   static void toWorkers(BuildContext context) =>
//       AppRoute.replace(const CarpetPerformersListPage());

//   static void toAddPerformer(BuildContext context) =>
//       AppRoute.to(const AddPerformerPage());

//   static void toWorkerAccountStatement(
//     BuildContext context, {
//     Object? arguments,
//   }) =>
//       AppRoute.to(const PerformerAccountStatementPage(), arguments: arguments);

//   static void toCarriers(BuildContext context) =>
//       AppRoute.replace(const CarriersListPage());

//   static void toTasks(BuildContext context) =>
//       AppRoute.replace(const TasksListPage());

//   static void toAddTask(BuildContext context) =>
//       AppRoute.to(const AddTaskPage());

//   static void toTaskDetail(BuildContext context, {Object? arguments}) =>
//       AppRoute.to(const TaskDetailPage(), arguments: arguments);

//   static void toMosqueTaskDetail(BuildContext context, {Object? arguments}) =>
//       AppRoute.to(const MosqueTaskDetailPage(), arguments: arguments);

//   static void toMosques(BuildContext context) =>
//       AppRoute.replace(const MosquesListPage());

//   static void toAddMosque(BuildContext context) =>
//       AppRoute.to(const AddMosquePage());

//   static void toCostEstimate(BuildContext context) =>
//       AppRoute.replace(const CostSummaryPage());

//   static void toPurchases(BuildContext context) =>
//       AppRoute.replace(const PurchasesListPage());

//   static void toAddPurchaseOrder(BuildContext context) =>
//       AppRoute.to(const AddPurchaseOrderPage());

//   static void toNotifications(BuildContext context) =>
//       AppRoute.replace(const NotificationsPage());

//   static void toInventory(BuildContext context) =>
//       AppRoute.replace(const InventoryManagementPage());

//   static void toSettings(BuildContext context) =>
//       AppRoute.replace(const SettingsPage());

//   static void toFinancialReports(BuildContext context) =>
//       AppRoute.replace(const FinancialReportsPage());

//   static void toReports(BuildContext context) =>
//       AppRoute.replace(const ReportsListPage());

//   static void toReportViewer(BuildContext context, {Object? arguments}) =>
//       AppRoute.to(const ReportViewerPage(), arguments: arguments);

//   static void toPinLock(BuildContext context) =>
//       AppRoute.to(const PinLockPage());

//   static void toAddExpense(BuildContext context) =>
//       AppRoute.to(const AddExpensePage());
// }

// final class AppRoute {
//   static final GlobalKey<NavigatorState> navigatorKey =
//       GlobalKey<NavigatorState>();

//   /// الانتقال لصفحة جديدة
//   static Future<T?> to<T>(Widget page, {Object? arguments}) {
//     return navigatorKey.currentState!.push<T>(
//       MaterialPageRoute(
//         builder: (_) => page,
//         settings: RouteSettings(arguments: arguments),
//       ),
//     );
//   }

//   /// استبدال الصفحة الحالية بصفحة جديدة
//   static Future<T?> replace<T>(Widget page, {Object? arguments}) {
//     return navigatorKey.currentState!.pushReplacement<T, dynamic>(
//       MaterialPageRoute(
//         builder: (_) => page,
//         settings: RouteSettings(arguments: arguments),
//       ),
//     );
//   }

//   /// العودة للخلف
//   static void pop([dynamic result]) {
//     return navigatorKey.currentState?.pop(result);
//   }

//   /// الانتقال لصفحة جديدة وحذف كل الصفحات السابقة
//   static Future<T?> toAndRemoveUntil<T>(Widget page, {Object? arguments}) {
//     return navigatorKey.currentState!.pushAndRemoveUntil<T>(
//       MaterialPageRoute(
//         builder: (_) => page,
//         settings: RouteSettings(arguments: arguments),
//       ),
//       (route) => false,
//     );
//   }
// }
