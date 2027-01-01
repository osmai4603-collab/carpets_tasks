import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' as intl;

import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/currency/currency_info.dart';
import '../../../../core/enums/purchase_material_type.dart';
import '../../../../core/theme/app_text_theme.dart';
import '../../../../core/widgets/app_form_page.dart';
import '../../../../core/widgets/currency_selector.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/purchase_entity.dart';
import '../cubit/purchases_cubit.dart';

class PurchaseFormRouteArgs {
  final int missionId;
  final String campaignName;
  final PurchaseEntity? purchase;

  const PurchaseFormRouteArgs({
    required this.missionId,
    required this.campaignName,
    this.purchase,
  });
}

class PurchaseFormPage extends StatefulWidget {
  final int missionId;
  final PurchaseEntity? purchase;

  const PurchaseFormPage({super.key, required this.missionId, this.purchase});

  @override
  State<PurchaseFormPage> createState() => _PurchaseFormPageState();
}

class _PurchaseFormPageState extends State<PurchaseFormPage> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _quantityController;
  late TextEditingController _unitPriceController;
  late TextEditingController _supplierNameController;
  late TextEditingController _notesController;

  DateTime _purchaseDate = DateTime.now();
  PurchaseMaterialType _selectedMaterialType = PurchaseMaterialType.carpet;
  double _totalPrice = 0.0;
  String _currencyCode = 'YER';
  bool _saving = false;
  final _dateFormat = intl.DateFormat('yyyy-MM-dd', 'en');

  @override
  void initState() {
    super.initState();

    final purchase = widget.purchase;
    if (purchase != null) {
      _selectedMaterialType = purchase.materialType;
      _currencyCode = purchase.currencyCode;
      _quantityController = TextEditingController(
        text: purchase.quantity.toString(),
      );
      _unitPriceController = TextEditingController(
        text: purchase.unitPrice.toString(),
      );
      _supplierNameController = TextEditingController(
        text: purchase.supplierName ?? '',
      );
      _notesController = TextEditingController(text: purchase.notes ?? '');
      _purchaseDate = purchase.purchaseDate;
      _totalPrice = purchase.quantity * purchase.unitPrice;
    } else {
      _selectedMaterialType = PurchaseMaterialType.carpet;
      _quantityController = TextEditingController();
      _unitPriceController = TextEditingController();
      _supplierNameController = TextEditingController();
      _notesController = TextEditingController();
    }

    _quantityController.addListener(_calculateTotal);
    _unitPriceController.addListener(_calculateTotal);
  }

  @override
  void dispose() {
    _quantityController.removeListener(_calculateTotal);
    _unitPriceController.removeListener(_calculateTotal);

    _quantityController.dispose();
    _unitPriceController.dispose();
    _supplierNameController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _calculateTotal() {
    final qty = double.tryParse(_quantityController.text) ?? 0.0;
    final price = double.tryParse(_unitPriceController.text) ?? 0.0;
    setState(() {
      _totalPrice = qty * price;
    });
  }

  Future<void> _savePurchase() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final materialType = _selectedMaterialType;

      final qty = double.parse(_quantityController.text);
      final price = double.parse(_unitPriceController.text);
      final totalPrice = qty * price;

      final newPurchase = PurchaseEntity(
        id: widget.purchase?.id,
        missionId: widget.missionId,
        materialType: materialType,
        quantity: qty,
        unitPrice: price,
        totalPrice: totalPrice,
        currencyCode: _currencyCode,
        supplierName: _supplierNameController.text.trim(),
        notes: _notesController.text.trim(),
        purchaseDate: _purchaseDate,
      );

      if (widget.purchase == null) {
        await context.read<PurchasesCubit>().addPurchase(newPurchase);
      } else {
        await context.read<PurchasesCubit>().updatePurchase(newPurchase);
      }

      if (!mounted) return;
      final saveState = context.read<PurchasesCubit>().state;
      if (saveState is PurchasesError) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(saveState.message)));
        return;
      }
      Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) rethrow;
      setState(() => _saving = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  Future<void> _selectDate(BuildContext context, ColorScheme colors) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _purchaseDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: colors.copyWith(
              primary: colors.primary,
              onPrimary: colors.onPrimary,
              surface: colors.surface,
              onSurface: colors.onSurface,
            ),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
    if (picked != null && picked != _purchaseDate) {
      setState(() {
        _purchaseDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final isEditing = widget.purchase != null;
    return AppFormPage(
      title: isEditing ? localization.editButton : localization.addPurchase,
      formKey: _formKey,
      isSaving: _saving,
      saveLabel: localization.saveButton,
      cancelLabel: localization.cancelButton,
      onSave: _savePurchase,
      children: [
        AppFormSection(
          title: localization.purchaseDetailsSection,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildMaterialTypeSelector(localization, colors),
              const SizedBox(height: 16),
              CurrencySelector(
                value: _currencyCode,
                onChanged: (code) => setState(() => _currencyCode = code),
              ),
              const SizedBox(height: 16),
              AppNumericFormField(
                controller: _quantityController,
                label: localization.quantityLabel,
                validator: (value) {
                  final quantity = double.tryParse(value?.trim() ?? '');
                  return quantity == null || !quantity.isFinite || quantity <= 0
                      ? localization.invalidNumberMessage
                      : null;
                },
              ),
              const SizedBox(height: 16),
              AppNumericFormField(
                controller: _unitPriceController,
                label: localization.priceLabel,
                validator: (value) {
                  final price = double.tryParse(value?.trim() ?? '');
                  return price == null || !price.isFinite || price < 0
                      ? localization.invalidNumberMessage
                      : null;
                },
              ),
              const SizedBox(height: 16),
              _buildTotalAmountBox(localization, colors),
            ],
          ),
        ),
        AppFormSection(
          title: localization.purchaseSupplierSection,
          child: Column(
            children: [
              _buildTextField(
                controller: _supplierNameController,
                label: localization.supplierNameOptionalLabel,
                icon: AppIcons.user,
                colors: colors,
              ),
              const SizedBox(height: 16),
              _buildDateField(localization, colors),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _notesController,
                label: localization.notesLabel,
                icon: AppIcons.assignment,
                maxLines: 3,
                colors: colors,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMaterialTypeSelector(
    AppLocalizations localization,
    ColorScheme colors,
  ) {
    return Wrap(
      spacing: Spacing.small,
      runSpacing: Spacing.small,
      children: PurchaseMaterialType.values.map((type) {
        final isSelected = _selectedMaterialType == type;
        return ChoiceChip(
          label: Text(type.displayName(localization)),
          selected: isSelected,
          onSelected: (selected) {
            if (selected) {
              setState(() {
                _selectedMaterialType = type;
              });
            }
          },
          selectedColor: colors.primaryContainer,
          labelStyle: TextStyle(
            color: isSelected
                ? colors.onPrimaryContainer
                : colors.onSurfaceVariant,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
          backgroundColor: colors.surfaceContainerHighest.withValues(
            alpha: 0.5,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.mediumBorderRadius,
            side: BorderSide(
              color: isSelected
                  ? colors.primary
                  : colors.surface.withValues(alpha: 0),
              width: 1.5,
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTotalAmountBox(
    AppLocalizations localization,
    ColorScheme colors,
  ) {
    return Container(
      padding: Spacing.largePadding,
      decoration: BoxDecoration(
        color: colors.primaryContainer.withValues(alpha: 0.3),
        borderRadius: AppRadius.mediumBorderRadius,
        border: Border.all(color: colors.primaryContainer),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            localization.totalLabel,
            style: AppTextTheme.titleMedium.copyWith(
              color: colors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            key: const ValueKey('purchase-total-amount'),
            currencyInfoFor(_currencyCode).formatAmount(
              _totalPrice,
              Localizations.localeOf(context).toLanguageTag(),
            ),
            style: AppTextTheme.headlineSmall.copyWith(
              color: colors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateField(AppLocalizations localization, ColorScheme colors) {
    return InkWell(
      onTap: () => _selectDate(context, colors),
      borderRadius: AppRadius.mediumBorderRadius,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: localization.purchaseDateLabel,
          prefixIcon: Icon(AppIcons.calendar, color: colors.primary),
          border: OutlineInputBorder(
            borderRadius: AppRadius.mediumBorderRadius,
            borderSide: BorderSide(
              color: colors.outline.withValues(alpha: 0.3),
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: AppRadius.mediumBorderRadius,
            borderSide: BorderSide(
              color: colors.outline.withValues(alpha: 0.3),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: AppRadius.mediumBorderRadius,
            borderSide: BorderSide(color: colors.primary),
          ),
          filled: true,
          fillColor: colors.surface,
        ),
        child: Text(
          _dateFormat.format(_purchaseDate),
          style: AppTextTheme.bodyLarge,
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required ColorScheme colors,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: colors.primary),
        border: OutlineInputBorder(
          borderRadius: AppRadius.mediumBorderRadius,
          borderSide: BorderSide(color: colors.outline.withValues(alpha: 0.3)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.mediumBorderRadius,
          borderSide: BorderSide(color: colors.outline.withValues(alpha: 0.3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.mediumBorderRadius,
          borderSide: BorderSide(color: colors.primary),
        ),
        filled: true,
        fillColor: colors.surface,
        alignLabelWithHint: maxLines > 1,
      ),
    );
  }
}
