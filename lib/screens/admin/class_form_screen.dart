import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/class_model.dart';
import '../../models/faculty_model.dart';
import '../../repositories/class_repository.dart';
import '../../repositories/faculty_repository.dart';
import '../../repositories/in_use_exception.dart';
import '../../theme/app_theme.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/state_views.dart';

/// PART A — add and edit a class: name, semester and faculty.
///
/// The faculty is chosen from a drop-down filled live from the faculties
/// collection, and the class saves only the faculty's ID (facultyId).
class ClassFormScreen extends StatefulWidget {
  const ClassFormScreen({super.key, this.schoolClass});

  /// The class to edit, or null to add a new one.
  /// (Not called `class`: that is a Dart keyword.)
  final ClassModel? schoolClass;

  @override
  State<ClassFormScreen> createState() => _ClassFormScreenState();
}

class _ClassFormScreenState extends State<ClassFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _semesterController = TextEditingController();
  final _classRepository = ClassRepository();

  late final Stream<List<FacultyModel>> _faculties;
  String? _facultyId;
  bool _saving = false;

  bool get _isEditing => widget.schoolClass != null;

  @override
  void initState() {
    super.initState();
    _faculties = FacultyRepository().watchFaculties();

    final schoolClass = widget.schoolClass;
    if (schoolClass != null) {
      _nameController.text = schoolClass.name;
      _semesterController.text = '${schoolClass.semester}';
      _facultyId = schoolClass.facultyId;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _semesterController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    final schoolClass = ClassModel(
      id: widget.schoolClass?.id ?? '',
      name: _nameController.text.trim(),
      // The validator already checked that this is a whole number.
      semester: int.parse(_semesterController.text),
      facultyId: _facultyId!,
    );

    try {
      if (_isEditing) {
        await _classRepository.updateClass(schoolClass);
      } else {
        await _classRepository.addClass(schoolClass);
      }
      _closeWithMessage(_isEditing ? 'Class saved.' : 'Class added.');
    } catch (error) {
      _showMessage(friendlyErrorMessage(error));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final confirmed = await confirmDelete(context, 'this class');
    if (!confirmed || !mounted) return;

    setState(() => _saving = true);
    try {
      await _classRepository.deleteClass(widget.schoolClass!.id);
      _closeWithMessage('Class deleted.');
    } on InUseException catch (e) {
      // Students or courses still point to this class: nothing was deleted.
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

  void _closeWithMessage(String text) {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger.showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit class' : 'New class'),
        actions: [
          if (_isEditing)
            IconButton(
              tooltip: 'Delete class',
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
                    textCapitalization: TextCapitalization.characters,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Class name',
                      hintText: 'CS-7A',
                      prefixIcon: Icon(Icons.groups_outlined),
                    ),
                    validator: (value) {
                      if ((value ?? '').trim().isEmpty) {
                        return 'Enter the class name.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.m),
                  TextFormField(
                    controller: _semesterController,
                    keyboardType: TextInputType.number,
                    // Only digits can be typed, so int.parse is safe later.
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      labelText: 'Semester',
                      hintText: '7',
                      prefixIcon: Icon(Icons.timeline_outlined),
                    ),
                    validator: (value) {
                      final semester = int.tryParse(value ?? '');
                      if (semester == null || semester < 1 || semester > 12) {
                        return 'Enter a semester from 1 to 12.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.m),
                  _facultyDropdown(),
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
                        : Text(_isEditing ? 'Save changes' : 'Add class'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// A drop-down of all faculties, filled live from Firestore.
  Widget _facultyDropdown() {
    return StreamBuilder<List<FacultyModel>>(
      stream: _faculties,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Text(
            friendlyErrorMessage(snapshot.error),
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          );
        }
        if (!snapshot.hasData) {
          return const LinearProgressIndicator();
        }

        final faculties = snapshot.data!;
        // A drop-down may only show a value that is one of its items. If the
        // saved faculty was deleted, start empty and ask for a new one.
        final known = faculties.any((faculty) => faculty.id == _facultyId);

        return DropdownButtonFormField<String>(
          initialValue: known ? _facultyId : null,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: 'Faculty',
            prefixIcon: const Icon(Icons.account_balance_outlined),
            helperText: faculties.isEmpty
                ? 'No faculties yet. Add one in Academic › Faculties first.'
                : null,
          ),
          items: [
            for (final faculty in faculties)
              DropdownMenuItem(value: faculty.id, child: Text(faculty.name)),
          ],
          onChanged: (value) => setState(() => _facultyId = value),
          validator: (value) => value == null ? 'Choose a faculty.' : null,
        );
      },
    );
  }
}
