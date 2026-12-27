import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' as intl;

import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/theme/app_text_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/purchase_entity.dart';
import '../cubit/purchases_cubit.dart';

class PurchaseFormPage extends StatefulWidget {
  final int missionId;
  final PurchaseEntity? purchase;

  const PurchaseFormPage({super.key, required this.missionId, this.purchase});

  @override
  State<PurchaseFormPage> createState() => _PurchaseFormPageState();
}

class _PurchaseFormPageState extends State<PurchaseFormPage> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _materialTypeController;
  late TextEditingController _quantityController;
  late TextEditingController _unitPriceController;
  late TextEditingController _supplierNameController;
  late TextEditingController _notesController;

  DateTime _purchaseDate = DateTime.now();
  String? _selectedMaterialType;
  double _totalPrice = 0.0;
  final _dateFormat = intl.DateFormat('yyyy-MM-dd', 'en');

  final List<String> _predefinedMaterials = ['سجاد', 'عازل', 'غراء', 'أخرى'];

  @override
  void initState() {
    super.initState();

    final purchase = widget.purchase;
    if (purchase != null) {
      if (_predefinedMaterials.contains(purchase.materialType)) {
        _selectedMaterialType = purchase.materialType;
        _materialTypeController = TextEditingController();
      } else {
        _selectedMaterialType = 'أخرى';
        _materialTypeController = TextEditingController(
          text: purchase.materialType,
        );
      }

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
      _totalPrice = purchase.totalPrice;
    } else {
      _selectedMaterialType = _predefinedMaterials.first;
      _materialTypeController = TextEditingController();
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

    _materialTypeController.dispose();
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

  void _savePurchase(AppLocalizations localization) {
    if (_formKey.currentState!.validate()) {
      final materialType = _selectedMaterialType == 'أخرى'
          ? _materialTypeController.text.trim()
          : _selectedMaterialType!;

      if (materialType.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(localization.fieldRequired),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
        return;
      }

      final qty = double.parse(_quantityController.text);
      final price = double.parse(_unitPriceController.text);

      final newPurchase = PurchaseEntity(
        id: widget.purchase?.id,
        missionId: widget.missionId,
        materialType: materialType,
        quantity: qty,
        unitPrice: price,
        totalPrice: _totalPrice,
        supplierName: _supplierNameController.text.trim(),
        notes: _notesController.text.trim(),
        purchaseDate: _purchaseDate,
      );

      if (widget.purchase == null) {
        context.read<PurchasesCubit>().addPurchase(newPurchase);
      } else {
        context.read<PurchasesCubit>().updatePurchase(newPurchase);
      }

      Navigator.of(context).pop();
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
          child: child!,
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
    final localization = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final isEditing = widget.purchase != null;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: Text(
          isEditing ? localization.editButton : localization.addPurchase,
          style: AppTextTheme.titleLarge.copyWith(
            color: colors.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: colors.surface,
        elevation: 0.5,
        centerTitle: true,
        leading: Navigator.of(context).canPop()
            ? IconButton(
                icon: Icon(AppIcons.back, color: colors.onSurfaceVariant),
                onPressed: () => Navigator.pop(context),
              )
            : null,
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: SingleChildScrollView(
          padding: Spacing.largePadding,
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildSectionTitle(localization.itemLabel, colors),
                const SizedBox(height: Spacing.small),
                _buildMaterialTypeSelector(localization, colors),

                if (_selectedMaterialType == 'أخرى') ...[
                  const SizedBox(height: Spacing.medium),
                  _buildTextField(
                    controller: _materialTypeController,
                    label: localization.itemLabel,
                    icon: AppIcons.materials,
                    colors: colors,
                    validator: (value) => value == null || value.trim().isEmpty
                        ? localization.fieldRequired
                        : null,
                  ),
                ],

                const SizedBox(height: Spacing.large),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _buildTextField(
                        controller: _quantityController,
                        label: localization.quantityLabel,
                        icon: AppIcons.checkCircle,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        colors: colors,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return localization.fieldRequired;
                          }
                          if (double.tryParse(value) == null) {
                            return localization.invalidNumberMessage;
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: Spacing.medium),
                    Expanded(
                      child: _buildTextField(
                        controller: _unitPriceController,
                        label: localization.priceLabel,
                        icon: AppIcons.costs,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        colors: colors,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return localization.fieldRequired;
                          }
                          if (double.tryParse(value) == null) {
                            return localization.invalidNumberMessage;
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: Spacing.large),
                _buildTotalAmountBox(localization, colors),

                const SizedBox(height: Spacing.large),
                _buildSectionTitle('معلومات المورد والتاريخ', colors),
                const SizedBox(height: Spacing.small),
                _buildTextField(
                  controller: _supplierNameController,
                  label: 'اسم المورد (اختياري)',
                  icon: AppIcons.user,
                  colors: colors,
                ),

                const SizedBox(height: Spacing.medium),
                _buildDateField(localization, colors),

                const SizedBox(height: Spacing.medium),
                _buildTextField(
                  controller: _notesController,
                  label: localization.notesLabel,
                  icon: AppIcons.assignment,
                  maxLines: 3,
                  colors: colors,
                ),

                const SizedBox(height: Spacing.xlarge),
                ElevatedButton(
                  onPressed: () => _savePurchase(localization),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors.primary,
                    foregroundColor: colors.onPrimary,
                    padding: Spacing.largePadding,
                    shape: RoundedRectangleBorder(
                      borderRadius: AppRadius.mediumBorderRadius,
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    localization.saveButton,
                    style: AppTextTheme.titleMedium.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: Spacing.medium),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: TextButton.styleFrom(
                    padding: Spacing.largePadding,
                    shape: RoundedRectangleBorder(
                      borderRadius: AppRadius.mediumBorderRadius,
                    ),
                  ),
                  child: Text(
                    localization.cancelButton,
                    style: AppTextTheme.titleMedium.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, ColorScheme colors) {
    return Text(
      title,
      style: AppTextTheme.titleMedium.copyWith(
        color: colors.onSurface,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildMaterialTypeSelector(
    AppLocalizations localization,
    ColorScheme colors,
  ) {
    return Wrap(
      spacing: Spacing.small,
      runSpacing: Spacing.small,
      children: _predefinedMaterials.map((type) {
        final isSelected = _selectedMaterialType == type;
        return ChoiceChip(
          label: Text(type),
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
          backgroundColor: colors.surfaceVariant.withOpacity(0.5),
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.mediumBorderRadius,
            side: BorderSide(
              color: isSelected ? colors.primary : Colors.transparent,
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
        color: colors.primaryContainer.withOpacity(0.3),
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
            '${_totalPrice.toStringAsFixed(2)} ${localization.currencyRial}',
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
          labelText: 'تاريخ الشراء',
          prefixIcon: Icon(AppIcons.calendar, color: colors.primary),
          border: OutlineInputBorder(
            borderRadius: AppRadius.mediumBorderRadius,
            borderSide: BorderSide(color: colors.outline.withOpacity(0.3)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: AppRadius.mediumBorderRadius,
            borderSide: BorderSide(color: colors.outline.withOpacity(0.3)),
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
          borderSide: BorderSide(color: colors.outline.withOpacity(0.3)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.mediumBorderRadius,
          borderSide: BorderSide(color: colors.outline.withOpacity(0.3)),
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
