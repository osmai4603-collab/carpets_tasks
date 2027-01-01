import 'package:carpets_tasks/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../init_dependencies.dart';
import '../../../control/presentation/cubit/dashboard_cubit.dart';
import '../../../campaigns/domain/entities/mission_entity.dart';
import '../../../campaigns/presentation/cubit/missions_cubit.dart';
import '../../../campaigns/presentation/cubit/missions_state.dart';
import '../../../campaigns/presentation/pages/missions_page.dart';
import '../../../human_resources/presentation/cubit/mosques_cubit.dart';
import '../../../human_resources/presentation/cubit/transporters_cubit.dart';
import '../../../human_resources/presentation/cubit/workers_cubit.dart';
import '../../../human_resources/presentation/pages/mosques_page.dart';
import '../../../human_resources/presentation/pages/resources_page.dart';
import '../../../control/presentation/pages/settings_page.dart';
import '../../../control/presentation/pages/notifications_page.dart';
import '../../../reports/presentation/reports_page.dart';
import '../widgets/dashboard_statistics_section.dart';
import 'mission_tasks_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _currentIndex = 0;

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      const DashboardOverviewTab(),
      BlocProvider<MissionsCubit>(
        create: (context) => sl<MissionsCubit>(),
        child: const MissionsPage(),
      ),
      BlocProvider<MosquesCubit>(
        create: (context) => sl<MosquesCubit>(),
        child: const MosquesPage(),
      ),
      MultiBlocProvider(
        providers: [
          BlocProvider<WorkersCubit>(create: (context) => sl<WorkersCubit>()),
          BlocProvider<TransportersCubit>(
            create: (context) => sl<TransportersCubit>(),
          ),
        ],
        child: const ResourcesPage(),
      ),
      const NotificationsPage(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context);

    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: SizedBox(
        height: 60,
        child: NavigationBar(
          // type: BottomNavigationBarType.fixed,
          selectedIndex: _currentIndex,
          // selectedItemColor: colors.primary,
          // unselectedItemColor: colors.onSurfaceVariant.withValues(alpha: 0.6),
          // selectedLabelStyle: const TextStyle(
          //   fontWeight: FontWeight.bold,
          //   fontSize: 12,
          // ),

          // unselectedLabelStyle: const TextStyle(fontSize: 11),
          onDestinationSelected: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          destinations: [
            NavigationDestination(
              icon: const Icon(AppIcons.dashboard),
              label: localization.dashboardTitle,
            ),
            NavigationDestination(
              icon: const Icon(AppIcons.missions),
              label: localization.missionsTitle,
            ),
            NavigationDestination(
              icon: const Icon(AppIcons.mosques),
              label: localization.mosquesTitle,
            ),
            NavigationDestination(
              icon: const Icon(AppIcons.person),
              label: localization.resourcesTitle,
            ),
            NavigationDestination(
              icon: const Icon(AppIcons.notifications),
              label: localization.notificationsTitle,
            ),
          ],
        ),
      ),
    );
  }
}

