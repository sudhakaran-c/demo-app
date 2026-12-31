import 'package:material_ui/material_ui.dart';

import '../models/tracker_record.dart';

class RecordCategoryBadge extends StatelessWidget {
  const RecordCategoryBadge({super.key, required this.category, this.color});

  final String category;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final resolved = color ?? recordCategoryColor(category, Theme.of(context).colorScheme);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: resolved.withValues(alpha: .13),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.sell_outlined, size: 12, color: resolved),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            category,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: resolved),
          ),
        ),
      ]),
    );
  }
}

class RecordStatusPill extends StatelessWidget {
  const RecordStatusPill({super.key, required this.status, this.color});

  final TrackerRecordStatus status;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final resolved = color ?? recordStatusColor(status, Theme.of(context).colorScheme);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: resolved.withValues(alpha: .13),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(color: resolved, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          status.label,
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: resolved),
        ),
      ]),
    );
  }
}

Color recordCategoryColor(String category, ColorScheme colors) => switch (category) {
      'Definitions' => const Color(0xFF3E7C63),
      'Rights' => const Color(0xFF4C6FB1),
      'Responsibilities' => const Color(0xFFB4742E),
      'Guidance' => const Color(0xFF7B61A8),
      _ => colors.primary,
    };

Color recordStatusColor(TrackerRecordStatus status, ColorScheme colors) => switch (status) {
      TrackerRecordStatus.notStarted => colors.outline,
      TrackerRecordStatus.inProgress => const Color(0xFF4C6FB1),
      TrackerRecordStatus.needsReview => const Color(0xFFC07A2B),
      TrackerRecordStatus.completed => const Color(0xFF4E8A6B),
    };

Color recordPriorityColor(TrackerRecordPriority priority) => switch (priority) {
      TrackerRecordPriority.high => const Color(0xFFDA6B57),
      TrackerRecordPriority.medium => const Color(0xFFD49A3A),
      TrackerRecordPriority.low => const Color(0xFF6E9A7A),
    };
