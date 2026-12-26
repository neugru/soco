import 'package:material_ui/material_ui.dart';
import 'package:soco/src/core/theme/theme.dart';
import 'package:soco/src/core/widgets/widgets.dart';

/// GDPR Privacy Policy (*Datenschutzerklärung*) and *Impressum* placeholder
/// screen ready for legal copy before public release.
class PrivacySettingsScreen extends StatelessWidget {
  /// Creates a [PrivacySettingsScreen].
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Privacy & Legal')),
      body: SingleChildScrollView(
        child: PageContainer(
          maxWidth: 720,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HairlineCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PRIVACY POLICY (DATENSCHUTZERKLÄRUNG)',
                      style: AppTypography.microLabel(context),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'TODO(user): Replace this placeholder with your final '
                      'GDPR-compliant Privacy Policy before public launch.',
                      style: textTheme.titleSmall,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      '• Local-first by default: Soco works offline on mobile '
                      'and desktop without requiring an account.\n'
                      '• Zero third-party analytics, ad SDKs, or behavioral '
                      'trackers.\n'
                      '• Full data portability: Export and import your entire '
                      'barista library in JSON format at any time.\n'
                      '• Data deletion: Clear all local data in Settings, with '
                      'in-app cloud account deletion planned for synced '
                      'accounts (EU Frankfurt hosting).',
                      style: textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              HairlineCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('IMPRESSUM', style: AppTypography.microLabel(context)),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'TODO(user): Add your legally required Impressum details '
                      '(e.g. German § 5 DDG controller name, address, and '
                      'contact information) before publishing publicly.',
                      style: textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
