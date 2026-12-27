import 'package:carpets_tasks/core/constants/app_icons.dart';
import 'package:carpets_tasks/core/constants/app_radius.dart';
import 'package:carpets_tasks/core/constants/app_sizes.dart';
import 'package:carpets_tasks/core/constants/app_spacing.dart';
import 'package:carpets_tasks/core/theme/app_text_theme.dart';
import 'package:carpets_tasks/l10n/app_localizations.dart';
import 'package:carpets_tasks/features/human_resources/domain/entities/mosque_entity.dart';
import 'package:carpets_tasks/features/human_resources/presentation/cubit/mosques_cubit.dart';
import 'package:carpets_tasks/features/human_resources/presentation/cubit/mosques_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart' as url_launcher;

class MosquesPage extends StatefulWidget {
  const MosquesPage({super.key});

  @override
  State<MosquesPage> createState() => _MosquesPageState();
}

class _MosquesPageState extends State<MosquesPage> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MosquesCubit>().loadMosques();
    });
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text;
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _makePhoneCall(String phone) async {
    final uri = Uri.parse('tel:$phone');
    if (await url_launcher.canLaunchUrl(uri)) {
      await url_launcher.launchUrl(uri);
    }
  }

  void _showAddMosqueDialog(
    BuildContext context,
    AppLocalizations localization,
    ColorScheme colors,
  ) {
    final nameCtrl = TextEditingController();
    final cityCtrl = TextEditingController();
    final distCtrl = TextEditingController();
    final imamCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          constraints: BoxConstraints(
            maxWidth: 500,
            minWidth: 400,
          ),
          title: Text(
            localization.addMosqueTitle,
            style: AppTextTheme.titleLarge.copyWith(color: colors.primary),
          ),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameCtrl,
                    decoration: InputDecoration(
                      labelText: localization.mosqueNameLabel,
                      border: const OutlineInputBorder(),
                    ),
                    validator: (value) =>
                        value == null || value.trim().isEmpty
                        ? localization.mosqueNameLabel
                        : null,
                  ),
                  Spacing.verticalSpaceMedium,
                  TextFormField(
                    controller: cityCtrl,
                    decoration: InputDecoration(
                      labelText: localization.cityLabel,
                      border: const OutlineInputBorder(),
                    ),
                    validator: (value) =>
                        value == null || value.trim().isEmpty
                        ? localization.cityLabel
                        : null,
                  ),
                  Spacing.verticalSpaceMedium,
                  TextFormField(
                    controller: distCtrl,
                    decoration: InputDecoration(
                      labelText: localization.districtLabel,
                      border: const OutlineInputBorder(),
                    ),
                    validator: (value) =>
                        value == null || value.trim().isEmpty
                        ? localization.districtLabel
                        : null,
                  ),
                  Spacing.verticalSpaceMedium,
                  TextFormField(
                    controller: imamCtrl,
                    decoration: InputDecoration(
                      labelText: localization.imamNameLabel,
                      border: const OutlineInputBorder(),
                    ),
                    validator: (value) =>
                        value == null || value.trim().isEmpty
                        ? localization.imamNameLabel
                        : null,
                  ),
                  Spacing.verticalSpaceMedium,
                  TextFormField(
                    controller: phoneCtrl,
                    decoration: InputDecoration(
                      labelText: localization.imamPhoneLabel,
                      border: const OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.phone,
                    validator: (value) =>
                        value == null || value.trim().isEmpty
                        ? localization.imamPhoneLabel
                        : null,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(localization.cancelButton),
            ),
            ElevatedButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  final mosque = MosqueEntity(
                    name: nameCtrl.text.trim(),
                    city: cityCtrl.text.trim(),
                    district: distCtrl.text.trim(),
                    imamName: imamCtrl.text.trim(),
                    imamPhone: phoneCtrl.text.trim(),
                    createdAt: DateTime.now(),
                    updatedAt: DateTime.now(),
                  );
                  context.read<MosquesCubit>().addMosque(mosque);
                  Navigator.pop(dialogContext);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.primary,
                foregroundColor: colors.onPrimary,
              ),
              child: Text(localization.saveButton),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: Text(
          localization.mosquesRegistryTitle,
          style: AppTextTheme.titleLarge.copyWith(
            color: colors.primary,
            fontWeight: FontWeight.bold,
          ),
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
      body: Column(
        children: [
          Container(
            padding: Spacing.mediumPadding,
            color: colors.surface,
            child: TextFormField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: localization.searchMosqueHint,
                hintStyle: AppTextTheme.bodyMedium.copyWith(
                  color: colors.onSurfaceVariant.withOpacity(0.5),
                ),
                prefixIcon: Icon(
                  AppIcons.search,
                  color: colors.onSurfaceVariant,
                ),
                filled: true,
                fillColor: colors.surfaceVariant.withOpacity(0.1),
                contentPadding: Spacing.mediumPadding,
                border: OutlineInputBorder(
                  borderRadius: AppRadius.smllBorderRadius,
                  borderSide: BorderSide(
                    color: colors.outline.withOpacity(0.3),
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: AppRadius.smllBorderRadius,
                  borderSide: BorderSide(
                    color: colors.outline.withOpacity(0.2),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: AppRadius.smllBorderRadius,
                  borderSide: BorderSide(color: colors.primary),
                ),
              ),
            ),
          ),
          Expanded(
            child: BlocBuilder<MosquesCubit, MosquesState>(
              builder: (context, state) {
                if (state.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state.isError) {
                  return Center(
                    child: Text(
                      state.errorMessage ?? '',
                      style: AppTextTheme.bodyMedium.copyWith(
                        color: colors.error,
                      ),
                    ),
                  );
                }

                var mosques = state.mosques;

                if (_searchQuery.isNotEmpty) {
                  final query = _searchQuery.toLowerCase();
                  mosques = mosques.where((m) {
                    return m.name.toLowerCase().contains(query) ||
                        m.city.toLowerCase().contains(query) ||
                        m.district.toLowerCase().contains(query) ||
                        m.imamName.toLowerCase().contains(query);
                  }).toList();
                }

                if (mosques.isEmpty) {
                  return Center(
                    child: Text(
                      localization.noDataBody,
                      style: AppTextTheme.bodyMedium,
                    ),
                  );
                }

                return ListView.separated(
                  separatorBuilder: (_, index) => SizedBox(height: Spacing.medium),
                  padding: Spacing.mediumPadding,
                  itemCount: mosques.length,
                  itemBuilder: (context, index) {
                    final mosque = mosques[index];
                    return _buildMosqueCard(mosque, localization, colors);
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddMosqueDialog(context, localization, colors),
        backgroundColor: colors.primary,
        child: Icon(AppIcons.add, color: colors.onPrimary),
      ),
    );
  }

  Widget _buildMosqueCard(
    MosqueEntity mosque,
    AppLocalizations localization,
    ColorScheme colors,
  ) {
    return Card(
      margin: const EdgeInsets.all(0.0),
      child: Padding(
        padding: Spacing.mediumPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  AppIcons.mosques,
                  color: colors.primary,
                  size: AppSizes.iconMedium,
                ),
                Spacing.horizontalSpaceMedium,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        mosque.name,
                        style: AppTextTheme.titleMedium.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${mosque.city} - ${mosque.district}',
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
                    color: colors.primary.withOpacity(0.1),
                    borderRadius: AppRadius.smllBorderRadius,
                  ),
                  child: Text(
                    localization.needsFlooringStatusLabel,
                    style: AppTextTheme.labelSmall.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            Spacing.verticalSpaceMedium,
            Divider(color: colors.outline.withOpacity(0.2)),
            Spacing.verticalSpaceSmall,
            Row(
              children: [
                Icon(
                  AppIcons.user,
                  size: AppSizes.iconSmall,
                  color: colors.onSurfaceVariant,
                ),
                Spacing.horizontalSpaceSmall,
                Text(
                  '${localization.imamNameLabel}: ${mosque.imamName}',
                  style: AppTextTheme.bodyMedium,
                ),
              ],
            ),
            Spacing.verticalSpaceSmall,
            Row(
              children: [
                Icon(
                  AppIcons.call,
                  size: AppSizes.iconSmall,
                  color: colors.onSurfaceVariant,
                ),
                Spacing.horizontalSpaceSmall,
                Text(mosque.imamPhone, style: AppTextTheme.bodyMedium),
              ],
            ),
            Spacing.verticalSpaceMedium,
            ElevatedButton.icon(
              onPressed: () => _makePhoneCall(mosque.imamPhone),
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
  }
}
