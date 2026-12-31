import 'package:flutter/material.dart';

import '../models/certificate_record.dart';
import '../theme/app_theme.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final today = DateUtils.dateOnly(DateTime.now());
    final certificates = _sampleCertificates(today);
    final summary = CertificateSummary.fromRecords(
      certificates,
      today: today,
    );
    final recentCertificates = recentlyAddedCertificates(certificates);
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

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

  List<CertificateRecord> _sampleCertificates(DateTime today) {
    return [
      CertificateRecord(
        title: 'First Aid & CPR',
        issuer: 'Community Safety Institute',
        addedAt: today.subtract(const Duration(days: 4)),
        expiresAt: today.add(const Duration(days: 12)),
      ),
      CertificateRecord(
        title: 'Project Management',
        issuer: 'Professional Skills Academy',
        addedAt: today.subtract(const Duration(days: 12)),
        expiresAt: today.add(const Duration(days: 94)),
      ),
      CertificateRecord(
        title: 'Workplace Safety',
        issuer: 'Workplace Learning Center',
        addedAt: today.subtract(const Duration(days: 30)),
        expiresAt: today.subtract(const Duration(days: 8)),
      ),
      CertificateRecord(
        title: 'Data Privacy Essentials',
        issuer: 'Digital Trust Institute',
        addedAt: today.subtract(const Duration(days: 2)),
        expiresAt: today.add(const Duration(days: 3)),
      ),
      CertificateRecord(
        title: 'Cloud Fundamentals',
        issuer: 'Cloud Skills Network',
        addedAt: today.subtract(const Duration(days: 18)),
        expiresAt: today.add(const Duration(days: 185)),
      ),
      CertificateRecord(
        title: 'Customer Service Excellence',
        issuer: 'Service Training Group',
        addedAt: today.subtract(const Duration(days: 50)),
        expiresAt: today.add(const Duration(days: 365)),
      ),
      CertificateRecord(
        title: 'Emergency Response',
        issuer: 'Community Safety Institute',
        addedAt: today.subtract(const Duration(days: 60)),
        expiresAt: today.subtract(const Duration(days: 43)),
      ),
    ];
  }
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
