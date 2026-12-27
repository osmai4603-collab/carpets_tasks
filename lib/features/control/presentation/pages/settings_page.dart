import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../init_dependencies.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/app_settings_entity.dart';
import '../cubit/settings_cubit.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SettingsCubit>(
      create: (context) => sl<SettingsCubit>()..loadSettings(),
      child: const SettingsView(),
    );
  }
}

class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(localization.generalSettingsTitle),
        centerTitle: true,
      ),
      body: BlocConsumer<SettingsCubit, SettingsState>(
        listener: (context, state) {
          if (state is SettingsError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: colors.error,
              ),
            );
          } else if (state is BackupSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  '${localization.successLabel}: ${state.filePath}',
                ),
                backgroundColor: colors.primary,
              ),
            );
          } else if (state is RestoreSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(localization.successLabel),
                backgroundColor: colors.primary,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is SettingsLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is SettingsLoaded) {
            return _buildSettingsList(
              context,
              state.settings,
              localization,
              colors,
            );
          } else if (state is BackupInProgress ||
              state is RestoreInProgress) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  Spacing.verticalSpaceMedium,
                  Text('جاري المعالجة... يرجى الانتظار'),
                ],
              ),
            );
          }

          // Fallback for success states to reload
          return Center(
            child: ElevatedButton(
              onPressed: () => context.read<SettingsCubit>().loadSettings(),
              child: const Text('إعادة تحميل الإعدادات'),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSettingsList(
    BuildContext context,
    AppSettingsEntity settings,
    AppLocalizations localization,
    ColorScheme colors,
  ) {
    return ListView(
      padding: Spacing.mediumPadding,
      children: [
        // Profile Settings
        _buildSectionHeader(localization.profileLabel, colors),
        _buildSettingsCard(
          colors,
          children: [
            ListTile(
              leading: Icon(AppIcons.profile, color: colors.primary),
              title: const Text('أحمد محمد (مدير عمليات)'),
              subtitle: Text(localization.emailLabel),
              trailing: Icon(
                AppIcons.arrowForward,
                size: 16,
                color: colors.onSurfaceVariant,
              ),
              onTap: () {},
            ),
          ],
        ),
        Spacing.verticalSpaceMedium,

        // Appearance & Language
        _buildSectionHeader(localization.appearanceLabel, colors),
        _buildSettingsCard(
          colors,
          children: [
            ListTile(
              leading: Icon(AppIcons.theme, color: colors.primary),
              title: const Text('المظهر (الثيم)'),
              subtitle: Text(settings.theme == 'dark' ? 'داكن' : 'فاتح'),
              trailing: DropdownButton<String>(
                value: settings.theme,
                underline: const SizedBox(),
                items: const [
                  DropdownMenuItem(value: 'light', child: Text('فاتح')),
                  DropdownMenuItem(value: 'dark', child: Text('داكن')),
                  DropdownMenuItem(value: 'system', child: Text('تلقائي')),
                ],
                onChanged: (val) {
                  if (val != null) {
                    context.read<SettingsCubit>().updateSettings(
                      AppSettingsEntity(
                        currency: settings.currency,
                        theme: val,
                        notificationsEnabled: settings.notificationsEnabled,
                        isAutoLockEnabled: settings.isAutoLockEnabled,
                      ),
                    );
                  }
                },
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: Icon(AppIcons.language, color: colors.primary),
              title: Text(localization.interfaceLanguageLabel),
              subtitle: Text(localization.arabicSaudiLabel),
              trailing: Icon(
                AppIcons.arrowForward,
                size: 16,
                color: colors.onSurfaceVariant,
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: Icon(AppIcons.currency, color: colors.primary),
              title: Text(localization.defaultCurrencyLabel),
              subtitle: Text(localization.sarCurrencyLabel),
              trailing: Icon(
                AppIcons.arrowForward,
                size: 16,
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
        Spacing.verticalSpaceMedium,

        // Security & Notifications
        _buildSectionHeader(localization.securityAndPrivacyLabel, colors),
        _buildSettingsCard(
          colors,
          children: [
            SwitchListTile(
              secondary: Icon(AppIcons.notifications, color: colors.primary),
              title: const Text('تنبيهات الجوال والإشعارات'),
              value: settings.notificationsEnabled,
              onChanged: (val) {
                context.read<SettingsCubit>().updateSettings(
                  AppSettingsEntity(
                    currency: settings.currency,
                    theme: settings.theme,
                    notificationsEnabled: val,
                    isAutoLockEnabled: settings.isAutoLockEnabled,
                  ),
                );
              },
            ),
            const Divider(height: 1),
            SwitchListTile(
              secondary: Icon(AppIcons.security, color: colors.primary),
              title: const Text('قفل أمان تلقائي للمحفظة'),
              value: settings.isAutoLockEnabled,
              onChanged: (val) {
                context.read<SettingsCubit>().updateSettings(
                  AppSettingsEntity(
                    currency: settings.currency,
                    theme: settings.theme,
                    notificationsEnabled: settings.notificationsEnabled,
                    isAutoLockEnabled: val,
                  ),
                );
              },
            ),
          ],
        ),
        Spacing.verticalSpaceMedium,

        // Data & Backup
        _buildSectionHeader(localization.dataAndBackupLabel, colors),
        _buildSettingsCard(
          colors,
          children: [
            ListTile(
              leading: Icon(AppIcons.backup, color: colors.primary),
              title: Text(localization.backupNowLabel),
              subtitle: const Text(
                'إنشاء نسخة احتياطية محلية آمنة لكافة البيانات',
              ),
              trailing: Icon(
                AppIcons.arrowForward,
                size: 16,
                color: colors.onSurfaceVariant,
              ),
              onTap: () => context.read<SettingsCubit>().backupDatabase(),
            ),
            const Divider(height: 1),
            ListTile(
              leading: Icon(AppIcons.restore, color: colors.primary),
              title: Text(localization.restoreDataLabel),
              subtitle: const Text(
                'استعادة قاعدة البيانات من نسخة احتياطية محفوظة',
              ),
              trailing: Icon(
                AppIcons.arrowForward,
                size: 16,
                color: colors.onSurfaceVariant,
              ),
              onTap: () => context.read<SettingsCubit>().restoreDatabase(
                'local_backup.db',
              ),
            ),
          ],
        ),
        Spacing.verticalSpaceLarge,
      ],
    );
  }

  Widget _buildSectionHeader(String title, ColorScheme colors) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 8.0),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: colors.primary,
        ),
      ),
    );
  }

  Widget _buildSettingsCard(
    ColorScheme colors, {
    required List<Widget> children,
  }) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.largeBorderRadius,
        side: BorderSide(color: colors.outlineVariant.withAlpha(76)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );
  }
}
