import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soco/src/core/theme/theme.dart';
import 'package:soco/src/routing/app_router.dart';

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
  @override
  void initState() {
    super.initState();
    unawaited(syncPlatformWindowChrome(widget.brightness));
  }

  @override
  void didUpdateWidget(_WindowChromeSynchronizer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.brightness != widget.brightness) {
      unawaited(syncPlatformWindowChrome(widget.brightness));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.systemOverlayStyleFor(widget.brightness),
      child: widget.child,
    );
  }
}
