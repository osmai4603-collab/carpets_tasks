import 'dart:io';

import 'package:excel_plus/excel_plus.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../l10n/app_localizations.dart';
import '../domain/report_snapshot.dart';
import '../presentation/report_presentation.dart';

class ReportExportService {
  Future<File> createPdf(
    ReportSnapshot snapshot,
    AppLocalizations localization,
    String locale,
  ) async {
    final fontData = await rootBundle.load(
      'assets/fonts/NotoSansArabic-Regular.ttf',
    );
    final font = pw.Font.ttf(fontData);
    final fallbackFontData = await rootBundle.load(
      'assets/fonts/DejaVuSans.ttf',
    );
    final fallbackFont = pw.Font.ttf(fallbackFontData);
    final direction = locale.startsWith('ar')
        ? pw.TextDirection.rtl
        : pw.TextDirection.ltr;
    final document = pw.Document(
      theme: pw.ThemeData.withFont(
        base: font,
        bold: font,
        italic: font,
        boldItalic: font,
        fontFallback: [fallbackFont],
      ),
    );
    final sections = presentReport(snapshot, localization);
    document.addPage(
      pw.MultiPage(
        pageTheme: pw.PageTheme(
          pageFormat: PdfPageFormat.a4.landscape,
          textDirection: direction,
          theme: pw.ThemeData.withFont(
            base: font,
            bold: font,
            fontFallback: [fallbackFont],
          ),
        ),
        build: (context) => [
          pw.Text(
            reportTitle(snapshot.type, localization),
            style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
            textDirection: direction,
          ),
          pw.SizedBox(height: 6),
          pw.Text(
            snapshot.campaignName,
            textDirection: _pdfTextDirection(snapshot.campaignName, direction),
          ),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.start,
            children: [
              pw.Text(
                '${localization.reportGeneratedAt}:',
                textDirection: direction,
              ),
              pw.SizedBox(width: 4),
              pw.Text(
                DateFormat.yMd(locale).add_Hm().format(snapshot.generatedAt),
                textDirection: pw.TextDirection.ltr,
              ),
            ],
          ),
          pw.SizedBox(height: 18),
          for (final section in sections) ...[
            pw.Text(
              section.title,
              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
              textDirection: direction,
            ),
            pw.SizedBox(height: 6),
            if (section.rows.isEmpty)
              pw.Text(localization.reportNoData, textDirection: direction)
            else
              pw.TableHelper.fromTextArray(
                headers: section.columns
                    .map(
                      (column) => pw.Text(
                        column.label,
                        style: pw.TextStyle(
                          fontSize: 8,
                          fontWeight: pw.FontWeight.bold,
                        ),
                        textDirection: _pdfTextDirection(
                          column.label,
                          direction,
                        ),
                      ),
                    )
                    .toList(),
                data: section.rows
                    .map(
                      (row) => section.columns
                          .map(
                            (column) => reportCellText(
                              key: column.key,
                              value: row[column.key],
                              row: row,
                              locale: locale,
                              localization: localization,
                            ),
                          )
                          .toList(),
                    )
                    .toList(),
                cellBuilder: (index, value, rowNumber) {
                  final cellText = value.toString();
                  return pw.Text(
                    cellText,
                    style: const pw.TextStyle(fontSize: 7),
                    textDirection: _pdfTextDirection(cellText, direction),
                  );
                },
                tableDirection: direction,
                headerDirection: direction,
                cellAlignment: direction == pw.TextDirection.rtl
                    ? pw.Alignment.centerRight
                    : pw.Alignment.centerLeft,
                headerAlignment: pw.Alignment.center,
                headerStyle: pw.TextStyle(
                  fontSize: 8,
                  fontWeight: pw.FontWeight.bold,
                ),
                cellStyle: const pw.TextStyle(fontSize: 7),
              ),
            pw.SizedBox(height: 14),
          ],
        ],
      ),
    );
    return _writeFile(snapshot, 'pdf', await document.save());
  }

  Future<File> createExcel(
    ReportSnapshot snapshot,
    AppLocalizations localization,
    String locale,
  ) async {
    final excel = Excel.createExcel();
    final sheetName = excel.getDefaultSheet();
    if (sheetName == null) {
      throw StateError('Excel workbook did not create a default worksheet.');
    }
    excel[sheetName].isRTL = locale.startsWith('ar');
    excel.appendRow(sheetName, [
      TextCellValue(reportTitle(snapshot.type, localization)),
    ]);
    excel.appendRow(sheetName, [TextCellValue(snapshot.campaignName)]);
    excel.appendRow(sheetName, [
      TextCellValue(localization.reportGeneratedAt),
      TextCellValue(
        DateFormat.yMd(locale).add_Hm().format(snapshot.generatedAt),
      ),
    ]);
    excel.appendRow(sheetName, <CellValue?>[]);
    for (final section in presentReport(snapshot, localization)) {
      excel.appendRow(sheetName, [TextCellValue(section.title)]);
      excel.appendRow(
        sheetName,
        section.columns.map((column) => TextCellValue(column.label)).toList(),
      );
      if (section.rows.isEmpty) {
        excel.appendRow(sheetName, [TextCellValue(localization.reportNoData)]);
      } else {
        for (final row in section.rows) {
          excel.appendRow(
            sheetName,
            section.columns
                .map(
                  (column) => _excelCell(
                    column.key,
                    row[column.key],
                    row,
                    localization,
                    locale,
                  ),
                )
                .toList(),
          );
        }
      }
      excel.appendRow(sheetName, <CellValue?>[]);
    }
    final bytes = excel.encode();
    if (bytes == null) {
      throw StateError('Excel workbook could not be encoded.');
    }
    return _writeFile(snapshot, 'xlsx', bytes);
  }

  CellValue? _excelCell(
    String key,
    Object? value,
    Map<String, Object?> row,
    AppLocalizations localization,
    String locale,
  ) {
    if (value is int) return IntCellValue(value);
    if (value is double) return DoubleCellValue(value);
    return TextCellValue(
      reportCellText(
        key: key,
        value: value,
        row: row,
        locale: locale,
        localization: localization,
      ),
    );
  }

  Future<File> _writeFile(
    ReportSnapshot snapshot,
    String extension,
    List<int> bytes,
  ) async {
    final directory = await getTemporaryDirectory();
    final reportDirectory = Directory(path.join(directory.path, 'reports'));
    await reportDirectory.create(recursive: true);
    final timestamp = snapshot.generatedAt.microsecondsSinceEpoch;
    final file = File(
      path.join(
        reportDirectory.path,
        'report_${snapshot.type.name}_$timestamp.$extension',
      ),
    );
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }
}

pw.TextDirection _pdfTextDirection(
  String text,
  pw.TextDirection fallbackDirection,
) {
  final hasArabic = RegExp(
    r'[\u0600-\u06FF\u0750-\u077F\u08A0-\u08FF]',
  ).hasMatch(text);
  if (hasArabic) return pw.TextDirection.rtl;

  final hasLatinOrNumber = RegExp(
    r'[A-Za-z0-9\u0660-\u0669\u06F0-\u06F9]',
  ).hasMatch(text);
  if (hasLatinOrNumber) return pw.TextDirection.ltr;

  return fallbackDirection;
}
