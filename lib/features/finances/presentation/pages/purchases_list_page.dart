import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/currency/currency_info.dart';
import '../../../../core/theme/app_text_theme.dart';
import '../../../../init_dependencies.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/purchase_entity.dart';
import '../cubit/financial_summary_cubit.dart';
import '../cubit/purchases_cubit.dart';
import 'purchase_form_page.dart';

class PurchasesListPage extends StatelessWidget {
  final int missionId;
  final String campaignName;

  const PurchasesListPage({
    super.key,
    required this.missionId,
    required this.campaignName,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<PurchasesCubit>(
          create: (context) => sl<PurchasesCubit>()..getPurchases(missionId),
        ),
        BlocProvider<FinancialSummaryCubit>(
          create: (context) =>
              sl<FinancialSummaryCubit>()
                ..getMissionFinancialSummary(missionId),
        ),
      ],
      child: PurchasesListView(
        missionId: missionId,
        campaignName: campaignName,
      ),
    );
  }
}

class PurchasesListView extends StatefulWidget {
  final int missionId;
  final String campaignName;

  const PurchasesListView({
    super.key,
    required this.missionId,
    required this.campaignName,
  });

  @override
  State<PurchasesListView> createState() => _PurchasesListViewState();
}

class _PurchasesListViewState extends State<PurchasesListView> {
  final _dateFormat = DateFormat('yyyy-MM-dd', 'en');

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.surfaceContainerHighest.withValues(alpha: 0.3),
      appBar: AppBar(
        title: Column(
          children: [
            Text(
              localization.purchasesTitle,
              style: AppTextTheme.titleMedium.copyWith(
                color: colors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              widget.campaignName,
              style: AppTextTheme.bodySmall.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
        backgroundColor: colors.surface,
        elevation: 0.5,
        centerTitle: true,
        leading: Navigator.of(context).canPop()
            ? IconButton(
                icon: Icon(AppIcons.back, color: colors.onSurfaceVariant),
                onPressed: () => Navigator.pop(context),
              )
            : null,
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: _buildFinancialSummary(context, localization, colors),
          ),
          _buildPurchasesList(context, localization, colors),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context)
              .push(
                MaterialPageRoute(
                  builder: (_) => BlocProvider.value(
                    value: context.read<PurchasesCubit>(),
                    child: PurchaseFormPage(missionId: widget.missionId),
                  ),
                ),
              )
              .then((_) {
                if (!context.mounted) return;
                context
                    .read<FinancialSummaryCubit>()
                    .getMissionFinancialSummary(widget.missionId);
              });
        },
        backgroundColor: colors.primary,
        icon: Icon(AppIcons.add, color: colors.onPrimary),
        label: Text(
          localization.addPurchase,
          style: TextStyle(
            color: colors.onPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildFinancialSummary(
    BuildContext context,
    AppLocalizations localization,
    ColorScheme colors,
  ) {
    return BlocBuilder<FinancialSummaryCubit, FinancialSummaryState>(
      builder: (context, state) {
        if (state is FinancialSummaryLoading) {
          return const Padding(
            padding: Spacing.largePadding,
            child: Center(child: CircularProgressIndicator()),
          );
        } else if (state is FinancialSummaryLoaded) {
          final summary = state.summary;
          final locale = Localizations.localeOf(context).toLanguageTag();
          final spentPercent = summary.totalBudget > 0
              ? (summary.totalExpenses / summary.totalBudget).clamp(0.0, 1.0)
              : 0.0;

          return Container(
            margin: Spacing.mediumPadding,
            padding: Spacing.largePadding,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [colors.primary, colors.primary.withValues(alpha: 0.8)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: AppRadius.mediumBorderRadius,
              boxShadow: [
                BoxShadow(
                  color: colors.primary.withValues(alpha: 0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      localization.costSummaryTitle,
                      style: AppTextTheme.titleMedium.copyWith(
                        color: colors.onPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Icon(AppIcons.costs, color: colors.onPrimary),
                  ],
                ),
                const SizedBox(height: Spacing.large),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildSummaryStat(
                      localization.estimatedTotal,
                      summary.totalBudget,
                      summary.budgetCurrencyCode,
                      locale,
                      colors.onPrimary.withValues(alpha: 0.8),
                      colors.onPrimary,
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          localization.purchasesTitle,
                          style: AppTextTheme.bodySmall.copyWith(
                            color: colors.onPrimary.withValues(alpha: 0.8),
                          ),
                        ),
                        for (final total
                            in summary.purchasesByCurrency.entries)
                          Text(
                            currencyInfoFor(total.key).format(
                              total.value,
                              locale,
                            ),
                            style: AppTextTheme.titleMedium.copyWith(
                              color: colors.onPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        if (summary.purchasesByCurrency.isEmpty)
                          Text(
                            currencyInfoFor(
                              summary.budgetCurrencyCode,
                            ).format(0, locale),
                            style: AppTextTheme.titleMedium.copyWith(
                              color: colors.onPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: Spacing.medium),
                Text(
                  localization.totalExpensesLabel,
                  style: AppTextTheme.bodySmall.copyWith(
                    color: colors.onPrimary.withValues(alpha: 0.8),
                  ),
                ),
                for (final expense in summary.expensesByCurrency.entries)
                  Text(
                    currencyInfoFor(expense.key).format(expense.value, locale),
                    style: AppTextTheme.bodyMedium.copyWith(
                      color: colors.onPrimary,
                    ),
                  ),
                const SizedBox(height: Spacing.medium),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: spentPercent,
                    backgroundColor: colors.onPrimary.withValues(alpha: 0.2),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      spentPercent > 0.9 ? Colors.redAccent : colors.onPrimary,
                    ),
                    minHeight: 8,
                  ),
                ),
                const SizedBox(height: Spacing.small),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '${(spentPercent * 100).toStringAsFixed(1)}%',
                    style: AppTextTheme.labelSmall.copyWith(
                      color: colors.onPrimary.withValues(alpha: 0.9),
                    ),
                  ),
                ),
              ],
            ),
          );
        } else if (state is FinancialSummaryError) {
          return Center(
            child: Text(state.message, style: TextStyle(color: colors.error)),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildSummaryStat(
    String label,
    double amount,
    String currency,
    String locale,
    Color labelColor,
    Color amountColor,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextTheme.bodySmall.copyWith(color: labelColor)),
        const SizedBox(height: Spacing.xsmall),
        Text(
          currencyInfoFor(currency).format(amount, locale),
          style: AppTextTheme.titleLarge.copyWith(
            color: amountColor,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildPurchasesList(
    BuildContext context,
    AppLocalizations localization,
    ColorScheme colors,
  ) {
    return BlocBuilder<PurchasesCubit, PurchasesState>(
      builder: (context, state) {
        if (state is PurchasesLoading) {
          return const SliverFillRemaining(
            child: Center(child: CircularProgressIndicator()),
          );
        } else if (state is PurchasesError) {
          return SliverFillRemaining(
            child: Center(
              child: Text(state.message, style: TextStyle(color: colors.error)),
            ),
          );
        } else if (state is PurchasesLoaded) {
          if (state.purchases.isEmpty) {
            return SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      AppIcons.purchases,
                      size: 64,
                      color: colors.onSurfaceVariant.withValues(alpha: 0.5),
                    ),
                    const SizedBox(height: Spacing.medium),
                    Text(
                      localization.noDataFound,
                      style: AppTextTheme.bodyLarge.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return SliverPadding(
            padding: Spacing.mediumPadding.copyWith(bottom: 100),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate((context, index) {
                final purchase = state.purchases[index];
                return _buildPurchaseCard(purchase, localization, colors);
              }, childCount: state.purchases.length),
            ),
          );
        }
        return const SliverFillRemaining(child: SizedBox.shrink());
      },
    );
  }

  Widget _buildPurchaseCard(
    PurchaseEntity purchase,
    AppLocalizations localization,
    ColorScheme colors,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: Spacing.medium),
      shape: RoundedRectangleBorder(borderRadius: AppRadius.mediumBorderRadius),
      elevation: 0,
      color: colors.surface,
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
                    purchase.materialType.displayName(localization),
                    style: AppTextTheme.titleMedium.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                PopupMenuButton<String>(
                  icon: Icon(AppIcons.more, color: colors.onSurfaceVariant),
                  onSelected: (value) {
                    if (value == 'edit') {
                      final financialSummaryCubit = context
                          .read<FinancialSummaryCubit>();
                      Navigator.of(context)
                          .push(
                            MaterialPageRoute(
                              builder: (_) => BlocProvider.value(
                                value: context.read<PurchasesCubit>(),
                                child: PurchaseFormPage(
                                  missionId: widget.missionId,
                                  purchase: purchase,
                                ),
                              ),
                            ),
                          )
                          .then((_) {
                            financialSummaryCubit.getMissionFinancialSummary(
                              widget.missionId,
                            );
                          });
                    } else if (value == 'delete') {
                      _showDeleteDialog(
                        context,
                        purchase,
                        localization,
                        colors,
                      );
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(AppIcons.edit, color: colors.primary, size: 20),
                          const SizedBox(width: Spacing.small),
                          Text(localization.editButton),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(AppIcons.delete, color: colors.error, size: 20),
                          const SizedBox(width: Spacing.small),
                          Text(
                            localization.deleteButton,
                            style: TextStyle(color: colors.error),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const Divider(),
            _buildDetailRow(
              localization.quantityLabel,
              purchase.quantity.toString(),
              colors,
            ),
            const SizedBox(height: Spacing.small),
            _buildDetailRow(
              localization.priceLabel,
              '${purchase.unitPrice.toStringAsFixed(2)} ${localization.currencyRial}',
              colors,
            ),
            const SizedBox(height: Spacing.small),
            _buildDetailRow(
              localization.totalLabel,
              '${purchase.totalPrice.toStringAsFixed(2)} ${localization.currencyRial}',
              colors,
              isTotal: true,
            ),
            if (purchase.supplierName != null &&
                purchase.supplierName!.isNotEmpty) ...[
              const SizedBox(height: Spacing.small),
              _buildDetailRow('المورد', purchase.supplierName!, colors),
            ],
            const SizedBox(height: Spacing.small),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _dateFormat.format(purchase.purchaseDate),
                  style: AppTextTheme.bodySmall.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(
    String label,
    String value,
    ColorScheme colors, {
    bool isTotal = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTextTheme.bodyMedium.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        Text(
          value,
          style: AppTextTheme.bodyMedium.copyWith(
            color: isTotal ? colors.primary : colors.onSurface,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  void _showDeleteDialog(
    BuildContext context,
    PurchaseEntity purchase,
    AppLocalizations localization,
    ColorScheme colors,
  ) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('حذف عملية الشراء', style: AppTextTheme.titleLarge),
        content: Text('هل أنت متأكد من حذف هذه العملية؟'),
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.mediumBorderRadius,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              localization.cancelButton,
              style: TextStyle(color: colors.onSurfaceVariant),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              await context.read<PurchasesCubit>().deletePurchase(
                purchase.id!,
                purchase.missionId,
              );
              if (!context.mounted) return;
              await context
                  .read<FinancialSummaryCubit>()
                  .getMissionFinancialSummary(purchase.missionId);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.error,
              foregroundColor: colors.onError,
            ),
            child: Text(localization.deleteButton),
          ),
        ],
      ),
    );
  }
}
