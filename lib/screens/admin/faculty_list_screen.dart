import 'package:flutter/material.dart';

import '../../widgets/state_views.dart';

// Temporary: Milestone 3 replaces this file with the finished Part A list.
class FacultyListScreen extends StatelessWidget {
  const FacultyListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Faculties')),
      body: const EmptyView(
        icon: Icons.account_balance_outlined,
        title: 'Faculties',
        message: 'This list is built in Milestone 3.',
      ),
    );
  }
}
