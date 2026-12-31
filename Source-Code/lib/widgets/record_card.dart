import 'package:material_ui/material_ui.dart';

import '../models/tracker_record.dart';

class TrackerRecordCard extends StatelessWidget {
  const TrackerRecordCard({super.key, required this.record});

  final TrackerRecord record;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final categoryColor = _categoryColor(record.category, colors);
    final statusColor = _statusColor(record.status, colors);
    final priorityColor = _priorityColor(record.priority);

    return Card(
      key: ValueKey('tracker-record-${record.id}'),
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: _CategoryBadge(label: record.category, color: categoryColor),
              ),
            ),
            const SizedBox(width: 8),
            _StatusPill(status: record.status, color: statusColor),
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
        ]),
      ),
    );
  }
}

class _CategoryBadge extends StatelessWidget {
  const _CategoryBadge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: color.withValues(alpha: .13),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.sell_outlined, size: 12, color: color),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color),
            ),
          ),
        ]),
      );
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.status, required this.color});

  final TrackerRecordStatus status;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: color.withValues(alpha: .13),
          borderRadius: BorderRadius.circular(99),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            status.label,
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color),
          ),
        ]),
      );
}

Color _categoryColor(String category, ColorScheme colors) => switch (category) {
      'Definitions' => const Color(0xFF3E7C63),
      'Rights' => const Color(0xFF4C6FB1),
      'Responsibilities' => const Color(0xFFB4742E),
      'Guidance' => const Color(0xFF7B61A8),
      _ => colors.primary,
    };

Color _statusColor(TrackerRecordStatus status, ColorScheme colors) => switch (status) {
      TrackerRecordStatus.notStarted => colors.outline,
      TrackerRecordStatus.inProgress => const Color(0xFF4C6FB1),
      TrackerRecordStatus.needsReview => const Color(0xFFC07A2B),
      TrackerRecordStatus.completed => const Color(0xFF4E8A6B),
    };

Color _priorityColor(TrackerRecordPriority priority) => switch (priority) {
      TrackerRecordPriority.high => const Color(0xFFDA6B57),
      TrackerRecordPriority.medium => const Color(0xFFD49A3A),
      TrackerRecordPriority.low => const Color(0xFF6E9A7A),
    };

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
