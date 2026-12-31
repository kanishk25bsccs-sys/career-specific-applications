import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

const _demoCandidates = <_DemoCandidate>[
  _DemoCandidate(
    name: 'Alex Johnson',
    profileId: 'DEMO-CAND-1001',
    headline: 'IT Support Specialist',
    credentials: [
      _DemoCredential(
        title: 'CompTIA A+',
        issuer: 'CompTIA',
        area: 'IT',
        summary: 'Foundational IT support and troubleshooting skills.',
      ),
      _DemoCredential(
        title: 'CompTIA Network+',
        issuer: 'CompTIA',
        area: 'Networking',
        summary: 'Networking concepts, operations, and troubleshooting.',
      ),
    ],
  ),
  _DemoCandidate(
    name: 'Taylor Kim',
    profileId: 'DEMO-CAND-1002',
    headline: 'Cloud Systems Associate',
    credentials: [
      _DemoCredential(
        title: 'AWS Certified Cloud Practitioner',
        issuer: 'Amazon Web Services',
        area: 'Cloud',
        summary: 'Core cloud concepts and AWS services.',
      ),
      _DemoCredential(
        title: 'Microsoft Azure Fundamentals',
        issuer: 'Microsoft',
        area: 'Cloud',
        summary: 'Cloud concepts and foundational Azure services.',
      ),
    ],
  ),
  _DemoCandidate(
    name: 'Morgan Patel',
    profileId: 'DEMO-CAND-1003',
    headline: 'Cybersecurity Analyst',
    credentials: [
      _DemoCredential(
        title: 'CompTIA Security+',
        issuer: 'CompTIA',
        area: 'Cyber Security',
        summary: 'Core security skills for protecting systems and networks.',
      ),
      _DemoCredential(
        title: 'Certified in Cybersecurity',
        issuer: 'ISC2',
        area: 'Cyber Security',
        summary: 'Foundational knowledge for entry-level cybersecurity.',
      ),
    ],
  ),
  _DemoCandidate(
    name: 'Casey Rivera',
    profileId: 'DEMO-CAND-1004',
    headline: 'Data Analyst',
    credentials: [
      _DemoCredential(
        title: 'IBM Data Science Professional Certificate',
        issuer: 'IBM',
        area: 'Data Science',
        summary: 'Data analysis, Python, and machine learning foundations.',
      ),
      _DemoCredential(
        title: 'Google Data Analytics Professional Certificate',
        issuer: 'Google',
        area: 'Data Science',
        summary: 'Data cleaning, analysis, and visualization skills.',
      ),
    ],
  ),
];

class RecruiterDemoScreen extends StatefulWidget {
  const RecruiterDemoScreen({super.key});

  @override
  State<RecruiterDemoScreen> createState() => _RecruiterDemoScreenState();
}

class _RecruiterDemoScreenState extends State<RecruiterDemoScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final query = _searchController.text.trim().toLowerCase();
    final candidates = _demoCandidates.where((candidate) {
      if (query.isEmpty) {
        return true;
      }
      return [
        candidate.name,
        candidate.profileId,
        candidate.headline,
        for (final credential in candidate.credentials) ...[
          credential.title,
          credential.issuer,
          credential.area,
        ],
      ].any((value) => value.toLowerCase().contains(query));
    }).toList(growable: false);

    return Scaffold(
      appBar: AppBar(title: const Text('Recruiter demo')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            Card(
              color: AppTheme.softGreen,
              child: const Padding(
                padding: EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Sample profiles and credentials only. These entries '
                        'are fictional demo data and are not verified.',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              key: const Key('recruiter-search'),
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                labelText: 'Search demo candidates',
                hintText: 'Name, profile ID, credential, or issuer',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                        icon: const Icon(Icons.clear),
                      ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              '${candidates.length} demo '
              '${candidates.length == 1 ? 'profile' : 'profiles'}',
              style: textTheme.titleMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            if (candidates.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Text(
                    'No demo credentials found. Try a different search.',
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            else
              for (final candidate in candidates)
                Card(
                  child: ListTile(
                    key: Key('recruiter-candidate-${candidate.profileId}'),
                    leading: CircleAvatar(
                      backgroundColor: AppTheme.softGreen,
                      foregroundColor: colors.primary,
                      child: Text(candidate.name.substring(0, 1)),
                    ),
                    title: Text(candidate.name),
                    subtitle: Text(
                      '${candidate.headline}\n'
                      '${candidate.credentials.length} sample credentials · '
                      '${candidate.profileId}',
                    ),
                    isThreeLine: true,
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => _RecruiterCandidateDetailsScreen(
                            candidate: candidate,
                          ),
                        ),
                      );
                    },
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

class _RecruiterCandidateDetailsScreen extends StatelessWidget {
  const _RecruiterCandidateDetailsScreen({required this.candidate});

  final _DemoCandidate candidate;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Candidate credentials')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: AppTheme.softGreen,
                      foregroundColor: colors.primary,
                      child: Text(
                        candidate.name.substring(0, 1),
                        style: textTheme.titleLarge,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      candidate.name,
                      style: textTheme.headlineSmall?.copyWith(
                        color: AppTheme.deepGreen,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(candidate.headline),
                    const SizedBox(height: 8),
                    SelectableText('Demo profile ID: ${candidate.profileId}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              color: colors.tertiaryContainer,
              child: const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Demo credentials are fictional examples and have not been '
                  'verified with their issuers.',
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Credentials (${candidate.credentials.length})',
              style: textTheme.titleLarge?.copyWith(
                color: AppTheme.deepGreen,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            for (final credential in candidate.credentials)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        credential.title,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text('Issuer: ${credential.issuer}'),
                      Text('Career area: ${credential.area}'),
                      const SizedBox(height: 8),
                      Text(credential.summary),
                      const SizedBox(height: 8),
                      const Chip(
                        label: Text('Demo · not verified'),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DemoCandidate {
  const _DemoCandidate({
    required this.name,
    required this.profileId,
    required this.headline,
    required this.credentials,
  });

  final String name;
  final String profileId;
  final String headline;
  final List<_DemoCredential> credentials;
}

class _DemoCredential {
  const _DemoCredential({
    required this.title,
    required this.issuer,
    required this.area,
    required this.summary,
  });

  final String title;
  final String issuer;
  final String area;
  final String summary;
}
