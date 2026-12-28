import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soco/src/core/theme/theme.dart';

/// Single selectable option inside a [SocoSelectField].
@immutable
class SocoSelectItem<T> {
  /// Creates a [SocoSelectItem].
  const new({required this.value, required this.label, this.enabled = true});

  /// Option value emitted when selected.
  final T value;

  /// Human-readable single-line label rendered in the field and popover.
  final String label;

  /// Whether this option can be selected.
  final bool enabled;
}

/// Swiss / Industrial Minimal select field integrated with [Form] validation
/// and rendered with a flat hairline popover menu.
class SocoSelectField<T> extends FormField<T> {
  /// Creates a [SocoSelectField].
  new({
    required this.value,
    required this.items,
    required this.onChanged,
    this.labelText,
    this.hintText,
    this.suffixText,
    this.contentPadding,
    super.validator,
    super.autovalidateMode,
    super.key,
  }) : super(
         initialValue: value,
         enabled: onChanged != null && items.any((item) => item.enabled),
         builder: (rawState) {
           final state = rawState as _SocoSelectFieldState<T>;
           return state._buildField(rawState.context);
         },
       );

  /// Currently selected value.
  final T value;

  /// Ordered options displayed inside the popover menu.
  final List<SocoSelectItem<T>> items;

  /// Callback invoked when the user picks an option (`null` disables the
  /// control).
  final ValueChanged<T>? onChanged;

  /// Optional field label displayed by [InputDecorator].
  final String? labelText;

  /// Optional placeholder text shown when no option matches [value].
  final String? hintText;

  /// Optional trailing unit label displayed before the chevron icon.
  final String? suffixText;

  /// Optional override for [InputDecoration.contentPadding].
  final EdgeInsetsGeometry? contentPadding;

  @override
  FormFieldState<T> createState() => _SocoSelectFieldState<T>();
}

class _SocoSelectFieldState<T> extends FormFieldState<T> {
  static const double _maxMenuHeight = 320;

  final _menuController = MenuController();
  final _focusNode = FocusNode();
  final GlobalKey _anchorKey = GlobalKey();
  final List<FocusNode> _itemFocusNodes = <FocusNode>[];
  double? _menuWidth;
  bool _isHovered = false;

  @override
  SocoSelectField<T> get widget => super.widget as SocoSelectField<T>;

  bool get _isInteractive =>
      widget.onChanged != null && widget.items.any((item) => item.enabled);

  @override
  void initState() {
    super.initState();
    _syncItemFocusNodes();
  }

