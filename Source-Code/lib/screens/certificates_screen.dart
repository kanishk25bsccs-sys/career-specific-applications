import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../models/certificate_record.dart';
import '../services/certificate_store.dart';
import '../theme/app_theme.dart';
import 'certificate_form_screen.dart';

enum _CertificateAction { edit, delete }

enum _CertificateFilter {
  all('All', null),
  active('Active', CertificateStatus.active),
  expiringSoon('Expiring soon', CertificateStatus.expiringSoon),
  expired('Expired', CertificateStatus.expired);

  const _CertificateFilter(this.label, this.status);

  final String label;
  final CertificateStatus? status;
}

class CertificatesScreen extends StatefulWidget {
  const CertificatesScreen({required this.store, super.key});

  final CertificateStore store;

  @override
  State<CertificatesScreen> createState() => _CertificatesScreenState();
}

class _CertificatesScreenState extends State<CertificatesScreen> {
  final _searchController = TextEditingController();
  _CertificateFilter _selectedFilter = _CertificateFilter.all;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final store = widget.store;

    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final localizations = MaterialLocalizations.of(context);
        final allCertificates = store.certificates;
        final today = DateUtils.dateOnly(DateTime.now());
        final formatDate = (DateTime date) =>
            localizations.formatMediumDate(date);
        final records = recentlyAddedCertificates(
          allCertificates,
          limit: allCertificates.length,
        );
        final query = _searchController.text.trim().toLowerCase();
        final filteredRecords = records.where((certificate) {
          final matchesSearch =
              query.isEmpty ||
              certificate.title.toLowerCase().contains(query) ||
              certificate.issuer.toLowerCase().contains(query);
          final matchesStatus =
              _selectedFilter.status == null ||
              certificate.statusOn(today) == _selectedFilter.status;
          return matchesSearch && matchesStatus;
        }).toList(growable: false);

        return SafeArea(
          top: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
            children: [
              Text(
                'Your certificates',
                style: textTheme.headlineSmall?.copyWith(
                  color: AppTheme.deepGreen,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Keep your credentials and dates together.',
                style: textTheme.bodyLarge?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => CertificateFormScreen(store: store),
                    ),
                  );
                },
                icon: const Icon(Icons.add),
                label: const Text('Add certificate'),
              ),
              const SizedBox(height: 12),
              Chip(
                avatar: Icon(
                  Icons.auto_awesome_outlined,
                  size: 18,
                  color: colors.primary,
                ),
                label: const Text('Samples + saved certificates'),
                side: BorderSide.none,
                backgroundColor: AppTheme.softGreen,
                visualDensity: VisualDensity.compact,
              ),
              const SizedBox(height: 8),
              if (kIsWeb)
                Card(
                  child: ListTile(
                    leading: Icon(
                      Icons.notifications_off_outlined,
                      color: colors.onSurfaceVariant,
                    ),
                    title: const Text('Reminders require the mobile app'),
                    subtitle: const Text(
                      'The browser cannot schedule local renewal notifications. '
                      'Use a supported mobile app.',
                    ),
                  ),
                ),
              if (kIsWeb) const SizedBox(height: 8),
              TextField(
                key: const Key('certificate-search'),
                controller: _searchController,
                textInputAction: TextInputAction.search,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: 'Search certificates',
                  hintText: 'Name or issuing organization',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchController.text.isEmpty
                      ? null
                      : IconButton(
                          key: const Key('clear-certificate-search'),
                          tooltip: 'Clear search',
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                          icon: const Icon(Icons.clear),
                        ),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final filter in _CertificateFilter.values)
                    ChoiceChip(
                      key: Key('certificate-filter-${filter.name}'),
                      label: Text(filter.label),
                      selected: _selectedFilter == filter,
                      onSelected: (_) {
                        setState(() => _selectedFilter = filter);
                      },
                    ),
                ],
              ),
              const SizedBox(height: 8),
              if (filteredRecords.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 32,
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.search_off_outlined,
                        size: 40,
                        color: colors.onSurfaceVariant,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'No certificates found',
                        style: textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Try another search or status filter.',
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _selectedFilter = _CertificateFilter.all;
                          });
                        },
                        child: const Text('Clear search and filters'),
                      ),
                    ],
                  ),
                ),
              for (final certificate in filteredRecords)
                Card(
                  child: ListTile(
                    isThreeLine: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    leading: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppTheme.softGreen,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Icon(
                        Icons.workspace_premium_outlined,
                        color: colors.primary,
                      ),
                    ),
                    title: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          certificate.title,
                          style: textTheme.titleSmall?.copyWith(
                            color: AppTheme.deepGreen,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        _CertificateStatusChip(
                          status: certificate.statusOn(today),
                        ),
                      ],
                    ),
                    trailing: store.isSavedCertificate(certificate)
                        ? PopupMenuButton<_CertificateAction>(
                            tooltip: 'Certificate actions',
                            onSelected: (action) {
                              if (action == _CertificateAction.edit) {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => CertificateFormScreen(
                                      store: store,
                                      certificate: certificate,
                                    ),
                                  ),
                                );
                              } else {
                                _confirmDeleteCertificate(
                                  context,
                                  store,
                                  certificate,
                                );
                              }
                            },
                            itemBuilder: (context) => [
                              const PopupMenuItem(
                                value: _CertificateAction.edit,
                                child: Row(
                                  children: [
                                    Icon(Icons.edit_outlined),
                                    SizedBox(width: 12),
                                    Text('Edit'),
                                  ],
                                ),
                              ),
                              PopupMenuItem(
                                value: _CertificateAction.delete,
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.delete_outline,
                                      color: colors.error,
                                    ),
                                    const SizedBox(width: 12),
                                    Text(
                                      'Delete',
                                      style: TextStyle(color: colors.error),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            child: const Icon(Icons.more_vert),
                          )
                        : null,
                    subtitle: Text(
                      '${certificate.issuer}\n'
                      'Issued ${formatDate(certificate.issuedAt)}\n'
                      'Expires ${formatDate(certificate.expiresAt)}',
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

Future<void> _confirmDeleteCertificate(
  BuildContext context,
  CertificateStore store,
  CertificateRecord certificate,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Delete certificate?'),
      content: Text(
        'Are you sure you want to delete "${certificate.title}"?',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(dialogContext).colorScheme.error,
          ),
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );

  if (confirmed != true || !context.mounted) {
    return;
  }

  try {
    await store.deleteCertificate(certificate);
  } on CertificatePersistenceException catch (error) {
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error.message)),
    );
  }
}

class _CertificateStatusChip extends StatelessWidget {
  const _CertificateStatusChip({required this.status});

  final CertificateStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final (label, foreground, background) = switch (status) {
      CertificateStatus.active => (
          'Active',
          colors.primary,
          AppTheme.softGreen,
        ),
      CertificateStatus.expiringSoon => (
          'Expiring soon',
          Colors.deepOrange,
          Colors.orange.shade50,
        ),
      CertificateStatus.expired => (
          'Expired',
          colors.error,
          colors.errorContainer,
        ),
    };

    return Chip(
      key: Key('certificate-status-${status.name}'),
      label: Text(label),
      labelStyle: textTheme.labelSmall?.copyWith(
        color: foreground,
        fontWeight: FontWeight.w700,
      ),
      backgroundColor: background,
      side: BorderSide.none,
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }
}
