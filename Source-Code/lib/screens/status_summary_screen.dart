import 'package:material_ui/material_ui.dart';

import '../models/task.dart';

class StatusSummaryScreen extends StatelessWidget {
  const StatusSummaryScreen({super.key, required this.tasks});
  final List<TrackivaTask> tasks;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final completed = tasks.where((task) => task.status == TaskStatus.done).length;
    final inProgress = tasks.where((task) => task.status == TaskStatus.inProgress).length;
    final toDo = tasks.where((task) => task.status == TaskStatus.todo).length;
    final projects = <String>{...tasks.map((task) => task.project)}.toList()..sort();

    return ListView(padding: const EdgeInsets.fromLTRB(24, 24, 24, 36), children: [
      Text('Status Summary', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
      const SizedBox(height: 5),
      Text('A quick read on your tasks and project momentum.', style: TextStyle(color: colors.onSurfaceVariant)),
      const SizedBox(height: 22),
      LayoutBuilder(builder: (context, constraints) {
        final columns = constraints.maxWidth > 760 ? 3 : constraints.maxWidth > 460 ? 2 : 1;
        final width = (constraints.maxWidth - (columns - 1) * 14) / columns;
        final summaries = [
          _SummaryCard(label: 'To do', value: toDo, icon: Icons.pending_actions_outlined, tint: const Color(0xFFFFF0E4)),
          _SummaryCard(label: 'In progress', value: inProgress, icon: Icons.timelapse_rounded, tint: const Color(0xFFEEF0FA)),
          _SummaryCard(label: 'Completed', value: completed, icon: Icons.task_alt_rounded, tint: const Color(0xFFE7F0EA)),
        ];
        return Wrap(spacing: 14, runSpacing: 14, children: summaries.map((card) => SizedBox(width: width, child: card)).toList());
      }),
      const SizedBox(height: 20),
      Card(child: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text('Overall progress', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700))),
          Text('${tasks.isEmpty ? 0 : (completed / tasks.length * 100).round()}%', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: const Color(0xFF416B57))),
        ]),
        const SizedBox(height: 14),
        ClipRRect(borderRadius: BorderRadius.circular(99), child: LinearProgressIndicator(
          value: tasks.isEmpty ? 0 : completed / tasks.length,
          minHeight: 9,
          backgroundColor: colors.surfaceContainerHighest,
          color: const Color(0xFF53836C),
        )),
        const SizedBox(height: 9),
        Text('$completed of ${tasks.length} tasks completed', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant)),
      ]))),
      const SizedBox(height: 20),
      Text('Project status', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
      const SizedBox(height: 10),
      if (projects.isEmpty)
        const Card(child: Padding(padding: EdgeInsets.all(22), child: Text('Projects will appear here as you add tasks.')))
      else
        ...projects.map((project) {
          final projectTasks = tasks.where((task) => task.project == project).toList();
          final projectCompleted = projectTasks.where((task) => task.status == TaskStatus.done).length;
          return Card(
            child: Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(project, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700))),
                Text('$projectCompleted / ${projectTasks.length}', style: Theme.of(context).textTheme.labelMedium?.copyWith(color: colors.onSurfaceVariant)),
              ]),
              const SizedBox(height: 12),
              ClipRRect(borderRadius: BorderRadius.circular(99), child: LinearProgressIndicator(
                value: projectTasks.isEmpty ? 0 : projectCompleted / projectTasks.length,
                minHeight: 7,
              )),
            ])),
          );
        }),
    ]);
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.label, required this.value, required this.icon, required this.tint});
  final String label;
  final int value;
  final IconData icon;
  final Color tint;

  @override
  Widget build(BuildContext context) => Card(child: Padding(padding: const EdgeInsets.all(18), child: Row(children: [
        Container(width: 42, height: 42, decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(13)), child: Icon(icon, color: const Color(0xFF416B57), size: 21)),
        const SizedBox(width: 13),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('$value', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
        ]),
      ])));
}
