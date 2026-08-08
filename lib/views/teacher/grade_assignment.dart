import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/assignment_model.dart';
import '../../models/submission_model.dart';
import '../../viewmodels/teacher_viewmodel.dart';
import '../../widgets/custom_button.dart';

class GradeAssignmentScreen extends StatefulWidget {
  const GradeAssignmentScreen({required this.submissionId, super.key});

  final String submissionId;

  @override
  State<GradeAssignmentScreen> createState() => _GradeAssignmentScreenState();
}

class _GradeAssignmentScreenState extends State<GradeAssignmentScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _gradeController = TextEditingController();
  final TextEditingController _feedbackController = TextEditingController();

  @override
  void dispose() {
    _gradeController.dispose();
    _feedbackController.dispose();
    super.dispose();
  }

  Future<void> _saveGrade(SubmissionModel submission, int maximumMarks) async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final bool saved = await context.read<TeacherViewModel>().gradeSubmission(
      submissionId: submission.id,
      grade: int.parse(_gradeController.text),
      feedback: _feedbackController.text,
    );
    if (!mounted) {
      return;
    }
    if (saved) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Grade saved successfully.')),
      );
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.read<TeacherViewModel>().errorMessage ??
                'Unable to save grade.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final TeacherViewModel viewModel = context.watch<TeacherViewModel>();
    final SubmissionModel? submission = viewModel.submissions
        .cast<SubmissionModel?>()
        .firstWhere(
          (SubmissionModel? item) => item?.id == widget.submissionId,
          orElse: () => null,
        );
    if (submission == null) {
      return const Scaffold(body: Center(child: Text('Submission not found.')));
    }
    final AssignmentModel? assignment = viewModel.assignments
        .cast<AssignmentModel?>()
        .firstWhere(
          (AssignmentModel? item) => item?.id == submission.assignmentId,
          orElse: () => null,
        );
    final int maximumMarks = assignment?.maxMarks ?? 100;
    if (_gradeController.text.isEmpty && submission.grade != null) {
      _gradeController.text = submission.grade.toString();
      _feedbackController.text = submission.feedback ?? '';
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          submission.status == SubmissionStatus.graded
              ? 'Review Grade'
              : 'Grade Assignment',
        ),
      ),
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
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            submission.studentName,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 6),
                          Text(submission.assignmentTitle),
                          const SizedBox(height: 10),
                          Text(
                            'Submitted for review',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: _gradeController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Grade (out of $maximumMarks)',
                    ),
                    validator: (String? value) {
                      final int? grade = int.tryParse(value ?? '');
                      if (grade == null || grade < 0 || grade > maximumMarks) {
                        return 'Enter a grade from 0 to $maximumMarks.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _feedbackController,
                    minLines: 4,
                    maxLines: 6,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Feedback',
                      hintText: 'Share clear, constructive feedback.',
                      alignLabelWithHint: true,
                    ),
                    validator: (String? value) =>
                        value == null || value.trim().isEmpty
                        ? 'Feedback is required.'
                        : null,
                  ),
                  const SizedBox(height: 32),
                  AppButton(
                    label: submission.status == SubmissionStatus.graded
                        ? 'Update grade'
                        : 'Save grade',
                    isLoading: viewModel.isSaving,
                    onPressed: () => _saveGrade(submission, maximumMarks),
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
