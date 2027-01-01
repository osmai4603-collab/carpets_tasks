import 'package:carpets_tasks/core/routing/app_route_keys.dart';
import 'package:carpets_tasks/core/usecase/usecase.dart';
import 'package:carpets_tasks/features/campaigns/domain/entities/donor_entity.dart';
import 'package:carpets_tasks/features/campaigns/domain/entities/mission_entity.dart';
import 'package:carpets_tasks/features/campaigns/domain/repositories/campaigns_repository.dart';
import 'package:carpets_tasks/features/campaigns/presentation/cubit/cost_estimate_cubit.dart';
import 'package:carpets_tasks/features/campaigns/presentation/cubit/missions_cubit.dart';
import 'package:carpets_tasks/features/campaigns/presentation/pages/cost_estimate_page.dart';
import 'package:carpets_tasks/features/campaigns/presentation/pages/donor_contribution_form_page.dart';
import 'package:carpets_tasks/features/campaigns/presentation/pages/donor_form_page.dart';
import 'package:carpets_tasks/features/campaigns/presentation/pages/donors_management_page.dart';
import 'package:carpets_tasks/features/campaigns/presentation/pages/missions_page.dart';
import 'package:carpets_tasks/features/execution/domain/entities/mission_task_entity.dart';
import 'package:carpets_tasks/features/execution/domain/entities/mission_task_worker_entity.dart';
import 'package:carpets_tasks/features/execution/presentation/pages/mission_tasks_page.dart';
import 'package:carpets_tasks/features/execution/presentation/pages/task_details_page.dart';
import 'package:carpets_tasks/features/execution/presentation/pages/assign_workers_page.dart'
    show
        AssignWorkersPage,
        AssignWorkersRouteArgs,
        WorkerAssignmentFormPage,
        WorkerAssignmentFormRouteArgs;
import 'package:carpets_tasks/features/finances/presentation/pages/purchase_form_page.dart';
import 'package:carpets_tasks/features/finances/presentation/pages/purchases_list_page.dart';
import 'package:carpets_tasks/features/finances/presentation/pages/settlement_ledger_page.dart';
import 'package:carpets_tasks/features/finances/presentation/cubit/purchases_cubit.dart';
import 'package:carpets_tasks/features/human_resources/domain/entities/mosque_entity.dart';
import 'package:carpets_tasks/features/human_resources/presentation/cubit/mosques_cubit.dart';
import 'package:carpets_tasks/features/human_resources/domain/usecases/mosque_usecases.dart';
import 'package:carpets_tasks/features/human_resources/presentation/pages/mosque_form_page.dart';
import 'package:carpets_tasks/features/human_resources/presentation/pages/mosques_page.dart';
import 'package:carpets_tasks/init_dependencies.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

