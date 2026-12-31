import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'certification_details_screen.dart';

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
          skills: [
            'Hardware and peripheral troubleshooting',
            'Operating system installation and support',
            'Networking and security fundamentals',
          ],
          benefits: [
            'Build a foundation for help desk and desktop support work.',
            'Demonstrate practical troubleshooting knowledge.',
          ],
        ),
        _CertificateRecommendation(
          title: 'CompTIA Network+',
          issuer: 'CompTIA',
          description: 'Networking concepts, operations, and troubleshooting.',
          skills: [
            'Network configuration and operations',
            'Network troubleshooting',
            'Network security fundamentals',
          ],
          benefits: [
            'Validate vendor-neutral networking fundamentals.',
            'Prepare for further study in network administration.',
          ],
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
          skills: [
            'Cloud concepts and shared responsibility',
            'Core AWS services and use cases',
            'Cloud billing, pricing, and support',
          ],
          benefits: [
            'Show foundational knowledge of AWS and cloud computing.',
            'Create a starting point for role-specific AWS learning.',
          ],
        ),
        _CertificateRecommendation(
          title: 'Microsoft Azure Fundamentals',
          issuer: 'Microsoft',
          description: 'Cloud concepts and foundational Azure services.',
          skills: [
            'Cloud concepts and service types',
            'Core Azure architecture and services',
            'Azure security, governance, and cost management',
          ],
          benefits: [
            'Demonstrate familiarity with Azure cloud fundamentals.',
            'Build a base for further Azure certifications.',
          ],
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
          skills: [
            'Threats, vulnerabilities, and mitigations',
            'Identity and access management',
            'Security operations and incident response',
          ],
          benefits: [
            'Show broad, vendor-neutral cybersecurity knowledge.',
            'Support preparation for entry-level security responsibilities.',
          ],
        ),
        _CertificateRecommendation(
          title: 'Certified in Cybersecurity',
          issuer: 'ISC2',
          description: 'Foundational knowledge for entry-level cybersecurity.',
          skills: [
            'Security principles and access controls',
            'Network security fundamentals',
            'Security operations and incident response',
          ],
          benefits: [
            'Build a structured foundation for cybersecurity learning.',
            'Demonstrate knowledge of core security concepts.',
          ],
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
          skills: [
            'Python and SQL for data analysis',
            'Data visualization and analysis',
            'Machine learning foundations',
          ],
          benefits: [
            'Practice an end-to-end data science workflow.',
            'Develop project experience to discuss in a portfolio.',
          ],
        ),
        _CertificateRecommendation(
          title: 'Google Data Analytics Professional Certificate',
          issuer: 'Google',
          description: 'Data cleaning, analysis, and visualization skills.',
          skills: [
            'Data cleaning and preparation',
            'Spreadsheet and SQL analysis',
            'Data visualization and communication',
          ],
          benefits: [
            'Build a foundation for data analytics roles.',
            'Practice presenting findings from data.',
          ],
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
    required this.skills,
    required this.benefits,
  });

  final String title;
  final String issuer;
  final String description;
  final List<String> skills;
  final List<String> benefits;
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
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => CertificationDetailsScreen(
                        title: recommendation.title,
                        issuer: recommendation.issuer,
                        category: category.title,
                        overview: recommendation.description,
                        skills: recommendation.skills,
                        benefits: recommendation.benefits,
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
