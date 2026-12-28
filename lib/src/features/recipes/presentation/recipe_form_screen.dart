import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soco/src/core/domain/app_failure.dart';
import 'package:soco/src/core/domain/units.dart';
import 'package:soco/src/core/providers/repository_providers.dart';
import 'package:soco/src/core/theme/theme.dart';
import 'package:soco/src/core/widgets/widgets.dart';
import 'package:soco/src/features/beans/domain/bean.dart';
import 'package:soco/src/features/beans/presentation/beans_providers.dart';
import 'package:soco/src/features/equipment/domain/equipment.dart';
import 'package:soco/src/features/equipment/domain/equipment_compatibility.dart';
import 'package:soco/src/features/equipment/domain/equipment_with_settings.dart';
import 'package:soco/src/features/equipment/presentation/equipment_providers.dart';
import 'package:soco/src/features/recipes/domain/recipe.dart';
import 'package:soco/src/features/recipes/domain/recipe_detail.dart';
import 'package:soco/src/features/recipes/domain/recipe_extra_field.dart';
import 'package:soco/src/features/recipes/domain/recipe_setting_value.dart';
import 'package:soco/src/features/recipes/presentation/recipes_providers.dart';
import 'package:soco/src/features/recipes/presentation/widgets/recipe_equipment_picker.dart';
import 'package:soco/src/features/recipes/presentation/widgets/recipe_extra_fields_editor.dart';
import 'package:soco/src/features/recipes/presentation/widgets/recipe_setting_inputs.dart';

/// Add/Edit recipe form featuring permanent nullable Dose/Yield/Time inputs
/// with live ratio preview, optional bean selector, hard-blocking equipment
/// compatibility picker, dynamic custom equipment setting inputs, and freeform
/// extra fields.
class RecipeFormScreen extends ConsumerStatefulWidget {
  /// Creates a [RecipeFormScreen].
  const new({super.key, this.recipeId, this.initialBeanId});

  /// Recipe UUID when editing an existing recipe.
  final String? recipeId;

  /// Optional bean UUID pre-selected from `?beanId=...` when creating a recipe.
  final String? initialBeanId;

  @override
  ConsumerState<RecipeFormScreen> createState() => _RecipeFormScreenState();
}

