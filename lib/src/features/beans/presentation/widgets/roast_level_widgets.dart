import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:soco/src/core/theme/theme.dart';
import 'package:soco/src/features/beans/domain/roast_level.dart';

/// Displays a [RoastLevel] as five flat geometric coffee bean pictograms
/// following the Swiss / Industrial Minimal style.
class RoastLevelIndicator extends StatelessWidget {
  /// Creates a read-only 5-bean [RoastLevelIndicator].
  const new({
    required this.level,
    super.key,
    this.beanWidth = 10,
    this.beanHeight = 14,
    this.spacing = 4,
    this.showLabel = false,
  });

  /// Roast level to highlight (`1`-`5`).
  final RoastLevel level;

  /// Width of each bean glyph in logical pixels.
  final double beanWidth;

  /// Height of each bean glyph in logical pixels.
  final double beanHeight;

  /// Horizontal gap between adjacent bean glyphs.
  final double spacing;

  /// Whether to append the human-readable label (e.g. `Medium (3/5)`).
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final labelText = '${level.label} (${level.value}/5)';

    return Semantics(
      label: 'Roast level ${level.value} of 5, ${level.label}',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < RoastLevel.values.length; i++) ...[
            if (i > 0) SizedBox(width: spacing),
            _CoffeeBeanGlyph(
              filled: i < level.value,
              fillColor: colors.inkPrimary,
              outlineColor: colors.controlBorder,
              creaseColor: colors.surface,
              width: beanWidth,
              height: beanHeight,
            ),
          ],
          if (showLabel) ...[
            const SizedBox(width: AppSpacing.sm),
            Flexible(
              child: Text(
                labelText,
                style: AppTypography.metricSmall(context)
                    .copyWith(color: colors.inkSecondary),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Interactive 1-to-5 coffee bean selector for choosing an optional
/// [RoastLevel] on the bean form screen.
class RoastLevelPicker extends StatelessWidget {
  /// Creates a [RoastLevelPicker] with 48x48dp accessible tap targets.
  const new({
    required this.value,
    required this.onChanged,
    super.key,
    this.legacyText,
  });

  /// Currently selected roast level, or `null` when unset.
  final RoastLevel? value;

  /// Invoked when the user selects a level or clears the current selection.
  final ValueChanged<RoastLevel?> onChanged;

  /// Unrecognized legacy text preserved from an older bean record, if any.
  final String? legacyText;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final current = value;

    final statusText = current != null
        ? '${current.value}/5 · ${current.label}'
        : (legacyText != null && legacyText!.trim().isNotEmpty
              ? legacyText!.trim()
              : 'Not set');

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
              Text(
                'Roast level (optional)',
                style: textTheme.bodyMedium?.copyWith(color: colors.inkPrimary),
              ),
              Text(
                statusText,
                style: AppTypography.metricSmall(context)
                    .copyWith(color: current != null ? colors.accent : null),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xs,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: AppRadius.smAll,
            border: AppRadius.hairlineBorder(colors.controlBorder),
          ),
          child: Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    for (final level in RoastLevel.values)
                      _RoastBeanButton(
                        level: level,
                        isFilled:
                            current != null && level.value <= current.value,
                        isSelected: current == level,
                        onPressed: () {
                          // Tapping the active bean clears the optional field.
                          onChanged(current == level ? null : level);
                        },
                      ),
                  ],
                ),
              ),
              if (current != null)
                IconButton(
                  onPressed: () => onChanged(null),
                  tooltip: 'Clear roast level',
                  constraints: const BoxConstraints(
                    minWidth: AppSpacing.minTapTarget,
                    minHeight: AppSpacing.minTapTarget,
                  ),
                  icon: Icon(Icons.close, size: 18, color: colors.inkSecondary),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RoastBeanButton extends StatelessWidget {
  const new({
    required this.level,
    required this.isFilled,
    required this.isSelected,
    required this.onPressed,
  });

  final RoastLevel level;
  final bool isFilled;
  final bool isSelected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Semantics(
      button: true,
      selected: isSelected,
      label: 'Roast level ${level.value} of 5, ${level.label}',
      excludeSemantics: true,
      child: Tooltip(
        message: '${level.value}/5 · ${level.label}',
        child: SizedBox(
          width: AppSpacing.minTapTarget,
          height: AppSpacing.minTapTarget,
          child: TextButton(
            onPressed: onPressed,
            style:
                TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(
                    AppSpacing.minTapTarget,
                    AppSpacing.minTapTarget,
                  ),
                  backgroundColor: isSelected ? colors.accentSubtle : null,
                  shape: RoundedRectangleBorder(borderRadius: AppRadius.smAll),
                ).copyWith(
                  side: WidgetStateProperty.resolveWith((states) {
                    if (states.contains(WidgetState.focused)) {
                      return AppRadius.focusSide(colors.focusRing);
                    }
                    if (isSelected) {
                      return AppRadius.hairlineSide(colors.accent);
                    }
                    return BorderSide.none;
                  }),
                ),
            child: _CoffeeBeanGlyph(
              filled: isFilled,
              fillColor: isSelected ? colors.accent : colors.inkPrimary,
              outlineColor: colors.controlBorder,
              creaseColor: isSelected ? colors.accentSubtle : colors.surface,
              width: 15,
              height: 21,
            ),
          ),
        ),
      ),
    );
  }
}

class _CoffeeBeanGlyph extends StatelessWidget {
  const new({
    required this.filled,
    required this.fillColor,
    required this.outlineColor,
    required this.creaseColor,
    required this.width,
    required this.height,
  });

  final bool filled;
  final Color fillColor;
  final Color outlineColor;
  final Color creaseColor;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: _CoffeeBeanPainter(
          filled: filled,
          fillColor: fillColor,
          outlineColor: outlineColor,
          creaseColor: creaseColor,
        ),
      ),
    );
  }
}

class _CoffeeBeanPainter extends CustomPainter {
  const new({
    required this.filled,
    required this.fillColor,
    required this.outlineColor,
    required this.creaseColor,
  });

  final bool filled;
  final Color fillColor;
  final Color outlineColor;
  final Color creaseColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final strokeWidth = (size.width * 0.12).clamp(1.1, 1.6);

    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..rotate(math.pi / 7);

    final rect = Rect.fromCenter(
      center: Offset.zero,
      width: size.width - strokeWidth,
      height: size.height - strokeWidth,
    );

    if (filled) {
      canvas.drawOval(rect, Paint()..color = fillColor);
    } else {
      canvas.drawOval(
        rect,
        Paint()
          ..color = outlineColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth,
      );
    }

    // Center S-crease matching a roasted coffee bean pictogram.
    final creaseHalfH = rect.height * 0.42;
    final curveOffset = rect.width * 0.18;
    final creasePath = Path()
      ..moveTo(0, -creaseHalfH)
      ..cubicTo(
        -curveOffset,
        -creaseHalfH * 0.3,
        curveOffset,
        creaseHalfH * 0.3,
        0,
        creaseHalfH,
      );

    canvas
      ..drawPath(
        creasePath,
        Paint()
          ..color = filled ? creaseColor : outlineColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.round,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_CoffeeBeanPainter oldDelegate) =>
      filled != oldDelegate.filled ||
      fillColor != oldDelegate.fillColor ||
      outlineColor != oldDelegate.outlineColor ||
      creaseColor != oldDelegate.creaseColor;
}
