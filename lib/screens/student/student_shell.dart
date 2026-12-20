import 'package:flutter/material.dart';

import '../../models/user_model.dart';
import '../../widgets/role_shell.dart';
import '../common/profile_screen.dart';
import 'events_screen.dart';
import 'home_screen.dart';
import 'news_screen.dart';
import 'tasks_screen.dart';

/// The student's app: Home · Tasks · Events · News · Profile.
class StudentShell extends StatelessWidget {
  const StudentShell({super.key, required this.user});

  /// The signed-in student, read by the AuthGate.
  final UserModel user;

  @override
  Widget build(BuildContext context) {
    return RoleShell(
      tabs: [
        RoleTab(
          label: 'Home',
          icon: Icons.home_outlined,
          selectedIcon: Icons.home,
          screen: HomeScreen(user: user),
        ),
        RoleTab(
          label: 'Tasks',
          icon: Icons.assignment_outlined,
          selectedIcon: Icons.assignment,
          screen: TasksScreen(user: user),
        ),
        RoleTab(
          label: 'Events',
          icon: Icons.event_outlined,
          selectedIcon: Icons.event,
          screen: EventsScreen(user: user),
        ),
        const RoleTab(
          label: 'News',
          icon: Icons.campaign_outlined,
          selectedIcon: Icons.campaign,
          screen: NewsScreen(),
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
