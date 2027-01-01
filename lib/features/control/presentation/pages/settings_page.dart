import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/currency/currency_info.dart';
import '../../../../features/auth/presentation/pages/change_password_page.dart';
import '../../../../init_dependencies.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/app_settings_entity.dart';
import '../cubit/settings_cubit.dart';
import '../widgets/restore_picker_widget.dart';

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

  Future<void> _requestBackup(
    BuildContext context,
    AppLocalizations localization,
  ) async {
    final controller = TextEditingController();
    try {
      final password = await showDialog<String>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(localization.backupPasswordDialogTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(localization.backupPasswordDialogMessage),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                autofocus: true,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: localization.backupPasswordHint,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(localization.cancelButton),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(controller.text),
              child: Text(localization.backupButtonLabel),
            ),
          ],
        ),
      );
      if (password == null || !context.mounted) return;
      if (password.length < 12) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(localization.backupPasswordLengthError)),
        );
        return;
      }
      await context.read<SettingsCubit>().backupDatabase(password: password);
    } finally {
      controller.dispose();
    }
  }

  Future<void> _shareBackup(BuildContext context, String filePath) async {
    try {
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(filePath)],
          subject: AppLocalizations.of(context).backupShareSubject,
          text: AppLocalizations.of(context).backupShareText,
        ),
      );
    } on PlatformException {
      if (context.mounted) {
        _showShareError(context);
      }
    } on MissingPluginException {
      if (context.mounted) {
        _showShareError(context);
      }
    }
  }

  void _showShareError(BuildContext context) {
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).backupShareError)),
    );
  }

  Widget _buildBackupSuccessView(
    BuildContext context,
    BackupSuccess state,
    AppLocalizations localization,
    ColorScheme colors,
  ) {
    final fileName = state.filePath.split('/').last;
    return Center(
      child: Padding(
        padding: Spacing.mediumPadding,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(AppIcons.backup, size: 64, color: colors.primary),
            Spacing.verticalSpaceMedium,
            Text(
              localization.backupSuccess,
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            Spacing.verticalSpaceSmall,
            Text(
              fileName,
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
            Spacing.verticalSpaceMedium,
            FilledButton.icon(
              onPressed: () => _shareBackup(context, state.filePath),
              icon: const Icon(Icons.share),
              label: Text(localization.backupShareLabel),
            ),
            TextButton(
              onPressed: () => context.read<SettingsCubit>().loadSettings(),
              child: Text(localization.backLabel),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(localization.generalSettingsTitle),
        centerTitle: true,
      ),
      body: BlocConsumer<SettingsCubit, SettingsState>(
        listener: (context, state) {
          if (state is SettingsLoaded) {
            AppSettingsScope.of(context).apply(state.settings);
          }
          if (state is SettingsError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: colors.error,
              ),
            );
          } else if (state is BackupSuccess) {
            _shareBackup(context, state.filePath);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(localization.backupSuccess),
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
          } else if (state is BackupInProgress || state is RestoreInProgress) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  Spacing.verticalSpaceMedium,
                  Text(localization.processingPleaseWait),
                ],
              ),
            );
          }
          if (state is BackupSuccess) {
            return _buildBackupSuccessView(
              context,
              state,
              localization,
              colors,
            );
          }

          // Fallback for success states to reload
          return Center(
            child: ElevatedButton(
              onPressed: () => context.read<SettingsCubit>().loadSettings(),
              child: Text(localization.reloadSettingsButton),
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
              title: Text(localization.profileAdminTitle),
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
              title: Text(localization.theme),
              subtitle: Text(
                settings.theme == 'dark'
                    ? localization.themeModeDark
                    : settings.theme == 'system'
                    ? localization.themeModeSystem
                    : localization.themeModeLight,
              ),
              trailing: DropdownButton<String>(
                value: settings.theme,
                underline: const SizedBox(),
                items: [
                  DropdownMenuItem(
                    value: 'light',
                    child: Text(localization.themeModeLight),
                  ),
                  DropdownMenuItem(
                    value: 'dark',
                    child: Text(localization.themeModeDark),
                  ),
                  DropdownMenuItem(
                    value: 'system',
                    child: Text(localization.themeModeSystem),
                  ),
                ],
                onChanged: (val) {
                  if (val != null) {
                    context.read<SettingsCubit>().updateSettings(
                      AppSettingsEntity(
                        currency: settings.currency,
                        theme: val,
                        locale: settings.locale,
                        notificationsEnabled: settings.notificationsEnabled,
                        isAutoLockEnabled: settings.isAutoLockEnabled,
                        autoLockDurationMinutes:
                            settings.autoLockDurationMinutes,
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
              subtitle: Text(
                settings.locale == 'en'
                    ? localization.englishLanguageLabel
                    : localization.arabicLanguageLabel,
              ),
              trailing: DropdownButton<String>(
                value: settings.locale,
                underline: const SizedBox(),
                items: [
                  DropdownMenuItem(
                    value: 'ar',
                    child: Text(localization.arabicLanguageLabel),
                  ),
                  DropdownMenuItem(
                    value: 'en',
                    child: Text(localization.englishLanguageLabel),
                  ),
                ],
                onChanged: (val) {
                  if (val != null) {
                    context.read<SettingsCubit>().updateSettings(
                      AppSettingsEntity(
                        currency: settings.currency,
                        theme: settings.theme,
                        locale: val,
                        notificationsEnabled: settings.notificationsEnabled,
                        isAutoLockEnabled: settings.isAutoLockEnabled,
                        autoLockDurationMinutes:
                            settings.autoLockDurationMinutes,
                      ),
                    );
                  }
                },
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: Icon(AppIcons.currency, color: colors.primary),
              title: Text(localization.defaultCurrencyLabel),
              subtitle: Text(localization.defaultCurrencyLabel),
              trailing: DropdownButton<String>(
                value:
                    supportedCurrencies.any(
                      (currency) => currency.code == settings.currency,
                    )
                    ? settings.currency
                    : 'YER',
                underline: const SizedBox(),
                items: supportedCurrencies
                    .map(
                      (currency) => DropdownMenuItem(
                        value: currency.code,
                        child: Text(
                          '${currency.code} - ${currency.nameFor(settings.locale)}',
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (code) {
                  if (code == null) return;
                  context.read<SettingsCubit>().updateSettings(
                    AppSettingsEntity(
                      currency: code,
                      theme: settings.theme,
                      locale: settings.locale,
                      notificationsEnabled: settings.notificationsEnabled,
                      isAutoLockEnabled: settings.isAutoLockEnabled,
                      autoLockDurationMinutes: settings.autoLockDurationMinutes,
                    ),
                  );
                },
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
              secondary: Icon(
                Icons.notifications_active,
                color: colors.primary,
              ),
              title: Text(localization.localNotificationsEnabledTitle),
              subtitle: Text(localization.localNotificationsEnabledDescription),
              value: settings.notificationsEnabled,
              onChanged: (enabled) {
                context.read<SettingsCubit>().updateSettings(
                  AppSettingsEntity(
                    currency: settings.currency,
                    theme: settings.theme,
                    locale: settings.locale,
                    notificationsEnabled: enabled,
                    isAutoLockEnabled: settings.isAutoLockEnabled,
                    autoLockDurationMinutes: settings.autoLockDurationMinutes,
                  ),
                );
              },
            ),
            const Divider(height: 1),
            SwitchListTile(
              secondary: Icon(AppIcons.security, color: colors.primary),
              title: Text(localization.autoLockWalletTitle),
              value: settings.isAutoLockEnabled,
              onChanged: (val) {
                context.read<SettingsCubit>().updateSettings(
                  AppSettingsEntity(
                    currency: settings.currency,
                    theme: settings.theme,
                    locale: settings.locale,
                    notificationsEnabled: settings.notificationsEnabled,
                    isAutoLockEnabled: val,
                    autoLockDurationMinutes: settings.autoLockDurationMinutes,
                  ),
                );
              },
            ),
            const Divider(height: 1),
            ListTile(
              leading: Icon(AppIcons.security, color: colors.primary),
              title: Text(localization.autoLockDuration),
              trailing: DropdownButton<int>(
                value: settings.autoLockDurationMinutes,
                underline: const SizedBox(),
                items: [
                  DropdownMenuItem(
                    value: 5,
                    child: Text(localization.autoLock5Min),
                  ),
                  DropdownMenuItem(
                    value: 15,
                    child: Text(localization.autoLock15Min),
                  ),
                ],
                onChanged: settings.isAutoLockEnabled
                    ? (value) {
                        if (value != null) {
                          context.read<SettingsCubit>().updateSettings(
                            AppSettingsEntity(
                              currency: settings.currency,
                              theme: settings.theme,
                              locale: settings.locale,
                              notificationsEnabled:
                                  settings.notificationsEnabled,
                              isAutoLockEnabled: settings.isAutoLockEnabled,
                              autoLockDurationMinutes: value,
                            ),
                          );
                        }
                      }
                    : null,
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: Icon(AppIcons.security, color: colors.primary),
              title: Text(localization.changePassword),
              trailing: Icon(
                AppIcons.arrowForward,
                size: 16,
                color: colors.onSurfaceVariant,
              ),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const ChangePasswordPage(),
                ),
              ),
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
              subtitle: Text(localization.backupLocalSubtitle),
              trailing: Icon(
                AppIcons.arrowForward,
                size: 16,
                color: colors.onSurfaceVariant,
              ),
              onTap: () => _requestBackup(context, localization),
            ),
            const Divider(height: 1),
            const RestorePickerWidget(),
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
