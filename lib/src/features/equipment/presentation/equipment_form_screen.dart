import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soco/src/core/domain/app_failure.dart';
import 'package:soco/src/core/providers/repository_providers.dart';
import 'package:soco/src/core/theme/theme.dart';
import 'package:soco/src/core/widgets/widgets.dart';
import 'package:soco/src/features/equipment/domain/equipment.dart';
import 'package:soco/src/features/equipment/domain/equipment_setting.dart';
import 'package:soco/src/features/equipment/domain/equipment_with_settings.dart';
import 'package:soco/src/features/equipment/presentation/equipment_providers.dart';
import 'package:soco/src/features/equipment/presentation/equipment_type_ui.dart';
import 'package:soco/src/features/equipment/presentation/widgets/custom_settings_builder.dart';
import 'package:soco/src/features/equipment/presentation/widgets/setting_editor_dialog.dart';

/// Add/Edit equipment screen featuring a blank-canvas custom settings builder
/// with zero forced preset settings.
class EquipmentFormScreen extends ConsumerStatefulWidget {
  /// Creates an [EquipmentFormScreen]. When [equipmentId] is `null`, a new
  /// blank equipment item is created.
  const new({super.key, this.equipmentId});

  /// Equipment UUID when editing an existing item.
  final String? equipmentId;

  @override
  ConsumerState<EquipmentFormScreen> createState() =>
      _EquipmentFormScreenState();
}

