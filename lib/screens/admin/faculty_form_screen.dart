import 'package:flutter/material.dart';

import '../../models/faculty_model.dart';
import '../../repositories/faculty_repository.dart';
import '../../repositories/in_use_exception.dart';
import '../../theme/app_theme.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/state_views.dart';

/// PART A — add and edit a faculty in one screen.
///
/// FacultyFormScreen()                  → add a new faculty
/// FacultyFormScreen(faculty: faculty)  → edit it; the bin icon deletes it
class FacultyFormScreen extends StatefulWidget {
  const FacultyFormScreen({super.key, this.faculty});

  /// The faculty to edit, or null to add a new one.
  final FacultyModel? faculty;

  @override
  State<FacultyFormScreen> createState() => _FacultyFormScreenState();
}

class _FacultyFormScreenState extends State<FacultyFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _repository = FacultyRepository();

  bool _saving = false;

  bool get _isEditing => widget.faculty != null;

  @override
  void initState() {
    super.initState();
    // When editing, start with the saved name.
    _nameController.text = widget.faculty?.name ?? '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    // Check on the device first; the Firestore rules are the real check.
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    final faculty = FacultyModel(
      id: widget.faculty?.id ?? '', // ignored by addFaculty
      name: _nameController.text.trim(),
    );

    try {
      if (_isEditing) {
        await _repository.updateFaculty(faculty);
      } else {
        await _repository.addFaculty(faculty);
      }
      _closeWithMessage(_isEditing ? 'Faculty saved.' : 'Faculty added.');
    } catch (error) {
      _showMessage(friendlyErrorMessage(error));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final confirmed = await confirmDelete(context, 'this faculty');
    if (!confirmed || !mounted) return;

    setState(() => _saving = true);
    try {
      await _repository.deleteFaculty(widget.faculty!.id);
      _closeWithMessage('Faculty deleted.');
    } on InUseException catch (e) {
      // Classes still point to this faculty: nothing was deleted.
      _showMessage(e.message);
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

  /// Goes back to the list and shows [text] there.
  void _closeWithMessage(String text) {
    if (!mounted) return;
    // Take the messenger before pop: it belongs to the app, so the SnackBar
    // stays on screen after this form closes.
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger.showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit faculty' : 'New faculty'),
        actions: [
          if (_isEditing)
            IconButton(
              tooltip: 'Delete faculty',
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: _saving ? null : _delete,
            ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.m),
                children: [
                  TextFormField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _save(),
                    decoration: const InputDecoration(
                      labelText: 'Faculty name',
                      hintText: 'Computer Science',
                      prefixIcon: Icon(Icons.account_balance_outlined),
                    ),
                    validator: (value) {
                      if ((value ?? '').trim().isEmpty) {
                        return 'Enter the faculty name.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.l),
                  FilledButton(
                    onPressed: _saving ? null : _save,
                    child: _saving
                        ? SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.4,
                              color: colors.onPrimary,
                            ),
                          )
                        : Text(_isEditing ? 'Save changes' : 'Add faculty'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
