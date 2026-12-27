import 'package:material_ui/material_ui.dart';
import 'package:soco/src/core/theme/theme.dart';
import 'package:soco/src/core/widgets/widgets.dart';

/// Mutable form draft for a lightweight recipe extra field (`label` + `value`).
class ExtraFieldDraft {
  /// Creates an [ExtraFieldDraft].
  new({
    required this.id,
    required this.label,
    required this.value,
    this.createdAt,
  });

  /// Stable UUID for this extra field row.
  final String id;

  /// Freeform field label (e.g. `WDT`, `Paper filter`, `Bloom`).
  String label;

  /// Freeform field value.
  String value;

  /// Original creation timestamp if persisted.
  final DateTime? createdAt;
}

/// Inline editor for adding, editing, reordering, and removing lightweight
/// freeform `recipe_extra_fields`.
class RecipeExtraFieldsEditor extends StatelessWidget {
  /// Creates a [RecipeExtraFieldsEditor].
  const new({
    required this.fields,
    required this.onAdd,
    required this.onMoveUp,
    required this.onMoveDown,
    required this.onRemove,
    required this.onChanged,
    super.key,
  });

  /// Ordered draft rows.
  final List<ExtraFieldDraft> fields;

  /// Adds a new blank row.
  final VoidCallback onAdd;

  /// Moves row at index up.
  final ValueChanged<int> onMoveUp;

  /// Moves row at index down.
  final ValueChanged<int> onMoveDown;

  /// Removes row at index.
  final ValueChanged<int> onRemove;

  /// Called when any label or value changes.
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              Text('EXTRA DETAILS', style: AppTypography.microLabel(context)),
              OutlinedButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add field'),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        if (fields.isEmpty)
          HairlineCard(
            backgroundColor: colors.surfaceMuted,
            child: Text('No extra fields added.', style: textTheme.bodyMedium),
          )
        else
          Column(
            children: [
              for (var i = 0; i < fields.length; i++) ...[
                if (i > 0) const SizedBox(height: AppSpacing.sm),
                HairlineCard(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    children: [
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final labelField = TextFormField(
                            key: ValueKey('extra-label-${fields[i].id}'),
                            initialValue: fields[i].label,
                            decoration: const InputDecoration(
                              labelText: 'Label',
                              hintText: 'e.g. WDT, Paper filter, Bloom',
                            ),
                            textInputAction: TextInputAction.next,
                            onChanged: (v) {
                              fields[i].label = v;
                              onChanged();
                            },
                            validator: (v) {
                              final hasVal = fields[i].value.trim().isNotEmpty;
                              if (hasVal && (v == null || v.trim().isEmpty)) {
                                return 'Enter a label.';
                              }
                              return null;
                            },
                          );
                          final valueField = TextFormField(
                            key: ValueKey('extra-value-${fields[i].id}'),
                            initialValue: fields[i].value,
                            decoration: const InputDecoration(
                              labelText: 'Value',
                              hintText: 'e.g. Yes, Bottom, 45g / 30s',
                            ),
                            textInputAction: TextInputAction.done,
                            onChanged: (v) {
                              fields[i].value = v;
                              onChanged();
                            },
                            validator: (v) {
                              final hasLabel = fields[i].label
                                  .trim()
                                  .isNotEmpty;
                              if (hasLabel && (v == null || v.trim().isEmpty)) {
                                return 'Enter a value.';
                              }
                              return null;
                            },
                          );

                          if (constraints.maxWidth < 420) {
                            return Column(
                              children: [
                                labelField,
                                const SizedBox(height: AppSpacing.sm),
                                valueField,
                              ],
                            );
                          }

                          return Row(
                            children: [
                              Expanded(child: labelField),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(child: valueField),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      SizedBox(
                        width: double.infinity,
                        child: Wrap(
                          alignment: WrapAlignment.end,
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          children: [
                            IconButton(
                              onPressed: i > 0 ? () => onMoveUp(i) : null,
                              tooltip: 'Move field up',
                              icon: const Icon(Icons.arrow_upward),
                            ),
                            IconButton(
                              onPressed: i < fields.length - 1
                                  ? () => onMoveDown(i)
                                  : null,
                              tooltip: 'Move field down',
                              icon: const Icon(Icons.arrow_downward),
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            IconButton(
                              onPressed: () => onRemove(i),
                              tooltip: 'Remove extra field',
                              icon: Icon(
                                Icons.delete_outline,
                                color: colors.danger,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
      ],
    );
  }
}
