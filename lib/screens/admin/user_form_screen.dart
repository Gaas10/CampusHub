// lib/screens/admin/user_form_screen.dart
// PART B · TASK 2 (your task) — People: add and edit a user
//
// What this screen must do:
//   1. Adding a person takes two steps. First the admin creates the login in the
//      Firebase console: Authentication › Users › Add user (email + password),
//      and copies the User UID. Then this form creates the profile.
//      (The app cannot create the login itself: createUserWithEmailAndPassword
//      would sign the admin out and sign the new user in.)
//   2. Fields: UID (typed or pasted when adding, read-only when editing),
//      university ID, full name, email, and a role drop-down from UserRole.values.
//   3. When the role is student, also show a class drop-down from
//      ClassRepository().watchClasses().
//   4. Save: UserRepository().addUser(...) or updateUser(...). It uses the UID as the document ID,
//      so the AuthGate finds the profile. For a student also call
//      StudentRepository().saveStudent(StudentModel(id: uid, classId: ...)).
//      Show a SnackBar and pop.
//
// Example to follow: lib/screens/admin/class_form_screen.dart (Part A)

import 'package:flutter/material.dart';

import '../../models/user_model.dart';
import '../../widgets/todo_view.dart';

class UserFormScreen extends StatefulWidget {
  const UserFormScreen({super.key, this.user});

  final UserModel? user;

  @override
  State<UserFormScreen> createState() => _UserFormScreenState();
}

class _UserFormScreenState extends State<UserFormScreen> {
  // Your streams, controllers and other state go here.

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.user == null ? 'New user' : 'Edit user'),
      ),
      body: const TodoView(
        task: 2,
        screen: 'People: add and edit a user',
        file: 'lib/screens/admin/user_form_screen.dart',
        example: 'lib/screens/admin/class_form_screen.dart',
      ),
    );
  }
}
