import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/teacher_viewmodel.dart';
import '../../widgets/custom_button.dart';

class PublishAnnouncementScreen extends StatefulWidget {
  const PublishAnnouncementScreen({super.key});

  @override
  State<PublishAnnouncementScreen> createState() =>
      _PublishAnnouncementScreenState();
}

class _PublishAnnouncementScreenState extends State<PublishAnnouncementScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();
  String _audience = 'My classes';

  @override
  void dispose() {
    _titleController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _publish() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final bool published = await context
        .read<TeacherViewModel>()
        .publishAnnouncement(
          title: _titleController.text,
          message: _messageController.text,
          audience: _audience,
        );
    if (!mounted) {
      return;
    }
    if (published) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Announcement published.')));
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.read<TeacherViewModel>().errorMessage ??
                'Unable to publish announcement.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isSaving = context.watch<TeacherViewModel>().isSaving;
    return Scaffold(
      appBar: AppBar(title: const Text('Publish Announcement')),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: <Widget>[
                  Text(
                    'Share an update',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _titleController,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Announcement title',
                    ),
                    validator: _required,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: _audience,
                    decoration: const InputDecoration(labelText: 'Audience'),
                    items:
                        const <String>['My classes', 'All students', 'Parents']
                            .map(
                              (String value) => DropdownMenuItem<String>(
                                value: value,
                                child: Text(value),
                              ),
                            )
                            .toList(),
                    onChanged: isSaving
                        ? null
                        : (String? value) => setState(() => _audience = value!),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _messageController,
                    minLines: 6,
                    maxLines: 9,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Message',
                      alignLabelWithHint: true,
                    ),
                    validator: _required,
                  ),
                  const SizedBox(height: 32),
                  AppButton(
                    label: 'Publish announcement',
                    isLoading: isSaving,
                    onPressed: _publish,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'This field is required.' : null;
}
