import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/currency/currency_info.dart';
import '../../../../core/widgets/app_form_page.dart'
    show AppFormPage, AppFormSection, AppNumericFormField;
import '../../../../core/widgets/currency_selector.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/cost_estimate_breakdown.dart';
import '../../domain/entities/cost_estimate_entity.dart';
import '../cubit/cost_estimate_cubit.dart';
import '../cubit/cost_estimate_state.dart';

class CostEstimateRouteArgs {
  final int missionId;
  final String missionTitle;

  const CostEstimateRouteArgs({
    required this.missionId,
    required this.missionTitle,
  });
}

class CostEstimatePage extends StatefulWidget {
  final int missionId;
  final String missionTitle;

  const CostEstimatePage({
    super.key,
    required this.missionId,
    required this.missionTitle,
  });

  @override
  State<CostEstimatePage> createState() => _CostEstimatePageState();
}

class _CostEstimatePageState extends State<CostEstimatePage> {
  final _formKey = GlobalKey<FormState>();
  late final Map<String, TextEditingController> _controllers = {
    'carpet': TextEditingController(),
    'insulation': TextEditingController(),
    'glue': TextEditingController(),
    'installation': TextEditingController(),
    'transport': TextEditingController(),
    'workerTransport': TextEditingController(),
  };
  bool _fieldsLoaded = false;
  String _currencyCode = 'YER';

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _populateFields(CostEstimateEntity? estimate) {
    if (_fieldsLoaded) return;
    _fieldsLoaded = true;
    _currencyCode = estimate?.currencyCode ?? 'YER';
    _controllers['carpet']!.text =
        estimate?.carpetPricePerMeter.toString() ?? '0';
    _controllers['insulation']!.text =
        estimate?.insulationPricePerMeter.toString() ?? '0';
    _controllers['glue']!.text = estimate?.gluePricePerUnit.toString() ?? '0';
    _controllers['installation']!.text =
        estimate?.installationPricePerMeter.toString() ?? '0';
    _controllers['transport']!.text = estimate?.transportCost.toString() ?? '0';
    _controllers['workerTransport']!.text =
        estimate?.workerTransportCost.toString() ?? '0';
  }

  double _price(String key) => double.tryParse(_controllers[key]!.text) ?? 0;

