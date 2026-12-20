// lib/screens/admin/user_list_screen.dart
// PART B · TASK 2 (your task) — People: the list of users
//
// What this screen must do:
//   1. Listen to UserRepository().watchAllUsers() with a StreamBuilder.
//   2. Show loading, error (Try again), empty and data states.
//   3. Each row: full name, email and a ChipLabel with user.role.label
//      (Admin, Lecturer, Student). Sort or group the rows by role.
//   4. Tap a row: open UserFormScreen(user: user).
//   5. The + button already opens UserFormScreen() to add a user.
//
// Example to follow: lib/screens/admin/class_list_screen.dart (Part A)

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../widgets/todo_view.dart';
import 'user_form_screen.dart';

class UserListScreen extends StatefulWidget {
  const UserListScreen({super.key});

  @override
  State<UserListScreen> createState() => _UserListScreenState();
}

class _UserListScreenState extends State<UserListScreen> {
  // Your streams, controllers and other state go here.

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.m,
                AppSpacing.l,
                AppSpacing.m,
                0,
              ),
              child: Text(
                'People',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
            ),
            const Expanded(
              child: TodoView(
                task: 2,
                screen: 'People: the list of users',
                file: 'lib/screens/admin/user_list_screen.dart',
                example: 'lib/screens/admin/class_list_screen.dart',
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add user',
        onPressed: () => Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => const UserFormScreen())),
        child: const Icon(Icons.add),
      ),
    );
  }
}
