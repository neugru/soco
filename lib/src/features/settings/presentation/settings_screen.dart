import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:soco/src/core/domain/app_failure.dart';
import 'package:soco/src/core/domain/sync_status.dart';
import 'package:soco/src/core/providers/repository_providers.dart';
import 'package:soco/src/core/theme/theme.dart';
import 'package:soco/src/core/widgets/widgets.dart';
import 'package:soco/src/features/settings/domain/export_bundle.dart';

/// Settings and data ownership screen supporting theme selection, JSON
/// export/import with schema validation, two-step local data wipe, and
/// account/privacy entry points.
class SettingsScreen extends ConsumerWidget {
  /// Creates the [SettingsScreen].
  const new({super.key});

  Future<void> _exportJson(BuildContext context, WidgetRef ref) async {
    final jsonText = await ref
        .read(exportImportRepositoryProvider)
        .exportJsonString();
    if (!context.mounted) return;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Export Soco Data (JSON)'),
        content: SizedBox(
          width: 480,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Portable schema v$kCurrentExportSchemaVersion JSON export '
                  'covering equipment, custom settings, beans, and recipes.',
                  style: Theme.of(dialogContext).textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.md),
                Container(
                  constraints: const BoxConstraints(maxHeight: 240),
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.of(dialogContext).surfaceMuted,
                    borderRadius: AppRadius.smAll,
                    border: AppRadius.hairlineBorder(
                      AppColors.of(dialogContext).border,
                    ),
                  ),
                  child: SingleChildScrollView(
                    child: SelectableText(
                      jsonText,
                      style: AppTypography.metricSmall(dialogContext),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
          OutlinedButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: jsonText));
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('JSON copied to clipboard.')),
                );
              }
            },
            icon: const Icon(Icons.copy_outlined, size: 18),
            label: const Text('Copy JSON'),
          ),
          FilledButton.icon(
            onPressed: () async {
              await SharePlus.instance.share(
                ShareParams(text: jsonText, subject: 'Soco Export (JSON)'),
              );
            },
            icon: const Icon(Icons.share_outlined, size: 18),
            label: const Text('Share'),
          ),
        ],
      ),
    );
  }

  Future<void> _pickJsonFile(BuildContext context, WidgetRef ref) async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['json'],
    );
    if (files.isEmpty) return;
    final bytes = await files.single.readAsBytes();
    final rawJson = utf8.decode(bytes);
    if (context.mounted) {
      await _validateAndConfirmImport(context, ref, rawJson);
    }
  }

  Future<void> _openPasteImportDialog(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final rawJson = await showDialog<String>(
      context: context,
      builder: (_) => const _PasteJsonImportDialog(),
    );
    if (rawJson == null || rawJson.trim().isEmpty || !context.mounted) return;
    await _validateAndConfirmImport(context, ref, rawJson);
  }

  Future<void> _validateAndConfirmImport(
    BuildContext context,
    WidgetRef ref,
    String rawJson,
  ) async {
    final repo = ref.read(exportImportRepositoryProvider);
    final ExportBundle bundle;
    try {
      bundle = repo.validateAndParseJson(rawJson);
    } on AppFailure catch (failure) {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Invalid Export File'),
          content: Text(failure.message),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      return;
    }

    final summary = bundle.toSummary();
    if (!context.mounted) return;

    final strategy = await showDialog<ImportStrategy>(
      context: context,
      builder: (dialogContext) {
        final colors = AppColors.of(dialogContext);
        return AlertDialog(
          title: const Text('Confirm JSON Import'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Validated backup contains:'),
              const SizedBox(height: AppSpacing.md),
              Text(
                '• Equipment: ${summary.equipmentCount}\n'
                '• Custom settings: ${summary.equipmentSettingsCount}\n'
                '• Beans: ${summary.beansCount}\n'
                '• Recipes: ${summary.recipesCount}\n'
                '• Extra fields: ${summary.recipeExtraFieldsCount}',
                style: AppTypography.metricSmall(dialogContext),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Choose Merge to keep existing records, or Replace to replace '
                'current local data with this backup.',
                style: Theme.of(dialogContext).textTheme.bodyMedium,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            OutlinedButton(
              onPressed: () =>
                  Navigator.of(dialogContext).pop(ImportStrategy.merge),
              child: const Text('Merge'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: colors.danger,
                foregroundColor: colors.surface,
              ),
              onPressed: () =>
                  Navigator.of(dialogContext).pop(ImportStrategy.replace),
              child: const Text('Replace'),
            ),
          ],
        );
      },
    );

    if (strategy == null || !context.mounted) return;
    await repo.importJsonString(rawJson, strategy: strategy);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Imported ${summary.recipesCount} recipes, '
            '${summary.equipmentCount} equipment, '
            '${summary.beansCount} beans.',
          ),
        ),
      );
    }
  }

  Future<void> _clearAllLocalData(BuildContext context, WidgetRef ref) async {
    final step1 = await showConfirmDialog(
      context: context,
      title: 'Clear all local data?',
      message:
          'This removes all recipes, equipment, custom settings, and beans '
          'stored on this device. Export a JSON backup first if you want a '
          'copy.',
      confirmLabel: 'Continue',
      isDestructive: true,
    );
    if (!step1 || !context.mounted) return;

    final step2 = await showConfirmDialog(
      context: context,
      title: 'Confirm permanent wipe',
      message:
          'Are you sure you want to permanently erase all local Soco data?',
      confirmLabel: 'Erase Everything',
      isDestructive: true,
    );
    if (!step2 || !context.mounted) return;

    await ref.read(exportImportRepositoryProvider).clearAllLocalData();
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('All local data cleared.')));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeControllerProvider);
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SingleChildScrollView(
        child: PageContainer(
          maxWidth: 760,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('APPEARANCE', style: AppTypography.microLabel(context)),
              const SizedBox(height: AppSpacing.sm),
              HairlineCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Theme Mode', style: textTheme.titleSmall),
                    const SizedBox(height: AppSpacing.md),
                    SegmentedButton<ThemeMode>(
                      segments: const [
                        ButtonSegment(
                          value: ThemeMode.system,
                          label: Text('System'),
                          icon: Icon(Icons.brightness_auto_outlined),
                        ),
                        ButtonSegment(
                          value: ThemeMode.light,
                          label: Text('Light'),
                          icon: Icon(Icons.light_mode_outlined),
                        ),
                        ButtonSegment(
                          value: ThemeMode.dark,
                          label: Text('Dark'),
                          icon: Icon(Icons.dark_mode_outlined),
                        ),
                      ],
                      selected: {themeMode},
                      onSelectionChanged: (selection) {
                        ref
                            .read(themeModeControllerProvider.notifier)
                            .select(selection.first);
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text('DATA OWNERSHIP', style: AppTypography.microLabel(context)),
              const SizedBox(height: AppSpacing.sm),
              HairlineCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.download_outlined),
                      title: const Text('Export Data (JSON)'),
                      subtitle: const Text(
                        'Portable backup of equipment, settings, beans, and '
                        'recipes',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _exportJson(context, ref),
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.upload_file_outlined),
                      title: const Text('Import JSON File'),
                      subtitle: const Text(
                        'Pick a .json backup file to merge or replace data',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _pickJsonFile(context, ref),
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.paste_outlined),
                      title: const Text('Import JSON from Text'),
                      subtitle: const Text(
                        'Paste JSON directly for quick import and validation',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _openPasteImportDialog(context, ref),
                    ),
                    const Divider(),
                    ListTile(
                      leading: Icon(
                        Icons.delete_forever_outlined,
                        color: colors.danger,
                      ),
                      title: Text(
                        'Clear All Local Data',
                        style: textTheme.bodyLarge?.copyWith(
                          color: colors.danger,
                        ),
                      ),
                      subtitle: const Text(
                        'Permanently erase all local recipes, beans, and '
                        'equipment',
                      ),
                      onTap: () => _clearAllLocalData(context, ref),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                'ACCOUNT & PRIVACY',
                style: AppTypography.microLabel(context),
              ),
              const SizedBox(height: AppSpacing.sm),
              HairlineCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.sync_outlined),
                      title: const Text('Account & Sync'),
                      subtitle: const Text('Local-only mode active'),
                      trailing: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SyncStatusBadge(status: SyncStatus.localOnly),
                          SizedBox(width: AppSpacing.xs),
                          Icon(Icons.chevron_right),
                        ],
                      ),
                      onTap: () => context.go('/settings/account'),
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.privacy_tip_outlined),
                      title: const Text('Privacy Policy & Impressum'),
                      subtitle: const Text(
                        'GDPR data ownership, zero trackers, legal notice',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.go('/settings/privacy'),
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

class _PasteJsonImportDialog extends StatefulWidget {
  const new();

  @override
  State<_PasteJsonImportDialog> createState() => _PasteJsonImportDialogState();
}

class _PasteJsonImportDialogState extends State<_PasteJsonImportDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Import JSON Data'),
      content: SizedBox(
        width: 480,
        child: TextField(
          controller: _controller,
          maxLines: 8,
          decoration: const InputDecoration(
            labelText: 'Paste Soco JSON export',
            hintText: '{"schema_version": 1, ...}',
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_controller.text),
          child: const Text('Validate & Continue'),
        ),
      ],
    );
  }
}
