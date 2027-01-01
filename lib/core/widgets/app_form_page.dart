import 'package:flutter/material.dart';

class AppFormPage extends StatelessWidget {
  final String title;
  final GlobalKey<FormState> formKey;
  final List<Widget> children;
  final VoidCallback onSave;
  final bool isSaving;
  final String saveLabel;
  final String cancelLabel;
  final bool canSave;

  const AppFormPage({
    super.key,
    required this.title,
    required this.formKey,
    required this.children,
    required this.onSave,
    required this.saveLabel,
    required this.cancelLabel,
    this.isSaving = false,
    this.canSave = true,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        leading: IconButton(
          tooltip: cancelLabel,
          onPressed: isSaving ? null : () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: formKey,
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisAlignment: .start,
                          spacing: 16,
                          children: children,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Material(
                color: colors.surface,
                elevation: 2,
                child: SafeArea(
                  top: false,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 760),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: isSaving
                                    ? null
                                    : () => Navigator.of(context).maybePop(),
                                child: Text(cancelLabel),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: isSaving || !canSave ? null : onSave,
                                child: isSaving
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : Text(saveLabel),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AppFormSection extends StatelessWidget {
  final String title;
  final Widget child;
  final String? description;

  const AppFormSection({
    super.key,
    required this.title,
    required this.child,
    this.description,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.all(0),
      child: Column(
        spacing: 8,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: textTheme.titleMedium),
          if (description != null)
            Text(
              description!,
              style: textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),

          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class AppNumericFormField extends StatelessWidget {
  final Key? fieldKey;
  final TextEditingController controller;
  final String label;
  final String? Function(String?)? validator;
  final String? suffixText;
  final bool allowSigned;
  final bool allowDecimal;
  final bool enabled;
  final ValueChanged<String>? onChanged;

  const AppNumericFormField({
    super.key,
    this.fieldKey,
    required this.controller,
    required this.label,
    this.validator,
    this.suffixText,
    this.allowSigned = false,
    this.allowDecimal = true,
    this.enabled = true,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      key: fieldKey,
      controller: controller,
      enabled: enabled,
      textDirection: TextDirection.ltr,
      keyboardType: TextInputType.numberWithOptions(
        decimal: allowDecimal,
        signed: allowSigned,
      ),
      decoration: InputDecoration(labelText: label, suffixText: suffixText),
      validator: validator,
      onChanged: onChanged,
    );
  }
}

class AppPhoneFormField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? Function(String?)? validator;

  const AppPhoneFormField({
    super.key,
    required this.controller,
    required this.label,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      textDirection: TextDirection.ltr,
      keyboardType: TextInputType.phone,
      decoration: InputDecoration(labelText: label),
      validator: validator,
    );
  }
}
