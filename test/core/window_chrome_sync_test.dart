import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soco/src/app.dart';
import 'package:soco/src/core/theme/theme.dart';
import 'package:soco/src/core/theme/window_chrome_sync_io.dart';

import '../fakes/fake_repositories.dart';

void main() {
  group('AppTheme systemOverlayStyle', () {
    test('light theme configures dark icons on transparent system bars', () {
      final style = AppTheme.light().appBarTheme.systemOverlayStyle!;

      expect(style, AppTheme.systemOverlayStyleFor(Brightness.light));
      expect(style.statusBarColor, Colors.transparent);
      expect(style.statusBarIconBrightness, Brightness.dark);
      expect(style.statusBarBrightness, Brightness.light);
      expect(style.systemStatusBarContrastEnforced, isFalse);
      expect(style.systemNavigationBarColor, Colors.transparent);
      expect(style.systemNavigationBarDividerColor, Colors.transparent);
      expect(style.systemNavigationBarIconBrightness, Brightness.dark);
      expect(style.systemNavigationBarContrastEnforced, isFalse);
    });

    test('dark theme configures light icons on transparent system bars', () {
      final style = AppTheme.dark().appBarTheme.systemOverlayStyle!;

      expect(style, AppTheme.systemOverlayStyleFor(Brightness.dark));
      expect(style.statusBarColor, Colors.transparent);
      expect(style.statusBarIconBrightness, Brightness.light);
      expect(style.statusBarBrightness, Brightness.dark);
      expect(style.systemStatusBarContrastEnforced, isFalse);
      expect(style.systemNavigationBarColor, Colors.transparent);
      expect(style.systemNavigationBarDividerColor, Colors.transparent);
      expect(style.systemNavigationBarIconBrightness, Brightness.light);
      expect(style.systemNavigationBarContrastEnforced, isFalse);
    });
  });

  testWidgets(
    'SocoApp syncs Linux window chrome channel and AnnotatedRegion when '
    'switching Light, Dark, and System themes',
    (tester) async {
      debugIsLinuxOverride = true;
      addTearDown(() => debugIsLinuxOverride = null);

      tester.view.physicalSize = const Size(1200, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

      final recordedCalls = <String>[];
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            ..setMockMethodCallHandler(linuxWindowChromeChannel, (call) async {
              if (call.method == 'setBrightness') {
                recordedCalls.add(call.arguments as String);
              }
              return null;
            });
      addTearDown(
        () =>
            messenger.setMockMethodCallHandler(linuxWindowChromeChannel, null),
      );

      final store = InMemorySocoStore();
      addTearDown(store.dispose);

      await tester.pumpWidget(
        ProviderScope(
          overrides: buildFakeRepositoryOverrides(store),
          child: const SocoApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Initial launch in System (light OS) syncs light chrome & overlay.
      expect(recordedCalls, ['light']);
      expect(
        tester
            .widget<AnnotatedRegion<SystemUiOverlayStyle>>(
              find.byType(AnnotatedRegion<SystemUiOverlayStyle>).first,
            )
            .value,
        AppTheme.systemOverlayStyleFor(Brightness.light),
      );

      // Navigate to Settings -> Appearance and switch explicitly to Dark.
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationRail),
          matching: find.text('Settings'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Appearance'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();

      expect(recordedCalls, ['light', 'dark']);
      expect(
        tester
            .widget<AnnotatedRegion<SystemUiOverlayStyle>>(
              find.byType(AnnotatedRegion<SystemUiOverlayStyle>).first,
            )
            .value,
        AppTheme.systemOverlayStyleFor(Brightness.dark),
      );

      // Switch explicitly to Light.
      await tester.tap(find.text('Light'));
      await tester.pumpAndSettle();

      expect(recordedCalls, ['light', 'dark', 'light']);
      expect(
        tester
            .widget<AnnotatedRegion<SystemUiOverlayStyle>>(
              find.byType(AnnotatedRegion<SystemUiOverlayStyle>).first,
            )
            .value,
        AppTheme.systemOverlayStyleFor(Brightness.light),
      );

      // Switch back to System and toggle OS platform brightness to Dark.
      await tester.tap(find.text('System'));
      await tester.pumpAndSettle();

      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      await tester.pumpAndSettle();

      expect(recordedCalls, ['light', 'dark', 'light', 'dark']);
      expect(
        tester
            .widget<AnnotatedRegion<SystemUiOverlayStyle>>(
              find.byType(AnnotatedRegion<SystemUiOverlayStyle>).first,
            )
            .value,
        AppTheme.systemOverlayStyleFor(Brightness.dark),
      );
    },
  );

  group('Linux bottom-corner clipping', () {
    Future<void> dispatchWindowRounded({required bool isRounded}) async {
      final payload = const StandardMethodCodec().encodeMethodCall(
        MethodCall('setWindowRounded', isRounded),
      );
      await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .handlePlatformMessage(
            linuxWindowChromeChannel.name,
            payload,
            (_) {},
          );
    }

    testWidgets(
      'clips bottom corners on Linux when unmaximized, switches background '
      'with theme, and disables clipping without losing state when maximized',
      (tester) async {
        debugIsLinuxOverride = true;
        addTearDown(() => debugIsLinuxOverride = null);

        tester.view.physicalSize = const Size(1200, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        tester.platformDispatcher.platformBrightnessTestValue =
            Brightness.light;
        addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

        final messenger =
            TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
              ..setMockMethodCallHandler(
                linuxWindowChromeChannel,
                (call) async => call.method == 'setBrightness' ? true : null,
              );
        addTearDown(
          () => messenger.setMockMethodCallHandler(
            linuxWindowChromeChannel,
            null,
          ),
        );

        final store = InMemorySocoStore();
        addTearDown(store.dispose);

        await tester.pumpWidget(
          ProviderScope(
            overrides: buildFakeRepositoryOverrides(store),
            child: const SocoApp(),
          ),
        );
        await tester.pumpAndSettle();

        final clipFinder = find.byKey(linuxWindowClipKey);
        expect(clipFinder, findsOneWidget);

        var clip = tester.widget<ClipRRect>(clipFinder);
        expect(
          clip.borderRadius,
          const BorderRadius.vertical(bottom: Radius.circular(12)),
        );
        expect(clip.clipBehavior, Clip.antiAlias);
        expect(
          (clip.child! as ColoredBox).color,
          AppColorTokens.light.background,
        );

        // Navigate to Settings -> Appearance and switch to Dark theme.
        await tester.tap(
          find.descendant(
            of: find.byType(NavigationRail),
            matching: find.text('Settings'),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Appearance'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Dark'));
        await tester.pumpAndSettle();

        clip = tester.widget<ClipRRect>(clipFinder);
        expect(
          (clip.child! as ColoredBox).color,
          AppColorTokens.dark.background,
        );

        // Simulate maximizing/tiling/fullscreening via GTK runner push.
        await dispatchWindowRounded(isRounded: false);
        await tester.pump();

        clip = tester.widget<ClipRRect>(clipFinder);
        expect(clip.borderRadius, BorderRadius.zero);
        expect(clip.clipBehavior, Clip.none);
        // Active Appearance sub-page state must remain intact (no remount).
        expect(find.text('THEME'), findsOneWidget);

        // Simulate restoring floating window state.
        await dispatchWindowRounded(isRounded: true);
        await tester.pump();

        clip = tester.widget<ClipRRect>(clipFinder);
        expect(clip.borderRadius, AppRadius.linuxWindowBottom);
        expect(clip.clipBehavior, Clip.antiAlias);
      },
    );

    testWidgets(
      'starts unclipped on Linux when host reports already maximized/tiled',
      (tester) async {
        debugIsLinuxOverride = true;
        addTearDown(() => debugIsLinuxOverride = null);

        final messenger =
            TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
              ..setMockMethodCallHandler(
                linuxWindowChromeChannel,
                (call) async => call.method == 'setBrightness' ? false : null,
              );
        addTearDown(
          () => messenger.setMockMethodCallHandler(
            linuxWindowChromeChannel,
            null,
          ),
        );

        final store = InMemorySocoStore();
        addTearDown(store.dispose);

        await tester.pumpWidget(
          ProviderScope(
            overrides: buildFakeRepositoryOverrides(store),
            child: const SocoApp(),
          ),
        );
        await tester.pumpAndSettle();

        final clip = tester.widget<ClipRRect>(find.byKey(linuxWindowClipKey));
        expect(clip.borderRadius, BorderRadius.zero);
        expect(clip.clipBehavior, Clip.none);
      },
    );

    testWidgets(
      'leaves non-Linux platforms untouched with zero clipping or IPC calls',
      (tester) async {
        debugIsLinuxOverride = false;
        addTearDown(() => debugIsLinuxOverride = null);

        final recordedCalls = <String>[];
        final messenger =
            TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
              ..setMockMethodCallHandler(linuxWindowChromeChannel, (
                call,
              ) async {
                recordedCalls.add(call.method);
                return null;
              });
        addTearDown(
          () => messenger.setMockMethodCallHandler(
            linuxWindowChromeChannel,
            null,
          ),
        );

        final store = InMemorySocoStore();
        addTearDown(store.dispose);

        await tester.pumpWidget(
          ProviderScope(
            overrides: buildFakeRepositoryOverrides(store),
            child: const SocoApp(),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(linuxWindowClipKey), findsNothing);
        expect(recordedCalls, isEmpty);
      },
    );
  });
}
