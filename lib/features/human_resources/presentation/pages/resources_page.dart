import 'package:carpets_tasks/core/constants/app_icons.dart';
import 'package:carpets_tasks/core/constants/app_radius.dart';
import 'package:carpets_tasks/core/constants/app_sizes.dart';
import 'package:carpets_tasks/core/constants/app_spacing.dart';
import 'package:carpets_tasks/core/theme/app_text_theme.dart';
import 'package:carpets_tasks/core/theme/app_semantic_colors.dart';
import 'package:carpets_tasks/features/control/presentation/pages/settings_page.dart';
import 'package:carpets_tasks/l10n/app_localizations.dart';
import 'package:carpets_tasks/features/human_resources/presentation/cubit/workers_cubit.dart';
import 'package:carpets_tasks/features/human_resources/presentation/cubit/workers_state.dart';
import 'package:carpets_tasks/features/human_resources/presentation/cubit/transporters_cubit.dart';
import 'package:carpets_tasks/features/human_resources/presentation/cubit/transporters_state.dart';
import 'package:carpets_tasks/features/human_resources/presentation/pages/add_worker_page.dart';
import 'package:carpets_tasks/features/human_resources/presentation/pages/add_transporter_page.dart';
import 'package:carpets_tasks/features/human_resources/domain/entities/worker_entity.dart';
import 'package:carpets_tasks/features/human_resources/domain/entities/transporter_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart' as url_launcher;

class ResourcesPage extends StatefulWidget {
  const ResourcesPage({super.key});

  @override
  State<ResourcesPage> createState() => _ResourcesPageState();
}

