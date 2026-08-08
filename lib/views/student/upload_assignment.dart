import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/assignment_model.dart';
import '../../viewmodels/student_viewmodel.dart';
import '../../widgets/custom_button.dart';

class UploadAssignmentScreen extends StatefulWidget {
  const UploadAssignmentScreen({required this.assignmentId, super.key});

  final String assignmentId;

  @override
  State<UploadAssignmentScreen> createState() => _UploadAssignmentScreenState();
}

class _UploadAssignmentScreenState extends State<UploadAssignmentScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _fileNameController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  @override
  void dispose() {
    _fileNameController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _upload() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final bool uploaded = await context
        .read<StudentViewModel>()
        .uploadAssignment(
          assignmentId: widget.assignmentId,
          fileName: _fileNameController.text,
          note: _noteController.text,
        );
    if (!mounted) {
      return;
    }
    if (uploaded) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Assignment uploaded successfully.')),
      );
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.read<StudentViewModel>().errorMessage ?? 'Upload failed.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final StudentViewModel viewModel = context.watch<StudentViewModel>();
    final AssignmentModel? assignment = viewModel.assignmentById(
      widget.assignmentId,
    );
    if (assignment == null) {
      return const Scaffold(body: Center(child: Text('Assignment not found.')));
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Upload Assignment')),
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
                    assignment.title,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    assignment.subject,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 28),
                  TextFormField(
                    controller: _fileNameController,
                    textCapitalization: TextCapitalization.none,
                    decoration: const InputDecoration(
                      labelText: 'File name',
                      hintText: 'e.g. literary_analysis.pdf',
                      prefixIcon: Icon(Icons.attach_file_outlined),
                    ),
                    validator: (String? value) =>
                        value == null || value.trim().isEmpty
                        ? 'Enter the file name you want to upload.'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _noteController,
                    minLines: 4,
                    maxLines: 6,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Submission note (optional)',
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Demo mode stores your submission locally. File picking will be connected with cloud storage later.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 32),
                  AppButton(
                    label: 'Submit assignment',
                    isLoading: viewModel.isSaving,
                    onPressed: _upload,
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
