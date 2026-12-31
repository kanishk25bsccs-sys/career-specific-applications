import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  static const _categories = [
    _CertificateCategory(
      title: 'IT',
      description: 'Build skills in support, systems, and networking.',
      icon: Icons.computer_outlined,
      examples: [
        'IT Support',
        'Networking',
        'Systems Administration',
      ],
    ),
    _CertificateCategory(
      title: 'Cloud',
      description: 'Explore cloud platforms, architecture, and security.',
      icon: Icons.cloud_outlined,
      examples: [
        'Cloud Fundamentals',
        'Cloud Architecture',
        'Cloud Security',
      ],
    ),
    _CertificateCategory(
      title: 'Cyber Security',
      description: 'Learn to protect systems, networks, and information.',
      icon: Icons.shield_outlined,
      examples: [
        'Cybersecurity Foundations',
        'Security Operations',
        'Ethical Hacking',
      ],
    ),
    _CertificateCategory(
      title: 'Data Science',
      description: 'Develop data analysis, machine learning, and reporting skills.',
      icon: Icons.insights_outlined,
      examples: [
        'Data Analytics',
        'Machine Learning',
        'Data Visualization',
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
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
              'Explore certificates',
              style: textTheme.headlineSmall?.copyWith(
                color: AppTheme.deepGreen,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Browse example credentials by career area.',
              style: textTheme.bodyLarge?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            for (final category in _categories) ...[
              _CategoryCard(category: category),
              const SizedBox(height: 12),
            ],
          ],
        ),
      ),
    );
  }
}

class _CertificateCategory {
  const _CertificateCategory({
    required this.title,
    required this.description,
    required this.icon,
    required this.examples,
  });

  final String title;
  final String description;
  final IconData icon;
  final List<String> examples;
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({required this.category});

  final _CertificateCategory category;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppTheme.softGreen,
                  foregroundColor: colors.primary,
                  child: Icon(category.icon),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    category.title,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppTheme.deepGreen,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(category.description),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final example in category.examples)
                  Chip(
                    label: Text(example),
                    backgroundColor: AppTheme.softGreen,
                    side: BorderSide.none,
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
