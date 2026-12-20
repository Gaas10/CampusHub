import 'package:flutter/material.dart';

import '../../models/user_model.dart';
import '../../widgets/role_shell.dart';
import '../common/profile_screen.dart';
import 'academic_screen.dart';
import 'announcement_list_screen.dart';
import 'event_list_screen.dart';
import 'user_list_screen.dart';

/// The admin's app: Academic · People · Events · News · Profile.
class AdminShell extends StatelessWidget {
  const AdminShell({super.key, required this.user});

  /// The signed-in admin, read by the AuthGate.
  final UserModel user;

  @override
  Widget build(BuildContext context) {
    return RoleShell(
      tabs: [
        const RoleTab(
          label: 'Academic',
          icon: Icons.school_outlined,
          selectedIcon: Icons.school,
          screen: AcademicScreen(),
        ),
        const RoleTab(
          label: 'People',
          icon: Icons.people_outline,
          selectedIcon: Icons.people,
          screen: UserListScreen(),
        ),
        const RoleTab(
          label: 'Events',
          icon: Icons.event_outlined,
          selectedIcon: Icons.event,
          screen: EventListScreen(),
        ),
        const RoleTab(
          label: 'News',
          icon: Icons.campaign_outlined,
          selectedIcon: Icons.campaign,
          screen: AnnouncementListScreen(),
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
