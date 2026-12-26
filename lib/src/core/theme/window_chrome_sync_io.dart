import 'dart:io' show Platform;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Method channel communicating active brightness to the Linux GTK runner.
@visibleForTesting
const MethodChannel linuxWindowChromeChannel = MethodChannel(
  'soco/window_chrome',
);

/// Synchronizes host window chrome with [brightness].
///
/// On Linux, notifies the native GTK headerbar via `soco/window_chrome`.
/// On Android, iOS, and other native targets this is a no-op because system
/// bars are driven by [SystemUiOverlayStyle].
Future<void> syncPlatformWindowChrome(Brightness brightness) async {
  if (!Platform.isLinux) return;

  final mode = brightness == Brightness.dark ? 'dark' : 'light';
  try {
    await linuxWindowChromeChannel.invokeMethod<void>('setBrightness', mode);
  } on MissingPluginException {
    // Expected in headless widget tests without an attached Linux GTK runner.
  } on PlatformException {
    // Non-fatal window chrome sync failures must never interrupt UI updates.
  }
}
