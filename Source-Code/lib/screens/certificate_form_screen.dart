import 'package:flutter/material.dart';

import '../models/certificate_record.dart';
import '../services/certificate_store.dart';
import '../theme/app_theme.dart';

class CertificateFormScreen extends StatefulWidget {
  const CertificateFormScreen({required this.store, super.key});

  final CertificateStore store;

  @override
  State<CertificateFormScreen> createState() => _CertificateFormScreenState();
}

class _CertificateFormScreenState extends State<CertificateFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _issuerController = TextEditingController();
  late DateTime _issueDate;
  late DateTime _expiryDate;

  @override
  void initState() {
    super.initState();
    _issueDate = DateUtils.dateOnly(DateTime.now());
    _expiryDate = _issueDate.add(const Duration(days: 365));
  }

  @override
  void dispose() {
    _titleController.dispose();
    _issuerController.dispose();
    super.dispose();
  }

  void _saveCertificate() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    widget.store.addCertificate(
      CertificateRecord(
        title: _titleController.text.trim(),
        issuer: _issuerController.text.trim(),
        addedAt: DateUtils.dateOnly(DateTime.now()),
        issuedAt: DateUtils.dateOnly(_issueDate),
        expiresAt: DateUtils.dateOnly(_expiryDate),
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final today = DateUtils.dateOnly(DateTime.now());

    return Scaffold(
      appBar: AppBar(title: const Text('Add certificate')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Certificate details',
                      style: textTheme.headlineSmall?.copyWith(
                        color: AppTheme.deepGreen,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Enter the certificate name, issuer, and validity dates.',
                      style: textTheme.bodyLarge?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 24),
                    TextFormField(
                      key: const Key('certificate-title'),
                      controller: _titleController,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Certificate name',
                        prefixIcon: Icon(Icons.workspace_premium_outlined),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Enter a certificate name';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      key: const Key('certificate-issuer'),
                      controller: _issuerController,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Issuing organization',
                        prefixIcon: Icon(Icons.apartment_outlined),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Enter the issuing organization';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    _DatePickerField(
                      key: const Key('certificate-issue-date'),
                      label: 'Issue date',
                      value: _issueDate,
                      firstDate: DateTime(1900),
                      lastDate: today,
                      onChanged: (date) => setState(() => _issueDate = date),
                      validator: (value) {
                        if (value == null) {
                          return 'Select an issue date';
                        }
                        if (DateUtils.dateOnly(value).isAfter(today)) {
                          return 'Issue date cannot be in the future';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    _DatePickerField(
                      key: const Key('certificate-expiry-date'),
                      label: 'Expiry date',
                      value: _expiryDate,
                      firstDate: _issueDate,
                      lastDate: DateTime(2100),
                      onChanged: (date) => setState(() => _expiryDate = date),
                      validator: (value) {
                        if (value == null) {
                          return 'Select an expiry date';
                        }
                        if (DateUtils.dateOnly(value)
                            .isBefore(DateUtils.dateOnly(_issueDate))) {
                          return 'Expiry date must not be before issue date';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: _saveCertificate,
                      icon: const Icon(Icons.save_outlined),
                      label: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 14),
                        child: Text('Save certificate'),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Certificates are kept in memory for this demo and '
                      'will be cleared when the app closes.',
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DatePickerField extends StatelessWidget {
  const _DatePickerField({
    required this.label,
    required this.value,
    required this.firstDate,
    required this.lastDate,
    required this.onChanged,
    required this.validator,
    super.key,
  });

  final String label;
  final DateTime value;
  final DateTime firstDate;
  final DateTime lastDate;
  final ValueChanged<DateTime> onChanged;
  final FormFieldValidator<DateTime> validator;

  @override
  Widget build(BuildContext context) {
    return FormField<DateTime>(
      initialValue: value,
      validator: validator,
      builder: (field) {
        final selectedDate = field.value ?? value;
        final formattedDate =
            MaterialLocalizations.of(context).formatMediumDate(selectedDate);

        return InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () async {
            var initialDate = DateUtils.dateOnly(selectedDate);
            if (initialDate.isBefore(firstDate)) {
              initialDate = firstDate;
            } else if (initialDate.isAfter(lastDate)) {
              initialDate = lastDate;
            }

            final pickedDate = await showDatePicker(
              context: context,
              initialDate: initialDate,
              firstDate: firstDate,
              lastDate: lastDate,
            );
            if (pickedDate != null) {
              final date = DateUtils.dateOnly(pickedDate);
              field.didChange(date);
              onChanged(date);
            }
          },
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: label,
              prefixIcon: const Icon(Icons.calendar_month_outlined),
              suffixIcon: const Icon(Icons.arrow_drop_down),
              errorText: field.errorText,
            ),
            child: Text(formattedDate),
          ),
        );
      },
    );
  }
}
