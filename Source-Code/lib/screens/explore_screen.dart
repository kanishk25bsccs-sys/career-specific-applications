import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  static const _categories = [
    _CareerCategory(
      id: 'it',
      title: 'IT',
      icon: Icons.computer_outlined,
      recommendations: [
        _CertificateRecommendation(
          title: 'CompTIA A+',
          issuer: 'CompTIA',
          description: 'Foundational IT support and troubleshooting skills.',
        ),
        _CertificateRecommendation(
          title: 'CompTIA Network+',
          issuer: 'CompTIA',
          description: 'Networking concepts, operations, and troubleshooting.',
        ),
      ],
    ),
    _CareerCategory(
      id: 'cloud',
      title: 'Cloud',
      icon: Icons.cloud_outlined,
      recommendations: [
        _CertificateRecommendation(
          title: 'AWS Certified Cloud Practitioner',
          issuer: 'Amazon Web Services',
          description: 'Core cloud concepts and AWS services.',
        ),
        _CertificateRecommendation(
          title: 'Microsoft Azure Fundamentals',
          issuer: 'Microsoft',
          description: 'Cloud concepts and foundational Azure services.',
        ),
      ],
    ),
    _CareerCategory(
      id: 'cyber-security',
      title: 'Cyber Security',
      icon: Icons.shield_outlined,
      recommendations: [
        _CertificateRecommendation(
          title: 'CompTIA Security+',
          issuer: 'CompTIA',
          description: 'Core security skills for protecting systems and networks.',
        ),
        _CertificateRecommendation(
          title: 'Certified in Cybersecurity',
          issuer: 'ISC2',
          description: 'Foundational knowledge for entry-level cybersecurity.',
        ),
      ],
    ),
    _CareerCategory(
      id: 'data-science',
      title: 'Data Science',
      icon: Icons.insights_outlined,
      recommendations: [
        _CertificateRecommendation(
          title: 'IBM Data Science Professional Certificate',
          issuer: 'IBM',
          description: 'Data analysis, Python, and machine learning foundations.',
        ),
        _CertificateRecommendation(
          title: 'Google Data Analytics Professional Certificate',
          issuer: 'Google',
          description: 'Data cleaning, analysis, and visualization skills.',
        ),
      ],
    ),
  ];

  final Set<String> _selectedInterests = {};

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final selectedCategories = _categories
        .where((category) => _selectedInterests.contains(category.id))
        .toList(growable: false);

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
              'Choose your career interests to get tailored recommendations.',
              style: textTheme.bodyLarge?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            Text('Career interests', style: textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final category in _categories)
                  FilterChip(
                    key: Key('career-interest-${category.id}'),
                    label: Text(category.title),
                    selected: _selectedInterests.contains(category.id),
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _selectedInterests.add(category.id);
                        } else {
                          _selectedInterests.remove(category.id);
                        }
                      });
                    },
                  ),
              ],
            ),
            const SizedBox(height: 16),
            if (selectedCategories.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(
                        Icons.lightbulb_outline,
                        color: colors.primary,
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Select one or more interests to see recommended '
                          'certificates.',
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else ...[
              Text('Recommended for you', style: textTheme.titleLarge),
              const SizedBox(height: 8),
              for (final category in selectedCategories) ...[
                _RecommendationCard(category: category),
                const SizedBox(height: 12),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _CareerCategory {
  const _CareerCategory({
    required this.id,
    required this.title,
    required this.icon,
    required this.recommendations,
  });

  final String id;
  final String title;
  final IconData icon;
  final List<_CertificateRecommendation> recommendations;
}

class _CertificateRecommendation {
  const _CertificateRecommendation({
    required this.title,
    required this.issuer,
    required this.description,
  });

  final String title;
  final String issuer;
  final String description;
}

class _RecommendationCard extends StatelessWidget {
  const _RecommendationCard({required this.category});

  final _CareerCategory category;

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
                Icon(category.icon, color: colors.primary),
                const SizedBox(width: 8),
                Text(
                  category.title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppTheme.deepGreen,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (final recommendation in category.recommendations)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.workspace_premium_outlined),
                title: Text(recommendation.title),
                subtitle: Text(
                  '${recommendation.issuer} · ${recommendation.description}',
                ),
              ),
          ],
        ),
      ),
    );
  }
}
