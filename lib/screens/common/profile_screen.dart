import 'package:flutter/material.dart';

import '../../models/class_model.dart';
import '../../models/faculty_model.dart';
import '../../models/user_model.dart';
import '../../repositories/auth_repository.dart';
import '../../repositories/class_repository.dart';
import '../../repositories/faculty_repository.dart';
import '../../repositories/student_repository.dart';
import '../../theme/app_theme.dart';
import '../../widgets/chip_label.dart';
import '../../widgets/info_row.dart';

/// The Profile tab of every role.
///
/// Everyone sees their name, role, university ID and email (from
/// users/{uid}). A student also sees their class, semester and faculty,
/// which takes three more reads: students → classes → faculties.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.user});

  final UserModel user;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Future<_StudentInfo>? _studentInfo;

  @override
  void initState() {
    super.initState();
    if (widget.user.role == UserRole.student) {
      _studentInfo = _loadStudentInfo();
    }
  }

  /// Follows the IDs from one document to the next:
  /// students/{uid}.classId → classes/{classId}.facultyId → faculties/{facultyId}
  Future<_StudentInfo> _loadStudentInfo() async {
    final student = await StudentRepository().getStudent(widget.user.id);
    if (student == null) return const _StudentInfo();

    final schoolClass = await ClassRepository().getClass(student.classId);
    if (schoolClass == null) return const _StudentInfo();

    final faculty = await FacultyRepository().getFaculty(schoolClass.facultyId);
    return _StudentInfo(schoolClass: schoolClass, faculty: faculty);
  }

  void _retry() {
    // Braces, not =>: setState() refuses a function that returns a Future.
    setState(() {
      _studentInfo = _loadStudentInfo();
    });
  }

  Future<void> _logOut() async {
    await AuthRepository().signOut();
    if (!mounted) return;
    // The AuthGate shows Login by itself once the user is signed out.
    // Closing any screens opened on top makes sure the gate is visible.
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final user = widget.user;
    final initial = user.fullName.trim().isEmpty
        ? '?'
        : user.fullName.trim()[0].toUpperCase();

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.m),
              children: [
                const SizedBox(height: AppSpacing.s),
                Text('Profile', style: textTheme.headlineLarge),
                const SizedBox(height: AppSpacing.l),
                Center(
                  child: CircleAvatar(
                    radius: 44,
                    backgroundColor: colors.primary,
                    foregroundColor: colors.onPrimary,
                    child: Text(
                      initial,
                      style: textTheme.headlineMedium?.copyWith(
                        color: colors.onPrimary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.m),
                Text(
                  user.fullName,
                  textAlign: TextAlign.center,
                  style: textTheme.headlineMedium,
                ),
                const SizedBox(height: AppSpacing.s),
                Center(child: ChipLabel(label: user.role.label)),
                const SizedBox(height: AppSpacing.l),
                Card(
                  child: Column(
                    children: [
                      InfoRow(
                        icon: Icons.badge_outlined,
                        label: 'University ID',
                        value: user.universityId,
                      ),
                      const Divider(),
                      InfoRow(
                        icon: Icons.mail_outline_rounded,
                        label: 'Email',
                        value: user.email,
                      ),
                      const Divider(),
                      InfoRow(
                        icon: Icons.verified_user_outlined,
                        label: 'Role',
                        value: user.role.label,
                      ),
                    ],
                  ),
                ),
                if (_studentInfo != null) ...[
                  const SizedBox(height: AppSpacing.m),
                  _StudentCard(info: _studentInfo!, onRetry: _retry),
                ],
                const SizedBox(height: AppSpacing.l),
                OutlinedButton.icon(
                  onPressed: _logOut,
                  icon: const Icon(Icons.logout_rounded),
                  label: const Text('Log out'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// What the student card shows. Both are null when the student has no
/// students document or class yet.
class _StudentInfo {
  const _StudentInfo({this.schoolClass, this.faculty});

  final ClassModel? schoolClass;
  final FacultyModel? faculty;
}

class _StudentCard extends StatelessWidget {
  const _StudentCard({required this.info, required this.onRetry});

  final Future<_StudentInfo> info;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: FutureBuilder<_StudentInfo>(
        future: info,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Padding(
              padding: EdgeInsets.all(AppSpacing.l),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          if (snapshot.hasError) {
            return ListTile(
              leading: const Icon(Icons.cloud_off_rounded),
              title: const Text('Could not load your class.'),
              trailing: TextButton(
                onPressed: onRetry,
                child: const Text('Try again'),
              ),
            );
          }

          final schoolClass = snapshot.data!.schoolClass;
          final faculty = snapshot.data!.faculty;
          return Column(
            children: [
              InfoRow(
                icon: Icons.groups_outlined,
                label: 'Class',
                value: schoolClass?.name ?? 'Not assigned yet',
              ),
              const Divider(),
              InfoRow(
                icon: Icons.timeline_outlined,
                label: 'Semester',
                value: schoolClass == null ? '' : '${schoolClass.semester}',
              ),
              const Divider(),
              InfoRow(
                icon: Icons.account_balance_outlined,
                label: 'Faculty',
                value: faculty?.name ?? '',
              ),
            ],
          );
        },
      ),
    );
  }
}
