import 'package:material_ui/material_ui.dart';

import '../models/task.dart';
import '../models/tracker_record.dart';
import '../widgets/record_badges.dart';

class StatusSummaryScreen extends StatelessWidget {
  const StatusSummaryScreen({
    super.key,
    this.records = const [],
    this.tasks = const [],
  });

  final List<TrackerRecord> records;
  final List<TrackivaTask> tasks;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final total = records.length;
    final counts = {
      for (final status in TrackerRecordStatus.values)
        status: records.where((record) => record.status == status).length,
    };
    final completed = counts[TrackerRecordStatus.completed] ?? 0;
    final active = records.where((record) => !record.isArchived).length;
    final archived = total - active;
    final progress = total == 0 ? 0.0 : completed / total;
    final percent = (progress * 100).round();
    final recentItems = [...records]
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    final recentlyUpdated = recentItems.take(5).toList(growable: false);
    final categoryCounts = <String, int>{};
    for (final record in records) {
      categoryCounts.update(
        record.category,
        (value) => value + 1,
        ifAbsent: () => 1,
      );
    }
    final extraCategories =
        categoryCounts.keys
            .where((category) => !trackerRecordCategories.contains(category))
            .toList()
          ..sort();
    final categoryOrder = [...trackerRecordCategories, ...extraCategories];
    final categoryItems = <_ChartItem>[
      for (final category in categoryOrder)
        if ((categoryCounts[category] ?? 0) > 0)
          _ChartItem(
            label: category,
            count: categoryCounts[category]!,
            color: recordCategoryColor(category, colors),
          ),
    ];
    final statusItems = <_ChartItem>[
      for (final status in TrackerRecordStatus.values)
        if ((counts[status] ?? 0) > 0)
          _ChartItem(
            label: status.label,
            count: counts[status]!,
            color: recordStatusColor(status, colors),
          ),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 36),
      children: [
        Text(
          'Status Summary',
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 5),
        Text(
          'A clear view of your tracker records and recent activity.',
          style: TextStyle(color: colors.onSurfaceVariant),
        ),
        const SizedBox(height: 22),
        _TotalRecordsCard(total: total, active: active, archived: archived),
        const SizedBox(height: 22),
        LayoutBuilder(
          builder: (context, constraints) {
            final categoryChart = _DistributionChartCard(
              key: const ValueKey('category-breakdown-chart'),
              title: 'Category breakdown',
              subtitle:
                  'How tracker records are distributed across categories.',
              items: categoryItems,
            );
            final statusChart = _DistributionChartCard(
              key: const ValueKey('status-breakdown-chart'),
              title: 'Status breakdown',
              subtitle: 'How tracker records are distributed across statuses.',
              items: statusItems,
            );
            if (constraints.maxWidth >= 760) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: categoryChart),
                  const SizedBox(width: 14),
                  Expanded(child: statusChart),
                ],
              );
            }
            return Column(
              children: [
                categoryChart,
                const SizedBox(height: 14),
                statusChart,
              ],
            );
          },
        ),
        const SizedBox(height: 22),
        Text(
          'Records by status',
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 900
                ? 4
                : constraints.maxWidth >= 560
                ? 2
                : 1;
            const spacing = 14.0;
            final width =
                (constraints.maxWidth - spacing * (columns - 1)) / columns;
            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: [
                for (final status in TrackerRecordStatus.values)
                  SizedBox(
                    width: width,
                    child: _StatusSummaryCard(
                      status: status,
                      count: counts[status] ?? 0,
                      total: total,
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 20),
        _OverallProgressCard(
          progress: progress,
          percent: percent,
          completed: completed,
          total: total,
        ),
        const SizedBox(height: 22),
        Text(
          'Recently updated',
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        if (recentlyUpdated.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(22),
              child: Text('No recently updated records yet.'),
            ),
          )
        else
          for (var index = 0; index < recentlyUpdated.length; index++) ...[
            if (index > 0) const SizedBox(height: 10),
            _RecentRecordCard(record: recentlyUpdated[index]),
          ],
      ],
    );
  }
}

