import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_portfolio/core/theme/app_theme.dart';
import 'package:my_portfolio/sections/project_sec_widgets.dart/project_data.dart';
import 'package:my_portfolio/sections/projects_section.dart';

void main() {
  testWidgets('ProjectsSection renders Vet Management App and navigates cleanly on desktop', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkNeon(),
        home: const Scaffold(
          body: SingleChildScrollView(
            child: ProjectsSection(),
          ),
        ),
      ),
    );

    await tester.pump();
    expect(find.text('Projects'), findsOneWidget);
    expect(find.text('Vet Management App'), findsOneWidget);
    expect(find.text('View on Play Store'), findsWidgets);
    expect(find.text('01 / ${projects.length.toString().padLeft(2, '0')}'), findsOneWidget);

    await tester.ensureVisible(find.byIcon(Icons.arrow_forward));
    await tester.tap(find.byIcon(Icons.arrow_forward));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
    expect(find.text('02 / ${projects.length.toString().padLeft(2, '0')}'), findsOneWidget);
    expect(find.text('Veerangana'), findsOneWidget);
  });

  testWidgets('ProjectsSection fits mobile viewport without overflow', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkNeon(),
        home: const Scaffold(
          body: SingleChildScrollView(
            child: ProjectsSection(),
          ),
        ),
      ),
    );

    await tester.pump();
    expect(find.text('Vet Management App'), findsOneWidget);
  });

  test('Project data includes updated links', () {
    final byTitle = {for (final p in projects) p.title: p};
    expect(
      byTitle['Supplify']?.link,
      'https://github.com/rashimeena/supplify',
    );
    expect(
      byTitle['ShilpKaar']?.link,
      'https://github.com/rashimeena/ShilpKar',
    );
    expect(
      byTitle['Vet Management App']?.link,
      'https://play.google.com/store/apps/details?id=com.vetappindia.vetaxis',
    );
    expect(
      byTitle['Veerangana']?.link,
      'https://play.google.com/store/apps/details?id=com.lucky.veerangana&pcampaignid=web_share',
    );
    expect(
      byTitle['WeTravel']?.link,
      'https://github.com/ansh5922/wetravel',
    );
  });
}
