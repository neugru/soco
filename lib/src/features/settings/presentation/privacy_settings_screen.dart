import 'package:material_ui/material_ui.dart';
import 'package:soco/src/core/theme/theme.dart';
import 'package:soco/src/core/widgets/widgets.dart';

/// GDPR Privacy Policy (*Datenschutzerklärung*) and *Impressum* placeholder
/// screen ready for legal copy before public release.
class PrivacySettingsScreen extends StatelessWidget {
  /// Renders legal policy placeholders and soco's local-first privacy summary.
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Privacy & legal')),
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
                    // TODO(user): Replace placeholder with final GDPR-compliant
                    // Privacy Policy before public launch.
                    Text(
                      'Placeholder: the final GDPR privacy policy will be '
                      'published here before public release.',
                      style: textTheme.titleSmall,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      '• Local-first by default: soco works offline on mobile '
                      'and desktop without requiring an account.\n'
                      '• Zero third-party analytics, ad SDKs, or behavioral '
                      'trackers.\n'
                      '• Full data portability: export and import your entire '
                      'barista library in JSON format at any time.\n'
                      '• Data deletion: clear all local data in Settings, with '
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
                    // TODO(user): Add legally required Impressum controller
                    // details (e.g. German § 5 DDG) before public launch.
                    Text(
                      'Placeholder: controller name, address, and contact '
                      'details (Impressum) will be published here before '
                      'public release.',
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