class _TotalRecordsCard extends StatelessWidget {
  const _TotalRecordsCard({
    required this.total,
    required this.active,
    required this.archived,
  });

  final int total;
  final int active;
  final int archived;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      key: const ValueKey('status-summary-total'),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: colors.secondaryContainer,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(
                Icons.inventory_2_outlined,
                color: colors.onSecondaryContainer,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total records',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$total',
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '$active active',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (archived > 0)
                  Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Text(
                      '$archived archived',
                      style: Theme.of(context).textTheme.labelSmall
                          ?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ChartItem {
  const _ChartItem({
    required this.label,
    required this.count,
    required this.color,
  });

  final String label;
  final int count;
  final Color color;
}

class _DistributionChartCard extends StatelessWidget {
  const _DistributionChartCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.items,
  });

  final String title;
  final String subtitle;
  final List<_ChartItem> items;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final total = items.fold<int>(0, (sum, item) => sum + item.count);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            if (items.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'No records to chart yet.',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: colors.onSurfaceVariant),
                ),
              )
            else ...[
              SizedBox(
                height: 18,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: Row(
                    children: [
                      for (final item in items)
                        Expanded(
                          flex: item.count,
                          child: Tooltip(
                            message: _chartTooltip(item, total),
                            child: Container(color: item.color),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final item in items)
                    Tooltip(
                      message: _chartTooltip(item, total),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: item.color.withValues(alpha: .11),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: item.color,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              item.label,
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '${item.count} · ${_sharePercent(item.count, total)}%',
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(color: colors.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

String _chartTooltip(_ChartItem item, int total) {
  final noun = item.count == 1 ? 'record' : 'records';
  return '${item.label}: ${item.count} $noun (${_sharePercent(item.count, total)}%)';
}

int _sharePercent(int count, int total) =>
    total == 0 ? 0 : (count / total * 100).round();

class _StatusSummaryCard extends StatelessWidget {
  const _StatusSummaryCard({
    required this.status,
    required this.count,
    required this.total,
  });

  final TrackerRecordStatus status;
  final int count;
  final int total;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final color = recordStatusColor(status, colors);
    final share = total == 0 ? 0.0 : count / total;
    final percent = (share * 100).round();
    return Card(
      key: ValueKey('status-summary-status-${status.name}'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: .13),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(_statusIcon(status), size: 19, color: color),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    status.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '$count',
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(width: 6),
                Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Text(
                    '$percent%',
                    style: Theme.of(context).textTheme.labelSmall
                        ?.copyWith(color: colors.onSurfaceVariant),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: share,
                minHeight: 6,
                backgroundColor: colors.surfaceContainerHighest,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OverallProgressCard extends StatelessWidget {
  const _OverallProgressCard({
    required this.progress,
    required this.percent,
    required this.completed,
    required this.total,
  });

  final double progress;
  final int percent;
  final int completed;
  final int total;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      key: const ValueKey('status-summary-overall-progress'),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Overall progress',
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                Text(
                  '$percent%',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF416B57),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 10,
                backgroundColor: colors.surfaceContainerHighest,
                color: const Color(0xFF4E8A6B),
              ),
            ),
            const SizedBox(height: 9),
            Text(
              '$completed of $total records completed',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: colors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecentRecordCard extends StatelessWidget {
  const _RecentRecordCard({required this.record});

  final TrackerRecord record;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      key: ValueKey('recent-record-${record.id}'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    record.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(width: 12),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.schedule_rounded,
                      size: 14,
                      color: colors.onSurfaceVariant,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Updated ${_formatDate(record.updatedAt)}',
                      style: Theme.of(context).textTheme.labelSmall
                          ?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                RecordCategoryBadge(category: record.category),
                RecordStatusPill(status: record.status),
                if (record.isArchived)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Archived',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

IconData _statusIcon(TrackerRecordStatus status) => switch (status) {
  TrackerRecordStatus.notStarted => Icons.radio_button_unchecked_rounded,
  TrackerRecordStatus.inProgress => Icons.timelapse_rounded,
  TrackerRecordStatus.needsReview => Icons.rate_review_outlined,
  TrackerRecordStatus.completed => Icons.task_alt_rounded,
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
