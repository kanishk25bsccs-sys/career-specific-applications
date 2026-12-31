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
        expiresAt: today.add(const Duration(days: 12)),
      ),
      CertificateRecord(
        title: 'Project Management',
        issuer: 'Professional Skills Academy',
        expiresAt: today.add(const Duration(days: 94)),
      ),
      CertificateRecord(
        title: 'Workplace Safety',
        issuer: 'Workplace Learning Center',
        expiresAt: today.subtract(const Duration(days: 8)),
      ),
      CertificateRecord(
        title: 'Data Privacy Essentials',
        issuer: 'Digital Trust Institute',
        expiresAt: today.add(const Duration(days: 3)),
      ),
      CertificateRecord(
        title: 'Cloud Fundamentals',
        issuer: 'Cloud Skills Network',
        expiresAt: today.add(const Duration(days: 185)),
      ),
      CertificateRecord(
        title: 'Customer Service Excellence',
        issuer: 'Service Training Group',
        expiresAt: today.add(const Duration(days: 365)),
      ),
      CertificateRecord(
        title: 'Emergency Response',
        issuer: 'Community Safety Institute',
        expiresAt: today.subtract(const Duration(days: 43)),
      ),
    ];
  }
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
