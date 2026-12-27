import 'package:flutter/material.dart';

import '../../models/class_model.dart';
import '../../models/student_model.dart';
import '../../models/user_model.dart';
import '../../repositories/auth_repository.dart';
import '../../repositories/class_repository.dart';
import '../../repositories/student_repository.dart';
import '../../repositories/user_repository.dart';
import '../../theme/app_theme.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/link_dropdown.dart';
import '../../widgets/save_button.dart';
import '../../widgets/state_views.dart';

/// Add and edit a person's profile (users/{uid}), and for a student also
/// their class (students/{uid}).
///
/// The login itself is created in the Firebase console, not here: the app
/// can only create an account by signing the admin out and the new user in.
class UserFormScreen extends StatefulWidget {
  const UserFormScreen({super.key, this.user});

  /// The user to edit, or null to add a new one.
  final UserModel? user;

  @override
  State<UserFormScreen> createState() => _UserFormScreenState();
}

class _UserFormScreenState extends State<UserFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _uidController = TextEditingController();
  final _universityIdController = TextEditingController();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _userRepository = UserRepository();
  final _studentRepository = StudentRepository();
  final _classes = ClassRepository().watchClasses();

  UserRole _role = UserRole.student;
  String? _classId;
  bool _loadingClass = false;
  bool _saving = false;

  bool get _isEditing => widget.user != null;

  /// Admins cannot delete themselves or change their own role: with no admin
  /// left, nobody could manage the app any more.
  bool get _isMe => widget.user?.id == AuthRepository().currentUser?.uid;

  @override
  void initState() {
    super.initState();
    final user = widget.user;
    if (user != null) {
      _uidController.text = user.id;
      _universityIdController.text = user.universityId;
      _nameController.text = user.fullName;
      _emailController.text = user.email;
      _role = user.role;
      if (user.role == UserRole.student) _loadClass(user.id);
    }
  }

  @override
  void dispose() {
    _uidController.dispose();
    _universityIdController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  /// The class is not in users/{uid} but in students/{uid}.
  Future<void> _loadClass(String uid) async {
    _loadingClass = true;
    try {
      final student = await _studentRepository.getStudent(uid);
      _classId = student?.classId;
    } catch (error) {
      _showMessage(friendlyErrorMessage(error));
    } finally {
      if (mounted) setState(() => _loadingClass = false);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final isStudent = _role == UserRole.student;
    // Null while the class drop-down is still loading.
    if (isStudent && _classId == null) return;

    setState(() => _saving = true);
    final user = UserModel(
      id: _uidController.text.trim(),
      universityId: _universityIdController.text.trim(),
      fullName: _nameController.text.trim(),
      email: _emailController.text.trim(),
      role: _role,
    );

    try {
      if (_isEditing) {
        await _userRepository.updateUser(user);
      } else {
        // addUser would replace an existing profile with the same UID.
        if (await _userRepository.getUser(user.id) != null) {
          _showMessage('This UID already has a profile. Edit it instead.');
          return;
        }
        await _userRepository.addUser(user);
      }

      if (isStudent) {
        await _studentRepository.saveStudent(
          StudentModel(id: user.id, classId: _classId!),
        );
      } else if (widget.user?.role == UserRole.student) {
        // No longer a student: leave no record behind in the old class.
        await _studentRepository.deleteStudent(user.id);
      }
      _closeWithMessage(_isEditing ? 'Profile saved.' : 'Profile added.');
    } catch (error) {
      _showMessage(friendlyErrorMessage(error));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final confirmed = await confirmDelete(
      context,
      'this profile',
      message:
          'This cannot be undone. The login account stays in Firebase '
          'Authentication: delete it there too.',
    );
    if (!confirmed || !mounted) return;

    setState(() => _saving = true);
    try {
      // An app cannot delete someone else's login account, only the two
      // documents. Without a profile, the AuthGate lets the person no further.
      final uid = widget.user!.id;
      await _studentRepository.deleteStudent(uid);
      await _userRepository.deleteUser(uid);
      _closeWithMessage('Profile deleted.');
    } catch (error) {
      _showMessage(friendlyErrorMessage(error));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _showMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  void _closeWithMessage(String text) {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger.showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit user' : 'New user'),
        actions: [
          if (_isEditing && !_isMe)
            IconButton(
              tooltip: 'Delete user',
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: _saving ? null : _delete,
            ),
        ],
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Form(
              key: _formKey,
              // Not a ListView: that removes fields that are scrolled away,
              // and then validate() would skip them.
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.m),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _uidController,
                      readOnly: _isEditing,
                      decoration: InputDecoration(
                        labelText: 'User UID',
                        prefixIcon: const Icon(Icons.key_outlined),
                        helperText: _isEditing
                            ? 'The UID cannot be changed.'
                            : 'In the Firebase console, open Authentication › '
                                  'Users, add the user, then copy the UID here.',
                        helperMaxLines: 3,
                      ),
                      validator: (value) {
                        final uid = (value ?? '').trim();
                        if (uid.isEmpty) return 'Paste the UID.';
                        if (uid.contains(RegExp(r'[\s/]'))) {
                          return 'A UID has no spaces or slashes.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.m),
                    TextFormField(
                      controller: _universityIdController,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'University ID',
                        hintText: '20240153',
                        prefixIcon: Icon(Icons.badge_outlined),
                      ),
                      validator: (value) => (value ?? '').trim().isEmpty
                          ? 'Enter the university ID.'
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.m),
                    TextFormField(
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Full name',
                        hintText: 'Hodan Ali',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                      validator: (value) => (value ?? '').trim().isEmpty
                          ? 'Enter the full name.'
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.m),
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      autocorrect: false,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        hintText: 'The same email as the login',
                        prefixIcon: Icon(Icons.mail_outline_rounded),
                      ),
                      validator: (value) => (value ?? '').contains('@')
                          ? null
                          : 'Enter the email of the login account.',
                    ),
                    const SizedBox(height: AppSpacing.m),
                    DropdownButtonFormField<UserRole>(
                      initialValue: _role,
                      decoration: InputDecoration(
                        labelText: 'Role',
                        prefixIcon: const Icon(Icons.verified_user_outlined),
                        helperText: _isMe
                            ? 'You cannot change your own role.'
                            : null,
                      ),
                      items: [
                        for (final role in UserRole.values)
                          DropdownMenuItem(
                            value: role,
                            child: Text(role.label),
                          ),
                      ],
                      onChanged: _isMe
                          ? null
                          : (role) => setState(() => _role = role!),
                    ),
                    if (_role == UserRole.student) ...[
                      const SizedBox(height: AppSpacing.m),
                      if (_loadingClass)
                        const LinearProgressIndicator()
                      else
                        LinkDropdown<ClassModel>(
                          label: 'Class',
                          icon: Icons.groups_outlined,
                          stream: _classes,
                          idOf: (schoolClass) => schoolClass.id,
                          nameOf: (schoolClass) => schoolClass.name,
                          value: _classId,
                          onChanged: (id) => setState(() => _classId = id),
                          emptyHint:
                              'No classes yet. Add one in Academic › Classes.',
                        ),
                    ],
                    const SizedBox(height: AppSpacing.l),
                    SaveButton(
                      label: _isEditing ? 'Save changes' : 'Add user',
                      saving: _saving,
                      onPressed: _save,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
