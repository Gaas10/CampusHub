import 'package:flutter/material.dart';

import '../../models/user_model.dart';
import '../../widgets/role_shell.dart';
import '../common/profile_screen.dart';
import 'lecturer_tasks_screen.dart';
import 'my_courses_screen.dart';

/// The lecturer's app: My Courses · Tasks · Profile.
class LecturerShell extends StatelessWidget {
  const LecturerShell({super.key, required this.user});

  /// The signed-in lecturer, read by the AuthGate.
  final UserModel user;

  @override
  Widget build(BuildContext context) {
    return RoleShell(
      tabs: [
        RoleTab(
          label: 'My Courses',
          icon: Icons.menu_book_outlined,
          selectedIcon: Icons.menu_book,
          screen: MyCoursesScreen(user: user),
        ),
        RoleTab(
          label: 'Tasks',
          icon: Icons.assignment_outlined,
          selectedIcon: Icons.assignment,
          screen: LecturerTasksScreen(user: user),
        ),
        RoleTab(
          label: 'Profile',
          icon: Icons.person_outline,
          selectedIcon: Icons.person,
          screen: ProfileScreen(user: user),
        ),
      ],
    );
  }
}
