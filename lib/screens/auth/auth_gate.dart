// Only the User type is used here; the sign-in itself goes through AuthRepository.
import 'package:firebase_auth/firebase_auth.dart' show User;
import 'package:flutter/material.dart';

import '../../models/user_model.dart';
import '../../repositories/auth_repository.dart';
import '../../repositories/user_repository.dart';
import '../../theme/app_theme.dart';
import '../../widgets/state_views.dart';
import '../admin/admin_shell.dart';
import '../lecturer/lecturer_shell.dart';
import '../student/student_shell.dart';
import 'login_screen.dart';

/// Decides what the user sees, from two facts:
///   1. Is someone signed in?   (Firebase Authentication)
///   2. What is their role?     (users/{uid} in Firestore)
///
/// It listens to the sign-in state, so it reacts on its own: after Log in it
/// opens the right shell, and after Log out it shows Login again. No screen
/// has to navigate to Login or to a shell itself.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final _authRepository = AuthRepository();
  final _userRepository = UserRepository();

  // Created once. A new stream on every build would restart the listening.
  late final Stream<User?> _authState = _authRepository.authStateChanges();

  String? _profileUid;
  Future<UserModel?>? _profile;

  /// Reads the profile once per signed-in user, not on every rebuild.
  Future<UserModel?> _profileOf(String uid) {
    if (uid != _profileUid) {
      _profileUid = uid;
      _profile = _userRepository.getUser(uid);
    }
    return _profile!;
  }

  void _retry() {
    // Braces, not =>: setState() refuses a function that returns a Future.
    setState(() {
      _profile = _userRepository.getUser(_profileUid!);
    });
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _authState,
      builder: (context, authSnapshot) {
        if (authSnapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: LoadingView());
        }

        final user = authSnapshot.data;
        if (user == null) {
          // Signed out: forget the old profile, so the next login reads again.
          _profileUid = null;
          // Close any screen still open on top of the gate (for example a
          // form), so Login is what the user sees. Profile does this too;
          // this also covers a sign-out that starts anywhere else.
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
          });
          return const LoginScreen();
        }

        return FutureBuilder<UserModel?>(
          future: _profileOf(user.uid),
          builder: (context, profileSnapshot) {
            if (profileSnapshot.connectionState != ConnectionState.done) {
              return const Scaffold(body: LoadingView());
            }
            if (profileSnapshot.hasError) {
              return _GateProblem(
                onLogOut: _authRepository.signOut,
                child: ErrorView(error: profileSnapshot.error, onRetry: _retry),
              );
            }

            final profile = profileSnapshot.data;
            if (profile == null) {
              return _GateProblem(
                onLogOut: _authRepository.signOut,
                child: _NoProfileView(email: user.email ?? ''),
              );
            }

            // Exhaustive: if a new role is added to UserRole, this switch
            // stops compiling until the new role gets a shell.
            return switch (profile.role) {
              UserRole.student => StudentShell(user: profile),
              UserRole.lecturer => LecturerShell(user: profile),
              UserRole.admin => AdminShell(user: profile),
            };
          },
        );
      },
    );
  }
}

/// A full screen for a problem the user cannot fix inside the app,
/// with a Log out button so they are never stuck.
class _GateProblem extends StatelessWidget {
  const _GateProblem({required this.child, required this.onLogOut});

  final Widget child;
  final VoidCallback onLogOut;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(child: child),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.l),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: OutlinedButton.icon(
                  onPressed: onLogOut,
                  icon: const Icon(Icons.logout_rounded),
                  label: const Text('Log out'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NoProfileView extends StatelessWidget {
  const _NoProfileView({required this.email});

  final String email;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.person_off_outlined,
                size: 48,
                color: colors.onSurfaceVariant,
              ),
              const SizedBox(height: AppSpacing.m),
              Text(
                'Your account has no profile yet. Ask the admin.',
                textAlign: TextAlign.center,
                style: textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.s),
              Text(
                'You are signed in as $email, but there is no users '
                'document for this account in Firestore.',
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
