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
        allowedExtensions: const ['db', 'sqlite', 'sqlite3'],
      );
      if (file == null || !mounted) {
        return;
      }

      final path = file.path;
      if (path == null) {
        _showError(AppLocalizations.of(context).restoreFileAccessError);
        return;
      }

      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(AppLocalizations.of(context).restoreConfirmationTitle),
          content: Text(
            AppLocalizations.of(context).restoreConfirmationMessage,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(AppLocalizations.of(context).cancelButton),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(AppLocalizations.of(context).restoreButton),
            ),
          ],
        ),
      );
      if (confirmed == true && mounted) {
        context.read<SettingsCubit>().restoreDatabase(path);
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