  @override
  void didUpdateWidget(SocoSelectField<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.items.length != oldWidget.items.length) {
      _syncItemFocusNodes();
    }
    if (widget.value != oldWidget.value) {
      setValue(widget.value);
    }
  }

  @override
  void dispose() {
    for (final node in _itemFocusNodes) {
      node.dispose();
    }
    _focusNode.dispose();
    super.dispose();
  }

  void _syncItemFocusNodes() {
    while (_itemFocusNodes.length < widget.items.length) {
      _itemFocusNodes.add(FocusNode());
    }
    while (_itemFocusNodes.length > widget.items.length) {
      _itemFocusNodes.removeLast().dispose();
    }
  }

  void _toggleMenu() {
    if (!_isInteractive) return;
    if (_menuController.isOpen) {
      _menuController.close();
    } else {
      _openMenu();
    }
  }

  void _openMenu({bool focusItem = false}) {
    if (!_isInteractive) return;
    final box = _anchorKey.currentContext?.findRenderObject() as RenderBox?;
    if (box != null && box.hasSize) {
      _menuWidth = box.size.width;
    }
    _focusNode.requestFocus();
    _menuController.open();
    setState(() {});
    if (focusItem) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _menuController.isOpen) {
          _focusInitialMenuItem();
        }
      });
    }
  }

  void _focusInitialMenuItem() {
    var targetIndex = -1;
    for (var i = 0; i < widget.items.length; i++) {
      if (widget.items[i].enabled && widget.items[i].value == value) {
        targetIndex = i;
        break;
      }
    }
    if (targetIndex == -1) {
      targetIndex = widget.items.indexWhere((item) => item.enabled);
    }
    if (targetIndex >= 0 && targetIndex < _itemFocusNodes.length) {
      _itemFocusNodes[targetIndex].requestFocus();
    }
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (!_isInteractive || event is! KeyDownEvent) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.escape && _menuController.isOpen) {
      _menuController.close();
      _focusNode.requestFocus();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowDown ||
        key == LogicalKeyboardKey.arrowUp) {
      if (_menuController.isOpen) {
        _focusInitialMenuItem();
      } else {
        _openMenu(focusItem: true);
      }
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.enter || key == LogicalKeyboardKey.space) {
      if (_menuController.isOpen) {
        _menuController.close();
      } else {
        _openMenu(focusItem: true);
      }
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  SocoSelectItem<T>? _findSelectedItem() {
    for (final item in widget.items) {
      if (item.value == value) {
        return item;
      }
    }
    return null;
  }

  Widget _buildField(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final isInteractive = _isInteractive;
    final selectedItem = _findSelectedItem();
    final isFocused = _focusNode.hasFocus || _menuController.isOpen;
    final displayText = selectedItem?.label ?? widget.hintText ?? '';
    final isEmpty = displayText.isEmpty;

    final effectiveDecoration = InputDecoration(
      labelText: widget.labelText,
      hintText: widget.hintText,
      errorText: errorText,
      enabled: isInteractive,
      contentPadding: widget.contentPadding,
      fillColor: !isInteractive
          ? colors.surfaceMuted
          : _isHovered && !isFocused
          ? Color.alphaBlend(colors.hoverOverlay, colors.surface)
          : colors.surface,
    ).applyDefaults(Theme.of(context).inputDecorationTheme);

    final menuStyle = MenuStyle(
      elevation: const WidgetStatePropertyAll(0),
      shadowColor: const WidgetStatePropertyAll(Colors.transparent),
      surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
      backgroundColor: WidgetStatePropertyAll(colors.surface),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(vertical: AppSpacing.xs),
      ),
      minimumSize: _menuWidth != null
          ? WidgetStatePropertyAll(Size(_menuWidth!, 0))
          : null,
      maximumSize: WidgetStatePropertyAll(
        Size(_menuWidth ?? double.infinity, _maxMenuHeight),
      ),
      side: WidgetStatePropertyAll(AppRadius.hairlineSide(colors.border)),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
      ),
    );

    return MenuAnchor(
      controller: _menuController,
      childFocusNode: _focusNode,
      crossAxisUnconstrained: false,
      useRootOverlay: true,
      alignmentOffset: const Offset(0, AppSpacing.xs),
      style: menuStyle,
      onOpen: () => setState(() {}),
      onClose: () => setState(() {}),
      menuChildren: [
        for (var i = 0; i < widget.items.length; i++)
          _buildMenuItem(
            option: widget.items[i],
            focusNode: _itemFocusNodes[i],
            isSelected: widget.items[i].value == value,
            colors: colors,
            textTheme: textTheme,
          ),
      ],
      builder: (context, controller, child) {
        return Semantics(
          button: true,
          enabled: isInteractive,
          expanded: controller.isOpen,
          label: widget.labelText,
          value: selectedItem?.label,
          child: MouseRegion(
            cursor: isInteractive
                ? SystemMouseCursors.click
                : SystemMouseCursors.basic,
            onEnter: isInteractive
                ? (_) => setState(() => _isHovered = true)
                : null,
            onExit: isInteractive
                ? (_) => setState(() => _isHovered = false)
                : null,
            child: Focus(
              focusNode: _focusNode,
              canRequestFocus: isInteractive,
              onFocusChange: (_) => setState(() {}),
              onKeyEvent: _handleKeyEvent,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: isInteractive ? _toggleMenu : null,
                child: ConstrainedBox(
                  key: _anchorKey,
                  constraints: const BoxConstraints(
                    minHeight: AppSpacing.minTapTarget,
                  ),
                  child: InputDecorator(
                    isFocused: isFocused,
                    isEmpty: isEmpty,
                    decoration: effectiveDecoration,
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            displayText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodyLarge?.copyWith(
                              color: !isInteractive || selectedItem == null
                                  ? colors.inkTertiary
                                  : colors.inkPrimary,
                            ),
                          ),
                        ),
                        if (widget.suffixText != null &&
                            widget.suffixText!.trim().isNotEmpty) ...[
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            widget.suffixText!,
                            style: textTheme.bodyMedium?.copyWith(
                              color: colors.inkSecondary,
                            ),
                          ),
                        ],
                        const SizedBox(width: AppSpacing.sm),
                        Icon(
                          controller.isOpen
                              ? Icons.expand_less
                              : Icons.expand_more,
                          size: 20,
                          color: isInteractive
                              ? (isFocused
                                    ? colors.inkPrimary
                                    : colors.inkSecondary)
                              : colors.inkTertiary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildMenuItem({
    required SocoSelectItem<T> option,
    required FocusNode focusNode,
    required bool isSelected,
    required AppColorTokens colors,
    required TextTheme textTheme,
  }) {
    return MenuItemButton(
      focusNode: focusNode,
      onPressed: option.enabled
          ? () {
              didChange(option.value);
              widget.onChanged?.call(option.value);
              _focusNode.requestFocus();
            }
          : null,
      style: ButtonStyle(
        splashFactory: NoSplash.splashFactory,
        minimumSize: WidgetStatePropertyAll(
          Size(_menuWidth ?? 0, AppSpacing.minTapTarget),
        ),
        maximumSize: _menuWidth != null
            ? WidgetStatePropertyAll(Size(_menuWidth!, double.infinity))
            : null,
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: AppSpacing.md),
        ),
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (isSelected) {
            return colors.accentSubtle;
          }
          if (states.contains(WidgetState.focused) ||
              states.contains(WidgetState.hovered)) {
            return colors.surfaceMuted;
          }
          return colors.surface;
        }),
        overlayColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.focused)) {
            return colors.focusRing.withValues(alpha: 0.16);
          }
          if (states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.pressed)) {
            return colors.hoverOverlay;
          }
          return Colors.transparent;
        }),
      ),
      trailingIcon: isSelected
          ? Icon(Icons.check, size: 18, color: colors.accent)
          : null,
      child: Text(
        option.label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: textTheme.bodyLarge?.copyWith(
          color: !option.enabled
              ? colors.inkTertiary
              : isSelected
              ? colors.accent
              : colors.inkPrimary,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
        ),
      ),
    );
  }
}
