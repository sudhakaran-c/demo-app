import 'package:material_ui/material_ui.dart';

import '../models/awareness_resource.dart';
import '../models/tracker_record.dart';
import '../services/awareness_resource_repository.dart';
import 'edit_record_dialog.dart';
import 'link_resources_dialog.dart';
import 'record_badges.dart';

Future<void> showTrackerRecordDetailDialog(
  BuildContext context, {
  required TrackerRecord record,
  required Future<void> Function(TrackerRecord) onRecordUpdated,
  Future<void> Function(TrackerRecord)? onRecordDeleted,
  AwarenessResourceRepository? resourceRepository,
}) => showDialog<void>(
  context: context,
  builder: (_) => TrackerRecordDetailDialog(
    record: record,
    onRecordUpdated: onRecordUpdated,
    onRecordDeleted: onRecordDeleted,
    resourceRepository: resourceRepository,
  ),
);

Future<bool> showDeleteRecordConfirmation(
  BuildContext context,
  TrackerRecord record,
) async {
  final colors = Theme.of(context).colorScheme;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      key: const ValueKey('delete-record-dialog'),
      title: const Text('Delete record?'),
      content: Text(
        'This will permanently delete "${record.title}" and its update history. This action cannot be undone.',
      ),
      actions: [
        TextButton(
          key: const ValueKey('delete-record-cancel'),
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const ValueKey('delete-record-confirm'),
          style: FilledButton.styleFrom(
            backgroundColor: colors.error,
            foregroundColor: colors.onError,
          ),
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}

class TrackerRecordDetailDialog extends StatefulWidget {
  const TrackerRecordDetailDialog({
    super.key,
    required this.record,
    required this.onRecordUpdated,
    this.onRecordDeleted,
    this.resourceRepository,
  });

  final TrackerRecord record;
  final Future<void> Function(TrackerRecord) onRecordUpdated;
  final Future<void> Function(TrackerRecord)? onRecordDeleted;
  final AwarenessResourceRepository? resourceRepository;

  @override
  State<TrackerRecordDetailDialog> createState() =>
      _TrackerRecordDetailDialogState();
}

class _TrackerRecordDetailDialogState extends State<TrackerRecordDetailDialog> {
  late TrackerRecord _record;
  late Future<List<AwarenessResource>> _resourcesFuture;

  @override
  void initState() {
    super.initState();
    _record = widget.record;
    _resourcesFuture =
        (widget.resourceRepository ?? AwarenessResourceRepository())
            .loadResources();
  }

  Future<void> _editRecord() async {
    final updated = await showEditRecordDialog(context, record: _record);
    if (updated == null || !mounted) return;
    await widget.onRecordUpdated(updated);
    if (!mounted) return;
    setState(() => _record = updated);
  }

  Future<void> _toggleArchive() async {
    final updated = _record.copyWith(
      isArchived: !_record.isArchived,
      updatedAt: DateTime.now(),
    );
    await widget.onRecordUpdated(updated);
    if (!mounted) return;
    setState(() => _record = updated);
  }

  Future<void> _deleteRecord() async {
    final confirmed = await showDeleteRecordConfirmation(context, _record);
    if (!confirmed || !mounted) return;
    await widget.onRecordDeleted?.call(_record);
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  bool _isLinkableResource(AwarenessResource resource) =>
      resource.category != AwarenessResourceCategory.responsibilities;

  List<AwarenessResource> _linkedResourcesFor(
    List<AwarenessResource> resources,
  ) {
    final byId = {for (final resource in resources) resource.id: resource};
    final linked = <AwarenessResource>[];
    for (final id in _record.linkedResourceIds) {
      final resource = byId[id];
      if (resource != null && _isLinkableResource(resource)) {
        linked.add(resource);
      }
    }
    return linked;
  }

  Future<void> _manageLinkedResources() async {
    List<AwarenessResource> resources;
    try {
      resources = await _resourcesFuture;
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Awareness resources could not be loaded.'),
        ),
      );
      return;
    }
    if (!mounted) return;
    final linkable = resources
        .where(_isLinkableResource)
        .toList(growable: false);
    final selected = await showLinkResourcesDialog(
      context,
      resources: linkable,
      selectedIds: _record.linkedResourceIds,
    );
    if (selected == null || !mounted) return;
    final updated = _record.copyWith(
      linkedResourceIds: selected,
      updatedAt: DateTime.now(),
    );
    await widget.onRecordUpdated(updated);
    if (!mounted) return;
    setState(() => _record = updated);
  }

  Future<void> _showLinkedResourceDetails(AwarenessResource resource) =>
      showDialog<void>(
        context: context,
        builder: (dialogContext) {
          final colors = Theme.of(dialogContext).colorScheme;
          return AlertDialog(
            key: const ValueKey('linked-resource-detail-dialog'),
            title: Text(resource.title),
            content: SizedBox(
              width: 460,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${resource.category.label} · Quick reference',
                      style: Theme.of(dialogContext).textTheme.labelSmall
                          ?.copyWith(
                            color: colors.onSurfaceVariant,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      resource.summary,
                      style: Theme.of(dialogContext).textTheme.bodyMedium
                          ?.copyWith(fontWeight: FontWeight.w600, height: 1.4),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      resource.detailedExplanation,
                      style: Theme.of(dialogContext).textTheme.bodyMedium
                          ?.copyWith(height: 1.45),
                    ),
                    if (resource.checklistSteps.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Text(
                        'Checklist',
                        style: Theme.of(dialogContext).textTheme.labelSmall
                            ?.copyWith(
                              color: colors.onSurfaceVariant,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 6),
                      for (final step in resource.checklistSteps)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.check_circle_outline_rounded,
                                size: 16,
                                color: colors.primary,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  step.text,
                                  style: Theme.of(dialogContext)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(height: 1.4),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                    if (resource.tags.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final tag in resource.tags)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: colors.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                tag,
                                style: Theme.of(dialogContext)
                                    .textTheme
                                    .labelSmall
                                    ?.copyWith(color: colors.onSurfaceVariant),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text('Close'),
              ),
            ],
          );
        },
      );

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final details = <({String label, String value})>[
      (label: 'Category', value: _record.category),
      (label: 'Status', value: _record.status.label),
      (label: 'Priority', value: _record.priority.label),
      (label: 'Created', value: _formatDateTime(_record.createdAt)),
      (label: 'Last updated', value: _formatDateTime(_record.updatedAt)),
      (label: 'Record ID', value: _record.id),
    ];

    return Dialog(
      key: const ValueKey('record-detail-dialog'),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 22, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: colors.secondaryContainer,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(
                      Icons.description_outlined,
                      color: colors.onSecondaryContainer,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Record details',
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  IconButton(
                    key: const ValueKey('record-detail-close'),
                    tooltip: 'Close',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                _record.title,
                key: const ValueKey('record-detail-title'),
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w700, height: 1.2),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  RecordCategoryBadge(category: _record.category),
                  RecordStatusPill(status: _record.status),
                  _PriorityPill(priority: _record.priority),
                  if (_record.isArchived) const _ArchivedPill(),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton.tonalIcon(
                    key: const ValueKey('record-detail-edit'),
                    onPressed: _editRecord,
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Edit record'),
                  ),
                  OutlinedButton.icon(
                    key: const ValueKey('record-detail-archive'),
                    onPressed: _toggleArchive,
                    icon: Icon(
                      _record.isArchived
                          ? Icons.unarchive_outlined
                          : Icons.archive_outlined,
                    ),
                    label: Text(_record.isArchived ? 'Restore' : 'Archive'),
                  ),
                  OutlinedButton.icon(
                    key: const ValueKey('record-detail-delete'),
                    onPressed: _deleteRecord,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: colors.error,
                      side: BorderSide(
                        color: colors.error.withValues(alpha: .5),
                      ),
                    ),
                    icon: const Icon(Icons.delete_outline_rounded),
                    label: const Text('Delete'),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const _SectionTitle('Description'),
              const SizedBox(height: 6),
              Text(
                _record.description.isEmpty
                    ? 'No description provided.'
                    : _record.description,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(height: 1.5),
              ),
              const SizedBox(height: 20),
              const _SectionTitle('Details'),
              const SizedBox(height: 10),
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth >= 480 ? 2 : 1;
                  const spacing = 12.0;
                  final width =
                      (constraints.maxWidth - spacing * (columns - 1)) /
                      columns;
                  return Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: [
                      for (final detail in details)
                        SizedBox(
                          width: width,
                          child: _DetailItem(
                            label: detail.label,
                            value: detail.value,
                          ),
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  const _SectionTitle('Update history timeline'),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: colors.secondaryContainer,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      '${_record.updateHistory.length}',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: colors.onSecondaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (_record.updateHistory.isEmpty)
                Text(
                  'No update notes yet.',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: colors.onSurfaceVariant),
                )
              else
                _UpdateHistoryTimeline(entries: _record.updateHistory),
              const SizedBox(height: 20),
              Row(
                children: [
                  const _SectionTitle('Linked awareness resources'),
                  const Spacer(),
                  TextButton.icon(
                    key: const ValueKey('record-detail-link-resources'),
                    onPressed: _manageLinkedResources,
                    icon: const Icon(Icons.link_rounded, size: 18),
                    label: const Text('Link resources'),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              FutureBuilder<List<AwarenessResource>>(
                future: _resourcesFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        'Loading awareness resources...',
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: colors.onSurfaceVariant),
                      ),
                    );
                  }
                  if (snapshot.hasError) {
                    return Text(
                      'Awareness resources could not be loaded.',
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: colors.onSurfaceVariant),
                    );
                  }
                  final linked = _linkedResourcesFor(snapshot.data ?? const []);
                  if (linked.isEmpty) {
                    return Text(
                      'No awareness resources linked yet. Attach Definitions, Rights, or Guidance items for quick context.',
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: colors.onSurfaceVariant),
                    );
                  }
                  return Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final resource in linked)
                        InputChip(
                          key: ValueKey('linked-resource-${resource.id}'),
                          avatar: Icon(
                            _resourceCategoryIcon(resource.category),
                            size: 17,
                          ),
                          label: Text(resource.title),
                          tooltip: resource.summary,
                          onPressed: () => _showLinkedResourceDetails(resource),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: Theme.of(context).textTheme.titleSmall
        ?.copyWith(fontWeight: FontWeight.w700),
  );
}

class _DetailItem extends StatelessWidget {
  const _DetailItem({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: colors.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _ArchivedPill extends StatelessWidget {
  const _ArchivedPill();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.archive_outlined,
            size: 13,
            color: colors.onSurfaceVariant,
          ),
          const SizedBox(width: 5),
          Text(
            'Archived',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _PriorityPill extends StatelessWidget {
  const _PriorityPill({required this.priority});

  final TrackerRecordPriority priority;

  @override
  Widget build(BuildContext context) {
    final color = recordPriorityColor(priority);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            '${priority.label} priority',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _UpdateHistoryTimeline extends StatelessWidget {
  const _UpdateHistoryTimeline({required this.entries});

  final List<TrackerRecordNote> entries;

  @override
  Widget build(BuildContext context) {
    final ordered = [...entries]
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return Column(
      children: [
        for (var index = 0; index < ordered.length; index++)
          _TimelineEntry(
            note: ordered[index],
            isLast: index == ordered.length - 1,
          ),
      ],
    );
  }
}

class _TimelineEntry extends StatelessWidget {
  const _TimelineEntry({required this.note, required this.isLast});

  final TrackerRecordNote note;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final transition = _statusTransitionFor(note);
    final markerColor = transition == null
        ? colors.primary
        : recordStatusColor(transition.next, colors);
    final comment = _noteComment(note, transition: transition);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 20,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 5),
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: markerColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(width: 2, color: colors.outlineVariant),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              key: ValueKey('timeline-entry-${note.id}'),
              margin: EdgeInsets.only(bottom: isLast ? 0 : 14),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.schedule_rounded,
                        size: 13,
                        color: colors.onSurfaceVariant,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          _formatDateTime(note.createdAt),
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(color: colors.onSurfaceVariant),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: colors.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          transition == null ? 'Note' : 'Status update',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(color: colors.onSurfaceVariant),
                        ),
                      ),
                    ],
                  ),
                  if (transition != null) ...[
                    const SizedBox(height: 10),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 10,
                      runSpacing: 8,
                      children: [
                        _StatusSnapshot(
                          label: 'Previous status',
                          status: transition.previous,
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 16),
                          child: Icon(
                            Icons.arrow_forward_rounded,
                            size: 18,
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        _StatusSnapshot(
                          label: 'New status',
                          status: transition.next,
                        ),
                      ],
                    ),
                  ],
                  if (comment.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      'Comment',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      comment,
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(height: 1.4),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusSnapshot extends StatelessWidget {
  const _StatusSnapshot({required this.label, required this.status});

  final String label;
  final TrackerRecordStatus status;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.w600,
        ),
      ),
      const SizedBox(height: 4),
      RecordStatusPill(status: status),
    ],
  );
}

IconData _resourceCategoryIcon(AwarenessResourceCategory category) =>
    switch (category) {
      AwarenessResourceCategory.definitions => Icons.menu_book_outlined,
      AwarenessResourceCategory.rights => Icons.verified_user_outlined,
      AwarenessResourceCategory.responsibilities =>
        Icons.assignment_turned_in_outlined,
      AwarenessResourceCategory.guidance => Icons.lightbulb_outline_rounded,
    };

({TrackerRecordStatus previous, TrackerRecordStatus next})?
_statusTransitionFor(TrackerRecordNote note) {
  if (note.previousStatus != null && note.newStatus != null) {
    return (previous: note.previousStatus!, next: note.newStatus!);
  }
  final match = RegExp(r'^Status changed from (.+) to (.+)$')
      .firstMatch(note.note.trim());
  if (match == null) return null;
  final previous = _statusFromLabel(match.group(1)!);
  final next = _statusFromLabel(match.group(2)!);
  if (previous == null || next == null) return null;
  return (previous: previous, next: next);
}

TrackerRecordStatus? _statusFromLabel(String label) {
  for (final status in TrackerRecordStatus.values) {
    if (status.label == label) return status;
  }
  return null;
}

String _noteComment(
  TrackerRecordNote note, {
  required ({TrackerRecordStatus previous, TrackerRecordStatus next})?
  transition,
}) {
  final trimmed = note.note.trim();
  if (transition != null &&
      note.previousStatus == null &&
      note.newStatus == null) {
    return '';
  }
  return trimmed;
}

String _formatDateTime(DateTime date) {
  final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
  final minute = date.minute.toString().padLeft(2, '0');
  final period = date.hour >= 12 ? 'PM' : 'AM';
  return '${_months[date.month]} ${date.day}, ${date.year} · $hour:$minute $period';
}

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
