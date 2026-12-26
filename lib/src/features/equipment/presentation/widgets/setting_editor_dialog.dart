import 'package:material_ui/material_ui.dart';
import 'package:soco/src/core/theme/theme.dart';
import 'package:soco/src/features/equipment/domain/equipment_setting.dart';

/// Mutable form draft representing a custom equipment setting before save.
class EquipmentSettingDraft {
  /// Creates an [EquipmentSettingDraft].
  new({
    required this.id,
    required this.name,
    required this.valueType,
    required this.isPersisted,
    this.unit,
    this.options = const <String>[],
    this.defaultValue,
    this.createdAt,
  });

  /// Stable UUID preserved across edits.
  final String id;

  /// Setting label.
  final String name;

  /// Value type determining recipe input control and validation.
  final SettingValueType valueType;

  /// Whether this setting already existed in storage (triggers soft-delete
  /// confirmation copy when removed).
  final bool isPersisted;

  /// Optional display unit label.
  final String? unit;

  /// Choice options when [valueType] is [SettingValueType.choice].
  final List<String> options;

  /// Optional default pre-fill value.
  final String? defaultValue;

  /// Original creation timestamp if persisted.
  final DateTime? createdAt;
}

/// Shows a dialog to add or edit a user-defined [EquipmentSettingDraft].
Future<EquipmentSettingDraft?> showSettingEditorDialog({
  required BuildContext context,
  required String id,
  EquipmentSettingDraft? initial,
}) {
  return showDialog<EquipmentSettingDraft>(
    context: context,
    builder: (context) => _SettingEditorDialog(id: id, initial: initial),
  );
}

class _SettingEditorDialog extends StatefulWidget {
  const new({required this.id, this.initial});

  final String id;
  final EquipmentSettingDraft? initial;

  @override
  State<_SettingEditorDialog> createState() => _SettingEditorDialogState();
}

class _SettingEditorDialogState extends State<_SettingEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _unitController;
  late final TextEditingController _optionsController;
  late final TextEditingController _defaultController;
  late SettingValueType _valueType;
  String? _boolDefault;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _nameController = TextEditingController(text: initial?.name ?? '');
    _unitController = TextEditingController(text: initial?.unit ?? '');
    _optionsController = TextEditingController(
      text: initial?.options.join(', ') ?? '',
    );
    _valueType = initial?.valueType ?? SettingValueType.number;
    _boolDefault = _valueType == SettingValueType.boolean
        ? initial?.defaultValue
        : null;
    _defaultController = TextEditingController(
      text: _valueType == SettingValueType.boolean
          ? ''
          : (initial?.defaultValue ?? ''),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _unitController.dispose();
    _optionsController.dispose();
    _defaultController.dispose();
    super.dispose();
  }

  List<String> _parsedOptions() {
    return _optionsController.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toSet()
        .toList();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final options = _valueType == SettingValueType.choice
        ? _parsedOptions()
        : const <String>[];
    final rawUnit = _unitController.text.trim();
    final rawDefault = _valueType == SettingValueType.boolean
        ? _boolDefault
        : _defaultController.text.trim();

    final draft = EquipmentSettingDraft(
      id: widget.initial?.id ?? widget.id,
      name: _nameController.text.trim(),
      valueType: _valueType,
      isPersisted: widget.initial?.isPersisted ?? false,
      unit: rawUnit.isEmpty ? null : rawUnit,
      options: options,
      defaultValue: (rawDefault == null || rawDefault.isEmpty)
          ? null
          : rawDefault,
      createdAt: widget.initial?.createdAt,
    );
    Navigator.of(context).pop(draft);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initial != null;

    return AlertDialog(
      title: Text(isEditing ? 'Edit Custom Setting' : 'Add Custom Setting'),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Setting name',
                    hintText: 'e.g. Grind Setting, Boiler Temp, Pre-infusion',
                  ),
                  textInputAction: TextInputAction.next,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Enter a setting name.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                DropdownButtonFormField<SettingValueType>(
                  initialValue: _valueType,
                  decoration: const InputDecoration(labelText: 'Value type'),
                  items: [
                    for (final type in SettingValueType.values)
                      DropdownMenuItem(value: type, child: Text(type.label)),
                  ],
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() {
                      _valueType = value;
                      _boolDefault = null;
                      _defaultController.clear();
                    });
                  },
                ),
                if (_valueType != SettingValueType.boolean) ...[
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: _unitController,
                    decoration: const InputDecoration(
                      labelText: 'Unit (optional)',
                      hintText: 'e.g. °C, bar, s, clicks, RPM',
                    ),
                    textInputAction: TextInputAction.next,
                  ),
                ],
                if (_valueType == SettingValueType.choice) ...[
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: _optionsController,
                    decoration: const InputDecoration(
                      labelText: 'Options (comma-separated)',
                      hintText: 'e.g. Low, Medium, High',
                    ),
                    onChanged: (_) => setState(() {}),
                    validator: (_) {
                      if (_parsedOptions().isEmpty) {
                        return 'Enter at least one option separated by commas.';
                      }
                      return null;
                    },
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                if (_valueType == SettingValueType.boolean)
                  DropdownButtonFormField<String?>(
                    initialValue: _boolDefault,
                    decoration: const InputDecoration(
                      labelText: 'Default value (optional)',
                    ),
                    items: const [
                      DropdownMenuItem(child: Text('None')),
                      DropdownMenuItem(value: 'true', child: Text('Yes')),
                      DropdownMenuItem(value: 'false', child: Text('No')),
                    ],
                    onChanged: (val) => setState(() => _boolDefault = val),
                  )
                else if (_valueType == SettingValueType.choice)
                  DropdownButtonFormField<String?>(
                    initialValue:
                        _parsedOptions().contains(
                          _defaultController.text.trim(),
                        )
                        ? _defaultController.text.trim()
                        : null,
                    decoration: const InputDecoration(
                      labelText: 'Default choice (optional)',
                    ),
                    items: [
                      const DropdownMenuItem(child: Text('None')),
                      for (final option in _parsedOptions())
                        DropdownMenuItem(value: option, child: Text(option)),
                    ],
                    onChanged: (val) {
                      setState(() {
                        _defaultController.text = val ?? '';
                      });
                    },
                  )
                else
                  TextFormField(
                    controller: _defaultController,
                    decoration: const InputDecoration(
                      labelText: 'Default value (optional)',
                      hintText: 'Pre-filled when attached to a recipe',
                    ),
                    keyboardType: switch (_valueType) {
                      SettingValueType.number =>
                        const TextInputType.numberWithOptions(decimal: true),
                      SettingValueType.integer => TextInputType.number,
                      _ => TextInputType.text,
                    },
                    validator: (value) {
                      final tempSetting = EquipmentSetting(
                        id: widget.id,
                        equipmentId: 'draft',
                        name: 'draft',
                        valueType: _valueType,
                        options: _parsedOptions(),
                        createdAt: DateTime.utc(2026),
                        updatedAt: DateTime.utc(2026),
                      );
                      return tempSetting.validateValueError(value);
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(isEditing ? 'Update Setting' : 'Add Setting'),
        ),
      ],
    );
  }
}