class _RecipeFormScreenState extends ConsumerState<RecipeFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _doseController = TextEditingController();
  final _yieldController = TextEditingController();
  final _timeController = TextEditingController();
  final _notesController = TextEditingController();

  String? _selectedBeanId;
  bool _favorite = false;
  final List<Equipment> _selectedEquipment = <Equipment>[];
  final Map<String, String> _settingValues = <String, String>{};
  final Map<String, String> _existingValueRowIds = <String, String>{};
  final Map<String, DateTime> _existingValueCreatedAt = <String, DateTime>{};
  final Map<String, List<RecipeConfiguredSetting>> _historicalByEquipment =
      <String, List<RecipeConfiguredSetting>>{};
  final List<ExtraFieldDraft> _extraFields = <ExtraFieldDraft>[];

  Recipe? _existingRecipe;
  bool _hydrated = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _selectedBeanId = widget.initialBeanId;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _doseController.dispose();
    _yieldController.dispose();
    _timeController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _hydrate(RecipeDetail detail) {
    if (_hydrated) return;
    _hydrated = true;
    final recipe = detail.recipe;
    _existingRecipe = recipe;
    _titleController.text = recipe.title;
    _doseController.text = recipe.doseG == null ? '' : recipe.doseG.toString();
    _yieldController.text = recipe.yieldG == null
        ? ''
        : recipe.yieldG.toString();
    _timeController.text = recipe.targetTimeS == null
        ? ''
        : recipe.targetTimeS.toString();
    _notesController.text = recipe.notes ?? '';
    _selectedBeanId = recipe.beanId;
    _favorite = recipe.favorite;

    _selectedEquipment.clear();
    _settingValues.clear();
    _existingValueRowIds.clear();
    _existingValueCreatedAt.clear();
    _historicalByEquipment.clear();

    for (final eqDetail in detail.equipmentDetails) {
      final eq = eqDetail.equipment;
      if (eq != null) {
        _selectedEquipment.add(eq);
      }
      for (final configured in eqDetail.configuredSettings) {
        final sv = configured.settingValue;
        _existingValueRowIds[sv.settingId] = sv.id;
        _existingValueCreatedAt[sv.settingId] = sv.createdAt;
        if (configured.isSettingDeleted) {
          _historicalByEquipment
              .putIfAbsent(sv.equipmentId, () => [])
              .add(configured);
        } else {
          _settingValues[sv.settingId] = sv.value;
        }
      }
    }

    _extraFields
      ..clear()
      ..addAll(
        detail.extraFields.map(
          (f) => ExtraFieldDraft(
            id: f.id,
            label: f.label,
            value: f.value,
            createdAt: f.createdAt,
          ),
        ),
      );
  }

  void _attachEquipment(EquipmentWithSettings entry) {
    final check = EquipmentCompatibility.checkCandidate(
      selected: _selectedEquipment,
      candidate: entry.equipment,
    );
    if (!check.isAllowed) return;

    setState(() {
      _selectedEquipment.add(entry.equipment);
      for (final setting in entry.settings) {
        if (!_settingValues.containsKey(setting.id) &&
            setting.defaultValue != null &&
            setting.defaultValue!.trim().isNotEmpty) {
          _settingValues[setting.id] = setting.defaultValue!.trim();
        }
      }
    });
  }

  void _detachEquipment(String equipmentId) {
    setState(() {
      _selectedEquipment.removeWhere((e) => e.id == equipmentId);
      _historicalByEquipment.remove(equipmentId);
    });
  }

  double? _parseOptionalDouble(TextEditingController c) {
    final text = c.text.trim();
    if (text.isEmpty) return null;
    return double.tryParse(text);
  }

  int? _parseOptionalInt(TextEditingController c) {
    final text = c.text.trim();
    if (text.isEmpty) return null;
    return int.tryParse(text);
  }

  Future<void> _save(List<EquipmentWithSettings> allEquipment) async {
    if (!_formKey.currentState!.validate() || _saving) return;
    setState(() => _saving = true);

    try {
      final ids = ref.read(idGeneratorProvider);
      final now = DateTime.now().toUtc();
      final recipeId = _existingRecipe?.id ?? ids.newId();
      final notes = _notesController.text.trim();

      final recipe = Recipe(
        id: recipeId,
        userId: _existingRecipe?.userId,
        beanId: _selectedBeanId,
        title: _titleController.text.trim(),
        doseG: _parseOptionalDouble(_doseController),
        yieldG: _parseOptionalDouble(_yieldController),
        targetTimeS: _parseOptionalInt(_timeController),
        favorite: _favorite,
        notes: notes.isEmpty ? null : notes,
        createdAt: _existingRecipe?.createdAt ?? now,
        updatedAt: now,
      );

      final equipmentMap = {
        for (final entry in allEquipment) entry.equipment.id: entry,
      };
      final valueEntities = <RecipeSettingValue>[];

      for (final eq in _selectedEquipment) {
        final activeDefs = equipmentMap[eq.id]?.settings ?? const [];
        for (final setting in activeDefs) {
          final raw = _settingValues[setting.id]?.trim();
          if (raw == null || raw.isEmpty) continue;
          valueEntities.add(
            RecipeSettingValue(
              id: _existingValueRowIds[setting.id] ?? ids.newId(),
              userId: recipe.userId,
              recipeId: recipeId,
              equipmentId: eq.id,
              settingId: setting.id,
              value: raw,
              settingNameSnapshot: setting.name,
              unitSnapshot: setting.unit,
              createdAt: _existingValueCreatedAt[setting.id] ?? now,
              updatedAt: now,
            ),
          );
        }

        final historical = _historicalByEquipment[eq.id] ?? const [];
        for (final item in historical) {
          valueEntities.add(
            item.settingValue.copyWith(recipeId: recipeId, updatedAt: now),
          );
        }
      }

      final extraEntities = <RecipeExtraField>[];
      var sortIndex = 0;
      for (final draft in _extraFields) {
        final label = draft.label.trim();
        final value = draft.value.trim();
        if (label.isEmpty && value.isEmpty) continue;
        extraEntities.add(
          RecipeExtraField(
            id: draft.id,
            userId: recipe.userId,
            recipeId: recipeId,
            label: label,
            value: value,
            sortOrder: sortIndex++,
            createdAt: draft.createdAt ?? now,
            updatedAt: now,
          ),
        );
      }

      await ref
          .read(recipeRepositoryProvider)
          .saveDetail(
            recipe: recipe,
            selectedEquipment: List<Equipment>.unmodifiable(_selectedEquipment),
            settingValues: valueEntities,
            extraFields: extraEntities,
          );

      if (mounted) {
        context.go('/recipes/$recipeId');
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
    final isEditing = widget.recipeId != null;
    final equipmentAsync = ref.watch(
      equipmentListWithSettingsProvider(includeArchived: true),
    );
    final beansAsync = ref.watch(beansListProvider(includeArchived: true));

    if (isEditing && !_hydrated) {
      final detailAsync = ref.watch(recipeDetailProvider(widget.recipeId!));
      return Scaffold(
        appBar: AppBar(title: const Text('Edit recipe')),
        body: AsyncValueWidget<RecipeDetail?>(
          value: detailAsync,
          loadingLabel: 'Loading recipe...',
          errorMessage: 'Unable to load recipe.',
          onRetry: () => ref.invalidate(recipeDetailProvider(widget.recipeId!)),
          data: (detail) {
            if (detail == null) {
              return EmptyStateView(
                icon: Icons.menu_book_outlined,
                title: 'Recipe not found',
                subtitle: 'This recipe may have been deleted.',
                actionLabel: 'Back to recipes',
                onAction: () => context.go('/recipes'),
              );
            }
            _hydrate(detail);
            return _buildForm(
              isEditing: true,
              equipmentAsync: equipmentAsync,
              beansAsync: beansAsync,
            );
          },
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit recipe' : 'New recipe')),
      body: _buildForm(
        isEditing: isEditing,
        equipmentAsync: equipmentAsync,
        beansAsync: beansAsync,
      ),
    );
  }

  Widget _buildForm({
    required bool isEditing,
    required AsyncValue<List<EquipmentWithSettings>> equipmentAsync,
    required AsyncValue<List<Bean>> beansAsync,
  }) {
    final colors = AppColors.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final allEquipment =
        equipmentAsync.asData?.value ?? const <EquipmentWithSettings>[];
    final selectedEquipmentIds = _selectedEquipment.map((e) => e.id).toSet();
    final selectableEquipment = allEquipment
        .where(
          (entry) =>
              !entry.equipment.archived ||
              selectedEquipmentIds.contains(entry.equipment.id),
        )
        .toList();
    final allBeans = beansAsync.asData?.value ?? const <Bean>[];
    final selectableBeans = allBeans
        .where((b) => !b.archived || b.id == _selectedBeanId)
        .toList();
    final resolvedBeanId = selectableBeans.any((b) => b.id == _selectedBeanId)
        ? _selectedBeanId
        : null;

    final equipmentById = {
      for (final entry in allEquipment) entry.equipment.id: entry,
    };

    final liveRatio = Units.formatRatioOrDash(
      _parseOptionalDouble(_doseController),
      _parseOptionalDouble(_yieldController),
    );

    return SingleChildScrollView(
      padding: EdgeInsets.only(bottom: bottomInset + AppSpacing.xxl),
      child: PageContainer(
        maxWidth: 800,
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HairlineCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _titleController,
                            decoration: const InputDecoration(
                              labelText: 'Recipe title',
                              hintText: 'e.g. Morning Espresso, V60 1:16',
                            ),
                            textInputAction: TextInputAction.next,
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Enter a recipe title.'
                                : null,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        IconButton(
                          onPressed: () =>
                              setState(() => _favorite = !_favorite),
                          tooltip: _favorite
                              ? 'Unmark favorite'
                              : 'Mark as favorite',
                          icon: Icon(
                            _favorite ? Icons.star : Icons.star_outline,
                            color: _favorite
                                ? colors.accent
                                : colors.inkSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    SocoSelectField<String?>(
                      key: ValueKey(
                        'recipe-bean-field-${resolvedBeanId ?? 'none'}',
                      ),
                      value: resolvedBeanId,
                      labelText: 'Bean (optional)',
                      items: [
                        const SocoSelectItem<String?>(
                          value: null,
                          label: 'No bean linked',
                        ),
                        for (final bean in selectableBeans)
                          SocoSelectItem<String?>(
                            value: bean.id,
                            label: bean.archived
                                ? '${bean.displayLabel} (archived)'
                                : bean.displayLabel,
                          ),
                      ],
                      onChanged: (val) => setState(() => _selectedBeanId = val),
                    ),
                    if (beansAsync.hasError) ...[
                      const SizedBox(height: AppSpacing.sm),
                      _InlineLoadError(
                        message: 'Unable to load beans.',
                        onRetry: () => ref.invalidate(
                          beansListProvider(includeArchived: true),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              HairlineCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: AppSpacing.md,
                        runSpacing: AppSpacing.xs,
                        children: [
                          Text(
                            'CORE METRICS',
                            style: AppTypography.microLabel(context),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'RATIO',
                                style: AppTypography.microLabel(context),
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Text(
                                liveRatio,
                                style: AppTypography.metricMedium(
                                  context,
                                  color: colors.accent,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final doseField = TextFormField(
                          controller: _doseController,
                          decoration: const InputDecoration(
                            labelText: 'Dose (g)',
                            hintText: '18.0',
                          ),
                          textInputAction: TextInputAction.next,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          onChanged: (_) => setState(() {}),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) return null;
                            final n = double.tryParse(v.trim());
                            if (n == null || n <= 0) return 'Must be > 0';
                            return null;
                          },
                        );
                        final yieldField = TextFormField(
                          controller: _yieldController,
                          decoration: const InputDecoration(
                            labelText: 'Yield (g)',
                            hintText: '36.0',
                          ),
                          textInputAction: TextInputAction.next,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          onChanged: (_) => setState(() {}),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) return null;
                            final n = double.tryParse(v.trim());
                            if (n == null || n <= 0) return 'Must be > 0';
                            return null;
                          },
                        );
                        final timeField = TextFormField(
                          controller: _timeController,
                          decoration: const InputDecoration(
                            labelText: 'Time (s)',
                            hintText: '28',
                          ),
                          textInputAction: TextInputAction.next,
                          keyboardType: TextInputType.number,
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) return null;
                            final n = int.tryParse(v.trim());
                            if (n == null || n <= 0) return 'Whole > 0';
                            return null;
                          },
                        );

                        if (constraints.maxWidth < 420) {
                          return Column(
                            children: [
                              doseField,
                              const SizedBox(height: AppSpacing.md),
                              yieldField,
                              const SizedBox(height: AppSpacing.md),
                              timeField,
                            ],
                          );
                        }

                        return Row(
                          children: [
                            Expanded(child: doseField),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(child: yieldField),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(child: timeField),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              if (equipmentAsync.hasError) ...[
                _InlineLoadError(
                  message: 'Unable to load equipment list.',
                  onRetry: () => ref.invalidate(
                    equipmentListWithSettingsProvider(includeArchived: true),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
              RecipeEquipmentPicker(
                availableEquipment: selectableEquipment,
                selectedEquipment: _selectedEquipment,
                onAttach: _attachEquipment,
                onDetach: _detachEquipment,
              ),
              for (final eq in _selectedEquipment) ...[
                const SizedBox(height: AppSpacing.lg),
                RecipeSettingInputsSection(
                  equipment: eq,
                  activeSettings: equipmentById[eq.id]?.settings ?? const [],
                  valuesBySettingId: _settingValues,
                  historicalSettings: _historicalByEquipment[eq.id] ?? const [],
                  onValueChanged: (settingId, value) {
                    setState(() {
                      if (value == null || value.trim().isEmpty) {
                        _settingValues.remove(settingId);
                      } else {
                        _settingValues[settingId] = value;
                      }
                    });
                  },
                  onClearHistorical: (settingId) {
                    setState(() {
                      _historicalByEquipment[eq.id]?.removeWhere(
                        (item) => item.settingValue.settingId == settingId,
                      );
                    });
                  },
                ),
              ],
              const SizedBox(height: AppSpacing.xl),
              RecipeExtraFieldsEditor(
                fields: _extraFields,
                onAdd: () {
                  final newId = ref.read(idGeneratorProvider).newId();
                  setState(
                    () => _extraFields.add(
                      ExtraFieldDraft(id: newId, label: '', value: ''),
                    ),
                  );
                },
                onMoveUp: (index) {
                  if (index <= 0) return;
                  setState(() {
                    final item = _extraFields.removeAt(index);
                    _extraFields.insert(index - 1, item);
                  });
                },
                onMoveDown: (index) {
                  if (index >= _extraFields.length - 1) return;
                  setState(() {
                    final item = _extraFields.removeAt(index);
                    _extraFields.insert(index + 1, item);
                  });
                },
                onRemove: (index) =>
                    setState(() => _extraFields.removeAt(index)),
                onChanged: () {},
              ),
              const SizedBox(height: AppSpacing.xl),
              HairlineCard(
                child: TextFormField(
                  controller: _notesController,
                  decoration: const InputDecoration(
                    labelText: 'Notes (optional)',
                    hintText: 'Tasting impressions, puck prep, adjustments',
                  ),
                  maxLines: 4,
                ),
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
                                  ? '/recipes/${widget.recipeId}'
                                  : '/recipes',
                            ),
                      child: const Text('Cancel'),
                    ),
                    FilledButton(
                      onPressed: _saving ? null : () => _save(allEquipment),
                      child: Text(
                        _saving
                            ? 'Saving...'
                            : isEditing
                            ? 'Save changes'
                            : 'Save recipe',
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

class _InlineLoadError extends StatelessWidget {
  const new({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Icon(Icons.error_outline, size: 16, color: colors.danger),
        Text(
          message,
          style: textTheme.bodySmall?.copyWith(color: colors.danger),
        ),
        TextButton(onPressed: onRetry, child: const Text('Try again')),
      ],
    );
  }
}