class DashboardOverviewTab extends StatelessWidget {
  const DashboardOverviewTab({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final localization = AppLocalizations.of(context);

    return MultiBlocProvider(
      providers: [
        BlocProvider<MissionsCubit>(
          create: (context) => sl<MissionsCubit>()..fetchMissions(),
        ),
        BlocProvider<WorkersCubit>(
          create: (context) => sl<WorkersCubit>()..loadWorkers(),
        ),
        BlocProvider<DashboardCubit>(
          create: (context) => sl<DashboardCubit>()..loadStatistics(),
        ),
      ],
      child: Scaffold(
        backgroundColor: colors.surfaceContainerHighest.withValues(alpha: 0.3),
        appBar: AppBar(
          title: Text(
            localization.executiveDashboardTitle,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          backgroundColor: colors.surface,
          elevation: 0.5,
          centerTitle: true,
          actions: [
            IconButton(
              tooltip: localization.reportsTitle,
              icon: const Icon(Icons.assessment_outlined),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const ReportsPage()),
              ),
            ),
            IconButton(
              tooltip: localization.generalSettingsTitle,
              icon: const Icon(AppIcons.settings),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const SettingsPage()),
              ),
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: Spacing.mediumPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome Banner
              Container(
                width: double.infinity,
                padding: Spacing.mediumPadding,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [colors.primary, colors.secondary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: AppRadius.largeBorderRadius,
                  boxShadow: [
                    BoxShadow(
                      color: colors.primary.withValues(alpha: 0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      localization.dashboardWelcomeBackLabel,
                      style: TextStyle(
                        color: colors.onPrimary,
                        fontSize: 13,
                      ),
                    ),
                    Spacing.verticalSpaceTiny,
                    Text(
                      localization.fieldOperationsSupervisorTitle,
                      style: TextStyle(
                        color: colors.onPrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Spacing.verticalSpaceMedium,
                    Text(
                      localization.executiveDashboardSubtitle,
                      style: TextStyle(
                        color: colors.onPrimary,
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              Spacing.verticalSpaceMedium,

              // Statistics are sourced from the persisted campaign and task data.
              Text(
                localization.executiveDashboardTitle,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: colors.onSurface,
                ),
              ),
              Spacing.verticalSpaceSmall,
              const DashboardStatisticsSection(),
              Spacing.verticalSpaceMedium,

              // Active Campaigns / Missions Section
              GestureDetector(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const MissionsPage()),
                  );
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      localization.activeCampaignsTitle,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: colors.onSurface,
                      ),
                    ),
                    Icon(
                      AppIcons.arrowForward,
                      size: 16,
                      color: colors.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
              Spacing.verticalSpaceSmall,
              BlocBuilder<MissionsCubit, MissionsState>(
                builder: (context, state) {
                  if (state is MissionsLoading) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(Spacing.medium),
                        child: CircularProgressIndicator(),
                      ),
                    );
                  } else if (state is MissionsError) {
                    return Center(
                      child: Text(
                        state.message,
                        style: TextStyle(color: colors.error),
                      ),
                    );
                  } else if (state is MissionsLoaded) {
                    final missions = state.missions;
                    if (missions.isEmpty) {
                      return Container(
                        width: double.infinity,
                        padding: Spacing.mediumPadding,
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: AppRadius.mediumBorderRadius,
                        ),
                        child: Center(
                          child: Text(
                            localization.noCampaignsMessage,
                            style: TextStyle(color: colors.onSurfaceVariant),
                          ),
                        ),
                      );
                    }

                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: missions.length,
                      itemBuilder: (context, index) {
                        final mission = missions[index];
                        return _buildCampaignCard(context, mission, colors);
                      },
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCampaignCard(
    BuildContext context,
    MissionEntity mission,
    ColorScheme colors,
  ) {
    final localization = AppLocalizations.of(context);

    return Container(
      margin: const EdgeInsets.only(bottom: Spacing.medium),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppRadius.mediumBorderRadius,
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withValues(alpha: 0.01),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: colors.surface.withValues(alpha: 0),
        borderRadius: AppRadius.mediumBorderRadius,
        child: InkWell(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => MissionTasksPage(
                  missionId: mission.id,
                  campaignName: mission.title,
                ),
              ),
            );
          },
          borderRadius: AppRadius.mediumBorderRadius,
          child: Padding(
            padding: Spacing.mediumPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        mission.title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: colors.onSurface,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: colors.primary.withValues(alpha: 0.1),
                        borderRadius: AppRadius.borderRadiusMedium,
                      ),
                      child: Text(
                        mission.status.name == 'active'
                            ? localization.activeNow
                            : mission.status.name == 'completed'
                            ? localization.completed
                            : localization.draftStatusLabel,
                        style: TextStyle(
                          color: colors.primary,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                Spacing.verticalSpaceSmall,
                if (mission.description != null &&
                    mission.description!.isNotEmpty) ...[
                  Text(
                    mission.description!,
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: 12,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Spacing.verticalSpaceMedium,
                ],
                Row(
                  children: [
                    Icon(AppIcons.costs, size: 14, color: colors.secondary),
                    Spacing.horizontalSpaceTiny,
                    Text(
                      '${localization.installationPricePerMeter}: '
                      '${mission.installationPricePerMeter.toInt()} '
                      '${localization.currencyYER}/m²',
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      localization.viewCampaignDetailsAndTasks,
                      style: TextStyle(
                        color: colors.primary,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
