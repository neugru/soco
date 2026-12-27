import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soco/src/core/theme/theme.dart';
import 'package:soco/src/routing/app_router.dart';

/// Key identifying the Linux desktop bottom-corner clipping wrapper.
@visibleForTesting
const Key linuxWindowClipKey = ValueKey<String>('linux-window-bottom-clip');

/// Root widget for the Soco application.
class SocoApp extends ConsumerWidget {
  /// Creates the root [SocoApp] widget.
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeControllerProvider);

    return MaterialApp.router(
      title: 'Soco',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      routerConfig: router,
      builder: (context, child) => _WindowChromeSynchronizer(
        brightness: Theme.of(context).brightness,
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }
}

class _WindowChromeSynchronizer extends StatefulWidget {
  const new({required this.brightness, required this.child});

  final Brightness brightness;
  final Widget child;

  @override
  State<_WindowChromeSynchronizer> createState() =>
      _WindowChromeSynchronizerState();
}

class _WindowChromeSynchronizerState extends State<_WindowChromeSynchronizer> {
  late final bool _isLinuxWindow;
  late bool _isWindowRounded;
  VoidCallback? _removeWindowRoundedListener;

  @override
  void initState() {
    super.initState();
    _isLinuxWindow = usesLinuxWindowRounding;
    _isWindowRounded = _isLinuxWindow;
    _removeWindowRoundedListener = listenLinuxWindowRoundedChanged(
      _onWindowRoundedChanged,
    );
    unawaited(_syncChrome(widget.brightness));
  }

  @override
  void didUpdateWidget(_WindowChromeSynchronizer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.brightness != widget.brightness) {
      unawaited(_syncChrome(widget.brightness));
    }
  }

  @override
  void dispose() {
    _removeWindowRoundedListener?.call();
    super.dispose();
  }

  Future<void> _syncChrome(Brightness brightness) async {
    final rounded = await syncPlatformWindowChrome(brightness);
    if (mounted &&
        _isLinuxWindow &&
        rounded != null &&
        _isWindowRounded != rounded) {
      setState(() => _isWindowRounded = rounded);
    }
  }

  void _onWindowRoundedChanged(bool isRounded) {
    if (mounted && _isLinuxWindow && _isWindowRounded != isRounded) {
      setState(() => _isWindowRounded = isRounded);
    }
  }

  @override
  Widget build(BuildContext context) {
    var content = widget.child;
    if (_isLinuxWindow) {
      content = ClipRRect(
        key: linuxWindowClipKey,
        borderRadius: _isWindowRounded
            ? AppRadius.linuxWindowBottom
            : BorderRadius.zero,
        clipBehavior: _isWindowRounded ? Clip.antiAlias : Clip.none,
        child: ColoredBox(
          color: AppColors.of(context).background,
          child: content,
        ),
      );
    }
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.systemOverlayStyleFor(widget.brightness),
      child: content,
    );
  }
}
