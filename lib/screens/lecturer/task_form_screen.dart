import 'package:flutter/material.dart';

import '../../models/course_model.dart';
import '../../models/task_model.dart';
import '../../repositories/auth_repository.dart';
import '../../repositories/task_repository.dart';
import '../../theme/app_theme.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/date_time_field.dart';
import '../../widgets/save_button.dart';
import '../../widgets/state_views.dart';

/// Add and edit a task of one [course].
class TaskFormScreen extends StatefulWidget {
  const TaskFormScreen({super.key, required this.course, this.task});

  final CourseModel course;

  /// The task to edit, or null to add a new one.
  final TaskModel? task;

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _repository = TaskRepository();

  TaskType _type = TaskType.assignment;
  DateTime? _dueAt;
  bool _saving = false;

  bool get _isEditing => widget.task != null;

  @override
  void initState() {
    super.initState();
    final task = widget.task;
    if (task != null) {
      _titleController.text = task.title;
      _descriptionController.text = task.description;
      _type = task.type;
      _dueAt = task.dueAt;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    final task = TaskModel(
      id: widget.task?.id ?? '',
      courseId: widget.course.id,
      // Copied from the course: students find their tasks by classId.
      classId: widget.course.classId,
      type: _type,
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      dueAt: _dueAt!,
      // The rules only accept a task in the lecturer's own name.
      createdBy: widget.task?.createdBy ?? AuthRepository().currentUser!.uid,
    );

    try {
      if (_isEditing) {
        await _repository.updateTask(task);
      } else {
        await _repository.addTask(task);
      }
      _closeWithMessage(_isEditing ? 'Task saved.' : 'Task added.');
    } catch (error) {
      _showMessage(friendlyErrorMessage(error));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final confirmed = await confirmDelete(context, 'this task');
    if (!confirmed || !mounted) return;

    setState(() => _saving = true);
    try {
      await _repository.deleteTask(widget.task!.id);
      _closeWithMessage('Task deleted.');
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
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit task' : 'New task'),
        actions: [
          if (_isEditing)
            IconButton(
              tooltip: 'Delete task',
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
                  spacing: AppSpacing.m,
                  children: [
                    Text(
                      '${widget.course.code} · ${widget.course.name}',
                      style: textTheme.titleMedium,
                    ),
                    TextFormField(
                      controller: _titleController,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Title',
                        prefixIcon: Icon(Icons.title_rounded),
                      ),
                      validator: (value) => (value ?? '').trim().isEmpty
                          ? 'Enter the title.'
                          : null,
                    ),
                    DropdownButtonFormField<TaskType>(
                      initialValue: _type,
                      decoration: const InputDecoration(
                        labelText: 'Type',
                        prefixIcon: Icon(Icons.category_outlined),
                      ),
                      items: [
                        for (final type in TaskType.values)
                          DropdownMenuItem(
                            value: type,
                            child: Text(type.label),
                          ),
                      ],
                      onChanged: (value) => _type = value!,
                    ),
                    TextFormField(
                      controller: _descriptionController,
                      minLines: 3,
                      maxLines: 6,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        alignLabelWithHint: true,
                      ),
                    ),
                    DateTimeField(
                      label: 'Due',
                      value: _dueAt,
                      onChanged: (value) => _dueAt = value,
                      validator: (value) => value == null
                          ? 'Choose the due date and time.'
                          : null,
                    ),
                    SaveButton(
                      label: _isEditing ? 'Save changes' : 'Add task',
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
