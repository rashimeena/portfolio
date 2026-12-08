import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_portfolio/core/theme/app_theme.dart';
import 'package:my_portfolio/sections/home_section.dart';
import 'package:my_portfolio/widgets/animated_background.dart';

void main() {
  testWidgets('AnimatedBackground renders, animates, and tracks hover cleanly', (
    WidgetTester tester,
  ) async {
    final cursorNotifier = ValueNotifier<Offset?>(null);
    addTearDown(cursorNotifier.dispose);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkNeon(),
        home: Scaffold(
          body: SizedBox(
            width: 800,
            height: 600,
            child: AnimatedBackground(cursorNotifier: cursorNotifier),
          ),
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 16));
    expect(find.byType(AnimatedBackground), findsOneWidget);
    expect(find.byType(CustomPaint), findsWidgets);

    cursorNotifier.value = const Offset(300, 250);
    await tester.pump(const Duration(milliseconds: 32));
    cursorNotifier.value = const Offset(500, 320);
    await tester.pump(const Duration(milliseconds: 32));
    cursorNotifier.value = null;
    await tester.pump(const Duration(milliseconds: 32));
  });

  testWidgets('HomeSection tracks mouse hover across hero area', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkNeon(),
        home: Scaffold(
          body: HomeSection(
            onContactTap: () {},
            onProjectsTap: () {},
          ),
        ),
      ),
    );

    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: Offset.zero);
    addTearDown(gesture.removePointer);

    await gesture.moveTo(const Offset(400, 300));
    await tester.pump(const Duration(milliseconds: 50));
    await gesture.moveTo(const Offset(650, 360));
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Contact Me'), findsOneWidget);
    expect(find.text('View Projects'), findsOneWidget);
  });

  testWidgets('AnimatedBackground respects disableAnimations', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: MaterialApp(
          theme: AppTheme.darkNeon(),
          home: const Scaffold(
            body: SizedBox(
              width: 800,
              height: 600,
              child: AnimatedBackground(),
            ),
          ),
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(AnimatedBackground), findsOneWidget);
  });
}
