import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../l10n/app_localizations.dart';
import '../cubit/settings_cubit.dart';

class RestorePickerWidget extends StatefulWidget {
  const RestorePickerWidget({super.key});

  @override
  State<RestorePickerWidget> createState() => _RestorePickerWidgetState();
}

class _RestorePickerWidgetState extends State<RestorePickerWidget> {
  bool _isPicking = false;

  Future<void> _pickAndRestore() async {
    setState(() => _isPicking = true);
    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: const ['zip', 'db', 'sqlite', 'sqlite3'],
      );
      if (file == null || !mounted) {
        return;
      }

      final path = file.path;
      if (path == null) {
        _showError(AppLocalizations.of(context).restoreFileAccessError);
        return;
      }

      final localization = AppLocalizations.of(context);
      final isArchive = path.toLowerCase().endsWith('.zip');
      String? password;
      if (isArchive) {
        final controller = TextEditingController();
        try {
          password = await showDialog<String>(
            context: context,
            builder: (dialogContext) => AlertDialog(
              title: Text(localization.restorePasswordDialogTitle),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(localization.restorePasswordDialogMessage),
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
                  onPressed: () =>
                      Navigator.of(dialogContext).pop(controller.text),
                  child: Text(localization.restoreButton),
                ),
              ],
            ),
          );
        } finally {
          controller.dispose();
        }
        if (password == null || !mounted) return;
        if (password.length < 12) {
          _showError(localization.backupPasswordLengthError);
          return;
        }
      }

      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(localization.restoreConfirmationTitle),
          content: Text(
            isArchive
                ? localization.restoreConfirmationMessage
                : '${localization.restoreConfirmationMessage}\n\n'
                      '${localization.restoreLegacyWarning}',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(localization.cancelButton),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(localization.restoreButton),
            ),
          ],
        ),
      );
      if (confirmed == true && mounted) {
        context.read<SettingsCubit>().restoreDatabase(path, password: password);
      }
    } catch (_) {
      if (mounted) {
        _showError(AppLocalizations.of(context).restorePickerError);
      }
    } finally {
      if (mounted) {
        setState(() => _isPicking = false);
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context);
    return ListTile(
      leading: const Icon(Icons.settings_backup_restore),
      title: Text(localization.restoreDataLabel),
      subtitle: Text(localization.restorePickerSubtitle),
      trailing: _isPicking
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.chevron_right),
      onTap: _isPicking ? null : _pickAndRestore,
    );
  }
}
