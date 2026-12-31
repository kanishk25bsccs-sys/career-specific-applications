import 'package:flutter/material.dart';

import '../models/certificate_record.dart';
import '../services/certificate_store.dart';
import '../theme/app_theme.dart';
import 'certificate_form_screen.dart';

class CertificatesScreen extends StatelessWidget {
  const CertificatesScreen({required this.store, super.key});

  final CertificateStore store;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final localizations = MaterialLocalizations.of(context);
        final allCertificates = store.certificates;
        final formatDate = (DateTime date) =>
            localizations.formatMediumDate(date);
        final records = recentlyAddedCertificates(
          allCertificates,
          limit: allCertificates.length,
        );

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
              for (final certificate in records)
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
                    title: Text(
                      certificate.title,
                      style: textTheme.titleSmall?.copyWith(
                        color: AppTheme.deepGreen,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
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
