import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../domain/report_snapshot.dart';
import 'report_builder_page.dart';
import 'report_presentation.dart';

class ReportsPage extends StatelessWidget {
  const ReportsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context);
    final types = ReportType.values;
    return Scaffold(
      appBar: AppBar(title: Text(localization.reportsTitle), centerTitle: true),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: types.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final type = types[index];
          return Card(
            child: ListTile(
              leading: Icon(_iconFor(type)),
              title: Text(reportTitle(type, localization)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ReportBuilderPage(type: type),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  IconData _iconFor(ReportType type) => switch (type) {
    ReportType.campaign => Icons.campaign_outlined,
    ReportType.costs => Icons.calculate_outlined,
    ReportType.workerStatement => Icons.person_outline,
    ReportType.transporterStatement => Icons.local_shipping_outlined,
    ReportType.mosqueStatus => Icons.account_balance_outlined,
  };
}
