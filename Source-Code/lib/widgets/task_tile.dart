import 'package:material_ui/material_ui.dart';

import '../models/task.dart';

class TaskTile extends StatelessWidget {
  const TaskTile({super.key, required this.task, required this.onStatusChanged});

  final TrackivaTask task;
  final ValueChanged<TaskStatus> onStatusChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDone = task.status == TaskStatus.done;
    final priorityColor = switch (task.priority) {
      TaskPriority.high => const Color(0xFFDA6B57),
      TaskPriority.medium => const Color(0xFFD49A3A),
      TaskPriority.low => const Color(0xFF6E9A7A),
    };

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Checkbox(
            value: isDone,
            onChanged: (_) => onStatusChanged(isDone ? TaskStatus.todo : TaskStatus.done),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        decoration: isDone ? TextDecoration.lineThrough : null,
                        color: isDone ? colors.onSurfaceVariant : colors.onSurface,
                      ),
                ),
                const SizedBox(height: 4),
                Text('${task.project}  ·  ${_dateLabel(task.dueDate)}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: priorityColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(task.priority.name, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: colors.onSurfaceVariant)),
        ],
      ),
    );
  }

  String _dateLabel(DateTime date) => '${_month(date.month)} ${date.day}';

  String _month(int month) => const [
        '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
      ][month];
}