  String _formatMoney(double amount) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    return currencyInfoFor(_currencyCode).formatAmount(amount, locale);
  }

  String _formatQuantity(num quantity) {
    if (quantity == quantity.roundToDouble()) {
      return quantity.toInt().toString();
    }
    return quantity.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
  }

  CostEstimateEntity _buildEstimate(CostEstimateEntity? current) {
    final now = DateTime.now().toIso8601String();
    return CostEstimateEntity(
      id: current?.id ?? 0,
      missionId: widget.missionId,
      carpetPricePerMeter: _price('carpet'),
      insulationPricePerMeter: _price('insulation'),
      gluePricePerUnit: _price('glue'),
      installationPricePerMeter: _price('installation'),
      transportCost: _price('transport'),
      workerTransportCost: _price('workerTransport'),
      currencyCode: _currencyCode,
      notes: current?.notes,
      createdAt: current?.createdAt ?? now,
      updatedAt: now,
      isDeleted: false,
    );
  }

  Future<void> _save(CostEstimateLoaded state) async {
    if (!_formKey.currentState!.validate()) return;
    final cubit = context.read<CostEstimateCubit>();
    final estimate = _buildEstimate(state.costEstimate);
    if (state.costEstimate == null) {
      await cubit.addCostEstimate(estimate);
    } else {
      await cubit.updateCostEstimate(estimate);
    }
  }

  Widget _buildPriceField({
    required AppLocalizations localization,
    required String key,
    required String label,
    required String unit,
  }) {
    return AppNumericFormField(
      fieldKey: ValueKey('cost-estimate-price-$key'),
      controller: _controllers[key]!,
      label: label,
      suffixText: '$_currencyCode / $unit',
      validator: (value) {
        final price = double.tryParse(value?.trim() ?? '');
        if (price == null || !price.isFinite || price < 0) {
          return localization.invalidNonNegativeNumber;
        }
        return null;
      },
      onChanged: (_) => setState(() {}),
    );
  }

  Widget _buildBreakdownRow({
    required String label,
    required String quantity,
    required String unitPrice,
    required String unitPriceUnit,
    required String amount,
    required String currency,
    required ColorScheme colors,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Spacing.small),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  '$quantity × $unitPrice $currency / $unitPriceUnit',
                  style: TextStyle(color: colors.onSurfaceVariant),
                ),
              ],
            ),
          ),
          const SizedBox(width: Spacing.small),
          Text(
            '$amount $currency',
            textAlign: TextAlign.end,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildEstimateContent(
    AppLocalizations localization,
    CostEstimateLoaded state,
  ) {
    final estimate = state.costEstimate;
    final quantities = state.quantities;
    _populateFields(estimate);
    final calculationInput = _buildEstimate(estimate);
    final breakdown = CostEstimateBreakdown.calculate(
      estimate: calculationInput,
      quantities: quantities,
    );
    final colors = Theme.of(context).colorScheme;
    const spacing = SizedBox(height: Spacing.medium);
    final squareMeter = localization.costEstimateSquareMeterUnit;
    final glueUnit = localization.costEstimateGlueUnit;
    final currency = _currencyCode;

    return AppFormPage(
      title: '${localization.costEstimationTitle}: ${widget.missionTitle}',
      formKey: _formKey,
      saveLabel: localization.saveButton,
      cancelLabel: localization.cancelButton,
      onSave: () => _save(state),
      children: [
        AppFormSection(
          title: localization.costEstimationTitle,
          description: localization.costEstimateQuantitySource,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CurrencySelector(
                value: _currencyCode,
                onChanged: (code) => setState(() => _currencyCode = code),
              ),
            ],
          ),
        ),
        AppFormSection(
          title: localization.materialCostsSection,
          child: Column(
            children: [
              _buildPriceField(
                localization: localization,
                key: 'carpet',
                label: localization.carpetPricePerMeter,
                unit: squareMeter,
              ),
              spacing,
              _buildPriceField(
                localization: localization,
                key: 'insulation',
                label: localization.insulationPricePerMeter,
                unit: squareMeter,
              ),
              spacing,
              _buildPriceField(
                localization: localization,
                key: 'glue',
                label: localization.gluePricePerUnit,
                unit: glueUnit,
              ),
            ],
          ),
        ),
        AppFormSection(
          title: localization.laborAndTransportSection,
          child: Column(
            children: [
              _buildPriceField(
                localization: localization,
                key: 'installation',
                label: localization.installationPricePerMeter,
                unit: squareMeter,
              ),
              spacing,
              _buildPriceField(
                localization: localization,
                key: 'transport',
                label: localization.transportCost,
                unit: localization.costEstimateFixedUnit,
              ),
              spacing,
              _buildPriceField(
                localization: localization,
                key: 'workerTransport',
                label: localization.workerTransportCost,
                unit: localization.costEstimateFixedUnit,
              ),
            ],
          ),
        ),
        AppFormSection(
          title: localization.costSummaryTitle,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(Spacing.medium),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildBreakdownRow(
                    label: localization.materialCarpet,
                    quantity:
                        '${_formatQuantity(quantities.carpetArea)} $squareMeter',
                    unitPrice: _formatMoney(_price('carpet')),
                    unitPriceUnit: squareMeter,
                    amount: _formatMoney(breakdown.carpetCost),
                    currency: currency,
                    colors: colors,
                  ),
                  _buildBreakdownRow(
                    label: localization.materialInsulation,
                    quantity:
                        '${_formatQuantity(quantities.insulationArea)} $squareMeter',
                    unitPrice: _formatMoney(_price('insulation')),
                    unitPriceUnit: squareMeter,
                    amount: _formatMoney(breakdown.insulationCost),
                    currency: currency,
                    colors: colors,
                  ),
                  _buildBreakdownRow(
                    label: localization.materialGlue,
                    quantity: '${quantities.glueCount} $glueUnit',
                    unitPrice: _formatMoney(_price('glue')),
                    unitPriceUnit: glueUnit,
                    amount: _formatMoney(breakdown.glueCost),
                    currency: currency,
                    colors: colors,
                  ),
                  _buildBreakdownRow(
                    label: localization.installationPricePerMeter,
                    quantity:
                        '${_formatQuantity(quantities.carpetArea)} $squareMeter',
                    unitPrice: _formatMoney(_price('installation')),
                    unitPriceUnit: squareMeter,
                    amount: _formatMoney(breakdown.installationCost),
                    currency: currency,
                    colors: colors,
                  ),
                  _buildBreakdownRow(
                    label: localization.transportCost,
                    quantity: '1 ${localization.costEstimateFixedUnit}',
                    unitPrice: _formatMoney(_price('transport')),
                    unitPriceUnit: localization.costEstimateFixedUnit,
                    amount: _formatMoney(breakdown.transportCost),
                    currency: currency,
                    colors: colors,
                  ),
                  _buildBreakdownRow(
                    label: localization.workerTransportCost,
                    quantity: '1 ${localization.costEstimateFixedUnit}',
                    unitPrice: _formatMoney(_price('workerTransport')),
                    unitPriceUnit: localization.costEstimateFixedUnit,
                    amount: _formatMoney(breakdown.workerTransportCost),
                    currency: currency,
                    colors: colors,
                  ),
                  const Divider(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        localization.estimatedTotal,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        '${_formatMoney(breakdown.total)} $currency',
                        key: const ValueKey('cost-estimate-total'),
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${localization.costEstimationTitle}: ${widget.missionTitle}',
        ),
      ),
      body: BlocConsumer<CostEstimateCubit, CostEstimateState>(
        listener: (context, state) {
          if (state is CostEstimateActionSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(localization.costEstimateSaved)),
            );
          }
        },
        builder: (context, state) {
          if (state is CostEstimateLoaded) {
            return _buildEstimateContent(localization, state);
          }
          if (state is CostEstimateError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(state.message, textAlign: TextAlign.center),
                  const SizedBox(height: Spacing.medium),
                  FilledButton(
                    onPressed: () => context
                        .read<CostEstimateCubit>()
                        .fetchCostEstimate(widget.missionId),
                    child: Text(localization.retryLabel),
                  ),
                ],
              ),
            );
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }
}
