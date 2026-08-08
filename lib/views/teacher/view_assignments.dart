import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/routes.dart';
import '../../viewmodels/teacher_viewmodel.dart';
import '../../widgets/assignment_card.dart';
import '../../widgets/app_state_card.dart';

class ViewAssignmentsScreen extends StatelessWidget {
  const ViewAssignmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final TeacherViewModel viewModel = context.watch<TeacherViewModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Assignments')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () =>
            Navigator.of(context).pushNamed(AppRoutes.createAssignment),
        icon: const Icon(Icons.add),
        label: const Text('New assignment'),
      ),
      body: SafeArea(
        top: false,
        child: viewModel.isSaving
            ? const Center(
                child: AppStateCard.loading(message: 'Updating assignments...'),
              )
            : viewModel.errorMessage != null
            ? Center(
                child: AppStateCard.error(
                  title: 'Assignments unavailable',
                  message: viewModel.errorMessage!,
                ),
              )
            : viewModel.assignments.isEmpty
            ? const _EmptyAssignments()
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 96),
                itemCount: viewModel.assignments.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (BuildContext context, int index) {
                  return AssignmentCard(
                    assignment: viewModel.assignments[index],
                    onTap: () =>
                        Navigator.of(context).pushNamed(AppRoutes.submissions),
                  );
                },
              ),
      ),
    );
  }
}

class _EmptyAssignments extends StatelessWidget {
  const _EmptyAssignments();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const AppStateCard.empty(
              title: 'No assignments yet',
              message: 'Create an assignment to share work with your class.',
            ),
          ],
        ),
      ),
    );
  }
}
