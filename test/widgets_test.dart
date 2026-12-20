import 'package:campushub/widgets/confirm_dialog.dart';
import 'package:campushub/widgets/role_shell.dart';
import 'package:campushub/widgets/todo_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// These tests use a plain MaterialApp instead of AppTheme, because the
// theme's Inter font would need the internet.

const _tabs = [
  RoleTab(
    label: 'One',
    icon: Icons.looks_one_outlined,
    selectedIcon: Icons.looks_one,
    screen: Text('Screen one'),
  ),
  RoleTab(
    label: 'Two',
    icon: Icons.looks_two_outlined,
    selectedIcon: Icons.looks_two,
    screen: Text('Screen two'),
  ),
];

Future<void> pumpAtWidth(
  WidgetTester tester,
  double width,
  Widget child,
) async {
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(home: child));
}

void main() {
  testWidgets('RoleShell uses a bottom bar on a phone and switches tabs', (
    tester,
  ) async {
    await pumpAtWidth(tester, 400, const RoleShell(tabs: _tabs));

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.text('Screen one'), findsOneWidget);

    await tester.tap(find.text('Two'));
    await tester.pumpAndSettle();
    expect(find.text('Screen two'), findsOneWidget);
  });

  testWidgets('RoleShell uses a rail at 600 px and wider', (tester) async {
    await pumpAtWidth(tester, 900, const RoleShell(tabs: _tabs));

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('confirmDelete returns true only for Delete', (tester) async {
    late BuildContext savedContext;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            savedContext = context;
            return const SizedBox();
          },
        ),
      ),
    );

    var answer = confirmDelete(savedContext, 'this faculty');
    await tester.pumpAndSettle();
    expect(find.text('Delete this faculty?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(await answer, isFalse);

    answer = confirmDelete(savedContext, 'this faculty');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(await answer, isTrue);
  });

  testWidgets('TodoView names the task and the file', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: TodoView(
            task: 1,
            screen: 'Course list',
            file: 'lib/screens/admin/course_list_screen.dart',
          ),
        ),
      ),
    );

    expect(find.text('Part B · Task 1'), findsOneWidget);
    expect(find.text('Course list'), findsOneWidget);
    expect(
      find.textContaining(
        'lib/screens/admin/course_list_screen.dart',
        findRichText: true,
      ),
      findsOneWidget,
    );
  });
}
