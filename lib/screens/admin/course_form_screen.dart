import 'package:flutter/material.dart';

import '../../models/class_model.dart';
import '../../models/course_model.dart';
import '../../models/user_model.dart';
import '../../repositories/class_repository.dart';
import '../../repositories/course_repository.dart';
import '../../repositories/in_use_exception.dart';
import '../../repositories/user_repository.dart';
import '../../theme/app_theme.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/link_dropdown.dart';
import '../../widgets/save_button.dart';
import '../../widgets/state_views.dart';

/// Add and edit a course: code, name, class and lecturer.
class CourseFormScreen extends StatefulWidget {
  const CourseFormScreen({super.key, this.course});

  /// The course to edit, or null to add a new one.
  final CourseModel? course;

  @override
  State<CourseFormScreen> createState() => _CourseFormScreenState();
}

class _CourseFormScreenState extends State<CourseFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  final _nameController = TextEditingController();
  final _repository = CourseRepository();

  // Created once: a new stream on every build would reload the drop-downs.
  final _classes = ClassRepository().watchClasses();
  final _lecturers = UserRepository().watchLecturers();

  String? _classId;
  String? _lecturerId;
  bool _saving = false;

  bool get _isEditing => widget.course != null;

  @override
  void initState() {
    super.initState();
    final course = widget.course;
    if (course != null) {
      _codeController.text = course.code;
      _nameController.text = course.name;
      _classId = course.classId;
      _lecturerId = course.lecturerId;
    }
  }

  @override
  void dispose() {
    _codeController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    // Null while the drop-downs are still loading.
    if (_classId == null || _lecturerId == null) return;

    setState(() => _saving = true);
    final course = CourseModel(
      id: widget.course?.id ?? '',
      code: _codeController.text.trim(),
      name: _nameController.text.trim(),
      classId: _classId!,
      lecturerId: _lecturerId!,
    );

    try {
      if (_isEditing) {
        await _repository.updateCourse(course);
      } else {
        await _repository.addCourse(course);
      }
      _closeWithMessage(_isEditing ? 'Course saved.' : 'Course added.');
    } catch (error) {
      _showMessage(friendlyErrorMessage(error));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final confirmed = await confirmDelete(context, 'this course');
    if (!confirmed || !mounted) return;

    setState(() => _saving = true);
    try {
      await _repository.deleteCourse(widget.course!.id);
      _closeWithMessage('Course deleted.');
    } on InUseException catch (e) {
      // Tasks still point to this course: nothing was deleted.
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
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit course' : 'New course'),
        actions: [
          if (_isEditing)
            IconButton(
              tooltip: 'Delete course',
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
                      controller: _codeController,
                      textCapitalization: TextCapitalization.characters,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Course code',
                        hintText: 'CS-341',
                        prefixIcon: Icon(Icons.tag_rounded),
                      ),
                      validator: (value) => (value ?? '').trim().isEmpty
                          ? 'Enter the course code.'
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.m),
                    TextFormField(
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Course name',
                        hintText: 'Mobile Application Development',
                        prefixIcon: Icon(Icons.menu_book_outlined),
                      ),
                      validator: (value) => (value ?? '').trim().isEmpty
                          ? 'Enter the course name.'
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.m),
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
                    const SizedBox(height: AppSpacing.m),
                    LinkDropdown<UserModel>(
                      label: 'Lecturer',
                      icon: Icons.person_outline,
                      stream: _lecturers,
                      idOf: (user) => user.id,
                      nameOf: (user) => user.fullName,
                      value: _lecturerId,
                      onChanged: (id) => setState(() => _lecturerId = id),
                      emptyHint: 'No lecturers yet. Add one in People.',
                    ),
                    const SizedBox(height: AppSpacing.l),
                    SaveButton(
                      label: _isEditing ? 'Save changes' : 'Add course',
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
