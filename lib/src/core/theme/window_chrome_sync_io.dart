import 'dart:io' show Platform;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Method channel communicating active brightness and window state with the
/// Linux GTK runner.
@visibleForTesting
const MethodChannel linuxWindowChromeChannel = MethodChannel(
  'soco/window_chrome',
);

/// Test-only override for [usesLinuxWindowRounding].
@visibleForTesting
bool? debugIsLinuxOverride;

/// Whether the current platform uses Linux desktop bottom-corner clipping.
bool get usesLinuxWindowRounding => debugIsLinuxOverride ?? Platform.isLinux;

void _noop() {}

/// Synchronizes host window chrome with [brightness].
///
/// On Linux, notifies the native GTK headerbar via `soco/window_chrome` and
/// returns whether bottom window corners should be rounded (or `null` if the
/// host runner did not supply a boolean state). On Android, iOS, and other
/// native targets this is a no-op because system bars are driven by
/// [SystemUiOverlayStyle].
Future<bool?> syncPlatformWindowChrome(Brightness brightness) async {
  if (!usesLinuxWindowRounding) return false;

  final mode = brightness == Brightness.dark ? 'dark' : 'light';
  try {
    return await linuxWindowChromeChannel.invokeMethod<bool>(
      'setBrightness',
      mode,
    );
  } on MissingPluginException {
    // Expected in headless widget tests without an attached Linux GTK runner.
    return null;
  } on PlatformException {
    // Non-fatal window chrome sync failures must never interrupt UI updates.
    return null;
  }
}

/// Registers a listener for Linux window rounded-corner state updates pushed
/// by the GTK runner over `soco/window_chrome`.
///
/// Returns a callback that removes the listener. No-op on non-Linux targets.
VoidCallback listenLinuxWindowRoundedChanged(ValueChanged<bool> onChanged) {
  if (!usesLinuxWindowRounding) return _noop;

  linuxWindowChromeChannel.setMethodCallHandler((call) async {
    if (call.method == 'setWindowRounded') {
      final isRounded = call.arguments;
      if (isRounded is bool) {
        onChanged(isRounded);
      }
    }
    return null;
  });

  return () => linuxWindowChromeChannel.setMethodCallHandler(null);
}