final class AppRouter {
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final WidgetBuilder builder = switch (settings.name) {
      AppRouteKeys.donors => (_) => const DonorsManagementPage(),
      AppRouteKeys.donorForm || AppRouteKeys.addDonor => (_) => DonorFormPage(
        donor: _optionalArgument<DonorEntity>(settings),
      ),
      AppRouteKeys.donorContributionForm => (_) {
        final args = _requiredArgument<DonorContributionFormArgs>(settings);
        return DonorContributionFormPage(
          donor: args.donor,
          missions: args.missions,
          repository: sl<CampaignsRepository>(),
        );
      },
      AppRouteKeys.missions => (_) => BlocProvider<MissionsCubit>(
        create: (_) => sl<MissionsCubit>(),
        child: const MissionsPage(),
      ),
      AppRouteKeys.missionForm => (_) => MissionFormPage(
        mission: _optionalArgument<MissionEntity>(settings),
      ),
      AppRouteKeys.missionTasks => (_) {
        final args = _requiredArgument<MissionTasksRouteArgs>(settings);
        return MissionTasksPage(
          missionId: args.missionId,
          campaignName: args.campaignName,
        );
      },
      AppRouteKeys.missionTaskForm || AppRouteKeys.addTask => (_) {
        final args = _requiredArgument<MissionTaskFormRouteArgs>(settings);
        return MissionTaskFormPage(
          missionId: args.missionId,
          mosques: args.mosques,
          task: args.task,
        );
      },
      AppRouteKeys.taskDetails => (_) {
        final args = _requiredArgument<TaskDetailsRouteArgs>(settings);
        return TaskDetailsPage(
          task: args.task,
          mosqueName: args.mosqueName,
          mosqueDistrict: args.mosqueDistrict,
        );
      },
      AppRouteKeys.mosques => (_) => BlocProvider<MosquesCubit>(
        create: (_) => sl<MosquesCubit>(),
        child: const MosquesPage(),
      ),
      AppRouteKeys.mosqueForm ||
      AppRouteKeys.addMosque => (_) => MosqueFormPage(
        mosque: _optionalArgument<MosqueEntity>(settings),
        loadPersonnel: (mosqueId) async {
          final result = await sl<GetMosquePersonnelUseCase>()(
            params: IdParams(id: mosqueId),
          );
          return result.fold(
            (failure) => throw StateError(failure.message),
            (personnel) => personnel,
          );
        },
      ),
      AppRouteKeys.costEstimate => (_) {
        final args = _requiredArgument<CostEstimateRouteArgs>(settings);
        return BlocProvider(
          create: (_) =>
              sl<CostEstimateCubit>()..fetchCostEstimate(args.missionId),
          child: CostEstimatePage(
            missionId: args.missionId,
            missionTitle: args.missionTitle,
          ),
        );
      },
      AppRouteKeys.purchases => (_) {
        final args = _requiredArgument<PurchasesListRouteArgs>(settings);
        return PurchasesListPage(
          missionId: args.missionId,
          campaignName: args.campaignName,
        );
      },
      AppRouteKeys.purchaseForm => (_) {
        final args = _requiredArgument<PurchaseFormRouteArgs>(settings);
        return BlocProvider<PurchasesCubit>(
          create: (_) => sl<PurchasesCubit>(),
          child: PurchaseFormPage(
            missionId: args.missionId,
            purchase: args.purchase,
          ),
        );
      },
      AppRouteKeys.settlementLedger => (_) {
        final args = _requiredArgument<SettlementLedgerRouteArgs>(settings);
        return SettlementLedgerPage(
          missionId: args.missionId,
          campaignName: args.campaignName,
        );
      },
      AppRouteKeys.settlementEntryForm => (_) {
        final args = _requiredArgument<SettlementEntryFormRouteArgs>(settings);
        return SettlementEntryFormPage(partyType: args.partyType);
      },
      AppRouteKeys.assignWorkers => (_) {
        final args = _requiredArgument<AssignWorkersRouteArgs>(settings);
        return AssignWorkersPage(
          task: args.task,
          mosqueName: args.mosqueName,
          mosqueDistrict: args.mosqueDistrict,
        );
      },
      AppRouteKeys.workerAssignmentForm => (_) {
        final args = _requiredArgument<WorkerAssignmentFormRouteArgs>(settings);
        return WorkerAssignmentFormPage(
          task: args.task,
          worker: args.worker,
          assignment: args.assignment,
        );
      },
      AppRouteKeys.deliveredQuantitiesForm =>
        (_) => DeliveredQuantitiesFormPage(
          task: _requiredArgument<MissionTaskEntity>(settings),
        ),
      _ => throw FlutterError('No route is registered for "${settings.name}".'),
    };
    return _materialRoute(settings, builder);
  }

  static Route<dynamic> _materialRoute(
    RouteSettings settings,
    WidgetBuilder builder,
  ) {
    return switch (settings.name) {
      AppRouteKeys.donorForm || AppRouteKeys.addDonor =>
        MaterialPageRoute<DonorEntity>(settings: settings, builder: builder),
      AppRouteKeys.donorContributionForm => MaterialPageRoute<bool>(
        settings: settings,
        builder: builder,
      ),
      AppRouteKeys.missionForm => MaterialPageRoute<MissionEntity>(
        settings: settings,
        builder: builder,
      ),
      AppRouteKeys.missionTaskForm ||
      AppRouteKeys.addTask => MaterialPageRoute<MissionTaskEntity>(
        settings: settings,
        builder: builder,
      ),
      AppRouteKeys.taskDetails || AppRouteKeys.purchaseForm =>
        MaterialPageRoute<void>(settings: settings, builder: builder),
      AppRouteKeys.mosqueForm ||
      AppRouteKeys.addMosque => MaterialPageRoute<MosqueFormSubmission>(
        settings: settings,
        builder: builder,
      ),
      AppRouteKeys.assignWorkers => MaterialPageRoute<bool>(
        settings: settings,
        builder: builder,
      ),
      AppRouteKeys.workerAssignmentForm =>
        MaterialPageRoute<MissionTaskWorkerEntity>(
          settings: settings,
          builder: builder,
        ),
      AppRouteKeys.deliveredQuantitiesForm =>
        MaterialPageRoute<DeliveredQuantitiesFormResult>(
          settings: settings,
          builder: builder,
        ),
      AppRouteKeys.settlementEntryForm =>
        MaterialPageRoute<SettlementEntryFormResult>(
          settings: settings,
          builder: builder,
        ),
      _ => MaterialPageRoute<Object?>(settings: settings, builder: builder),
    };
  }

  static T _requiredArgument<T>(RouteSettings settings) {
    final argument = settings.arguments;
    if (argument is T) return argument;
    throw FlutterError(
      'Route "${settings.name}" requires an argument of type $T; '
      'received ${argument.runtimeType}.',
    );
  }

  static T? _optionalArgument<T>(RouteSettings settings) {
    final argument = settings.arguments;
    if (argument == null) return null;
    return _requiredArgument<T>(settings);
  }
}
