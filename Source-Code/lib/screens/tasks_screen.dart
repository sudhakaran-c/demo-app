import 'package:material_ui/material_ui.dart';

import '../models/task.dart';
import '../widgets/task_tile.dart';

class TasksScreen extends StatelessWidget {
  const TasksScreen({super.key, required this.tasks, required this.onStatusChanged, required this.onAddTask});
  final List<TrackivaTask> tasks;
  final ValueChanged<TrackivaTask> onStatusChanged;
  final VoidCallback onAddTask;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ListView(padding: const EdgeInsets.all(24), children: [
      Row(children: [Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('My Tracker', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 5),
        Text('Keep the next step in sight.', style: TextStyle(color: colors.onSurfaceVariant)),
      ])), FilledButton.icon(onPressed: onAddTask, icon: const Icon(Icons.add), label: const Text('New task'))]),
      const SizedBox(height: 22),
      Card(child: Padding(padding: const EdgeInsets.all(18), child: tasks.isEmpty
          ? const Padding(padding: EdgeInsets.all(24), child: Center(child: Text('No tasks yet. Add one to get started.')))
          : Column(children: tasks.map((task) => TaskTile(task: task, onStatusChanged: (status) => onStatusChanged(task.copyWith(status: status)))).toList()))),
    ]);
  }
}
