import 'package:flutter/material.dart';

import '../../models/announcement_model.dart';
import '../../repositories/announcement_repository.dart';
import '../../repositories/auth_repository.dart';
import '../../theme/app_theme.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/save_button.dart';
import '../../widgets/state_views.dart';

/// Add and edit an announcement: title, message, office and "Important".
class AnnouncementFormScreen extends StatefulWidget {
  const AnnouncementFormScreen({super.key, this.announcement});

  /// The announcement to edit, or null to add a new one.
  final AnnouncementModel? announcement;

  @override
  State<AnnouncementFormScreen> createState() => _AnnouncementFormScreenState();
}

class _AnnouncementFormScreenState extends State<AnnouncementFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _messageController = TextEditingController();
  final _officeController = TextEditingController();
  final _repository = AnnouncementRepository();

  bool _isImportant = false;
  bool _saving = false;

  bool get _isEditing => widget.announcement != null;

  @override
  void initState() {
    super.initState();
    final announcement = widget.announcement;
    if (announcement != null) {
      _titleController.text = announcement.title;
      _messageController.text = announcement.message;
      _officeController.text = announcement.office;
      _isImportant = announcement.isImportant;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _messageController.dispose();
    _officeController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    final announcement = AnnouncementModel(
      id: widget.announcement?.id ?? '',
      title: _titleController.text.trim(),
      message: _messageController.text.trim(),
      office: _officeController.text.trim(),
      isImportant: _isImportant,
      // An edit keeps the name of the admin who published it.
      createdBy:
          widget.announcement?.createdBy ?? AuthRepository().currentUser!.uid,
    );

    try {
      if (_isEditing) {
        await _repository.updateAnnouncement(announcement);
      } else {
        await _repository.addAnnouncement(announcement);
      }
      _closeWithMessage(
        _isEditing ? 'Announcement saved.' : 'Announcement added.',
      );
    } catch (error) {
      _showMessage(friendlyErrorMessage(error));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final confirmed = await confirmDelete(context, 'this announcement');
    if (!confirmed || !mounted) return;

    setState(() => _saving = true);
    try {
      await _repository.deleteAnnouncement(widget.announcement!.id);
      _closeWithMessage('Announcement deleted.');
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
        title: Text(_isEditing ? 'Edit announcement' : 'New announcement'),
        actions: [
          if (_isEditing)
            IconButton(
              tooltip: 'Delete announcement',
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
                      controller: _titleController,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Title',
                        prefixIcon: Icon(Icons.title_rounded),
                      ),
                      validator: (value) => (value ?? '').trim().isEmpty
                          ? 'Enter the title.'
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.m),
                    TextFormField(
                      controller: _messageController,
                      textCapitalization: TextCapitalization.sentences,
                      minLines: 4,
                      maxLines: 8,
                      decoration: const InputDecoration(
                        labelText: 'Message',
                        alignLabelWithHint: true,
                      ),
                      validator: (value) => (value ?? '').trim().isEmpty
                          ? 'Enter the message.'
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.m),
                    TextFormField(
                      controller: _officeController,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Office',
                        hintText: 'Registrar',
                        prefixIcon: Icon(Icons.apartment_outlined),
                      ),
                      validator: (value) => (value ?? '').trim().isEmpty
                          ? 'Enter the office.'
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.s),
                    SwitchListTile(
                      title: const Text('Important'),
                      subtitle: const Text(
                        'Shown first, and on the Home screen',
                      ),
                      value: _isImportant,
                      onChanged: (value) =>
                          setState(() => _isImportant = value),
                    ),
                    const SizedBox(height: AppSpacing.m),
                    SaveButton(
                      label: _isEditing ? 'Save changes' : 'Publish',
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
