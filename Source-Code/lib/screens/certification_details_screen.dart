import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class CertificationDetailsScreen extends StatelessWidget {
  const CertificationDetailsScreen({
    required this.title,
    required this.issuer,
    required this.category,
    required this.overview,
    required this.skills,
    required this.benefits,
    super.key,
  });

  final String title;
  final String issuer;
  final String category;
  final String overview;
  final List<String> skills;
  final List<String> benefits;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Certification details')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Chip(
                      label: Text(category),
                      backgroundColor: AppTheme.softGreen,
                      side: BorderSide.none,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      title,
                      style: textTheme.headlineSmall?.copyWith(
                        color: AppTheme.deepGreen,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Offered by $issuer',
                      style: textTheme.titleMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(overview, style: textTheme.bodyLarge),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            _DetailsSection(
              title: "Skills you'll develop",
              icon: Icons.build_outlined,
              items: skills,
            ),
            const SizedBox(height: 12),
            _DetailsSection(
              title: 'Potential benefits',
              icon: Icons.trending_up_rounded,
              items: benefits,
            ),
            const SizedBox(height: 12),
            Text(
              'Certification requirements and career outcomes can vary. '
              'Check the issuer for current exam and program details.',
              style: textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailsSection extends StatelessWidget {
  const _DetailsSection({
    required this.title,
    required this.icon,
    required this.items,
  });

  final String title;
  final IconData icon;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: colors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: textTheme.titleLarge?.copyWith(
                      color: AppTheme.deepGreen,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (final item in items)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.check_circle_outline,
                      size: 20,
                      color: colors.primary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: Text(item)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