class _EquipmentFormScreenState extends ConsumerState<EquipmentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _notesController = TextEditingController();

  EquipmentType _type = EquipmentType.espressoMachine;
  final List<EquipmentSettingDraft> _settings = <EquipmentSettingDraft>[];
  Equipment? _existingEquipment;
  bool _hydrated = false;
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _hydrate(EquipmentWithSettings data) {
    if (_hydrated) return;
    _hydrated = true;
    _existingEquipment = data.equipment;
    _nameController.text = data.equipment.name;
    _notesController.text = data.equipment.notes ?? '';
    _type = data.equipment.type;
    _settings
      ..clear()
      ..addAll(
        data.settings.map(
          (s) => EquipmentSettingDraft(
            id: s.id,
            name: s.name,
            valueType: s.valueType,
            isPersisted: true,
            unit: s.unit,
            options: s.options,
            defaultValue: s.defaultValue,
            createdAt: s.createdAt,
          ),
        ),
      );
  }

  Future<void> _addSetting() async {
    final newId = ref.read(idGeneratorProvider).newId();
    final draft = await showSettingEditorDialog(context: context, id: newId);
    if (draft == null) return;
    setState(() => _settings.add(draft));
  }

  Future<void> _editSetting(int index) async {
    final current = _settings[index];
    final updated = await showSettingEditorDialog(
      context: context,
      id: current.id,
      initial: current,
    );
    if (updated == null) return;
    setState(() => _settings[index] = updated);
  }

  void _moveUp(int index) {
    if (index <= 0) return;
    setState(() {
      final item = _settings.removeAt(index);
      _settings.insert(index - 1, item);
    });
  }

  void _moveDown(int index) {
    if (index >= _settings.length - 1) return;
    setState(() {
      final item = _settings.removeAt(index);
      _settings.insert(index + 1, item);
    });
  }

  Future<void> _removeSetting(int index) async {
    final draft = _settings[index];
    if (draft.isPersisted) {
      final confirmed = await showConfirmDialog(
        context: context,
        title: 'Remove "${draft.name}"?',
        message:
            'This setting will be removed from new recipes. Existing recipes '
            'that saved a value will continue displaying it cleanly as a '
            'removed setting.',
        confirmLabel: 'Remove',
        isDestructive: true,
      );
      if (!confirmed) return;
    }
    setState(() => _settings.removeAt(index));
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _saving) return;
    setState(() => _saving = true);

    try {
      final ids = ref.read(idGeneratorProvider);
      final now = DateTime.now().toUtc();
      final equipmentId = _existingEquipment?.id ?? ids.newId();
      final notes = _notesController.text.trim();

      final equipment = Equipment(
        id: equipmentId,
        userId: _existingEquipment?.userId,
        name: _nameController.text.trim(),
        type: _type,
        notes: notes.isEmpty ? null : notes,
        archived: _existingEquipment?.archived ?? false,
        createdAt: _existingEquipment?.createdAt ?? now,
        updatedAt: now,
      );

      final settingEntities = [
        for (var i = 0; i < _settings.length; i++)
          EquipmentSetting(
            id: _settings[i].id,
            userId: equipment.userId,
            equipmentId: equipmentId,
            name: _settings[i].name,
            valueType: _settings[i].valueType,
            unit: _settings[i].unit,
            options: _settings[i].options,
            defaultValue: _settings[i].defaultValue,
            sortOrder: i,
            createdAt: _settings[i].createdAt ?? now,
            updatedAt: now,
          ),
      ];

      await ref
          .read(equipmentRepositoryProvider)
          .saveWithSettings(
            equipment: equipment,
            activeSettings: settingEntities,
          );

      if (mounted) {
        context.go('/equipment/$equipmentId');
      }
    } on AppFailure catch (failure) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(failure.message)));
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.equipmentId != null;

    if (isEditing && !_hydrated) {
      final asyncDetail = ref.watch(
        equipmentDetailProvider(widget.equipmentId!),
      );
      return Scaffold(
        appBar: AppBar(title: const Text('Edit equipment')),
        body: AsyncValueWidget<EquipmentWithSettings?>(
          value: asyncDetail,
          loadingLabel: 'Loading equipment...',
          errorMessage: 'Unable to load equipment.',
          onRetry: () =>
              ref.invalidate(equipmentDetailProvider(widget.equipmentId!)),
          data: (detail) {
            if (detail == null) {
              return EmptyStateView(
                icon: Icons.coffee_maker_outlined,
                title: 'Equipment not found',
                subtitle: 'This equipment item may have been deleted.',
                actionLabel: 'Back to equipment',
                onAction: () => context.go('/equipment'),
              );
            }
            _hydrate(detail);
            return _buildFormBody(isEditing: true);
          },
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit equipment' : 'New equipment'),
      ),
      body: _buildFormBody(isEditing: isEditing),
    );
  }

  Widget _buildFormBody({required bool isEditing}) {
    final colors = AppColors.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return SingleChildScrollView(
      padding: EdgeInsets.only(bottom: bottomInset + AppSpacing.xxl),
      child: PageContainer(
        maxWidth: 760,
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HairlineCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'EQUIPMENT DETAILS',
                      style: AppTypography.microLabel(context),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Name',
                        hintText: 'e.g. Lelit Mara X, Niche Zero, Hario V60',
                      ),
                      textInputAction: TextInputAction.next,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Enter an equipment name.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text('TYPE', style: AppTypography.microLabel(context)),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: [
                        for (final type in EquipmentType.values)
                          ChoiceChip(
                            avatar: Icon(
                              type.icon,
                              size: 16,
                              color: _type == type
                                  ? colors.accent
                                  : colors.inkSecondary,
                            ),
                            label: Text(type.label),
                            selected: _type == type,
                            onSelected: (_) => setState(() => _type = type),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    TextFormField(
                      controller: _notesController,
                      decoration: const InputDecoration(
                        labelText: 'Notes (optional)',
                        hintText: 'Burr type, basket size, calibration notes',
                      ),
                      maxLines: 3,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              CustomSettingsBuilder(
                settings: _settings,
                onAdd: _addSetting,
                onEdit: _editSetting,
                onMoveUp: _moveUp,
                onMoveDown: _moveDown,
                onRemove: _removeSetting,
              ),
              const SizedBox(height: AppSpacing.xl),
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.end,
                  spacing: AppSpacing.md,
                  runSpacing: AppSpacing.sm,
                  children: [
                    OutlinedButton(
                      onPressed: _saving
                          ? null
                          : () => context.go(
                              isEditing
                                  ? '/equipment/${widget.equipmentId}'
                                  : '/equipment',
                            ),
                      child: const Text('Cancel'),
                    ),
                    FilledButton(
                      onPressed: _saving ? null : _save,
                      child: Text(
                        _saving
                            ? 'Saving...'
                            : isEditing
                            ? 'Save changes'
                            : 'Save equipment',
                      ),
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
