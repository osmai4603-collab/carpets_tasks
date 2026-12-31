import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../init_dependencies.dart';
import '../../../../l10n/app_localizations.dart';
import '../data/report_export_service.dart';
import '../domain/report_snapshot.dart';
import 'report_presentation.dart';

class ReportPreviewPage extends StatefulWidget {
  final ReportSnapshot snapshot;

  const ReportPreviewPage({super.key, required this.snapshot});

  @override
  State<ReportPreviewPage> createState() => _ReportPreviewPageState();
}

class _ReportPreviewPageState extends State<ReportPreviewPage> {
  bool _sharing = false;

  Future<void> _createAndShare({required bool pdf}) async {
    if (_sharing) return;
    setState(() => _sharing = true);
    final localization = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    try {
      final exportService = sl<ReportExportService>();
      final File file = pdf
          ? await exportService.createPdf(widget.snapshot, localization, locale)
          : await exportService.createExcel(
              widget.snapshot,
              localization,
              locale,
            );
      final result = await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          subject: reportTitle(widget.snapshot.type, localization),
        ),
      );
      if (!mounted) return;
      if (result.status == ShareResultStatus.unavailable) {
        _showError(localization.reportShareError);
      }
    } on PlatformException catch (error) {
      if (mounted) _showError('${localization.reportShareError} $error');
    } on MissingPluginException catch (error) {
      if (mounted) _showError('${localization.reportShareError} $error');
    } catch (error) {
      if (mounted) _showError(error.toString());
    } finally {
      if (mounted) setState(() => _sharing = false);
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
    final locale = Localizations.localeOf(context).toLanguageTag();
    final sections = presentReport(widget.snapshot, localization);
    return Scaffold(
      appBar: AppBar(
        title: Text(localization.reportPreviewTitle),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            reportTitle(widget.snapshot.type, localization),
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 4),
          Text(widget.snapshot.campaignName),
          Text(
            '${localization.reportGeneratedAt}: '
            '${DateFormat.yMd(locale).add_Hm().format(widget.snapshot.generatedAt)}',
          ),
          const SizedBox(height: 16),
          for (final section in sections) ...[
            Text(section.title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            if (section.rows.isEmpty)
              Text(localization.reportNoData)
            else
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: section.columns
                      .map((column) => DataColumn(label: Text(column.label)))
                      .toList(),
                  rows: section.rows
                      .map(
                        (row) => DataRow(
                          cells: section.columns
                              .map(
                                (column) => DataCell(
                                  Text(
                                    reportCellText(
                                      key: column.key,
                                      value: row[column.key],
                                      row: row,
                                      locale: locale,
                                      localization: localization,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      )
                      .toList(),
                ),
              ),
            const SizedBox(height: 20),
          ],
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                onPressed: _sharing ? null : () => _createAndShare(pdf: true),
                icon: const Icon(Icons.picture_as_pdf_outlined),
                label: Text(localization.reportSharePdf),
              ),
              OutlinedButton.icon(
                onPressed: _sharing ? null : () => _createAndShare(pdf: false),
                icon: const Icon(Icons.table_view_outlined),
                label: Text(localization.reportShareExcel),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
