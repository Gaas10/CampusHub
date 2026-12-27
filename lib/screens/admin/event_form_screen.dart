import 'package:flutter/material.dart';

import '../../models/class_model.dart';
import '../../models/event_model.dart';
import '../../models/faculty_model.dart';
import '../../repositories/auth_repository.dart';
import '../../repositories/class_repository.dart';
import '../../repositories/event_repository.dart';
import '../../repositories/faculty_repository.dart';
import '../../theme/app_theme.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/date_time_field.dart';
import '../../widgets/link_dropdown.dart';
import '../../widgets/save_button.dart';
import '../../widgets/state_views.dart';

/// Add and edit an event. The audience decides who sees it: everyone, one
/// faculty or one class.
class EventFormScreen extends StatefulWidget {
  const EventFormScreen({super.key, this.event});

  /// The event to edit, or null to add a new one.
  final EventModel? event;

  @override
  State<EventFormScreen> createState() => _EventFormScreenState();
}

class _EventFormScreenState extends State<EventFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _placeController = TextEditingController();
  final _organizerController = TextEditingController();
  final _repository = EventRepository();
  final _faculties = FacultyRepository().watchFaculties();
  final _classes = ClassRepository().watchClasses();

  EventCategory _category = EventCategory.workshop;
  EventAudience _audience = EventAudience.everyone;
  DateTime? _startAt;
  DateTime? _endAt;
  String? _facultyId;
  String? _classId;
  bool _saving = false;

  bool get _isEditing => widget.event != null;

  @override
  void initState() {
    super.initState();
    final event = widget.event;
    if (event != null) {
      _titleController.text = event.title;
      _descriptionController.text = event.description;
      _placeController.text = event.place;
      _organizerController.text = event.organizer;
      _category = event.category;
      _audience = event.audience;
      _startAt = event.startAt;
      _endAt = event.endAt;
      _facultyId = event.facultyId;
      _classId = event.classId;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _placeController.dispose();
    _organizerController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final forFaculty = _audience == EventAudience.faculty;
    final forClass = _audience == EventAudience.class_;
    // Null while a drop-down is still loading.
    if (forFaculty && _facultyId == null) return;
    if (forClass && _classId == null) return;

    setState(() => _saving = true);
    final event = EventModel(
      id: widget.event?.id ?? '',
      title: _titleController.text.trim(),
      category: _category,
      description: _descriptionController.text.trim(),
      startAt: _startAt!,
      endAt: _endAt!,
      place: _placeController.text.trim(),
      organizer: _organizerController.text.trim(),
      audience: _audience,
      // Only the ID that belongs to the audience is saved.
      facultyId: forFaculty ? _facultyId : null,
      classId: forClass ? _classId : null,
      // An edit keeps the name of the admin who created the event.
      createdBy: widget.event?.createdBy ?? AuthRepository().currentUser!.uid,
    );

    try {
      if (_isEditing) {
        await _repository.updateEvent(event);
      } else {
        await _repository.addEvent(event);
      }
      _closeWithMessage(_isEditing ? 'Event saved.' : 'Event added.');
    } catch (error) {
      _showMessage(friendlyErrorMessage(error));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final confirmed = await confirmDelete(context, 'this event');
    if (!confirmed || !mounted) return;

    setState(() => _saving = true);
    try {
      await _repository.deleteEvent(widget.event!.id);
      _closeWithMessage('Event deleted.');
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

  String? _validateEnd(DateTime? end) {
    if (end == null) return 'Choose the end.';
    if (_startAt != null && !end.isAfter(_startAt!)) {
      return 'The end must be after the start.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit event' : 'New event'),
        actions: [
          if (_isEditing)
            IconButton(
              tooltip: 'Delete event',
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
                    _textField(
                      controller: _titleController,
                      label: 'Title',
                      icon: Icons.title_rounded,
                      error: 'Enter the title.',
                    ),
                    DropdownButtonFormField<EventCategory>(
                      initialValue: _category,
                      decoration: const InputDecoration(
                        labelText: 'Category',
                        prefixIcon: Icon(Icons.category_outlined),
                      ),
                      items: [
                        for (final category in EventCategory.values)
                          DropdownMenuItem(
                            value: category,
                            child: Text(category.label),
                          ),
                      ],
                      onChanged: (value) => _category = value!,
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
                      label: 'Starts',
                      value: _startAt,
                      onChanged: (value) => _startAt = value,
                      validator: (value) =>
                          value == null ? 'Choose the start.' : null,
                    ),
                    DateTimeField(
                      label: 'Ends',
                      value: _endAt,
                      onChanged: (value) => _endAt = value,
                      validator: _validateEnd,
                    ),
                    _textField(
                      controller: _placeController,
                      label: 'Place',
                      icon: Icons.place_outlined,
                      error: 'Enter the place.',
                    ),
                    _textField(
                      controller: _organizerController,
                      label: 'Organizer',
                      icon: Icons.person_outline,
                      error: 'Enter the organizer.',
                    ),
                    DropdownButtonFormField<EventAudience>(
                      initialValue: _audience,
                      decoration: const InputDecoration(
                        labelText: 'Audience',
                        prefixIcon: Icon(Icons.visibility_outlined),
                      ),
                      items: [
                        for (final audience in EventAudience.values)
                          DropdownMenuItem(
                            value: audience,
                            child: Text(audience.label),
                          ),
                      ],
                      onChanged: (value) => setState(() => _audience = value!),
                    ),
                    if (_audience == EventAudience.faculty)
                      LinkDropdown<FacultyModel>(
                        label: 'Faculty',
                        icon: Icons.account_balance_outlined,
                        stream: _faculties,
                        idOf: (faculty) => faculty.id,
                        nameOf: (faculty) => faculty.name,
                        value: _facultyId,
                        onChanged: (id) => setState(() => _facultyId = id),
                        emptyHint: 'No faculties yet. Add one in Academic.',
                      ),
                    if (_audience == EventAudience.class_)
                      LinkDropdown<ClassModel>(
                        label: 'Class',
                        icon: Icons.groups_outlined,
                        stream: _classes,
                        idOf: (schoolClass) => schoolClass.id,
                        nameOf: (schoolClass) => schoolClass.name,
                        value: _classId,
                        onChanged: (id) => setState(() => _classId = id),
                        emptyHint: 'No classes yet. Add one in Academic.',
                      ),
                    SaveButton(
                      label: _isEditing ? 'Save changes' : 'Add event',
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

  /// A required one-line text field.
  Widget _textField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required String error,
  }) {
    return TextFormField(
      controller: controller,
      textCapitalization: TextCapitalization.sentences,
      decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon)),
      validator: (value) => (value ?? '').trim().isEmpty ? error : null,
    );
  }
}
