import 'package:flutter/material.dart';

class RoleDashboard extends StatelessWidget {
  const RoleDashboard({
    required this.title,
    required this.greeting,
    required this.description,
    required this.icon,
    required this.highlights,
    super.key,
  });

  final String title;
  final String greeting;
  final String description;
  final IconData icon;
  final List<DashboardHighlight> highlights;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                color: colors.primaryContainer,
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          greeting,
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(
                                color: colors.onPrimaryContainer,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          description,
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(color: colors.onPrimaryContainer),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Icon(icon, size: 54, color: colors.onPrimaryContainer),
                ],
              ),
            ),
            const SizedBox(height: 28),
            Text('Overview', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            ...highlights.map(
              (DashboardHighlight highlight) => Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 8,
                  ),
                  leading: CircleAvatar(
                    backgroundColor: colors.secondaryContainer,
                    foregroundColor: colors.onSecondaryContainer,
                    child: Icon(highlight.icon),
                  ),
                  title: Text(highlight.title),
                  subtitle: Text(highlight.subtitle),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DashboardHighlight {
  const DashboardHighlight({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final IconData icon;
}
