import 'package:material_ui/material_ui.dart';

import '../models/task.dart';
import '../models/tracker_record.dart';
import '../widgets/record_card.dart';
import '../widgets/task_tile.dart';

class TasksScreen extends StatelessWidget {
  const TasksScreen({
    super.key,
    required this.tasks,
    required this.records,
    required this.onStatusChanged,
    required this.onAddTask,
    required this.onAddRecord,
  });

  final List<TrackivaTask> tasks;
  final List<TrackerRecord> records;
  final ValueChanged<TrackivaTask> onStatusChanged;
  final VoidCallback onAddTask;
  final VoidCallback onAddRecord;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final sortedRecords = [...records]..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return ListView(padding: const EdgeInsets.all(24), children: [
      LayoutBuilder(builder: (context, constraints) {
        final heading = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('My Tracker', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 5),
          Text('Keep the next step in sight.', style: TextStyle(color: colors.onSurfaceVariant)),
        ]);
        final actions = Wrap(spacing: 8, runSpacing: 8, children: [
          OutlinedButton.icon(
            onPressed: onAddTask,
            icon: const Icon(Icons.add_task_rounded),
            label: const Text('New task'),
          ),
          FilledButton.icon(onPressed: onAddRecord, icon: const Icon(Icons.add), label: const Text('New record')),
        ]);
        if (constraints.maxWidth < 520) {
          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            heading,
            const SizedBox(height: 14),
            actions,
          ]);
        }
        return Row(children: [Expanded(child: heading), actions]);
      }),
      const SizedBox(height: 24),
      Row(children: [
        Text('Awareness records', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: colors.secondaryContainer,
            borderRadius: BorderRadius.circular(99),
          ),
          child: Text(
            '${records.length}',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: colors.onSecondaryContainer,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ),
      ]),
      const SizedBox(height: 10),
      if (records.isEmpty)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Center(
              child: Column(children: [
                Icon(Icons.inbox_outlined, size: 34, color: colors.onSurfaceVariant),
                const SizedBox(height: 10),
                Text('No tracker records yet', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(
                  'Create your first record to see its status and updates here.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                ),
              ]),
            ),
          ),
        )
      else
        LayoutBuilder(builder: (context, constraints) {
          final columns = constraints.maxWidth >= 1000 ? 3 : constraints.maxWidth >= 660 ? 2 : 1;
          const spacing = 14.0;
          final width = (constraints.maxWidth - spacing * (columns - 1)) / columns;
          return Wrap(
            spacing: spacing,
            runSpacing: spacing,
            children: [
              for (final record in sortedRecords)
                SizedBox(width: width, child: TrackerRecordCard(record: record)),
            ],
          );
        }),
      const SizedBox(height: 26),
      Text('Tasks', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
      const SizedBox(height: 10),
      Card(child: Padding(padding: const EdgeInsets.all(18), child: tasks.isEmpty
          ? const Padding(padding: EdgeInsets.all(24), child: Center(child: Text('No tasks yet. Add one to get started.')))
          : Column(children: tasks.map((task) => TaskTile(task: task, onStatusChanged: (status) => onStatusChanged(task.copyWith(status: status)))).toList()))),
    ]);
  }
}
