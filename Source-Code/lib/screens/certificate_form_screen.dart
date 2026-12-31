import 'package:flutter/material.dart';

import '../models/certificate_record.dart';
import '../services/certificate_store.dart';
import '../theme/app_theme.dart';

class CertificateFormScreen extends StatefulWidget {
  const CertificateFormScreen({
    required this.store,
    this.certificate,
    super.key,
  });

  final CertificateStore store;
  final CertificateRecord? certificate;

  @override
  State<CertificateFormScreen> createState() => _CertificateFormScreenState();
}

class _CertificateFormScreenState extends State<CertificateFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _issuerController = TextEditingController();
  late DateTime _issueDate;
  late DateTime _expiryDate;
  String? _saveError;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final certificate = widget.certificate;
    if (certificate == null) {
      _issueDate = DateUtils.dateOnly(DateTime.now());
      _expiryDate = _issueDate.add(const Duration(days: 365));
    } else {
      _titleController.text = certificate.title;
      _issuerController.text = certificate.issuer;
      _issueDate = certificate.issuedAt;
      _expiryDate = certificate.expiresAt;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _issuerController.dispose();
    super.dispose();
  }

  Future<void> _saveCertificate() async {
    if (_isSaving || !_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSaving = true;
      _saveError = null;
    });

    try {
      final existing = widget.certificate;
      final updated = CertificateRecord(
        title: _titleController.text.trim(),
        issuer: _issuerController.text.trim(),
        addedAt: existing?.addedAt ?? DateUtils.dateOnly(DateTime.now()),
        issuedAt: DateUtils.dateOnly(_issueDate),
        expiresAt: DateUtils.dateOnly(_expiryDate),
      );
      if (existing == null) {
        await widget.store.addCertificate(updated);
      } else {
        await widget.store.updateCertificate(existing, updated);
      }
      if (mounted) {
        Navigator.of(context).pop();
      }
    } on CertificatePersistenceException catch (error) {
      if (mounted) {
        setState(() => _saveError = error.message);
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final today = DateUtils.dateOnly(DateTime.now());

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.certificate == null ? 'Add certificate' : 'Edit certificate',
        ),
      ),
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
                      widget.certificate == null
                          ? 'Certificate details'
                          : 'Update certificate details',
                      style: textTheme.headlineSmall?.copyWith(
                        color: AppTheme.deepGreen,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.certificate == null
                          ? 'Enter the certificate name, issuer, and validity dates.'
                          : 'Update the certificate name, issuer, or validity dates.',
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
                    if (_saveError case final error?) ...[
                      Text(
                        error,
                        style: textTheme.bodyMedium?.copyWith(
                          color: colors.error,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                    ],
                    FilledButton.icon(
                      onPressed: _isSaving ? null : _saveCertificate,
                      icon: _isSaving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(Icons.save_outlined),
                      label: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: Text(
                          widget.certificate == null
                              ? 'Save certificate'
                              : 'Save changes',
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Details are stored on this device. On Android, '
                      'certificates more than 30 days from expiry can receive '
                      'one local reminder around 9 AM if notifications are allowed. '
                      'No cloud sync is configured.',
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
