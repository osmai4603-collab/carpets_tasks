import 'package:carpets_tasks/core/constants/app_icons.dart';
import 'package:carpets_tasks/core/constants/app_radius.dart';
import 'package:carpets_tasks/core/constants/app_spacing.dart';
import 'package:carpets_tasks/core/currency/currency_info.dart';
import 'package:carpets_tasks/features/control/presentation/cubit/dashboard_cubit.dart';
import 'package:carpets_tasks/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class DashboardStatisticsSection extends StatelessWidget {
  const DashboardStatisticsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final localization = AppLocalizations.of(context);

    return BlocBuilder<DashboardCubit, DashboardState>(
      builder: (context, state) {
        if (state is DashboardLoading || state is DashboardInitial) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is DashboardError) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(state.message, style: TextStyle(color: colors.error)),
              TextButton.icon(
                onPressed: () =>
                    context.read<DashboardCubit>().loadStatistics(),
                icon: const Icon(AppIcons.sync),
                label: Text(localization.reloadStatisticsLabel),
              ),
            ],
          );
        }
        if (state is! DashboardLoaded) return const SizedBox.shrink();

        final statistics = state.statistics;
        return Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    colors,
                    AppIcons.missions,
                    localization.totalCampaignsLabel,
                    statistics.campaignsCount.toString(),
                  ),
                ),
                Spacing.horizontalSpaceMedium,
                Expanded(
                  child: _buildStatCard(
                    colors,
                    AppIcons.checkCircle,
                    localization.totalCompletedTasksLabel,
                    statistics.completedTasksCount.toString(),
                  ),
                ),
              ],
            ),
            Spacing.verticalSpaceMedium,
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    colors,
                    AppIcons.assignment,
                    localization.totalPendingTasksLabel,
                    statistics.pendingTasksCount.toString(),
                  ),
                ),
                Spacing.horizontalSpaceMedium,
                Expanded(
                  child: _buildStatCard(
                    colors,
                    AppIcons.sync,
                    localization.totalInProgressTasksLabel,
                    statistics.inProgressTasksCount.toString(),
                  ),
                ),
              ],
            ),
            Spacing.verticalSpaceMedium,
            _buildBudgetCard(context, state, localization, colors),
          ],
        );
      },
    );
  }

  Widget _buildBudgetCard(
    BuildContext context,
    DashboardLoaded state,
    AppLocalizations localization,
    ColorScheme colors,
  ) {
    final statistics = state.statistics;
    final currencyCodes = {
      ...statistics.budgetByCurrency.keys,
      ...statistics.expensesByCurrency.keys,
    }.toList()..sort();
    final locale = Localizations.localeOf(context).toLanguageTag();

    return Container(
      width: double.infinity,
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
              Text(
                currencyCodes.join(' · '),
                style: TextStyle(
                  color: colors.primary,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          if (currencyCodes.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: Spacing.medium),
              child: Text(localization.noDataBody),
            )
          else
            for (final code in currencyCodes) ...[
              Spacing.verticalSpaceMedium,
              _buildCurrencyBudget(
                code,
                statistics.budgetByCurrency[code] ?? 0,
                statistics.expensesByCurrency[code] ?? 0,
                localization,
                colors,
                locale,
              ),
            ],
        ],
      ),
    );
  }

  Widget _buildCurrencyBudget(
    String currencyCode,
    double budget,
    double expenses,
    AppLocalizations localization,
    ColorScheme colors,
    String locale,
  ) {
    final progress = budget > 0 ? expenses / budget : 0.0;
    final currency = currencyInfoFor(currencyCode);
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildBudgetItem(
              localization.totalBudgetLabel,
              currency.format(budget, locale),
              colors.primary,
              colors,
            ),
            _buildBudgetItem(
              localization.actualSpendingLabel,
              currency.format(expenses, locale),
              colors.error,
              colors,
            ),
            _buildBudgetItem(
              localization.remainingLabel,
              currency.format(budget - expenses, locale),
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

  Widget _buildStatCard(
    ColorScheme colors,
    IconData icon,
    String title,
    String value,
  ) {
    return Container(
      padding: Spacing.mediumPadding,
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: Spacing.smallPadding,
            decoration: BoxDecoration(
              color: colors.primary.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: colors.primary, size: 20),
          ),
          Spacing.verticalSpaceMedium,
          Text(
            title,
            style: TextStyle(color: colors.onSurfaceVariant, fontSize: 11),
          ),
          Spacing.verticalSpaceTiny,
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: colors.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
