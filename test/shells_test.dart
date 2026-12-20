import 'package:campushub/models/user_model.dart';
import 'package:campushub/screens/admin/admin_shell.dart';
import 'package:campushub/screens/lecturer/lecturer_shell.dart';
import 'package:campushub/screens/student/student_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Every tab of every shell must open a screen. The tabs used here do not
// read Firestore, so no Firebase connection is needed.

UserModel userWithRole(UserRole role) {
  return UserModel(
    id: 'uid-1',
    universityId: '20240153',
    fullName: 'Amina Yusuf',
    email: 'amina@campushub.test',
    role: role,
  );
}

Future<void> pumpShell(
  WidgetTester tester,
  Widget shell, {
  double width = 400,
}) async {
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(home: shell));
}

/// Taps the tab called [label] in the bottom bar and waits for the screen.
Future<void> openTab(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label)),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Admin shell: Academic · People · Events · News · Profile', (
    tester,
  ) async {
    await pumpShell(tester, AdminShell(user: userWithRole(UserRole.admin)));

    expect(find.text('Faculties'), findsOneWidget); // Academic hub
    await openTab(tester, 'People');
    expect(find.text('Part B · Task 2'), findsOneWidget);
    await openTab(tester, 'Events');
    expect(find.text('Part B · Task 4'), findsOneWidget);
    await openTab(tester, 'News');
    expect(find.text('Part B · Task 4'), findsOneWidget);
    await openTab(tester, 'Profile');
    expect(find.text('Amina Yusuf'), findsOneWidget);
    expect(find.text('Log out'), findsOneWidget);
  });

  testWidgets('Academic › Courses opens the Part B starter', (tester) async {
    await pumpShell(tester, AdminShell(user: userWithRole(UserRole.admin)));

    await tester.tap(find.text('Courses'));
    await tester.pumpAndSettle();
    expect(find.text('Part B · Task 1'), findsOneWidget);

    // Its + button opens the course form starter.
    await tester.tap(find.byTooltip('Add course'));
    await tester.pumpAndSettle();
    expect(find.text('New course'), findsOneWidget);
  });

  testWidgets('Lecturer shell: My Courses · Tasks · Profile', (tester) async {
    await pumpShell(
      tester,
      LecturerShell(user: userWithRole(UserRole.lecturer)),
    );

    expect(find.text('Part B · Task 3'), findsOneWidget);
    await openTab(tester, 'Tasks');
    expect(find.text('All my tasks'), findsOneWidget);
    await openTab(tester, 'Profile');
    expect(find.text('Lecturer'), findsWidgets);
  });

  testWidgets('Student shell: Home · Tasks · Events · News', (tester) async {
    await pumpShell(tester, StudentShell(user: userWithRole(UserRole.student)));

    expect(find.text('Hello, Amina'), findsOneWidget);
    for (final tab in ['Tasks', 'Events', 'News']) {
      await openTab(tester, tab);
      expect(find.text('Part B · Task 5'), findsOneWidget);
    }
  });

  testWidgets('At 600 px and wider the shells use a NavigationRail', (
    tester,
  ) async {
    await pumpShell(
      tester,
      AdminShell(user: userWithRole(UserRole.admin)),
      width: 1000,
    );

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });
}
