import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shishora/domain/models/child_report.dart';
import 'package:shishora/main.dart';
import 'package:shishora/ui/core/widgets/interactive_map_view.dart';
import 'package:shishora/ui/view_models/shishora_controller.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    InteractiveMapView.enableNetworkTiles = false;
  });

  testWidgets('Home renders branding, actions, search, and helpline', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final controller = ShishoraController();
    await tester.pumpWidget(ShishoraApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('Shishora'), findsOneWidget);
    expect(find.text('Report Missing Child'), findsOneWidget);
    expect(find.text('Report Found Child'), findsOneWidget);
    expect(find.text('Recently Reported Children'), findsOneWidget);
    expect(find.text('Rayan A.'), findsOneWidget);

    // Filter search works
    await tester.enterText(find.byType(TextField).first, 'Mirpur');
    await tester.pumpAndSettle();
    expect(find.text('Nabila K.'), findsOneWidget);
    expect(find.text('Rayan A.'), findsNothing);
  });

  testWidgets('All four screens connect and Report -> Details flow works', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final controller = ShishoraController();
    await tester.pumpWidget(ShishoraApp(controller: controller));
    await tester.pumpAndSettle();

    // Jump to Report screen via "Report Found Child"
    await tester.tap(find.text('Report Found Child'));
    await tester.pumpAndSettle();
    expect(find.text('Found Child Report'), findsOneWidget);

    // Jump to Child Details screen via bottom nav
    await tester.tap(find.text('Details'));
    await tester.pumpAndSettle();
    expect(find.text('I Have Information'), findsOneWidget);
    expect(find.text('Last Seen Location'), findsOneWidget);

    // Jump to Profile & Reports screen via bottom nav
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Profile & Reports'), findsOneWidget);
    expect(find.text('Admin Verification Dashboard'), findsOneWidget);

    // Open Admin Verification Dashboard and approve pending report
    await tester.tap(find.text('Admin Verification Dashboard'));
    await tester.pumpAndSettle();
    expect(find.text('Admin Verification Desk'), findsOneWidget);

    final verifyBtn = find.text('Verify ID & Approve');
    await tester.scrollUntilVisible(
      verifyBtn,
      250,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.tap(verifyBtn.first);
    await tester.pumpAndSettle();
    expect(
      controller.allReports
          .where((r) => r.status == ReportStatus.pending)
          .length,
      0,
    );
  });

  test('Controller submits report, adds sighting, and masks contact', () {
    final controller = ShishoraController();
    final created = controller.submitReport(
      reportType: ReportType.missing,
      childName: 'Zara Chowdhury',
      ageYears: 10,
      gender: ChildGender.girl,
      photoAsset: 'assets/images/child_nabila.jpg',
      heightCm: 138,
      clothing: 'Lavender jacket and glasses',
      physicalMarks: 'Small mole near chin',
      lastSeenLocation: 'Gulshan 2 Circle',
      district: 'Dhaka',
      latitude: 23.7949,
      longitude: 90.4143,
      lastSeenAt: DateTime.now(),
      guardianName: 'Salma Chowdhury',
      guardianPhone: '+880 1712-998877',
      guardianEmail: 'salma@example.com',
      authorityStation: 'Gulshan Police Station',
      additionalInfo: 'Carrying purple backpack',
      hideExactAddress: true,
      isUrgent: true,
    );

    expect(created.privacySafeName, 'Zara C.');
    expect(created.maskedPhone.contains('998877'), isFalse);
    expect(created.status, ReportStatus.pending);

    controller.addSightingTip(
      reportId: created.id,
      reporterName: 'Helper',
      isAnonymous: true,
      locationLabel: 'Gulshan Park Gate',
      latitude: 23.7955,
      longitude: 90.415,
      sightedAt: DateTime.now(),
      details: 'Saw child walking with school staff.',
      contactMethod: 'Authority Relay',
    );

    final refreshed = controller.allReports.firstWhere(
      (r) => r.id == created.id,
    );
    expect(refreshed.sightings.length, 1);
    expect(refreshed.sightings.first.reporterName, 'Anonymous Helper');
  });
}
