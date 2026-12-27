import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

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
        _showError('تعذر الوصول إلى الملف المحدد');
        return;
      }

      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('تأكيد استعادة البيانات'),
          content: const Text(
            'سيتم استبدال قاعدة البيانات الحالية. '
            'ستُنشأ نسخة أمان تلقائية قبل الاستبدال. هل تريد المتابعة؟',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('استعادة'),
            ),
          ],
        ),
      );
      if (confirmed == true && mounted) {
        context.read<SettingsCubit>().restoreDatabase(path);
      }
    } catch (_) {
      if (mounted) {
        _showError('تعذر اختيار ملف النسخة الاحتياطية');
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
    return ListTile(
      leading: const Icon(Icons.settings_backup_restore),
      title: const Text('استعادة البيانات'),
      subtitle: const Text('اختر ملف نسخة احتياطية صالحًا'),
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
