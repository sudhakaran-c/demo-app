import 'package:material_ui/material_ui.dart';

import '../models/task.dart';
import '../widgets/task_tile.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.tasks, required this.onStatusChanged, required this.onAddTask});

  final List<TrackivaTask> tasks;
  final ValueChanged<TrackivaTask> onStatusChanged;
  final VoidCallback onAddTask;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final completed = tasks.where((task) => task.status == TaskStatus.done).length;
    final openTasks = tasks.where((task) => task.status != TaskStatus.done).toList();
    final today = DateTime.now();

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 26, 24, 36),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Good ${today.hour < 12 ? 'morning' : today.hour < 18 ? 'afternoon' : 'evening'} 👋',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 5),
                Text('Here’s what’s happening with your work today.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant)),
              ]),
            ),
            FilledButton.icon(onPressed: onAddTask, icon: const Icon(Icons.add), label: const Text('New task')),
          ],
        ),
        const SizedBox(height: 26),
        LayoutBuilder(builder: (context, constraints) {
          final columns = constraints.maxWidth > 760 ? 4 : constraints.maxWidth > 450 ? 2 : 1;
          final cards = [
            _StatCard(label: 'Total tasks', value: '${tasks.length}', icon: Icons.task_alt, tint: const Color(0xFFE9F2EE)),
            _StatCard(label: 'In progress', value: '${tasks.where((task) => task.status == TaskStatus.inProgress).length}', icon: Icons.timelapse, tint: const Color(0xFFEEF0FB)),
            _StatCard(label: 'Completed', value: '$completed', icon: Icons.check_circle_outline, tint: const Color(0xFFE8F3F3)),
            _StatCard(label: 'To do', value: '${tasks.where((task) => task.status == TaskStatus.todo).length}', icon: Icons.pending_actions, tint: const Color(0xFFFFF2E5)),
          ];
          final width = (constraints.maxWidth - (columns - 1) * 14) / columns;
          return Wrap(spacing: 14, runSpacing: 14, children: cards.map((card) => SizedBox(width: width, child: card)).toList());
        }),
        const SizedBox(height: 26),
        LayoutBuilder(builder: (context, constraints) {
          final wide = constraints.maxWidth > 760;
          final list = _Panel(
            title: 'Upcoming tasks',
            trailing: TextButton(onPressed: onAddTask, child: const Text('Add task')),
            child: openTasks.isEmpty
                ? const Padding(padding: EdgeInsets.symmetric(vertical: 24), child: Center(child: Text('You’re all caught up.')))
                : Column(children: openTasks.take(5).map((task) => TaskTile(task: task, onStatusChanged: (status) => onStatusChanged(task.copyWith(status: status)))).toList()),
          );
          final focus = _Panel(
            title: 'This week',
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${openTasks.length} tasks on your list', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Text('A little progress each day adds up. Keep your focus on the next important thing.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant, height: 1.5)),
              const SizedBox(height: 22),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(value: tasks.isEmpty ? 0 : completed / tasks.length, minHeight: 9,
                    backgroundColor: colors.surfaceContainerHighest, color: const Color(0xFF53836C)),
              ),
              const SizedBox(height: 10),
              Text('$completed of ${tasks.length} tasks completed', style: Theme.of(context).textTheme.labelMedium?.copyWith(color: colors.onSurfaceVariant)),
            ]),
          );
          if (!wide) return Column(children: [list, const SizedBox(height: 16), focus]);
          return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(flex: 3, child: list), const SizedBox(width: 16), Expanded(flex: 2, child: focus)]);
        }),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value, required this.icon, required this.tint});
  final String label;
  final String value;
  final IconData icon;
  final Color tint;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(children: [
            Container(width: 42, height: 42, decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(13)), child: Icon(icon, color: const Color(0xFF426B58), size: 21)),
            const SizedBox(width: 13),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(value, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 2),
              Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
            ]),
          ]),
        ),
      );
}

class _Panel extends StatelessWidget {
  const _Panel({required this.title, required this.child, this.trailing});
  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [Expanded(child: Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700))), if (trailing != null) trailing!]),
            const SizedBox(height: 12),
            child,
          ]),
        ),
      );
}
