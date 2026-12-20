// lib/screens/admin/announcement_form_screen.dart
// PART B · TASK 4 (your task) — News: add and edit an announcement
//
// What this screen must do:
//   1. Fields: title (required), message (multi-line, required), office
//      (e.g. "Registrar") and an Important switch (SwitchListTile).
//   2. Save: AnnouncementRepository().addAnnouncement(...) or
//      updateAnnouncement(...), with createdBy = AuthRepository().currentUser!.uid.
//      SnackBar, then pop.
//   3. When editing, a delete icon in the AppBar with confirmDelete(...).
//
// Example to follow: lib/screens/admin/faculty_form_screen.dart (Part A)

import 'package:flutter/material.dart';

import '../../models/announcement_model.dart';
import '../../widgets/todo_view.dart';

class AnnouncementFormScreen extends StatefulWidget {
  const AnnouncementFormScreen({super.key, this.announcement});

  final AnnouncementModel? announcement;

  @override
  State<AnnouncementFormScreen> createState() => _AnnouncementFormScreenState();
}

class _AnnouncementFormScreenState extends State<AnnouncementFormScreen> {
  // Your streams, controllers and other state go here.

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.announcement == null
              ? 'New announcement'
              : 'Edit announcement',
        ),
      ),
      body: const TodoView(
        task: 4,
        screen: 'News: add and edit an announcement',
        file: 'lib/screens/admin/announcement_form_screen.dart',
        example: 'lib/screens/admin/faculty_form_screen.dart',
      ),
    );
  }
}
