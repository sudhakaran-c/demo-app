import 'package:material_ui/material_ui.dart';

import '../models/task.dart';

class ProjectsScreen extends StatelessWidget {
  const ProjectsScreen({super.key, required this.tasks});
  final List<TrackivaTask> tasks;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final projects = <String>{...tasks.map((task) => task.project)}.toList()..sort();
    return ListView(padding: const EdgeInsets.all(24), children: [
      Text('Projects', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
      const SizedBox(height: 5),
      Text('A clear view of the work you’re moving forward.', style: TextStyle(color: colors.onSurfaceVariant)),
      const SizedBox(height: 22),
      LayoutBuilder(builder: (context, constraints) {
        final columns = constraints.maxWidth > 760 ? 3 : constraints.maxWidth > 460 ? 2 : 1;
        final width = (constraints.maxWidth - (columns - 1) * 14) / columns;
        return Wrap(spacing: 14, runSpacing: 14, children: projects.map((project) {
          final projectTasks = tasks.where((task) => task.project == project).toList();
          final complete = projectTasks.where((task) => task.status == TaskStatus.done).length;
          return SizedBox(width: width, child: Card(child: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(width: 42, height: 42, decoration: BoxDecoration(color: colors.secondaryContainer, borderRadius: BorderRadius.circular(13)), child: Icon(Icons.folder_outlined, color: colors.onSecondaryContainer)),
            const SizedBox(height: 16),
            Text(project, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 5),
            Text('${projectTasks.length} tasks · $complete completed', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant)),
            const SizedBox(height: 16),
            ClipRRect(borderRadius: BorderRadius.circular(99), child: LinearProgressIndicator(value: projectTasks.isEmpty ? 0 : complete / projectTasks.length, minHeight: 7)),
          ]))));
        }).toList());
      }),
    ]);
  }
}
