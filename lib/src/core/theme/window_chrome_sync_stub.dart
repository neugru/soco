import 'package:material_ui/material_ui.dart';

/// Whether the current platform uses Linux desktop bottom-corner clipping.
bool get usesLinuxWindowRounding => false;

void _noop() {}

/// Synchronizes host window chrome or browser metadata with [brightness].
Future<bool?> syncPlatformWindowChrome(Brightness brightness) async => false;

/// Registers a listener for Linux desktop window rounded-corner updates.
VoidCallback listenLinuxWindowRoundedChanged(ValueChanged<bool> onChanged) =>
    _noop;
