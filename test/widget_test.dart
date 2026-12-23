import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';

import 'package:kid_app/app.dart';
import 'package:kid_app/core/platform/app_platform.dart';

import 'helpers/test_app.dart';

void main() {
  testWidgets('KidApp renders the starter screen first', (tester) async {
    await tester.pumpWithPlatform(
      platform: AppPlatform.android,
      child: const KidApp(),
    );

    expect(find.text('Ready for'), findsOneWidget);
    expect(find.text('adventure?'), findsOneWidget);
    expect(find.textContaining('cartoons and anime'), findsOneWidget);
    expect(find.text('Slide to start'), findsOneWidget);
    expect(find.text('Home foundation'), findsNothing);
  });

  testWidgets('Adventure pops in once without moving the slider', (
    tester,
  ) async {
    await tester.pumpWithPlatform(
      platform: AppPlatform.android,
      child: const KidApp(),
    );
    final title = find.text('adventure?');
    final slider = find.text('Slide to start');
    final initial = tester.getCenter(title);
    final button = tester.getCenter(slider);
    // A slow first image must not consume the entrance behind the splash.
    await tester.pump(const Duration(seconds: 2));
    expect(tester.getCenter(title), initial);
    await tester.runAsync(() async {
      await precacheImage(
        const AssetImage('assets/images/starter_anime_collage.png'),
        tester.element(find.byType(Scaffold)),
      );
    });
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 180));
    expect(tester.getCenter(title), initial);
    await tester.pump(const Duration(milliseconds: 680));
    final bounce = tester.getCenter(title);
    await tester.pumpAndSettle();
    final settled = tester.getCenter(title);
    expect(initial.dy, greaterThan(settled.dy));
    expect(bounce.dy, lessThan(settled.dy));
    expect(tester.getCenter(slider), button);
    await tester.pump(const Duration(seconds: 2));
    expect(tester.getCenter(title), settled);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('Reduced motion shows the title immediately', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWithPlatform(
      platform: AppPlatform.android,
      child: const KidApp(),
    );
    final title = find.text('adventure?');
    final initial = tester.getCenter(title);
    await tester.pumpAndSettle();
    expect(tester.getCenter(title), initial);
    expect(
      find.ancestor(of: title, matching: find.byType(Opacity)),
      findsNothing,
    );
  });

  for (final size in [
    const Size(320, 568),
    const Size(390, 844),
    const Size(430, 932),
  ]) {
    testWidgets('Starter copy fits above the slider at $size', (tester) async {
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWithPlatform(
        platform: AppPlatform.android,
        child: const KidApp(),
      );
      await tester.pumpAndSettle();
      final title = tester.getRect(find.text('adventure?'));
      final description = tester.getRect(
        find.textContaining('cartoons and anime'),
      );
      final button = tester.getRect(find.text('Slide to start'));
      expect(title.bottom, lessThan(description.top));
      expect(description.bottom, lessThan(button.top));
      expect(button.bottom, lessThan(size.height));
      expect(title.center.dx, closeTo(size.width / 2, 1));
    });
  }

  testWidgets('Short slide returns the rocket, full slide opens home', (
    tester,
  ) async {
    await tester.pumpWithPlatform(
      platform: AppPlatform.android,
      child: const KidApp(),
    );
    final rocket = find.byIcon(Icons.rocket_launch_rounded);
    final start = tester.getCenter(rocket);
    await tester.drag(rocket, const Offset(100, 0));
    await tester.pumpAndSettle();
    expect(tester.getCenter(rocket), start);
    await tester.drag(rocket, const Offset(600, 0));
    await tester.pumpAndSettle();
    expect(find.text('Home foundation'), findsOneWidget);
  });

  testWidgets('Starter screen opens the home shell', (tester) async {
    await tester.pumpWithPlatform(
      platform: AppPlatform.android,
      child: const KidApp(),
    );

    await tester.tap(find.text('Slide to start'));
    await tester.pumpAndSettle();

    expect(find.text('Kidoo'), findsOneWidget);
    expect(find.text('Home foundation'), findsOneWidget);
  });

  testWidgets('Android platform uses a Material page shell', (tester) async {
    await tester.pumpWithPlatform(
      platform: AppPlatform.android,
      child: const KidApp(),
    );

    await tester.tap(find.text('Slide to start'));
    await tester.pumpAndSettle();

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.byType(Scaffold), findsWidgets);
    expect(find.byType(AppBar), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(CupertinoPageScaffold), findsNothing);
  });

  testWidgets('iOS platform uses a Cupertino page shell', (tester) async {
    await tester.pumpWithPlatform(
      platform: AppPlatform.ios,
      child: const KidApp(),
    );

    await tester.tap(find.text('Slide to start'));
    await tester.pumpAndSettle();

    expect(find.byType(CupertinoApp), findsOneWidget);
    expect(find.byType(AdaptiveScaffold), findsWidgets);
    expect(find.byType(CupertinoTabScaffold), findsNothing);
  });

  testWidgets('Main navigation switches tabs on Android', (tester) async {
    await tester.pumpWithPlatform(
      platform: AppPlatform.android,
      child: const KidApp(),
    );

    await tester.tap(find.text('Slide to start'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    expect(find.text('Profile foundation'), findsOneWidget);
  });
}