class _ResourcesPageState extends State<ResourcesPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WorkersCubit>().loadWorkers();
      context.read<TransportersCubit>().loadTransporters();
    });
  }

  String _getInitials(String name) {
    if (name.isEmpty) return '?';
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}.${parts[1][0]}';
    }
    return parts[0][0];
  }

  void _makePhoneCall(String phone) async {
    final uri = Uri.parse('tel:$phone');
    if (await url_launcher.canLaunchUrl(uri)) {
      await url_launcher.launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: colors.surface,
        appBar: AppBar(
          title: Text(
            localization.resourcesTitle,
            style: AppTextTheme.titleLarge.copyWith(
              color: colors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          backgroundColor: colors.surface,
          elevation: 0.5,
          centerTitle: true,
          actions: [
            IconButton(
              icon: Icon(AppIcons.settings, color: colors.onSurfaceVariant),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => SettingsPage()),
                );
              },
            ),
          ],
        ),
        body: Column(
          children: [
            Container(
              color: colors.surface,
              child: TabBar(
                indicatorColor: colors.primary,
                labelColor: colors.primary,
                unselectedLabelColor: colors.onSurfaceVariant,
                labelStyle: AppTextTheme.labelLarge,
                tabs: [
                  Tab(text: localization.workersTab),
                  Tab(text: localization.transportersTab),
                  Tab(text: localization.donorsTab),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _buildWorkersTab(localization, colors),
                  _buildTransportersTab(localization, colors),
                  _buildDonorsTab(localization, colors),
                ],
              ),
            ),
          ],
        ),
        floatingActionButton: Builder(
          builder: (context) {
            return FloatingActionButton(
              onPressed: () async {
                final tabController = DefaultTabController.of(context);
                if (tabController.index == 0) {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BlocProvider.value(
                        value: context.read<WorkersCubit>(),
                        child: const AddWorkerPage(),
                      ),
                    ),
                  );
                  if (result == true && context.mounted) {
                    context.read<WorkersCubit>().loadWorkers();
                  }
                } else if (tabController.index == 1) {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BlocProvider.value(
                        value: context.read<TransportersCubit>(),
                        child: const AddTransporterPage(),
                      ),
                    ),
                  );
                  if (result == true && context.mounted) {
                    context.read<TransportersCubit>().loadTransporters();
                  }
                }
              },
              backgroundColor: colors.primary,
              child: Icon(AppIcons.add, color: colors.onPrimary),
            );
          },
        ),
      ),
    );
  }

  Future<void> _editWorker(WorkerEntity worker) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: context.read<WorkersCubit>(),
          child: AddWorkerPage(worker: worker),
        ),
      ),
    );
    if (result == true && mounted) {
      context.read<WorkersCubit>().loadWorkers();
    }
  }

  Future<void> _deleteWorker(
    WorkerEntity worker,
    AppLocalizations localization,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(localization.deleteWorkerTitle),
        content: Text('${localization.deleteWorkerConfirm} ${worker.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(localization.cancelButton),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(localization.deleteButton),
          ),
        ],
      ),
    );
    if (confirmed == true && worker.id != null && mounted) {
      await context.read<WorkersCubit>().deleteWorker(worker.id!);
    }
  }

  Future<void> _editTransporter(TransporterEntity transporter) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: context.read<TransportersCubit>(),
          child: AddTransporterPage(transporter: transporter),
        ),
      ),
    );
    if (result == true && mounted) {
      context.read<TransportersCubit>().loadTransporters();
    }
  }

  Future<void> _deleteTransporter(
    TransporterEntity transporter,
    AppLocalizations localization,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(localization.deleteTransporterTitle),
        content: Text(
          '${localization.deleteTransporterConfirm} ${transporter.name}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(localization.cancelButton),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(localization.deleteButton),
          ),
        ],
      ),
    );
    if (confirmed == true && transporter.id != null && mounted) {
      await context.read<TransportersCubit>().deleteTransporter(
        transporter.id!,
      );
    }
  }

  Widget _buildWorkersTab(AppLocalizations localization, ColorScheme colors) {
    return BlocBuilder<WorkersCubit, WorkersState>(
      builder: (context, state) {
        if (state.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state.isError) {
          return Center(
            child: Text(
              state.errorMessage ?? '',
              style: AppTextTheme.bodyMedium.copyWith(color: colors.error),
            ),
          );
        }

        final workers = state.workers;
        if (workers.isEmpty) {
          return Center(
            child: Text(
              localization.noDataBody,
              style: AppTextTheme.bodyMedium,
            ),
          );
        }

        return ListView.builder(
          padding: Spacing.mediumPadding,
          itemCount: workers.length,
          itemBuilder: (context, index) {
            final worker = workers[index];
            return _buildWorkerCard(worker, localization, colors);
          },
        );
      },
    );
  }

  Widget _buildWorkerCard(
    WorkerEntity worker,
    AppLocalizations localization,
    ColorScheme colors,
  ) {
    final initials = _getInitials(worker.name);
    final semanticColors = Theme.of(context).extension<AppSemanticColors>()!;

    return Container(
      margin: const EdgeInsets.only(bottom: Spacing.medium),
      padding: Spacing.mediumPadding,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppRadius.mediumBorderRadius,
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withValues(alpha: 0.03),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: AppSizes.avatarSmall,
                backgroundColor: colors.primary.withValues(alpha: 0.1),
                child: Text(
                  initials,
                  style: AppTextTheme.titleMedium.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Spacing.horizontalSpaceMedium,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(worker.name, style: AppTextTheme.titleMedium),
                    Text(
                      localization.roleLabel,
                      style: AppTextTheme.bodySmall.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: Spacing.paddingHVSmall,
                decoration: BoxDecoration(
                  color: colors.secondaryContainer,
                  borderRadius: AppRadius.smllBorderRadius,
                ),
                child: Row(
                  children: [
                    CircleAvatar(radius: 3, backgroundColor: colors.primary),
                    Spacing.horizontalSpaceTiny,
                    Text(
                      localization.availableStatusLabel,
                      style: AppTextTheme.labelSmall.copyWith(
                        color: colors.onSecondaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: localization.editButton,
                icon: const Icon(AppIcons.edit),
                onPressed: () => _editWorker(worker),
              ),
              IconButton(
                tooltip: localization.deleteButton,
                icon: Icon(AppIcons.delete, color: colors.error),
                onPressed: () => _deleteWorker(worker, localization),
              ),
            ],
          ),
          Spacing.verticalSpaceMedium,
          Row(
            children: [
              Icon(
                AppIcons.call,
                size: AppSizes.iconSmall,
                color: colors.onSurfaceVariant,
              ),
              Spacing.horizontalSpaceSmall,
              Text(
                worker.phone,
                style: AppTextTheme.bodyMedium,
                textDirection: TextDirection.ltr,
              ),
            ],
          ),
          Spacing.verticalSpaceSmall,
          Row(
            children: [
              Icon(
                AppIcons.star,
                size: AppSizes.iconSmall,
                color: semanticColors.warning,
              ),
              Spacing.horizontalSpaceSmall,
              Text(
                '5.0 (0 ${localization.missionsLabel})',
                style: AppTextTheme.bodyMedium,
              ),
            ],
          ),
          Spacing.verticalSpaceMedium,
          ElevatedButton.icon(
            onPressed: () => _makePhoneCall(worker.phone),
            icon: Icon(AppIcons.call, size: AppSizes.iconSmall),
            label: Text(localization.quickCallButton),
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.primaryContainer,
              foregroundColor: colors.onPrimaryContainer,
              elevation: 0,
              minimumSize: const Size(
                double.infinity,
                AppSizes.smallButtonHeight,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: AppRadius.smllBorderRadius,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransportersTab(
    AppLocalizations localization,
    ColorScheme colors,
  ) {
    return BlocBuilder<TransportersCubit, TransportersState>(
      builder: (context, state) {
        if (state.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state.isError) {
          return Center(
            child: Text(
              state.errorMessage ?? '',
              style: AppTextTheme.bodyMedium.copyWith(color: colors.error),
            ),
          );
        }

        final transporters = state.transporters;
        if (transporters.isEmpty) {
          return Center(
            child: Text(
              localization.noDataBody,
              style: AppTextTheme.bodyMedium,
            ),
          );
        }

        return ListView.builder(
          padding: Spacing.mediumPadding,
          itemCount: transporters.length,
          itemBuilder: (context, index) {
            final transporter = transporters[index];
            return _buildTransporterCard(transporter, localization, colors);
          },
        );
      },
    );
  }

  Widget _buildTransporterCard(
    TransporterEntity transporter,
    AppLocalizations localization,
    ColorScheme colors,
  ) {
    final initials = _getInitials(transporter.name);
    String typeLabel = '';
    typeLabel = transporter.type.name == 'pickup'
        ? localization.transporterTypePickup
        : transporter.type.name == 'dina'
        ? localization.transporterTypeDina
        : localization.transporterTypeTrailer;

    return Container(
      margin: const EdgeInsets.only(bottom: Spacing.medium),
      padding: Spacing.mediumPadding,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppRadius.mediumBorderRadius,
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withValues(alpha: 0.03),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: AppSizes.avatarSmall,
                backgroundColor: colors.primary.withValues(alpha: 0.1),
                child: Text(
                  initials,
                  style: AppTextTheme.titleMedium.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Spacing.horizontalSpaceMedium,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(transporter.name, style: AppTextTheme.titleMedium),
                    Text(
                      typeLabel,
                      style: AppTextTheme.bodySmall.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: Spacing.paddingHVSmall,
                decoration: BoxDecoration(
                  color: colors.secondaryContainer,
                  borderRadius: AppRadius.smllBorderRadius,
                ),
                child: Row(
                  children: [
                    CircleAvatar(radius: 3, backgroundColor: colors.primary),
                    Spacing.horizontalSpaceTiny,
                    Text(
                      localization.availableStatusLabel,
                      style: AppTextTheme.labelSmall.copyWith(
                        color: colors.onSecondaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: localization.editButton,
                icon: const Icon(AppIcons.edit),
                onPressed: () => _editTransporter(transporter),
              ),
              IconButton(
                tooltip: localization.deleteButton,
                icon: Icon(AppIcons.delete, color: colors.error),
                onPressed: () => _deleteTransporter(transporter, localization),
              ),
            ],
          ),
          Spacing.verticalSpaceMedium,
          Row(
            children: [
              Icon(
                AppIcons.call,
                size: AppSizes.iconSmall,
                color: colors.onSurfaceVariant,
              ),
              Spacing.horizontalSpaceSmall,
              Text(
                transporter.phone,
                style: AppTextTheme.bodyMedium,
                textDirection: TextDirection.ltr,
              ),
            ],
          ),
          if (transporter.routes != null && transporter.routes!.isNotEmpty) ...[
            Spacing.verticalSpaceSmall,
            Row(
              children: [
                Icon(
                  AppIcons.location,
                  size: AppSizes.iconSmall,
                  color: colors.onSurfaceVariant,
                ),
                Spacing.horizontalSpaceSmall,
                Expanded(
                  child: Text(
                    transporter.routes!,
                    style: AppTextTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          ],
          Spacing.verticalSpaceMedium,
          ElevatedButton.icon(
            onPressed: () => _makePhoneCall(transporter.phone),
            icon: Icon(AppIcons.call, size: AppSizes.iconSmall),
            label: Text(localization.quickCallButton),
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.primaryContainer,
              foregroundColor: colors.onPrimaryContainer,
              elevation: 0,
              minimumSize: const Size(
                double.infinity,
                AppSizes.smallButtonHeight,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: AppRadius.smllBorderRadius,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDonorsTab(AppLocalizations localization, ColorScheme colors) {
    return ListView.separated(
      separatorBuilder: (_, index) => const SizedBox(height: Spacing.medium),
      padding: Spacing.mediumPadding,
      itemCount: mockDonors.length,
      itemBuilder: (context, index) {
        final donor = mockDonors[index];
        return Card(
          margin: const EdgeInsets.all(Spacing.small),
          child: Container(
            padding: Spacing.mediumPadding,
            child: Column(
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: AppSizes.avatarSmall,
                      backgroundColor: colors.primary.withValues(alpha: 0.1),
                      child: Text(
                        donor.initials,
                        style: AppTextTheme.titleMedium.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Spacing.horizontalSpaceMedium,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(donor.name, style: AppTextTheme.titleMedium),
                          Text(
                            localization.donorsTitle,
                            style: AppTextTheme.bodySmall.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Spacing.verticalSpaceMedium,
                Row(
                  children: [
                    Icon(
                      AppIcons.call,
                      size: AppSizes.iconSmall,
                      color: colors.onSurfaceVariant,
                    ),
                    Spacing.horizontalSpaceSmall,
                    Text(
                      donor.phone,
                      style: AppTextTheme.bodyMedium,
                      textDirection: TextDirection.ltr,
                    ),
                  ],
                ),
                Spacing.verticalSpaceSmall,
                Row(
                  children: [
                    Icon(
                      AppIcons.costs,
                      size: AppSizes.iconSmall,
                      color: colors.primary,
                    ),
                    Spacing.horizontalSpaceSmall,
                    Text(
                      '${donor.totalContribution} ${localization.currencyRial} '
                      '(${localization.donorMosqueCountLabel(donor.mosqueCount)})',
                      style: AppTextTheme.bodyMedium,
                    ),
                  ],
                ),
                Spacing.verticalSpaceMedium,
                ElevatedButton.icon(
                  onPressed: () => _makePhoneCall(donor.phone),
                  icon: Icon(AppIcons.call, size: AppSizes.iconSmall),
                  label: Text(localization.quickCallButton),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors.primaryContainer,
                    foregroundColor: colors.onPrimaryContainer,
                    elevation: 0,
                    minimumSize: const Size(
                      double.infinity,
                      AppSizes.smallButtonHeight,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: AppRadius.smllBorderRadius,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class Donor {
  final String name;
  final String phone;
  final double totalContribution;
  final int mosqueCount;
  final String initials;

  Donor({
    required this.name,
    required this.phone,
    required this.totalContribution,
    required this.mosqueCount,
    required this.initials,
  });
}

final List<Donor> mockDonors = [
  Donor(
    name: 'الشيخ سليمان الراجحي',
    phone: '0505123456',
    totalContribution: 150000.0,
    mosqueCount: 5,
    initials: 'س.ر',
  ),
  Donor(
    name: 'مؤسسة إبراهيم الخيرية',
    phone: '0555654321',
    totalContribution: 85000.0,
    mosqueCount: 3,
    initials: 'م.إ',
  ),
  Donor(
    name: 'أبو عبد الله',
    phone: '0567890123',
    totalContribution: 30000.0,
    mosqueCount: 1,
    initials: 'أ.ع',
  ),
];
