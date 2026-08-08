import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/routes.dart';
import '../../models/assignment_model.dart';
import '../../viewmodels/student_viewmodel.dart';
import '../../widgets/custom_button.dart';

class AssignmentDetailsScreen extends StatelessWidget {
  const AssignmentDetailsScreen({required this.assignmentId, super.key});

  final String assignmentId;

  @override
  Widget build(BuildContext context) {
    final StudentViewModel viewModel = context.watch<StudentViewModel>();
    final AssignmentModel? assignment = viewModel.assignmentById(assignmentId);
    if (assignment == null) {
      return const Scaffold(body: Center(child: Text('Assignment not found.')));
    }
    final bool isSubmitted = viewModel.isSubmitted(assignment.id);
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Assignment Details')),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        assignment.subject,
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: colors.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        assignment.title,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              color: colors.onPrimaryContainer,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: <Widget>[
                          Icon(
                            Icons.event_outlined,
                            color: colors.onPrimaryContainer,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Due ${_dateLabel(assignment.dueDate)}',
                            style: TextStyle(color: colors.onPrimaryContainer),
                          ),
                          const SizedBox(width: 20),
                          Icon(
                            Icons.grade_outlined,
                            color: colors.onPrimaryContainer,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${assignment.maxMarks} marks',
                            style: TextStyle(color: colors.onPrimaryContainer),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                Text(
                  'Instructions',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 10),
                Text(
                  assignment.description,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 28),
                if (isSubmitted)
                  Card(
                    color: colors.tertiaryContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Row(
                        children: <Widget>[
                          Icon(
                            Icons.check_circle_outline,
                            color: colors.onTertiaryContainer,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Your assignment has been submitted.',
                              style: TextStyle(
                                color: colors.onTertiaryContainer,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  AppButton(
                    label: 'Upload assignment',
                    onPressed: () => Navigator.of(context).pushNamed(
                      AppRoutes.uploadAssignment,
                      arguments: assignment.id,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _dateLabel(DateTime date) => '${date.day}/${date.month}/${date.year}';
}
