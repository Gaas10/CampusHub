import 'package:flutter/material.dart';

import '../../models/faculty_model.dart';
import '../../repositories/faculty_repository.dart';
import '../../theme/app_theme.dart';
import '../../widgets/state_views.dart';
import 'faculty_form_screen.dart';

/// PART A — the list of faculties: live, A → Z. Tap a faculty to edit it,
/// tap + to add one.
///
/// This is the pattern every list in CampusHub follows:
///   1. Keep the stream in the State (created once in initState).
///   2. A StreamBuilder shows one of four states: error, loading, empty, data.
///   3. Try again simply creates a new stream with setState.
class FacultyListScreen extends StatefulWidget {
  const FacultyListScreen({super.key});

  @override
  State<FacultyListScreen> createState() => _FacultyListScreenState();
}

class _FacultyListScreenState extends State<FacultyListScreen> {
  final _repository = FacultyRepository();
  late Stream<List<FacultyModel>> _faculties;

  @override
  void initState() {
    super.initState();
    // Created once here, not in build: a new stream on every build would
    // start listening again each time the screen redraws.
    _faculties = _repository.watchFaculties();
  }

  void _retry() {
    setState(() => _faculties = _repository.watchFaculties());
  }

  /// No faculty → add a new one; a faculty → edit it.
  void _openForm([FacultyModel? faculty]) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => FacultyFormScreen(faculty: faculty)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Faculties')),
      body: StreamBuilder<List<FacultyModel>>(
        stream: _faculties,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return ErrorView(error: snapshot.error, onRetry: _retry);
          }
          if (!snapshot.hasData) {
            return const LoadingView();
          }

          final faculties = snapshot.data!;
          if (faculties.isEmpty) {
            return const EmptyView(
              icon: Icons.account_balance_outlined,
              title: 'No faculties yet',
              message:
                  'Tap + to add the first one, for example Computer Science.',
            );
          }

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView.separated(
                // Extra space at the bottom so the + button never hides a row.
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.m,
                  AppSpacing.m,
                  AppSpacing.m,
                  96,
                ),
                itemCount: faculties.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: AppSpacing.s),
                itemBuilder: (context, index) {
                  final faculty = faculties[index];
                  return Card(
                    clipBehavior: Clip.antiAlias,
                    child: ListTile(
                      leading: const Icon(Icons.account_balance_outlined),
                      title: Text(faculty.name),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => _openForm(faculty),
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add faculty',
        onPressed: () => _openForm(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
