import 'package:carpets_tasks/features/control/presentation/pages/notifications_page.dart';
import 'package:carpets_tasks/features/control/presentation/pages/settings_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../init_dependencies.dart';
import '../../../../l10n/app_localizations.dart';
import '../cubit/dashboard_cubit.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<DashboardCubit>(
      create: (context) => sl<DashboardCubit>()..loadStatistics(),
      child: const DashboardView(),
    );
  }
}

class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        leading: IconButton(
          icon: Icon(AppIcons.settings, color: colors.primary),
          onPressed: () => Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const SettingsPage())),
        ),
        actions: [
          IconButton(
            icon: Icon(AppIcons.notifications, color: colors.primary),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const NotificationsPage()),
            ),
          ),
          Padding(
            padding: Spacing.smallPadding,
            child: CircleAvatar(
              backgroundColor: colors.primaryContainer,
              child: Icon(AppIcons.person, color: colors.primary),
            ),
          ),
        ],
      ),
      body: BlocBuilder<DashboardCubit, DashboardState>(
        builder: (context, state) {
          if (state is DashboardLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is DashboardError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    AppIcons.info,
                    size: AppSizes.iconHuge,
                    color: colors.error,
                  ),
                  Spacing.verticalSpaceMedium,
                  Text(state.message, style: TextStyle(color: colors.error)),
                  Spacing.verticalSpaceMedium,
                  ElevatedButton(
                    onPressed: () =>
                        context.read<DashboardCubit>().loadStatistics(),
                    child: Text(localization.checkNotifications),
                  ),
                ],
              ),
            );
          } else if (state is DashboardLoaded) {
            return _buildDashboardContent(
              context,
              state,
              localization,
              colors,
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildDashboardContent(
    BuildContext context,
    DashboardLoaded state,
    AppLocalizations localization,
    ColorScheme colors,
  ) {
    final stats = state.statistics;

    return RefreshIndicator(
      onRefresh: () => context.read<DashboardCubit>().loadStatistics(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: Spacing.mediumPaddingHorizontal,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              localization.executiveDashboardTitle,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: colors.onSurface,
              ),
            ),
            Spacing.verticalSpaceTiny,
            Text(
              localization.executiveDashboardSubtitle,
              style: TextStyle(
                fontSize: 13,
                color: colors.onSurface.withAlpha(153),
              ),
            ),
            Spacing.verticalSpaceLarge,
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    colors,
                    icon: AppIcons.missions,
                    title: localization.totalCampaignsLabel,
                    value: stats.campaignsCount.toString(),
                    gradient: [colors.primary, colors.secondary],
                  ),
                ),
                Spacing.horizontalSpaceSmall,
                Expanded(
                  child: _buildStatCard(
                    colors,
                    icon: AppIcons.mosque,
                    title: localization.activeMissionsLabel,
                    value: stats.completedTasksCount.toString(),
                    gradient: [colors.tertiary, colors.secondary],
                  ),
                ),
              ],
            ),
            Spacing.verticalSpaceMedium,
            _buildBudgetCard(context, stats, localization, colors),
            Spacing.verticalSpaceMedium,
            _buildTasksOverviewCard(stats, localization, colors),
            Spacing.verticalSpaceMedium,
            _buildQuickActionsSection(context, localization, colors),
            Spacing.verticalSpaceLarge,
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(
    ColorScheme colors, {
    required IconData icon,
    required String title,
    required String value,
    required List<Color> gradient,
  }) {
    return Container(
      padding: Spacing.mediumPadding,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: AppRadius.largeBorderRadius,
        boxShadow: [
          BoxShadow(
            color: gradient.first.withAlpha(76),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: Spacing.smallPadding,
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(51),
              borderRadius: AppRadius.smallBorderRadius,
            ),
            child: Icon(icon, color: Colors.white, size: AppSizes.iconMedium),
          ),
          Spacing.verticalSpaceMedium,
          Text(
            value,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          Spacing.verticalSpaceTiny,
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.white.withAlpha(216),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBudgetCard(
    BuildContext context,
    dynamic stats,
    AppLocalizations localization,
    ColorScheme colors,
  ) {
    final totalBudget = stats.totalBudget;
    final totalExpenses = stats.totalExpenses;
    final remaining = stats.remainingBudget;
    final progress = totalBudget > 0 ? totalExpenses / totalBudget : 0.0;

    return Container(
      padding: Spacing.mediumPadding,
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withAlpha(76),
        borderRadius: AppRadius.largeBorderRadius,
        border: Border.all(color: colors.outlineVariant.withAlpha(76)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                localization.annualBudgetStatusLabel,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: colors.onSurface,
                ),
              ),
              Container(
                padding: Spacing.paddingHVSmall,
                decoration: BoxDecoration(
                  color: colors.primary.withAlpha(25),
                  borderRadius: AppRadius.smallBorderRadius,
                ),
                child: Text(
                  localization.currencySAR,
                  style: TextStyle(
                    color: colors.primary,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          Spacing.verticalSpaceMedium,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildBudgetItem(
                localization.totalBudgetLabel,
                totalBudget.toStringAsFixed(0),
                colors.primary,
                colors,
              ),
              _buildBudgetItem(
                localization.actualSpendingLabel,
                totalExpenses.toStringAsFixed(0),
                colors.error,
                colors,
              ),
              _buildBudgetItem(
                localization.remainingLabel,
                remaining.toStringAsFixed(0),
                colors.tertiary,
                colors,
              ),
            ],
          ),
          Spacing.verticalSpaceMedium,
          ClipRRect(
            borderRadius: AppRadius.borderRadiusMedium,
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              minHeight: 8,
              backgroundColor: colors.surfaceContainerHighest,
              valueColor: AlwaysStoppedAnimation<Color>(
                progress > 0.8 ? colors.error : colors.primary,
              ),
            ),
          ),
          Spacing.verticalSpaceTiny,
          Text(
            '${(progress * 100).toStringAsFixed(1)}%',
            style: TextStyle(
              fontSize: 11,
              color: colors.onSurface.withAlpha(127),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBudgetItem(
    String label,
    String value,
    Color color,
    ColorScheme colors,
  ) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Spacing.verticalSpaceTiny,
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: colors.onSurface.withAlpha(153),
          ),
        ),
      ],
    );
  }

  Widget _buildTasksOverviewCard(
    dynamic stats,
    AppLocalizations localization,
    ColorScheme colors,
  ) {
    return Container(
      padding: Spacing.mediumPadding,
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withAlpha(76),
        borderRadius: AppRadius.largeBorderRadius,
        border: Border.all(color: colors.outlineVariant.withAlpha(76)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            localization.viewAllTasksLabel,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: colors.onSurface,
            ),
          ),
          Spacing.verticalSpaceMedium,
          Row(
            children: [
              Expanded(
                child: _buildTaskChip(
                  localization.totalCompletedTasksLabel,
                  stats.completedTasksCount.toString(),
                  colors.primary,
                  colors,
                ),
              ),
              Spacing.horizontalSpaceSmall,
              Expanded(
                child: _buildTaskChip(
                  localization.totalPendingTasksLabel,
                  stats.pendingTasksCount.toString(),
                  colors.tertiary,
                  colors,
                ),
              ),
              Spacing.horizontalSpaceSmall,
              Expanded(
                child: _buildTaskChip(
                  localization.totalDelayedTasksLabel,
                  stats.delayedTasksCount.toString(),
                  colors.error,
                  colors,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTaskChip(
    String label,
    String count,
    Color color,
    ColorScheme colors,
  ) {
    return Container(
      padding: Spacing.smallPadding,
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        borderRadius: AppRadius.mediumBorderRadius,
        border: Border.all(color: color.withAlpha(51)),
      ),
      child: Column(
        children: [
          Text(
            count,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Spacing.verticalSpaceTiny,
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 10,
              color: colors.onSurface.withAlpha(178),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionsSection(
    BuildContext context,
    AppLocalizations localization,
    ColorScheme colors,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          localization.controlCenterLabel,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: colors.onSurface,
          ),
        ),
        Spacing.verticalSpaceMedium,
        Row(
          children: [
            Expanded(
              child: _buildActionTile(
                context,
                icon: AppIcons.notifications,
                label: localization.notificationsTitle,
                color: colors.error,
                colors: colors,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const NotificationsPage()),
                ),
              ),
            ),
            Spacing.horizontalSpaceSmall,
            Expanded(
              child: _buildActionTile(
                context,
                icon: AppIcons.settings,
                label: localization.settingsTitle,
                color: colors.tertiary,
                colors: colors,
                onTap: () => Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (_) => const SettingsPage())),
              ),
            ),
            Spacing.horizontalSpaceSmall,
            Expanded(
              child: _buildActionTile(
                context,
                icon: AppIcons.reports,
                label: localization.reportsTitle,
                color: colors.primary,
                colors: colors,
                onTap: () {},
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionTile(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required ColorScheme colors,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: Spacing.mediumPadding,
        decoration: BoxDecoration(
          color: color.withAlpha(15),
          borderRadius: AppRadius.mediumBorderRadius,
          border: Border.all(color: color.withAlpha(38)),
        ),
        child: Column(
          children: [
            Container(
              padding: Spacing.smallPadding,
              decoration: BoxDecoration(
                color: color.withAlpha(30),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: AppSizes.iconMedium),
            ),
            Spacing.verticalSpaceSmall,
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: colors.onSurface.withAlpha(204),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
