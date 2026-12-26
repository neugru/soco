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

      // Navigate to Settings and switch explicitly to Dark.
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationRail),
          matching: find.text('Settings'),
        ),
      );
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
}
