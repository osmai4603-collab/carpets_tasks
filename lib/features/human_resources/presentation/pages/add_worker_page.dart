import 'package:carpets_tasks/core/constants/app_icons.dart';
import 'package:carpets_tasks/core/constants/app_radius.dart';
import 'package:carpets_tasks/core/constants/app_sizes.dart';
import 'package:carpets_tasks/core/constants/app_spacing.dart';
import 'package:carpets_tasks/core/theme/app_text_theme.dart';
import 'package:carpets_tasks/l10n/app_localizations.dart';
import 'package:carpets_tasks/features/human_resources/domain/entities/worker_entity.dart';
import 'package:carpets_tasks/features/human_resources/presentation/cubit/workers_cubit.dart';
import 'package:carpets_tasks/features/human_resources/presentation/cubit/workers_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';



class AddWorkerPage extends StatefulWidget {
  const AddWorkerPage({super.key});

  @override
  State<AddWorkerPage> createState() => _AddWorkerPageState();
}

class _AddWorkerPageState extends State<AddWorkerPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _roleController = TextEditingController();
  final _specController = TextEditingController();
  final _nationalIdController = TextEditingController();

  String _selectedRatingLevel = 'experienced'; // Default

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _roleController.dispose();
    _specController.dispose();
    _nationalIdController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final worker = WorkerEntity(
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      context.read<WorkersCubit>().addWorker(worker);
    }
  }

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;

    return BlocConsumer<WorkersCubit, WorkersState>(
      listener: (context, state) {
        if (state.errorMessage != null && !state.isLoading) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: colors.error,
            ),
          );
        } else if (!state.isLoading && !state.isError) {
          // Success
          Navigator.pop(context, true);
        }
      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            title: Text(
              localization.addWorkerPageTitle,
              style: AppTextTheme.titleLarge,
            ),
            elevation: 0.5,
            centerTitle: true,
            leading: IconButton(
              icon: Icon(AppIcons.back, color: colors.onSurfaceVariant),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          body: Directionality(
            textDirection: TextDirection.rtl,
            child: Stack(
              children: [
                Form(
                  key: _formKey,
                  child: ListView(
                    padding: Spacing.mediumPadding,
                    children: [
                      Text(
                        localization.addWorkerDescriptionLabel,
                        style: AppTextTheme.bodyMedium.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      Spacing.verticalSpaceMedium,

                      // --- Basic Information ---
                      _buildSectionCard(
                        title: localization.basicInformationSectionTitle,
                        colors: colors,
                        children: [
                          _buildTextField(
                            label: localization.fullNameLabel,
                            hint: localization.enterWorkerNameHint,
                            controller: _nameController,
                            colors: colors,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return localization.fullNameLabel; // fallback validation text
                              }
                              return null;
                            },
                          ),
                          Spacing.verticalSpaceMedium,
                          _buildTextField(
                            label: localization.jobTitleLabel,
                            hint: localization.selectJobTitleHint,
                            controller: _roleController,
                            colors: colors,
                          ),
                          Spacing.verticalSpaceMedium,
                          _buildTextField(
                            label: localization.contactNumberLabel,
                            hint: localization.phoneLabel,
                            controller: _phoneController,
                            keyboardType: TextInputType.phone,
                            colors: colors,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return localization.phoneLabel;
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                      Spacing.verticalSpaceMedium,

                      // --- Experience & Specialization ---
                      _buildSectionCard(
                        title: localization.experienceSpecializationSectionTitle,
                        colors: colors,
                        children: [
                          _buildTextField(
                            label: localization.specializationLabel,
                            hint: localization.specializationHint,
                            controller: _specController,
                            colors: colors,
                          ),
                          Spacing.verticalSpaceMedium,
                          Text(
                            localization.initialRatingLevelLabel,
                            style: AppTextTheme.labelMedium.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Spacing.verticalSpaceSmall,
                          Row(
                            children: [
                              Expanded(
                                child: ChoiceChip(
                                  label: Text(localization.beginnerLabel),
                                  selected: _selectedRatingLevel == 'beginner',
                                  selectedColor: colors.primary.withOpacity(0.15),
                                  onSelected: (selected) {
                                    if (selected) {
                                      setState(() => _selectedRatingLevel = 'beginner');
                                    }
                                  },
                                ),
                              ),
                              Spacing.horizontalSpaceSmall,
                              Expanded(
                                child: ChoiceChip(
                                  label: Text(localization.experiencedLabel),
                                  selected: _selectedRatingLevel == 'experienced',
                                  selectedColor: colors.primary.withOpacity(0.15),
                                  onSelected: (selected) {
                                    if (selected) {
                                      setState(() => _selectedRatingLevel = 'experienced');
                                    }
                                  },
                                ),
                              ),
                              Spacing.horizontalSpaceSmall,
                              Expanded(
                                child: ChoiceChip(
                                  label: Text(localization.expertLabel),
                                  selected: _selectedRatingLevel == 'expert',
                                  selectedColor: colors.primary.withOpacity(0.15),
                                  onSelected: (selected) {
                                    if (selected) {
                                      setState(() => _selectedRatingLevel = 'expert');
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      Spacing.verticalSpaceMedium,

                      // --- Identity Data ---
                      _buildSectionCard(
                        title: localization.identityDataSectionTitle,
                        colors: colors,
                        children: [
                          _buildTextField(
                            label: localization.nationalIdLabel,
                            hint: localization.nationalIdHint,
                            controller: _nationalIdController,
                            keyboardType: TextInputType.number,
                            colors: colors,
                          ),
                          Spacing.verticalSpaceMedium,
                          Container(
                            padding: Spacing.mediumPadding,
                            decoration: BoxDecoration(
                              color: colors.primary.withOpacity(0.05),
                              borderRadius: AppRadius.smllBorderRadius,
                              border: Border.all(
                                color: colors.primary.withOpacity(0.1),
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  AppIcons.info,
                                  color: colors.primary,
                                  size: AppSizes.iconSmall,
                                ),
                                Spacing.horizontalSpaceSmall,
                                Expanded(
                                  child: Text(
                                    localization.nationalIdVerificationInfoLabel,
                                    style: AppTextTheme.bodySmall.copyWith(
                                      color: colors.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      Spacing.verticalSpaceLarge,

                      // --- Action Buttons ---
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Navigator.pop(context),
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(color: colors.outline),
                                minimumSize: const Size(double.infinity, AppSizes.buttonHeight),
                                shape: RoundedRectangleBorder(
                                  borderRadius: AppRadius.smllBorderRadius,
                                ),
                              ),
                              child: Text(
                                localization.cancelButton,
                                style: AppTextTheme.labelLarge.copyWith(
                                  color: colors.onSurface,
                                ),
                              ),
                            ),
                          ),
                          Spacing.horizontalSpaceMedium,
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _submit,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: colors.primary,
                                foregroundColor: colors.onPrimary,
                                minimumSize: const Size(double.infinity, AppSizes.buttonHeight),
                                shape: RoundedRectangleBorder(
                                  borderRadius: AppRadius.smllBorderRadius,
                                ),
                              ),
                              child: Text(
                                localization.saveWorkerButton,
                                style: AppTextTheme.labelLarge.copyWith(
                                  color: colors.onPrimary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      Spacing.verticalSpaceLarge,
                    ],
                  ),
                ),
                if (state.isLoading)
                  Container(
                    color: Colors.black26,
                    child: const Center(
                      child: CircularProgressIndicator(),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSectionCard({
    required String title,
    required ColorScheme colors,
    required List<Widget> children,
  }) {
    return Container(
      padding: Spacing.mediumPadding,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppRadius.mediumBorderRadius,
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withOpacity(0.02),
            blurRadius: 8,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTextTheme.titleMedium.copyWith(
              color: colors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          Spacing.verticalSpaceMedium,
          ...children,
        ],
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required ColorScheme colors,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextTheme.labelMedium.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        Spacing.verticalSpaceSmall,
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: AppTextTheme.bodyMedium.copyWith(
              color: colors.onSurfaceVariant.withOpacity(0.5),
            ),
            filled: true,
            fillColor: colors.surfaceVariant.withOpacity(0.1),
            contentPadding: Spacing.mediumPadding,
            border: OutlineInputBorder(
              borderRadius: AppRadius.smllBorderRadius,
              borderSide: BorderSide(color: colors.outline.withOpacity(0.5)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: AppRadius.smllBorderRadius,
              borderSide: BorderSide(color: colors.outline.withOpacity(0.3)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: AppRadius.smllBorderRadius,
              borderSide: BorderSide(color: colors.primary),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: AppRadius.smllBorderRadius,
              borderSide: BorderSide(color: colors.error),
            ),
          ),
        ),
      ],
    );
  }
}
