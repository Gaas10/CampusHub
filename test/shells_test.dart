import 'dart:async';

import 'package:campushub/models/user_model.dart';
import 'package:campushub/screens/admin/admin_shell.dart';
import 'package:campushub/screens/admin/course_list_screen.dart';
import 'package:campushub/screens/admin/event_form_screen.dart';
import 'package:campushub/screens/lecturer/lecturer_shell.dart';
import 'package:campushub/screens/student/student_shell.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

// Every tab of every shell must open its screen. Firebase is a mock with no
// database behind it, so every read fails here. The repository
// tests check the data.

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
  // Answer every Firestore message with nothing, so each read fails at once.
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.allMessagesHandler = (channel, handler, message) =>
      channel.contains('cloud_firestore')
      ? Future.value()
      : handler?.call(message) ?? messenger.delegate.send(channel, message);
  addTearDown(() => messenger.allMessagesHandler = null);
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(home: shell));
}

/// Lets an animation finish. pumpAndSettle() would wait forever while a
/// spinner is on the screen.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

/// Taps the tab called [label] in the bottom bar and waits for the screen.
Future<void> openTab(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label)),
  );
  await settle(tester);
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    setupFirebaseCoreMocks();
    await Firebase.initializeApp();
  });

  testWidgets('Admin shell: Academic · People · Events · News · Profile', (
    tester,
  ) async {
    await pumpShell(tester, AdminShell(user: userWithRole(UserRole.admin)));

    expect(find.text('Faculties'), findsOneWidget); // Academic hub
    await openTab(tester, 'People');
    expect(find.text('Lecturers'), findsOneWidget); // a filter chip
    expect(find.byTooltip('Add user'), findsOneWidget);
    await openTab(tester, 'Events');
    expect(find.byTooltip('Add event'), findsOneWidget);
    await openTab(tester, 'News');
    expect(find.byTooltip('Add announcement'), findsOneWidget);
    await openTab(tester, 'Profile');
    expect(find.text('Amina Yusuf'), findsOneWidget);
    expect(find.text('Log out'), findsOneWidget);
  });

  testWidgets('Academic › Courses opens the list and the form', (tester) async {
    await pumpShell(tester, AdminShell(user: userWithRole(UserRole.admin)));

    await tester.tap(find.text('Courses'));
    await settle(tester);
    expect(find.byType(CourseListScreen), findsOneWidget);

    await tester.tap(find.byTooltip('Add course'));
    await settle(tester);
    expect(find.text('New course'), findsOneWidget);

    // An empty form is not saved: it says what is missing.
    await tester.tap(find.text('Add course'));
    await tester.pump();
    expect(find.text('Enter the course code.'), findsOneWidget);
  });

  testWidgets('The event form checks the required fields', (tester) async {
    await pumpShell(tester, const EventFormScreen());

    await tester.ensureVisible(find.text('Add event'));
    await tester.tap(find.text('Add event'));
    await tester.pump();
    expect(find.text('Enter the title.'), findsOneWidget);
    expect(find.text('Choose the start.'), findsOneWidget);
    expect(find.text('Choose the end.'), findsOneWidget);
  });

  testWidgets('Lecturer shell: My Courses · Tasks · Profile', (tester) async {
    await pumpShell(
      tester,
      LecturerShell(user: userWithRole(UserRole.lecturer)),
    );

    expect(find.text('My Courses'), findsNWidgets(2)); // title and tab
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
      expect(find.text(tab), findsNWidgets(2)); // title and tab
    }
  });

  testWidgets('Profile: Try again loads the class again', (tester) async {
    await pumpShell(tester, StudentShell(user: userWithRole(UserRole.student)));
    await openTab(tester, 'Profile');
    expect(find.text('Could not load your class.'), findsOneWidget);

    // This time Firestore does not answer, so the screen must be loading.
    tester.binding.defaultBinaryMessenger.allMessagesHandler = (
      channel,
      handler,
      message,
    ) => Completer<ByteData?>().future;
    await tester.ensureVisible(find.text('Try again'));
    await tester.tap(find.text('Try again'));
    expect(tester.takeException(), isNull);
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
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
