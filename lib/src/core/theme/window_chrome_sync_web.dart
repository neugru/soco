import 'dart:js_interop';

import 'package:material_ui/material_ui.dart';
import 'package:soco/src/core/theme/app_colors.dart';

@JS('document')
external _JSDocument? get _document;

extension type _JSDocument._(JSObject _) implements JSObject {
  external _JSElement? get documentElement;
  external _JSElement? get head;
  external _JSElement? get body;
  external _JSNodeList querySelectorAll(String selectors);
  external _JSElement createElement(String tagName);
}

extension type _JSNodeList._(JSObject _) implements JSObject {
  external int get length;
  external _JSElement? item(int index);
}

extension type _JSElement._(JSObject _) implements JSObject {
  external _JSCssStyleDeclaration get style;
  external void setAttribute(String qualifiedName, String value);
  external void appendChild(_JSElement child);
}

extension type _JSCssStyleDeclaration._(JSObject _) implements JSObject {
  external void setProperty(String property, String value);
}

String _toCssHex(Color color) {
  final rgb = color.toARGB32() & 0x00FFFFFF;
  return '#${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}';
}

/// Whether the current platform uses Linux desktop bottom-corner clipping.
bool get usesLinuxWindowRounding => false;

void _noop() {}

/// Synchronizes browser `<meta name="theme-color">` tags and document
/// background with soco's active [brightness].
Future<bool?> syncPlatformWindowChrome(Brightness brightness) async {
  final doc = _document;
  if (doc == null) return false;

  final isDark = brightness == Brightness.dark;
  final bgColor = isDark
      ? AppColorTokens.dark.background
      : AppColorTokens.light.background;
  final hex = _toCssHex(bgColor);
  final scheme = isDark ? 'dark' : 'light';

  final root = doc.documentElement;
  if (root != null) {
    root.style
      ..setProperty('background-color', hex)
      ..setProperty('color-scheme', scheme);
  }

  final body = doc.body;
  if (body != null) {
    body.style.setProperty('background-color', hex);
  }

  final metas = doc.querySelectorAll('meta[name="theme-color"]');
  if (metas.length > 0) {
    for (var i = 0; i < metas.length; i++) {
      metas.item(i)?.setAttribute('content', hex);
    }
  } else {
    final head = doc.head;
    if (head != null) {
      final meta = doc.createElement('meta')
        ..setAttribute('name', 'theme-color')
        ..setAttribute('content', hex);
      head.appendChild(meta);
    }
  }

  return false;
}

/// No-op on Web; Linux window corner state is only emitted on Linux desktop.
VoidCallback listenLinuxWindowRoundedChanged(ValueChanged<bool> onChanged) =>
    _noop;
