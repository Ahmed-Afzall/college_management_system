import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/grade_model.dart';
import '../../viewmodels/parent_viewmodel.dart';
import '../../widgets/app_state_card.dart';

class ParentGradesScreen extends StatelessWidget {
  const ParentGradesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ParentViewModel viewModel = context.watch<ParentViewModel>();
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Grades')),
      body: SafeArea(
        top: false,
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
                    'Academic average',
                    style: TextStyle(color: colors.onPrimaryContainer),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${viewModel.gradeAverage.toStringAsFixed(0)}%',
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      color: colors.onPrimaryContainer,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Recent graded assessments',
                    style: TextStyle(color: colors.onPrimaryContainer),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            if (viewModel.grades.isEmpty)
              const AppStateCard.empty(
                title: 'No grades available',
                message: 'Results will appear once teachers publish them.',
              )
            else
              ...viewModel.grades.map(
                (GradeModel grade) => _ParentGradeCard(grade: grade),
              ),
          ],
        ),
      ),
    );
  }
}

class _ParentGradeCard extends StatelessWidget {
  const _ParentGradeCard({required this.grade});

  final GradeModel grade;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            CircleAvatar(
              radius: 26,
              backgroundColor: colors.secondaryContainer,
              foregroundColor: colors.onSecondaryContainer,
              child: Text('${grade.percentage.toStringAsFixed(0)}%'),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    grade.assessment,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    grade.subject,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 10),
                  Text(grade.feedback),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${grade.score}/${grade.maximumScore}',
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
    );
  }
}
