import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../models/certificate_record.dart';
import '../services/demo_auth_service.dart';
import '../theme/app_theme.dart';

class CredentialProfileScreen extends StatelessWidget {
  const CredentialProfileScreen({
    required this.user,
    required this.certificates,
    required this.onEditProfile,
    required this.onSignOut,
    super.key,
  });

  final DemoUser user;
  final List<CertificateRecord> certificates;
  final VoidCallback onEditProfile;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final profileId = user.credentialProfileId;
    final today = DateUtils.dateOnly(DateTime.now());

    return SafeArea(
      top: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        children: [
          Text(
            'Credential profile',
            style: textTheme.headlineSmall?.copyWith(
              color: AppTheme.deepGreen,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    backgroundColor: AppTheme.softGreen,
                    foregroundColor: colors.primary,
                    child: const Icon(Icons.person_outline),
                  ),
                  const SizedBox(height: 12),
                  Text('Welcome, ${user.name}', style: textTheme.titleLarge),
                  const SizedBox(height: 16),
                  Text(
                    'Unique profile ID',
                    style: textTheme.labelLarge?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: SelectableText(
                          profileId,
                          key: const Key('credential-profile-id'),
                          style: textTheme.titleMedium?.copyWith(
                            color: AppTheme.deepGreen,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      IconButton(
                        key: const Key('copy-credential-profile-id'),
                        tooltip: 'Copy profile ID',
                        onPressed: () => _copyProfileId(context, profileId),
                        icon: const Icon(Icons.copy_outlined),
                      ),
                    ],
                  ),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      key: const Key('open-profile-edit'),
                      onPressed: onEditProfile,
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Edit profile'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      key: const Key('share-credential-profile'),
                      onPressed: () => _shareProfile(context, today),
                      icon: const Icon(Icons.share_outlined),
                      label: const Text('Share profile'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'This demo ID lasts for the current app session. Sharing '
                    'creates a portable snapshot, not a public webpage or '
                    'independent credential verification.',
                    style: textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Saved credentials (${certificates.length})',
            style: textTheme.titleLarge?.copyWith(
              color: AppTheme.deepGreen,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          if (certificates.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Your saved certificates will appear here and be included '
                  'when you share your profile.',
                ),
              ),
            )
          else
            for (final certificate in certificates)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.workspace_premium_outlined),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              certificate.title,
                              style: textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(certificate.issuer),
                      Text('Issued ${_formatDate(certificate.issuedAt)}'),
                      Text('Expires ${_formatDate(certificate.expiresAt)}'),
                      const SizedBox(height: 8),
                      _ProfileStatus(status: certificate.statusOn(today)),
                    ],
                  ),
                ),
              ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: onSignOut,
            icon: const Icon(Icons.logout),
            label: const Text('Sign out'),
          ),
        ],
      ),
    );
  }

  Future<void> _copyProfileId(BuildContext context, String profileId) async {
    try {
      await Clipboard.setData(ClipboardData(text: profileId));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile ID copied.')),
        );
      }
    } on PlatformException catch (error) {
      _showError(
        context,
        'Could not copy the profile ID: ${error.message ?? error.code}',
      );
    } on MissingPluginException {
      _showError(context, 'Copying is unavailable on this platform.');
    }
  }

  Future<void> _shareProfile(
    BuildContext context,
    DateTime today,
  ) async {
    final shareText = _buildShareText(today);
    try {
      await SharePlus.instance.share(
        ShareParams(
          text: shareText,
          subject: '${user.name} - credential profile',
        ),
      );
    } on PlatformException catch (error) {
      _showError(
        context,
        'Could not open the share sheet: ${error.message ?? error.code}',
      );
    } on MissingPluginException {
      _showError(context, 'Sharing is unavailable on this platform.');
    }
  }

  String _buildShareText(DateTime today) {
    final buffer = StringBuffer()
      ..writeln('Credential profile: ${user.name}')
      ..writeln('Profile ID: ${user.credentialProfileId}')
      ..writeln()
      ..writeln('Saved credentials:');

    if (certificates.isEmpty) {
      buffer.writeln('No saved certificates yet.');
    } else {
      for (final certificate in certificates) {
        buffer
          ..writeln('- ${certificate.title}')
          ..writeln('  Issuer: ${certificate.issuer}')
          ..writeln('  Issued: ${_formatDate(certificate.issuedAt)}')
          ..writeln('  Expires: ${_formatDate(certificate.expiresAt)}')
          ..writeln('  Status: ${_statusLabel(certificate.statusOn(today))}');
      }
    }
    return buffer.toString().trim();
  }

  void _showError(BuildContext context, String message) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
  }
}

class _ProfileStatus extends StatelessWidget {
  const _ProfileStatus({required this.status});

  final CertificateStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      CertificateStatus.active => ('Active', const Color(0xFF167A4A)),
      CertificateStatus.expiringSoon => (
        'Expiring soon',
        const Color(0xFF9A6500),
      ),
      CertificateStatus.expired => (
        'Expired',
        Theme.of(context).colorScheme.error,
      ),
    };

    return Chip(
      label: Text(label),
      visualDensity: VisualDensity.compact,
      backgroundColor: color.withValues(alpha: 0.12),
      side: BorderSide.none,
    );
  }
}

String _formatDate(DateTime date) {
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

String _statusLabel(CertificateStatus status) => switch (status) {
  CertificateStatus.active => 'Active',
  CertificateStatus.expiringSoon => 'Expiring soon',
  CertificateStatus.expired => 'Expired',
};
