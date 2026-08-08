import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/routes.dart';
import '../../models/submission_model.dart';
import '../../viewmodels/teacher_viewmodel.dart';
import '../../widgets/app_state_card.dart';

class SubmissionsScreen extends StatelessWidget {
  const SubmissionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<SubmissionModel> submissions = context
        .watch<TeacherViewModel>()
        .submissions;
    return Scaffold(
      appBar: AppBar(title: const Text('Student Submissions')),
      body: SafeArea(
        top: false,
        child: submissions.isEmpty
            ? const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: AppStateCard.empty(
                    title: 'No submissions yet',
                    message:
                        'Student work will appear here when it is submitted.',
                  ),
                ),
              )
            : ListView.separated(
                padding: const EdgeInsets.all(24),
                itemCount: submissions.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (BuildContext context, int index) {
                  final SubmissionModel submission = submissions[index];
                  final bool graded =
                      submission.status == SubmissionStatus.graded;
                  final ColorScheme colors = Theme.of(context).colorScheme;
                  return Card(
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => Navigator.of(context).pushNamed(
                        AppRoutes.gradeAssignment,
                        arguments: submission.id,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Row(
                          children: <Widget>[
                            CircleAvatar(
                              backgroundColor: graded
                                  ? colors.tertiaryContainer
                                  : colors.secondaryContainer,
                              foregroundColor: graded
                                  ? colors.onTertiaryContainer
                                  : colors.onSecondaryContainer,
                              child: Icon(
                                graded
                                    ? Icons.verified_outlined
                                    : Icons.pending_actions_outlined,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    submission.studentName,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    submission.assignmentTitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodyMedium,
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: <Widget>[
                                      Icon(
                                        Icons.schedule_outlined,
                                        size: 16,
                                        color: colors.onSurfaceVariant,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        _timeLabel(submission.submittedAt),
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodySmall,
                                      ),
                                      const SizedBox(width: 10),
                                      Chip(
                                        label: Text(
                                          graded ? 'Graded' : 'Pending',
                                        ),
                                        visualDensity: VisualDensity.compact,
                                        backgroundColor: graded
                                            ? colors.tertiaryContainer
                                            : colors.primaryContainer,
                                        labelStyle: Theme.of(context)
                                            .textTheme
                                            .labelSmall
                                            ?.copyWith(
                                              color: graded
                                                  ? colors.onTertiaryContainer
                                                  : colors.onPrimaryContainer,
                                              fontWeight: FontWeight.w700,
                                            ),
                                        side: BorderSide.none,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right_rounded),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }

  String _timeLabel(DateTime date) {
    final Duration elapsed = DateTime.now().difference(date);
    if (elapsed.inHours < 1) return 'Just now';
    if (elapsed.inDays < 1) return '${elapsed.inHours}h ago';
    return '${elapsed.inDays}d ago';
  }
}
