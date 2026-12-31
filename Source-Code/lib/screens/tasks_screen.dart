import 'package:material_ui/material_ui.dart';

import '../models/task.dart';
import '../models/tracker_record.dart';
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
      const SizedBox(height: 22),
      if (records.isNotEmpty) ...[
        Text('Awareness records', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            child: Column(children: [
              for (var index = 0; index < records.length; index++) ...[
                if (index > 0) const Divider(height: 1),
                _RecordTile(record: records[index]),
              ],
            ]),
          ),
        ),
        const SizedBox(height: 22),
      ],
      Text('Tasks', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
      const SizedBox(height: 10),
      Card(child: Padding(padding: const EdgeInsets.all(18), child: tasks.isEmpty
          ? const Padding(padding: EdgeInsets.all(24), child: Center(child: Text('No tasks yet. Add one to get started.')))
          : Column(children: tasks.map((task) => TaskTile(task: task, onStatusChanged: (status) => onStatusChanged(task.copyWith(status: status)))).toList()))),
    ]);
  }
}

class _RecordTile extends StatelessWidget {
  const _RecordTile({required this.record});

  final TrackerRecord record;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final statusColor = switch (record.status) {
      TrackerRecordStatus.notStarted => colors.outline,
      TrackerRecordStatus.inProgress => const Color(0xFF4C6FB1),
      TrackerRecordStatus.needsReview => const Color(0xFFC07A2B),
      TrackerRecordStatus.completed => const Color(0xFF4E8A6B),
    };
    final noteCount = record.updateHistory.length;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Text(
              record.title,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(99),
            ),
            child: Text(
              record.status.label,
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: statusColor),
            ),
          ),
        ]),
        if (record.description.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            record.description,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant, height: 1.4),
          ),
        ],
        const SizedBox(height: 7),
        Wrap(spacing: 12, runSpacing: 4, children: [
          _MetaLabel(icon: Icons.category_outlined, text: record.category),
          _MetaLabel(icon: Icons.flag_outlined, text: record.priority.label),
          _MetaLabel(icon: Icons.schedule_rounded, text: _formatDate(record.createdAt)),
          if (noteCount > 0)
            _MetaLabel(
              icon: Icons.sticky_note_2_outlined,
              text: '$noteCount ${noteCount == 1 ? 'note' : 'notes'}',
            ),
        ]),
      ]),
    );
  }
}

class _MetaLabel extends StatelessWidget {
  const _MetaLabel({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 14, color: color),
      const SizedBox(width: 4),
      Text(text, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color)),
    ]);
  }
}

String _formatDate(DateTime date) =>
    '${_months[date.month]} ${date.day}, ${date.year}';

const _months = [
  '',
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
