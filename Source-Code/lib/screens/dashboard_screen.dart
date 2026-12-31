import 'package:flutter/material.dart';

import '../models/certificate_record.dart';
import '../services/certificate_store.dart';
import '../theme/app_theme.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({required this.store, super.key});

  final CertificateStore store;

  @override
  Widget build(BuildContext context) {
    final today = DateUtils.dateOnly(DateTime.now());
    final certificates = store.certificates;
    final summary = CertificateSummary.fromRecords(
      certificates,
      today: today,
    );
    final expiringCertificates = certificates
        .where(
          (certificate) =>
              certificate.statusOn(today) == CertificateStatus.expiringSoon,
        )
        .toList()
      ..sort((first, second) => first.expiresAt.compareTo(second.expiresAt));
    final recentCertificates = recentlyAddedCertificates(certificates);
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final localizations = MaterialLocalizations.of(context);

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Certificate overview',
              style: textTheme.headlineSmall?.copyWith(
                color: AppTheme.deepGreen,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'A clear view of your certifications and renewal dates.',
              style: textTheme.bodyLarge?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            const _SampleDataLabel(),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 620 ? 4 : 2;
                final cardWidth =
                    (constraints.maxWidth - 12 * (columns - 1)) / columns;
                final cardAspectRatio = switch (cardWidth) {
                  < 160 => 1.0,
                  < 220 => 1.2,
                  _ => 1.5,
                };
                return GridView.count(
                  crossAxisCount: columns,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: cardAspectRatio,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _SummaryCard(
                      label: 'Total',
                      count: summary.total,
                      icon: Icons.workspace_premium_outlined,
                      color: colors.primary,
                      surface: AppTheme.softGreen,
                    ),
                    _SummaryCard(
                      label: 'Active',
                      count: summary.active,
                      icon: Icons.verified_outlined,
                      color: const Color(0xFF177245),
                      surface: const Color(0xFFE8F5EC),
                    ),
                    _SummaryCard(
                      label: 'Expired',
                      count: summary.expired,
                      icon: Icons.event_busy_outlined,
                      color: const Color(0xFFB3261E),
                      surface: const Color(0xFFFCE8E6),
                    ),
                    _SummaryCard(
                      label: 'Expiring soon',
                      count: summary.expiringSoon,
                      icon: Icons.schedule_outlined,
                      color: const Color(0xFF8A5A00),
                      surface: const Color(0xFFFFF2D6),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 16),
            Text(
              'Sample dashboard data. Expiring soon means within '
              '${CertificateSummary.expiringSoonDays} days; those certificates '
              'are also counted as active.',
              style: textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 28),
            Text(
              'Expiring within ${CertificateSummary.expiringSoonDays} days',
              style: textTheme.titleLarge?.copyWith(
                color: AppTheme.deepGreen,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            if (expiringCertificates.isEmpty)
              Card(
                child: ListTile(
                  leading: Icon(
                    Icons.check_circle_outline,
                    color: colors.primary,
                  ),
                  title: const Text('No certificates expiring soon'),
                  subtitle: Text(
                    'Nothing needs renewal in the next '
                    '${CertificateSummary.expiringSoonDays} days.',
                  ),
                ),
              )
            else
              for (final certificate in expiringCertificates)
                Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    leading: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF2D6),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: const Icon(
                        Icons.schedule_outlined,
                        color: Color(0xFF8A5A00),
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
                      'Expires ${localizations.formatMediumDate(certificate.expiresAt)}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: Text(
                      _daysRemainingLabel(certificate.expiresAt, today),
                      textAlign: TextAlign.end,
                      style: textTheme.labelLarge?.copyWith(
                        color: const Color(0xFF8A5A00),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
            const SizedBox(height: 28),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recently added',
                  style: textTheme.titleLarge?.copyWith(
                    color: AppTheme.deepGreen,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'Latest ${recentCertificates.length}',
                  style: textTheme.labelLarge?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            for (final certificate in recentCertificates) ...[
              Card(
                child: ListTile(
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
                    'Added ${_addedTimeLabel(certificate.addedAt, today)}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ],
        ),
      ),
    );
  }

}

String _daysRemainingLabel(DateTime expiresAt, DateTime today) {
  final daysRemaining = DateUtils.dateOnly(expiresAt).difference(today).inDays;
  if (daysRemaining == 0) {
    return 'Today';
  }
  if (daysRemaining == 1) {
    return '1 day left';
  }
  return '$daysRemaining days left';
}

String _addedTimeLabel(DateTime addedAt, DateTime today) {
  final daysSinceAdded = today.difference(DateUtils.dateOnly(addedAt)).inDays;
  if (daysSinceAdded == 0) {
    return 'today';
  }
  if (daysSinceAdded == 1) {
    return 'yesterday';
  }
  return '$daysSinceAdded days ago';
}

class _SampleDataLabel extends StatelessWidget {
  const _SampleDataLabel();

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(
        Icons.auto_awesome_outlined,
        size: 18,
        color: Theme.of(context).colorScheme.primary,
      ),
      label: const Text('Demo data'),
      side: BorderSide.none,
      backgroundColor: AppTheme.softGreen,
      visualDensity: VisualDensity.compact,
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.label,
    required this.count,
    required this.icon,
    required this.color,
    required this.surface,
  });

  final String label;
  final int count;
  final IconData icon;
  final Color color;
  final Color surface;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: surface,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon, size: 21, color: color),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$count',
                  style: textTheme.headlineMedium?.copyWith(
                    color: AppTheme.deepGreen,
                    fontWeight: FontWeight.w700,
                    height: 1,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  style: textTheme.labelLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
