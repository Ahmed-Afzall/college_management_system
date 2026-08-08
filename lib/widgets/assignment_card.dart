import 'package:flutter/material.dart';

import '../models/assignment_model.dart';

enum AssignmentStatus { pending, submitted, graded }

class AssignmentStatusChip extends StatelessWidget {
  const AssignmentStatusChip({required this.status, super.key});

  final AssignmentStatus status;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final (String label, IconData icon, Color background, Color foreground)
    style = switch (status) {
      AssignmentStatus.pending => (
        'Pending',
        Icons.schedule_outlined,
        colors.primaryContainer,
        colors.onPrimaryContainer,
      ),
      AssignmentStatus.submitted => (
        'Submitted',
        Icons.check_circle_outline,
        colors.secondaryContainer,
        colors.onSecondaryContainer,
      ),
      AssignmentStatus.graded => (
        'Graded',
        Icons.workspace_premium_outlined,
        colors.tertiaryContainer,
        colors.onTertiaryContainer,
      ),
    };
    return Chip(
      avatar: Icon(style.$2, size: 16, color: style.$4),
      label: Text(style.$1),
      labelStyle: TextStyle(
        color: style.$4,
        fontWeight: FontWeight.w700,
        fontSize: 12,
      ),
      backgroundColor: style.$3,
      side: BorderSide.none,
      visualDensity: VisualDensity.compact,
      padding: const EdgeInsets.symmetric(horizontal: 4),
    );
  }
}

class AssignmentCard extends StatelessWidget {
  const AssignmentCard({required this.assignment, this.onTap, super.key});

  final AssignmentModel assignment;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Card(
      elevation: 2,
      shadowColor: colors.shadow.withValues(alpha: 0.12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.assignment_outlined,
                      color: colors.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          assignment.title,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          assignment.subject,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: colors.primary,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ],
                    ),
                  ),
                  const AssignmentStatusChip(status: AssignmentStatus.pending),
                ],
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 16,
                runSpacing: 8,
                children: <Widget>[
                  _AssignmentDetail(
                    icon: Icons.event_outlined,
                    label: 'Due ${_formatDate(assignment.dueDate)}',
                  ),
                  _AssignmentDetail(
                    icon: Icons.groups_outlined,
                    label: '${assignment.submissionCount} submissions',
                  ),
                  _AssignmentDetail(
                    icon: Icons.grade_outlined,
                    label: '${assignment.maxMarks} marks',
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerRight,
                child: OutlinedButton.icon(
                  onPressed: onTap,
                  icon: const Icon(Icons.visibility_outlined, size: 18),
                  label: const Text('View submissions'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    const List<String> months = <String>[
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${date.day} ${months[date.month - 1]}';
  }
}

class _AssignmentDetail extends StatelessWidget {
  const _AssignmentDetail({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(
          icon,
          size: 17,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 5),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
