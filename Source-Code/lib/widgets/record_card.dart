import 'package:material_ui/material_ui.dart';

import '../models/tracker_record.dart';
import 'record_badges.dart';

class TrackerRecordCard extends StatelessWidget {
  const TrackerRecordCard({super.key, required this.record, this.onTap, this.onQuickUpdate});

  final TrackerRecord record;
  final VoidCallback? onTap;
  final VoidCallback? onQuickUpdate;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final priorityColor = recordPriorityColor(record.priority);

    return Card(
      key: ValueKey('tracker-record-${record.id}'),
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: RecordCategoryBadge(category: record.category),
                ),
              ),
              const SizedBox(width: 8),
              RecordStatusPill(status: record.status),
            ]),
            const SizedBox(height: 14),
            Text(
              record.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, height: 1.25),
            ),
            if (record.description.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                record.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant, height: 1.45),
              ),
            ],
            const SizedBox(height: 16),
            Row(children: [
              Icon(Icons.schedule_rounded, size: 15, color: colors.onSurfaceVariant),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  'Updated ${_formatDate(record.updatedAt)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(color: colors.onSurfaceVariant),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(color: priorityColor, shape: BoxShape.circle),
              ),
              const SizedBox(width: 5),
              Text(
                record.priority.label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(color: colors.onSurfaceVariant),
              ),
            ]),
            if (onQuickUpdate != null) ...[
              const SizedBox(height: 4),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  key: ValueKey('quick-update-${record.id}'),
                  onPressed: onQuickUpdate,
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    minimumSize: const Size(0, 34),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  icon: const Icon(Icons.edit_note_rounded, size: 17),
                  label: const Text('Update status'),
                ),
              ),
            ],
          ]),
        ),
      ),
    );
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
