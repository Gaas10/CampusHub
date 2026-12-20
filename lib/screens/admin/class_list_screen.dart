import 'package:flutter/material.dart';

import '../../widgets/state_views.dart';

// Temporary: Milestone 3 replaces this file with the finished Part A list.
class ClassListScreen extends StatelessWidget {
  const ClassListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Classes')),
      body: const EmptyView(
        icon: Icons.groups_outlined,
        title: 'Classes',
        message: 'This list is built in Milestone 3.',
      ),
    );
  }
}
