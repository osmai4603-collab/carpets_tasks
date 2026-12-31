import 'package:flutter/material.dart';

import '../../../../init_dependencies.dart';
import '../../../../l10n/app_localizations.dart';
import '../data/reports_local_data_source.dart';
import '../domain/report_snapshot.dart';
import 'report_presentation.dart';
import 'report_preview_page.dart';

class ReportBuilderPage extends StatefulWidget {
  final ReportType type;

  const ReportBuilderPage({super.key, required this.type});

  @override
  State<ReportBuilderPage> createState() => _ReportBuilderPageState();
}

class _ReportBuilderPageState extends State<ReportBuilderPage> {
  List<ReportOption> _campaigns = const [];
  List<ReportOption> _parties = const [];
  int? _campaignId;
  int? _partyId;
  bool _loading = true;
  bool _generating = false;
  String? _error;

  String? get _partyType => switch (widget.type) {
    ReportType.workerStatement => 'worker',
    ReportType.transporterStatement => 'transporter',
    _ => null,
  };

  @override
  void initState() {
    super.initState();
    _loadOptions();
  }

  Future<void> _loadOptions() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final dataSource = sl<ReportsLocalDataSource>();
      final campaigns = await dataSource.getCampaigns();
      final parties = _partyType == null
          ? const <ReportOption>[]
          : await dataSource.getParties(_partyType!);
      if (!mounted) return;
      setState(() {
        _campaigns = campaigns;
        _parties = parties;
        _campaignId = campaigns.isEmpty ? null : campaigns.first.id;
        _partyId = parties.isEmpty ? null : parties.first.id;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString();
        _loading = false;
      });
    }
  }

  Future<void> _generate() async {
    final campaignId = _campaignId;
    if (campaignId == null ||
        (_partyType != null && _partyId == null) ||
        _generating) {
      return;
    }
    setState(() {
      _generating = true;
      _error = null;
    });
    try {
      final snapshot = await sl<ReportsLocalDataSource>().generate(
        type: widget.type,
        campaignId: campaignId,
        partyId: _partyId,
      );
      if (!mounted) return;
      await Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) => ReportPreviewPage(snapshot: snapshot),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _generating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context);
    final title = reportTitle(widget.type, localization);
    return Scaffold(
      appBar: AppBar(title: Text(title), centerTitle: true),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (_campaigns.isEmpty)
                  Text(localization.reportNoData)
                else
                  DropdownButtonFormField<int>(
                    initialValue:
                        _campaigns.any((campaign) => campaign.id == _campaignId)
                        ? _campaignId
                        : null,
                    decoration: InputDecoration(
                      labelText: localization.reportSelectCampaign,
                    ),
                    items: _campaigns
                        .map(
                          (campaign) => DropdownMenuItem(
                            value: campaign.id,
                            child: Text(campaign.name),
                          ),
                        )
                        .toList(),
                    onChanged: (id) => setState(() => _campaignId = id),
                  ),
                if (_partyType != null) ...[
                  const SizedBox(height: 16),
                  if (_parties.isEmpty)
                    Text(localization.reportNoData)
                  else
                    DropdownButtonFormField<int>(
                      initialValue:
                          _parties.any((party) => party.id == _partyId)
                          ? _partyId
                          : null,
                      decoration: InputDecoration(
                        labelText: localization.reportSelectParty,
                      ),
                      items: _parties
                          .map(
                            (party) => DropdownMenuItem(
                              value: party.id,
                              child: Text(party.name),
                            ),
                          )
                          .toList(),
                      onChanged: (id) => setState(() => _partyId = id),
                    ),
                ],
                if (_error != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    _error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed:
                      _campaignId == null ||
                          (_partyType != null && _partyId == null) ||
                          _generating
                      ? null
                      : _generate,
                  icon: _generating
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.description_outlined),
                  label: Text(localization.reportGenerateButton),
                ),
              ],
            ),
    );
  }
}
